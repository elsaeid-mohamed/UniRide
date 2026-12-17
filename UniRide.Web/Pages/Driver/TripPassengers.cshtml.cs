using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.Data.SqlClient;

namespace UniRide.Pages.Driver;

public class TripPassengersModel : PageModel
{
    private readonly Db Db;
    public TripPassengersModel(Db db) { Db = db; }

    [BindProperty(SupportsGet = true)] public int Id { get; set; }

    public Row Trip;
    public List<Row> Passengers;
    public static readonly string[] Types = { "Late Arrival", "No Show", "Payment Dispute", "Harassment", "Other" };

    // 1. Load the trip and its passengers
    void Load()
    {
        Trip = Db.Query(Q.TripHeader, new { TripID = Id, DriverID = User.Id() }).FirstOrDefault();
        Passengers = Trip == null ? new List<Row>() : Db.Query(Q.TripPassengers, new { TripID = Id, DriverID = User.Id() });
    }

    // 2. Show the passengers of a trip
    public IActionResult OnGet() { Load(); return Trip == null ? NotFound() : Page(); }

    // 3. Mark a passenger as paid
    // the driver marks a payment as received (for example cash)
    public IActionResult OnPostPaid(int bookingId)
    {
        var n = Db.Exec(@"UPDATE cs SET cs.PaymentStatus = 'Paid', cs.PaymentDate = SYSDATETIME()
                          FROM dbo.CostShare cs JOIN dbo.Booking b ON b.BookingID = cs.BookingID JOIN dbo.Trip t ON t.TripID = b.TripID
                          WHERE cs.BookingID = @b AND t.DriverID = @d AND cs.PaymentStatus = 'Pending'",
                        new { b = bookingId, d = User.Id() });
        TempData[n > 0 ? "Msg" : "Err"] = n > 0 ? "Payment marked as received." : "Nothing to mark.";
        return RedirectToPage(new { id = Id });
    }

    // 4. Rate a passenger
    public IActionResult OnPostRate(int bookingId, int score, string comment)
    {
        var bad = Rules.ScoreError(score) ?? Rules.TooLong(comment, 500, "Comment");
        if (bad != null) { TempData["Err"] = bad; return RedirectToPage(new { id = Id }); }
        try
        {
            var n = Db.Exec(@"INSERT INTO dbo.Rating (Score, Comment, RatingType, BookingID)
                              SELECT @s, @c, 'DriverToPassenger', b.BookingID
                              FROM dbo.Booking b JOIN dbo.Trip t ON t.TripID = b.TripID
                              WHERE b.BookingID = @b AND t.DriverID = @d AND b.Status = 'Completed'
                                AND NOT EXISTS (SELECT 1 FROM dbo.Rating r WHERE r.BookingID = b.BookingID AND r.RatingType = 'DriverToPassenger')",
                            new { s = score, c = string.IsNullOrWhiteSpace(comment) ? null : comment.Trim(), b = bookingId, d = User.Id() });
            TempData[n > 0 ? "Msg" : "Err"] = n > 0 ? "Passenger rated." : "You can rate a completed booking only once.";
        }
        catch (SqlException ex) { TempData["Err"] = Sx.Of(ex); }
        return RedirectToPage(new { id = Id });
    }

    // 5. Report a passenger
    public IActionResult OnPostReport(int bookingId, string type, string description)
    {
        if (string.IsNullOrWhiteSpace(description)) { TempData["Err"] = "Please describe the problem."; return RedirectToPage(new { id = Id }); }
        if (!Types.Contains(type)) { TempData["Err"] = "Choose the complaint type from the list."; return RedirectToPage(new { id = Id }); }
        var bad = Rules.TooLong(description, 1000, "Description");
        if (bad != null) { TempData["Err"] = bad; return RedirectToPage(new { id = Id }); }
        try
        {
            var n = Db.Exec(@"INSERT INTO dbo.Complaint (Type, Description, ReporterID, ReportedUserID, TripID, BookingID)
                              SELECT @t, @desc, @d, b.PassengerID, b.TripID, b.BookingID
                              FROM dbo.Booking b JOIN dbo.Trip t ON t.TripID = b.TripID
                              WHERE b.BookingID = @b AND t.DriverID = @d",
                            new { t = type, desc = description.Trim(), d = User.Id(), b = bookingId });
            TempData[n > 0 ? "Msg" : "Err"] = n > 0 ? "Your complaint was sent to the admins." : "Booking not found.";
        }
        catch (SqlException ex) { TempData["Err"] = Sx.Of(ex); }
        return RedirectToPage(new { id = Id });
    }
}
