using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.Data.SqlClient;

namespace UniRide.Pages.Admin;

public class IndexModel : PageModel
{
    private readonly Db Db;
    public IndexModel(Db db) { Db = db; }

    public Row S;
    public List<Row> Status;
    // 1. Load the admin dashboard
    public void OnGet()
    {
        S = Db.Query(Q.SystemSummary).First();
        Status = Db.Query(Reports.All.First(r => r.Key == "status").Sql);
    }
}
