using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.Data.SqlClient;

namespace UniRide.Pages.Admin;

public class VerifyModel : PageModel
{
    private readonly Db Db;
    public VerifyModel(Db db) { Db = db; }

    public List<Row> Users, Licenses, Expiring;

    // 1. List accounts and licenses to check
    public void OnGet()
    {
        Users = Db.Query(Q.PendingUsers);
        Licenses = Db.Query(Q.PendingLicenses);
        Expiring = Db.Query(Q.ExpiringLicenses);
    }

    // 2. Verify a student account
    public IActionResult OnPostVerify(int userId)
    {
        var n = Db.Exec(@"UPDATE dbo.Users SET Verified = 1, VerifiedByAdminID = @a, VerificationDate = CAST(GETDATE() AS DATE)
                          WHERE UserID = @u AND Verified = 0", new { a = User.Id(), u = userId });
        TempData[n > 0 ? "Msg" : "Err"] = n > 0 ? "Account verified." : "Already verified.";
        return RedirectToPage();
    }

    // 3. Approve a driving license
    public IActionResult OnPostApprove(int driverId)
    {
        var n = Db.Exec(@"UPDATE dbo.Driver SET LicenseStatus = 'Approved', LicenseApprovedByAdminID = @a, ApprovalDate = CAST(GETDATE() AS DATE)
                          WHERE UserID = @d AND LicenseStatus = 'Pending' AND LicenseEndDate > CAST(GETDATE() AS DATE)",
                        new { a = User.Id(), d = driverId });
        TempData[n > 0 ? "Msg" : "Err"] = n > 0 ? "License approved." : "Cannot approve: the license is not pending or it has already expired.";
        return RedirectToPage();
    }

    // 4. Mark ended licenses as expired
    public IActionResult OnPostExpire()
    {
        var n = Db.Exec(@"UPDATE dbo.Driver SET LicenseStatus = 'Expired'
                          WHERE LicenseStatus = 'Approved' AND LicenseEndDate < CAST(GETDATE() AS DATE)");
        TempData["Msg"] = n + " expired license(s) updated.";
        return RedirectToPage();
    }
}
