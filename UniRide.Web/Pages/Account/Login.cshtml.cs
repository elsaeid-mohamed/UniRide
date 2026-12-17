using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.Data.SqlClient;
using Microsoft.AspNetCore.Identity;

namespace UniRide.Pages.Account;

public class LoginModel : PageModel
{
    private readonly Db Db;
    private readonly LoginGuard Guard;
    public LoginModel(Db db, LoginGuard guard) { Db = db; Guard = guard; }

    [BindProperty] public string Email { get; set; }
    [BindProperty] public string Password { get; set; }
    [BindProperty(SupportsGet = true)] public string ReturnUrl { get; set; }
    public string Error;

    // 1. Log in
    public async Task<IActionResult> OnPostAsync()
    {
        var key = LoginGuard.Key(Email, HttpContext);
        if (Guard.IsLocked(key, out var minutes))
        {
            Error = "Too many wrong attempts. Try again in " + minutes + " minute(s).";
            return Page();
        }

        var u = Db.Query("SELECT UserID, PasswordHash, AccountState FROM dbo.Users WHERE Email = @Email",
                         new { Email = (Email ?? "").Trim() }).FirstOrDefault();
        if (u == null ||
            new PasswordHasher<object>().VerifyHashedPassword(null, u.Str("PasswordHash"), Password ?? "") == PasswordVerificationResult.Failed)
        {
            Guard.Fail(key);
            Error = "Wrong email or password.";
            return Page();
        }
        Guard.Reset(key);
        if (u.Str("AccountState") != "Active")
        {
            Error = "Your account is " + u.Str("AccountState") + ". Please contact an admin.";
            return Page();
        }
        await Auth.SignInAsync(HttpContext, Db, u.Int("UserID"));
        if (!string.IsNullOrEmpty(ReturnUrl) && Url.IsLocalUrl(ReturnUrl)) return LocalRedirect(ReturnUrl);
        return RedirectToPage("/Index");
    }
}
