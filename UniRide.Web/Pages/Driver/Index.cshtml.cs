using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.Data.SqlClient;

namespace UniRide.Pages.Driver;

public class IndexModel : PageModel
{
    private readonly Db Db;
    public IndexModel(Db db) { Db = db; }

    public Row Summary, Lic;
    public List<Row> Monthly;

    // 1. Load the driver dashboard
    public void OnGet()
    {
        var p = new { DriverID = User.Id() };
        Summary = Db.Query(Q.DriverSummary, p).FirstOrDefault();
        Lic = Db.Query(Q.DriverLicense, p).FirstOrDefault();
        Monthly = Db.Query(Q.DriverMonthly, p);
    }
}
