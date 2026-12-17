using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.Data.SqlClient;

namespace UniRide.Pages.Driver;

public class RequestsModel : PageModel
{
    private readonly Db Db;
    public RequestsModel(Db db) { Db = db; }

    public List<Row> Requests;

    // 1. List pending seat requests
    public void OnGet() { Requests = Db.Query(Q.DriverRequests, new { DriverID = User.Id() }); }

    // 2. Accept a seat request
    public IActionResult OnPostAccept(int bookingId)
    {
        try
        {
            Db.Transaction(tx =>
            {
                var n = tx.Exec(@"UPDATE b SET b.Status = 'Accepted', b.ResponseDate = SYSDATETIME()
                                  FROM dbo.Booking b JOIN dbo.Trip t ON t.TripID = b.TripID
                                  WHERE b.BookingID = @b AND t.DriverID = @d AND b.Status = 'Pending'",
                                new { b = bookingId, d = User.Id() });
                if (n == 0) throw new InvalidOperationException("This request is no longer pending.");
                // the cost share = price per seat x seats (the passenger chooses how to pay)
                tx.Exec(@"INSERT INTO dbo.CostShare (Amount, PaymentMethod, BookingID)
                          SELECT b.SeatsRequested * t.PricePerSeat, 'Cash', b.BookingID
                          FROM dbo.Booking b JOIN dbo.Trip t ON t.TripID = b.TripID
                          WHERE b.BookingID = @b AND NOT EXISTS (SELECT 1 FROM dbo.CostShare c WHERE c.BookingID = b.BookingID)",
                        new { b = bookingId });
            });
            TempData["Msg"] = "Request accepted.";
        }
        catch (InvalidOperationException ex) { TempData["Err"] = ex.Message; }
        catch (SqlException ex) { TempData["Err"] = Sx.Of(ex); }
        return RedirectToPage();
    }

    // 3. Reject a seat request
    public IActionResult OnPostReject(int bookingId)
    {
        var n = Db.Exec(@"UPDATE b SET b.Status = 'Rejected', b.ResponseDate = SYSDATETIME()
                          FROM dbo.Booking b JOIN dbo.Trip t ON t.TripID = b.TripID
                          WHERE b.BookingID = @b AND t.DriverID = @d AND b.Status = 'Pending'",
                        new { b = bookingId, d = User.Id() });
        TempData[n > 0 ? "Msg" : "Err"] = n > 0 ? "Request rejected." : "This request is no longer pending.";
        return RedirectToPage();
    }
}
