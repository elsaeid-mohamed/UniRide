using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.Data.SqlClient;

namespace UniRide.Pages.Passenger;

public class SearchModel : PageModel
{
    private readonly Db Db;
    public SearchModel(Db db) { Db = db; }

    [BindProperty(SupportsGet = true)] public int? AreaID { get; set; }
    [BindProperty(SupportsGet = true)] public DateTime? Date { get; set; }
    [BindProperty(SupportsGet = true)] public string Direction { get; set; }
    [BindProperty(SupportsGet = true)] public int? UniversityID { get; set; }
    [BindProperty(SupportsGet = true)] public TimeSpan? FromTime { get; set; }
    [BindProperty(SupportsGet = true)] public int Seats { get; set; } = 1;

    public List<Row> Areas, Universities, Trips;

    // 1. Search for trips
    public void OnGet()
    {
        if (Seats < 1) Seats = 1;
        Areas = Db.Query(Q.Areas);
        Universities = Db.Query(Q.Universities);
        Trips = Db.Query(Q.TripSearch, new
        {
            PassengerID = User.Id(),
            AreaID,
            Date,
            Direction = string.IsNullOrEmpty(Direction) ? null : Direction,
            UniversityID,
            FromTime,
            Seats
        });
    }
}
