using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.Data.SqlClient;

namespace UniRide.Pages.Passenger;

public class BookingsModel : PageModel
{
    private readonly Db Db;
    public BookingsModel(Db db) { Db = db; }

    public List<Row> Bookings;
    public Row Summary;
    public static readonly string[] Types = { "Unsafe Driving", "Late Arrival", "No Show", "Payment Dispute", "Harassment", "Other" };

    // 1. List my bookings
    public void OnGet()
    {
        Bookings = Db.Query(Q.MyBookings, new { PassengerID = User.Id() });
        Summary = Db.Query(Q.PassengerSummary, new { PassengerID = User.Id() }).FirstOrDefault();
    }

    // 2. Cancel a booking
    // cancel a Pending / Accepted booking before the trip starts
    public IActionResult OnPostCancel(int bookingId)
    {
        try
        {
            Db.Transaction(tx =>
            {
                var n = tx.Exec(@"UPDATE b SET b.Status = 'Cancelled'
                                  FROM dbo.Booking b JOIN dbo.Trip t ON t.TripID = b.TripID
                                  WHERE b.BookingID = @b AND b.PassengerID = @p
                                    AND b.Status IN ('Pending', 'Accepted') AND t.Status = 'Scheduled'",
                                new { b = bookingId, p = User.Id() });
                if (n == 0) throw new InvalidOperationException("This booking can no longer be cancelled.");
                tx.Exec(@"DELETE FROM dbo.CostShare WHERE BookingID = @b AND PaymentStatus = 'Pending'", new { b = bookingId });
                tx.Exec(@"UPDATE dbo.CostShare SET PaymentStatus = 'Refunded' WHERE BookingID = @b AND PaymentStatus = 'Paid'", new { b = bookingId });
            });
            TempData["Msg"] = "Booking cancelled.";
        }
        catch (InvalidOperationException ex) { TempData["Err"] = ex.Message; }
        catch (SqlException ex) { TempData["Err"] = Sx.Of(ex); }
        return RedirectToPage();
    }

    // 3. Pay for a booking
    // pay the cost share of an accepted booking
    public IActionResult OnPostPay(int bookingId, string method)
    {
        if (!Rules.PaymentMethods.Contains(method)) { TempData["Err"] = "Choose a payment method from the list."; return RedirectToPage(); }
        try
        {
            var n = Db.Exec(@"UPDATE cs SET cs.PaymentMethod = @m, cs.PaymentStatus = 'Paid', cs.PaymentDate = SYSDATETIME()
                              FROM dbo.CostShare cs JOIN dbo.Booking b ON b.BookingID = cs.BookingID
                              WHERE cs.BookingID = @b AND b.PassengerID = @p AND b.Status = 'Accepted' AND cs.PaymentStatus = 'Pending'",
                            new { m = method, b = bookingId, p = User.Id() });
            TempData[n > 0 ? "Msg" : "Err"] = n > 0 ? "Payment done." : "Nothing to pay for this booking.";
        }
        catch (SqlException ex) { TempData["Err"] = Sx.Of(ex); }
        return RedirectToPage();
    }

    // 4. Rate the driver
    public IActionResult OnPostRate(int bookingId, int score, string comment)
    {
        var bad = Rules.ScoreError(score) ?? Rules.TooLong(comment, 500, "Comment");
        if (bad != null) { TempData["Err"] = bad; return RedirectToPage(); }
        try
        {
            var n = Db.Exec(@"INSERT INTO dbo.Rating (Score, Comment, RatingType, BookingID)
                              SELECT @s, @c, 'PassengerToDriver', b.BookingID
                              FROM dbo.Booking b
                              WHERE b.BookingID = @b AND b.PassengerID = @p AND b.Status = 'Completed'
                                AND NOT EXISTS (SELECT 1 FROM dbo.Rating r WHERE r.BookingID = b.BookingID AND r.RatingType = 'PassengerToDriver')",
                            new { s = score, c = string.IsNullOrWhiteSpace(comment) ? null : comment.Trim(), b = bookingId, p = User.Id() });
            TempData[n > 0 ? "Msg" : "Err"] = n > 0 ? "Thank you for rating the driver." : "You can rate a completed booking only once.";
        }
        catch (SqlException ex) { TempData["Err"] = Sx.Of(ex); }
        return RedirectToPage();
    }

    // 5. Report the driver
    public IActionResult OnPostReport(int bookingId, string type, string description)
    {
        if (string.IsNullOrWhiteSpace(description)) { TempData["Err"] = "Please describe the problem."; return RedirectToPage(); }
        if (!Types.Contains(type)) { TempData["Err"] = "Choose the complaint type from the list."; return RedirectToPage(); }
        var bad = Rules.TooLong(description, 1000, "Description");
        if (bad != null) { TempData["Err"] = bad; return RedirectToPage(); }
        try
        {
            var n = Db.Exec(@"INSERT INTO dbo.Complaint (Type, Description, ReporterID, ReportedUserID, TripID, BookingID)
                              SELECT @t, @d, @p, t.DriverID, t.TripID, b.BookingID
                              FROM dbo.Booking b JOIN dbo.Trip t ON t.TripID = b.TripID
                              WHERE b.BookingID = @b AND b.PassengerID = @p",
                            new { t = type, d = description.Trim(), p = User.Id(), b = bookingId });
            TempData[n > 0 ? "Msg" : "Err"] = n > 0 ? "Your complaint was sent to the admins." : "Booking not found.";
        }
        catch (SqlException ex) { TempData["Err"] = Sx.Of(ex); }
        return RedirectToPage();
    }
}
