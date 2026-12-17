using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.Data.SqlClient;

namespace UniRide.Pages.Admin;

public class PlacesModel : PageModel
{
    private readonly Db Db;
    public PlacesModel(Db db) { Db = db; }

    public List<Row> Areas;
    public Dictionary<int, List<Row>> PointsByArea = new Dictionary<int, List<Row>>();

    // 1. List areas and pickup points
    public void OnGet()
    {
        Areas = Db.Query(Q.AreasWithPoints);
        foreach (var a in Areas)
            PointsByArea[a.Int("AreaID")] = Db.Query(Q.PointsOfArea, new { AreaID = a.Int("AreaID") });
    }

    // 2. Show the result message
    IActionResult Done(string ok, int n, string fail)
    {
        TempData[n > 0 ? "Msg" : "Err"] = n > 0 ? ok : fail;
        return RedirectToPage();
    }

    // 3. Add an area
    public IActionResult OnPostAddArea(string name, string city)
    {
        if (string.IsNullOrWhiteSpace(name) || string.IsNullOrWhiteSpace(city)) { TempData["Err"] = "Name and city are required."; return RedirectToPage(); }
        return Done("Area added.", Db.Exec("INSERT INTO dbo.Area (Name, City) VALUES (@n, @c)", new { n = name.Trim(), c = city.Trim() }), "");
    }

    // 4. Edit an area
    public IActionResult OnPostEditArea(int areaId, string name, string city)
    {
        return Done("Area updated.", Db.Exec("UPDATE dbo.Area SET Name = @n, City = @c WHERE AreaID = @a", new { n = (name ?? "").Trim(), c = (city ?? "").Trim(), a = areaId }), "Nothing changed.");
    }

    // 5. Delete an area
    public IActionResult OnPostDeleteArea(int areaId)
    {
        return Done("Area deleted.", Db.Exec(@"DELETE FROM dbo.Area WHERE AreaID = @a AND NOT EXISTS (SELECT 1 FROM dbo.PickupPoint WHERE AreaID = @a)", new { a = areaId }),
                    "This area still has pickup points, so it cannot be deleted.");
    }

    // 6. Add a pickup point
    public IActionResult OnPostAddPoint(int areaId, string name, string description, decimal? lat, decimal? lng)
    {
        if (string.IsNullOrWhiteSpace(name)) { TempData["Err"] = "Name is required."; return RedirectToPage(); }
        if ((lat == null) != (lng == null)) { TempData["Err"] = "Enter both latitude and longitude, or neither."; return RedirectToPage(); }
        try
        {
            return Done("Pickup point added.", Db.Exec(@"INSERT INTO dbo.PickupPoint (Name, Description, Latitude, Longitude, AreaID) VALUES (@n, @d, @la, @lo, @a)",
                new { n = name.Trim(), d = string.IsNullOrWhiteSpace(description) ? null : description.Trim(), la = lat, lo = lng, a = areaId }), "");
        }
        catch (SqlException ex) { TempData["Err"] = Sx.Of(ex); return RedirectToPage(); }
    }

    // 7. Edit a pickup point
    public IActionResult OnPostEditPoint(int pointId, string name, string description)
    {
        return Done("Pickup point updated.", Db.Exec("UPDATE dbo.PickupPoint SET Name = @n, Description = @d WHERE PointID = @p",
            new { n = (name ?? "").Trim(), d = string.IsNullOrWhiteSpace(description) ? null : description.Trim(), p = pointId }), "Nothing changed.");
    }

    // 8. Delete a pickup point
    public IActionResult OnPostDeletePoint(int pointId)
    {
        return Done("Pickup point deleted.", Db.Exec(@"DELETE FROM dbo.PickupPoint WHERE PointID = @p
              AND NOT EXISTS (SELECT 1 FROM dbo.Trip WHERE PointID = @p) AND NOT EXISTS (SELECT 1 FROM dbo.Booking WHERE PointID = @p)
              AND NOT EXISTS (SELECT 1 FROM dbo.SavedPickupPoint WHERE PointID = @p) AND NOT EXISTS (SELECT 1 FROM dbo.SavedRoute WHERE PointID = @p)",
              new { p = pointId }), "This point is used by trips, bookings or favorites, so it cannot be deleted.");
    }
}
