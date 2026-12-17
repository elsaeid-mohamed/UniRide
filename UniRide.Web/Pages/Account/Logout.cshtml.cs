using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.Data.SqlClient;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;

namespace UniRide.Pages.Account;

public class LogoutModel : PageModel
{
    private readonly Db Db;
    public LogoutModel(Db db) { Db = db; }

    // 1. Open the logout address (redirect to home)
    public IActionResult OnGet() { return RedirectToPage("/Index"); }

    // 2. Log out
    public async Task<IActionResult> OnPostAsync()
    {
        await HttpContext.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);
        return RedirectToPage("/Index");
    }
}
