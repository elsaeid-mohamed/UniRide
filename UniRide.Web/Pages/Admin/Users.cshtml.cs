using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.Data.SqlClient;

namespace UniRide.Pages.Admin;

public class UsersModel : PageModel
{
    private readonly Db Db;
    public UsersModel(Db db) { Db = db; }

    [BindProperty(SupportsGet = true)] public string Search { get; set; }
    public List<Row> Items;

    // 1. Search users
    public void OnGet() { Items = Db.Query(Q.UsersSearch, new { Search = string.IsNullOrWhiteSpace(Search) ? null : Search.Trim() }); }

    // 2. Activate, suspend or ban a user
    public IActionResult OnPostState(int userId, string state)
    {
        if (state != "Active" && state != "Suspended" && state != "Banned") { TempData["Err"] = "Invalid state."; return RedirectToPage(new { search = Search }); }
        var n = Db.Exec("UPDATE dbo.Users SET AccountState = @s WHERE UserID = @u AND UserID NOT IN (SELECT UserID FROM dbo.Admin)",
                        new { s = state, u = userId });
        TempData[n > 0 ? "Msg" : "Err"] = n > 0 ? "Account is now " + state + "." : "Admin accounts cannot be changed here.";
        return RedirectToPage(new { search = Search });
    }
}
