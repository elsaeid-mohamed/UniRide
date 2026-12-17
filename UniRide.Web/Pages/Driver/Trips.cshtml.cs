using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.Data.SqlClient;

namespace UniRide.Pages.Driver;

public class TripsModel : PageModel
{
    private readonly Db Db;
    public TripsModel(Db db) { Db = db; }

    public List<Row> Trips;

    // 1. List my trips
    public void OnGet() { Trips = Db.Query(Q.DriverTrips, new { DriverID = User.Id() }); }

    // 2. Start a trip
    public IActionResult OnPostStart(int tripId)
    {
        try
        {
            var n = Db.Exec("UPDATE dbo.Trip SET Status = 'In Progress' WHERE TripID = @t AND DriverID = @d AND Status = 'Scheduled'",
                            new { t = tripId, d = User.Id() });
            TempData[n > 0 ? "Msg" : "Err"] = n > 0 ? "Trip started." : "Only your scheduled trips can be started.";
        }
        catch (SqlException ex) { TempData["Err"] = Sx.Of(ex); }
        return RedirectToPage();
    }

    // 3. Finish a trip
    // finish: accepted bookings become Completed, pending payments become Paid
    public IActionResult OnPostFinish(int tripId)
    {
        try
        {
            Db.Transaction(tx =>
            {
                var ok = Convert.ToInt32(tx.Scalar("SELECT COUNT(*) FROM dbo.Trip WHERE TripID = @t AND DriverID = @d AND Status = 'In Progress'",
                                                   new { t = tripId, d = User.Id() }));
                if (ok == 0) throw new InvalidOperationException("Only a trip that is In Progress can be finished.");
                tx.Exec("UPDATE dbo.Booking SET Status = 'Completed' WHERE TripID = @t AND Status = 'Accepted'", new { t = tripId });
                tx.Exec(@"UPDATE cs SET cs.PaymentStatus = 'Paid', cs.PaymentDate = SYSDATETIME()
                          FROM dbo.CostShare cs JOIN dbo.Booking b ON b.BookingID = cs.BookingID
                          WHERE b.TripID = @t AND b.Status = 'Completed' AND cs.PaymentStatus = 'Pending'", new { t = tripId });
                tx.Exec("UPDATE dbo.Trip SET Status = 'Completed' WHERE TripID = @t AND DriverID = @d", new { t = tripId, d = User.Id() });
            });
            TempData["Msg"] = "Trip completed. You can now rate the passengers.";
        }
        catch (InvalidOperationException ex) { TempData["Err"] = ex.Message; }
        catch (SqlException ex) { TempData["Err"] = Sx.Of(ex); }
        return RedirectToPage();
    }

    // 4. Cancel a trip
    // cancel: cancel the bookings, refund paid money, remove unpaid cost shares, cancel the trip
    public IActionResult OnPostCancel(int tripId)
    {
        try
        {
            Db.Transaction(tx =>
            {
                var ok = Convert.ToInt32(tx.Scalar("SELECT COUNT(*) FROM dbo.Trip WHERE TripID = @t AND DriverID = @d AND Status = 'Scheduled'",
                                                   new { t = tripId, d = User.Id() }));
                if (ok == 0) throw new InvalidOperationException("Only your scheduled trips can be cancelled.");
                tx.Exec("UPDATE dbo.Booking SET Status = 'Cancelled' WHERE TripID = @t AND Status IN ('Pending', 'Accepted')", new { t = tripId });
                tx.Exec(@"UPDATE cs SET cs.PaymentStatus = 'Refunded'
                          FROM dbo.CostShare cs JOIN dbo.Booking b ON b.BookingID = cs.BookingID
                          WHERE b.TripID = @t AND b.Status = 'Cancelled' AND cs.PaymentStatus = 'Paid'", new { t = tripId });
                tx.Exec(@"DELETE cs FROM dbo.CostShare cs JOIN dbo.Booking b ON b.BookingID = cs.BookingID
                          WHERE b.TripID = @t AND b.Status = 'Cancelled' AND cs.PaymentStatus = 'Pending'", new { t = tripId });
                tx.Exec("UPDATE dbo.Trip SET Status = 'Cancelled' WHERE TripID = @t AND DriverID = @d", new { t = tripId, d = User.Id() });
            });
            TempData["Msg"] = "Trip cancelled. Its passengers were released.";
        }
        catch (InvalidOperationException ex) { TempData["Err"] = ex.Message; }
        catch (SqlException ex) { TempData["Err"] = Sx.Of(ex); }
        return RedirectToPage();
    }

    // 5. Edit a trip (price and notes)
    public IActionResult OnPostEdit(int tripId, decimal? price, string notes)
    {
        try
        {
            var n = Db.Exec(@"UPDATE dbo.Trip SET PricePerSeat = COALESCE(@price, PricePerSeat), Notes = COALESCE(@notes, Notes)
                              WHERE TripID = @t AND DriverID = @d AND Status = 'Scheduled'",
                            new { price, notes = string.IsNullOrWhiteSpace(notes) ? null : notes.Trim(), t = tripId, d = User.Id() });
            TempData[n > 0 ? "Msg" : "Err"] = n > 0 ? "Trip updated." : "Only your scheduled trips can be edited.";
        }
        catch (SqlException ex) { TempData["Err"] = Sx.Of(ex); }
        return RedirectToPage();
    }
}
