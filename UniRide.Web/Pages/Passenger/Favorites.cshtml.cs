using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.Data.SqlClient;

namespace UniRide.Pages.Passenger;

public class FavoritesModel : PageModel
{
    private readonly Db Db;
    public FavoritesModel(Db db) { Db = db; }

    public List<Row> Points, Routes, Matches, AllPoints, Universities;

    // 1. List my favorites
    public void OnGet()
    {
        var p = new { PassengerID = User.Id() };
        Points = Db.Query(Q.SavedPoints, p);
        Routes = Db.Query(Q.SavedRoutes, p);
        Matches = Db.Query(Q.SavedRouteMatches, p);
        AllPoints = Db.Query(Q.PointLabels);
        Universities = Db.Query(Q.Universities);
    }

    // 2. Save a pickup point
    public IActionResult OnPostSavePoint(int pointId)
    {
        Db.Exec(@"INSERT INTO dbo.SavedPickupPoint (PassengerID, PointID)
                  SELECT @p, @pt WHERE NOT EXISTS (SELECT 1 FROM dbo.SavedPickupPoint WHERE PassengerID = @p AND PointID = @pt)",
                new { p = User.Id(), pt = pointId });
        TempData["Msg"] = "Pickup point saved.";
        return RedirectToPage();
    }

    // 3. Remove a saved pickup point
    public IActionResult OnPostRemovePoint(int pointId)
    {
        Db.Exec("DELETE FROM dbo.SavedPickupPoint WHERE PassengerID = @p AND PointID = @pt", new { p = User.Id(), pt = pointId });
        TempData["Msg"] = "Removed.";
        return RedirectToPage();
    }

    // 4. Save a route
    public IActionResult OnPostSaveRoute(int pointId, int universityId, string direction)
    {
        Db.Exec(@"INSERT INTO dbo.SavedRoute (PassengerID, PointID, UniversityID, Direction)
                  SELECT @p, @pt, @u, @d
                  WHERE NOT EXISTS (SELECT 1 FROM dbo.SavedRoute WHERE PassengerID = @p AND PointID = @pt AND UniversityID = @u AND Direction = @d)",
                new { p = User.Id(), pt = pointId, u = universityId, d = direction });
        TempData["Msg"] = "Route saved.";
        return RedirectToPage();
    }

    // 5. Remove a saved route
    public IActionResult OnPostRemoveRoute(int routeId)
    {
        Db.Exec("DELETE FROM dbo.SavedRoute WHERE SavedRouteID = @r AND PassengerID = @p", new { r = routeId, p = User.Id() });
        TempData["Msg"] = "Removed.";
        return RedirectToPage();
    }
}
