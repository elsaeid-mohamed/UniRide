using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.Data.SqlClient;

namespace UniRide.Pages.Admin;

public class ReportsModel : PageModel
{
    private readonly Db Db;
    public ReportsModel(Db db) { Db = db; }

    [BindProperty(SupportsGet = true)] public string Key { get; set; }

    public ReportDef Current;
    public List<Row> Result;
    public string Error;

    // the screen shows names, never IDs: every ID parameter is a list of names
    public static readonly Dictionary<string, string> Labels = new Dictionary<string, string>
    {
        { "DriverID", "Driver" }, { "PassengerID", "Passenger" }, { "AreaID", "Area" },
        { "UniversityID", "University" }, { "FromDate", "From date" }, { "ToDate", "To date" }
    };
    public Dictionary<string, List<Row>> Options = new Dictionary<string, List<Row>>();

    // 1. Load the dropdown lists of a report
    void LoadOptions()
    {
        foreach (var p in Current.Params)
        {
            if (p == "DriverID")
                Options[p] = Db.Query(@"SELECT d.UserID AS Value, CONCAT(u.FirstName, N' ', u.LastName) AS Label
                                        FROM dbo.Driver d JOIN dbo.Users u ON u.UserID = d.UserID ORDER BY u.FirstName, u.LastName");
            else if (p == "PassengerID")
                Options[p] = Db.Query(@"SELECT ps.UserID AS Value, CONCAT(u.FirstName, N' ', u.LastName) AS Label
                                        FROM dbo.Passenger ps JOIN dbo.Users u ON u.UserID = ps.UserID ORDER BY u.FirstName, u.LastName");
            else if (p == "AreaID")
                Options[p] = Db.Query("SELECT AreaID AS Value, CONCAT(Name, N' - ', City) AS Label FROM dbo.Area ORDER BY Name");
            else if (p == "UniversityID")
                Options[p] = Db.Query("SELECT UniversityID AS Value, Name AS Label FROM dbo.University ORDER BY Name");
        }
    }

    // 2. Run the chosen report
    public void OnGet()
    {
        Current = Reports.All.FirstOrDefault(r => r.Key == Key);
        if (Current == null) return;
        LoadOptions();

        var args = new Dictionary<string, object>();
        foreach (var p in Current.Params)
        {
            var raw = Request.Query[p].ToString();
            if (string.IsNullOrWhiteSpace(raw)) continue;
            if (p.EndsWith("Date") && DateTime.TryParse(raw, out var d)) args[p] = d;
            else if (p.EndsWith("ID") && int.TryParse(raw, out var i)) args[p] = i;
        }

        if (Current.Params.Any(p => !args.ContainsKey(p)))
        {
            if (Request.Query.Count > 1) Error = "Fill in every value of this report.";
            return;
        }

        try { Result = Db.Query(Current.Sql, args); }
        catch (SqlException ex) { Error = Sx.Of(ex); }
    }
}
