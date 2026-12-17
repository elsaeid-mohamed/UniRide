using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.Data.SqlClient;
using Microsoft.AspNetCore.Identity;

namespace UniRide.Pages;

public class ProfileModel : PageModel
{
    private readonly Db Db;
    public ProfileModel(Db db) { Db = db; }

    public Row Me;
    public Row Lic;

    // 1. Load my profile
    void Load()
    {
        Me = Db.Query(Q.Profile, new { UserID = User.Id() }).First();
        Lic = Db.Query(Q.DriverLicense, new { DriverID = User.Id() }).FirstOrDefault();
    }

    // 2. Show my profile
    public void OnGet() { Load(); }

    // 3. Change my password
    public IActionResult OnPostPassword(string oldPassword, string newPassword)
    {
        var hasher = new PasswordHasher<object>();
        var cur = Db.Scalar("SELECT PasswordHash FROM dbo.Users WHERE UserID = @u", new { u = User.Id() }) as string;
        if (cur == null || hasher.VerifyHashedPassword(null, cur, oldPassword ?? "") == PasswordVerificationResult.Failed)
        { TempData["Err"] = "Current password is wrong."; return RedirectToPage(); }
        { var pe = Rules.PasswordError(newPassword); if (pe != null) { TempData["Err"] = pe; return RedirectToPage(); } }
        Db.Exec("UPDATE dbo.Users SET PasswordHash = @h WHERE UserID = @u", new { h = hasher.HashPassword(null, newPassword), u = User.Id() });
        TempData["Msg"] = "Password changed.";
        return RedirectToPage();
    }

    // 4. Add the passenger role
    public async Task<IActionResult> OnPostBecomePassengerAsync(string emergencyPhone)
    {
        Db.Exec(@"INSERT INTO dbo.Passenger (UserID, EmergencyPhone)
                  SELECT @u, @e WHERE NOT EXISTS (SELECT 1 FROM dbo.Passenger WHERE UserID = @u)",
                new { u = User.Id(), e = string.IsNullOrWhiteSpace(emergencyPhone) ? null : emergencyPhone.Trim() });
        await Auth.SignInAsync(HttpContext, Db, User.Id());
        TempData["Msg"] = "You can now book trips as a passenger.";
        return RedirectToPage();
    }

    // 5. Add the driver role
    public async Task<IActionResult> OnPostBecomeDriverAsync(string licenseNo, DateTime? licenseEnd)
    {
        if (string.IsNullOrWhiteSpace(licenseNo) || licenseEnd == null)
        { TempData["Err"] = "Enter the license number and its end date."; return RedirectToPage(); }
        try
        {
            Db.Exec(@"INSERT INTO dbo.Driver (UserID, LicenseNo, LicenseEndDate)
                      SELECT @u, @n, @d WHERE NOT EXISTS (SELECT 1 FROM dbo.Driver WHERE UserID = @u)",
                    new { u = User.Id(), n = licenseNo.Trim(), d = licenseEnd.Value });
        }
        catch (SqlException ex) { TempData["Err"] = Sx.Of(ex); return RedirectToPage(); }
        await Auth.SignInAsync(HttpContext, Db, User.Id());
        TempData["Msg"] = "Driver profile created. An admin must approve your license before you can offer trips.";
        return RedirectToPage();
    }
}
