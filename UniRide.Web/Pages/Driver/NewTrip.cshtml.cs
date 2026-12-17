using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.Data.SqlClient;

namespace UniRide.Pages.Driver;

public class NewTripModel : PageModel
{
    private readonly Db Db;
    public NewTripModel(Db db) { Db = db; }

    [BindProperty] public int VehicleID { get; set; }
    [BindProperty] public DateTime? TripDate { get; set; }
    [BindProperty] public TimeSpan? DepartureTime { get; set; }
    [BindProperty] public int TotalSeats { get; set; }
    [BindProperty] public decimal PricePerSeat { get; set; }
    [BindProperty] public string Direction { get; set; }
    [BindProperty] public int UniversityID { get; set; }
    [BindProperty] public int PointID { get; set; }
    [BindProperty] public string Notes { get; set; }
    [BindProperty] public bool Repeat { get; set; }
    [BindProperty] public DateTime? EndDate { get; set; }
    [BindProperty] public List<string> Days { get; set; } = new List<string>();

    public List<Row> Vehicles, Universities, Points;
    public Row Lic;
    public string Error;
    public static readonly string[] AllDays = { "Saturday", "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday" };

    // 1. Load vehicles, universities and pickup points
    void Load()
    {
        Vehicles = Db.Query(Q.DriverVehicles, new { DriverID = User.Id() });
        Universities = Db.Query(Q.Universities);
        Points = Db.Query(Q.PointLabels);
        Lic = Db.Query(Q.DriverLicense, new { DriverID = User.Id() }).FirstOrDefault();
    }

    // 2. Show the offer-a-trip form
    public void OnGet() { Load(); }

    // 3. Post a trip (single or repeated weekly)
    public IActionResult OnPost()
    {
        Load();
        if (TripDate == null || DepartureTime == null) { Error = "Choose the date and the time."; return Page(); }
        if (TripDate.Value.Date < DateTime.Today) { Error = "The trip date cannot be in the past."; return Page(); }
        if (Direction != "To Campus" && Direction != "From Campus") { Error = "Choose the direction."; return Page(); }
        if (TotalSeats < 1) { Error = "Offer at least one seat."; return Page(); }
        if (Repeat)
        {
            if (EndDate == null || EndDate.Value.Date < TripDate.Value.Date) { Error = "The end date must be on or after the trip date."; return Page(); }
            if ((EndDate.Value.Date - TripDate.Value.Date).TotalDays > 120) { Error = "A repeating trip can cover at most 120 days."; return Page(); }
            if (Days == null || Days.Count == 0) { Error = "Choose at least one day of the week."; return Page(); }
        }

        try
        {
            var verified = Convert.ToInt32(Db.Scalar("SELECT CAST(Verified AS INT) FROM dbo.Users WHERE UserID = @u", new { u = User.Id() }));
            if (verified != 1) { Error = "Your account is not verified yet."; return Page(); }

            int created = 0;
            Db.Transaction(tx =>
            {
                int? scheduleId = null;
                if (Repeat)
                {
                    scheduleId = Convert.ToInt32(tx.Scalar(
                        "INSERT INTO dbo.RecurringSchedule (StartDate, EndDate) VALUES (@s, @e); SELECT CAST(SCOPE_IDENTITY() AS INT);",
                        new { s = TripDate.Value.Date, e = EndDate.Value.Date }));
                    foreach (var day in Days.Where(d => AllDays.Contains(d)).Distinct())
                        tx.Exec("INSERT INTO dbo.ScheduleDay (ScheduleID, DayOfWeek) VALUES (@id, @d)", new { id = scheduleId.Value, d = day });

                    // one trip for every chosen weekday between the two dates
                    created = tx.Exec(@"
                        ;WITH Dates AS (
                            SELECT CAST(@s AS DATE) AS D
                            UNION ALL SELECT DATEADD(DAY, 1, D) FROM Dates WHERE D < @e)
                        INSERT INTO dbo.Trip (TripDate, DepartureTime, TotalSeats, PricePerSeat, Notes, Direction, DriverID, VehicleID, ScheduleID, UniversityID, PointID)
                        SELECT dt.D, @time, @seats, @price, @notes, @dir, @driver, @vehicle, @sid, @uni, @point
                        FROM Dates dt
                        JOIN dbo.ScheduleDay sd ON sd.ScheduleID = @sid
                             AND sd.DayOfWeek = CHOOSE(DATEDIFF(DAY, '2000-01-01', dt.D) % 7 + 1,
                                 'Saturday', 'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday')
                        OPTION (MAXRECURSION 400);",
                        new { s = TripDate.Value.Date, e = EndDate.Value.Date, time = DepartureTime.Value, seats = TotalSeats, price = PricePerSeat,
                              notes = string.IsNullOrWhiteSpace(Notes) ? null : Notes.Trim(), dir = Direction, driver = User.Id(),
                              vehicle = VehicleID, sid = scheduleId.Value, uni = UniversityID, point = PointID });
                    if (created == 0) throw new InvalidOperationException("None of the chosen weekdays falls between the two dates.");
                }
                else
                {
                    created = tx.Exec(@"INSERT INTO dbo.Trip (TripDate, DepartureTime, TotalSeats, PricePerSeat, Notes, Direction, DriverID, VehicleID, ScheduleID, UniversityID, PointID)
                                        VALUES (@date, @time, @seats, @price, @notes, @dir, @driver, @vehicle, NULL, @uni, @point)",
                        new { date = TripDate.Value.Date, time = DepartureTime.Value, seats = TotalSeats, price = PricePerSeat,
                              notes = string.IsNullOrWhiteSpace(Notes) ? null : Notes.Trim(), dir = Direction, driver = User.Id(),
                              vehicle = VehicleID, uni = UniversityID, point = PointID });
                }
            });
            TempData["Msg"] = created + " trip(s) created.";
            return RedirectToPage("/Driver/Trips");
        }
        catch (InvalidOperationException ex) { Error = ex.Message; return Page(); }
        catch (SqlException ex) { Error = Sx.Of(ex); return Page(); }
    }
}
