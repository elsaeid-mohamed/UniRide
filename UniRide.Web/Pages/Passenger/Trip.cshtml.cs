using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.Data.SqlClient;

namespace UniRide.Pages.Passenger;

public class TripModel : PageModel
{
    private readonly Db Db;
    public TripModel(Db db) { Db = db; }

    [BindProperty(SupportsGet = true)] public int Id { get; set; }
    [BindProperty(SupportsGet = true)] public int Seats { get; set; } = 1;
    [BindProperty] public int PointID { get; set; }

    public Row Trip;
    public List<Row> Reviews, Points;

    // 1. Load the trip, reviews and pickup points
    void Load()
    {
        if (Seats < 1) Seats = 1;
        Trip = Db.Query(Q.TripDetails, new { TripID = Id, SeatsWanted = Seats }).FirstOrDefault();
        Reviews = Db.Query(Q.DriverReviews, new { TripID = Id });
        Points = Db.Query(Q.PointLabels);
    }

    // 2. Show the trip details
    public IActionResult OnGet()
    {
        Load();
        if (Trip == null) return NotFound();
        if (PointID == 0) PointID = Trip.Int("PointID");
        return Page();
    }

    // 3. Request a seat
    public IActionResult OnPostBook()
    {
        try
        {
            var verified = Convert.ToInt32(Db.Scalar("SELECT CAST(Verified AS INT) FROM dbo.Users WHERE UserID = @u", new { u = User.Id() }));
            if (verified != 1)
            {
                TempData["Err"] = "Your account is not verified yet. An admin must verify it before you can book.";
                return RedirectToPage(new { id = Id, seats = Seats });
            }
            Db.Exec(@"INSERT INTO dbo.Booking (SeatsRequested, PassengerID, TripID, PointID)
                      VALUES (@Seats, @p, @Id, @PointID)",
                    new { Seats, p = User.Id(), Id, PointID });
            TempData["Msg"] = "Seat requested. The driver will accept or reject it.";
            return RedirectToPage("/Passenger/Bookings");
        }
        catch (SqlException ex)
        {
            TempData["Err"] = Sx.Of(ex);
            return RedirectToPage(new { id = Id, seats = Seats });
        }
    }
}
