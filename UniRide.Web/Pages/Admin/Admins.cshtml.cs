using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.Data.SqlClient;
using Microsoft.AspNetCore.Identity;

namespace UniRide.Pages.Admin;

public class AdminsModel : PageModel
{
    private readonly Db Db;
    public AdminsModel(Db db) { Db = db; }

    public List<Row> Admins, Universities;

    // 1. Load admins and universities
    void Load()
    {
        Admins = Db.Query(Q.AdminList);
        Universities = Db.Query(Q.Universities);
    }

    // 2. Show the admins page
    public void OnGet() { Load(); }

    // 3. Create a new admin account
    // (a) a brand-new admin account
    public IActionResult OnPostCreate(string firstName, string lastName, string email, string password, string phone,
                                      string gender, string studentId, int universityId, string role)
    {
        if (string.IsNullOrWhiteSpace(firstName) || string.IsNullOrWhiteSpace(lastName) || string.IsNullOrWhiteSpace(email) ||
            string.IsNullOrWhiteSpace(studentId) || string.IsNullOrWhiteSpace(role))
        { TempData["Err"] = "Fill in all the required fields."; return RedirectToPage(); }
        { var pe = Rules.PasswordError(password); if (pe != null) { TempData["Err"] = pe; return RedirectToPage(); } }
        try
        {
            var hash = new PasswordHasher<object>().HashPassword(null, password);
            Db.Transaction(tx =>
            {
                var id = Convert.ToInt32(tx.Scalar(
                    @"INSERT INTO dbo.Users (FirstName, LastName, Email, PasswordHash, Phone, Gender, StudentID, UniversityID)
                      VALUES (@f, @l, @e, @h, @p, @g, @s, @u); SELECT CAST(SCOPE_IDENTITY() AS INT);",
                    new { f = firstName.Trim(), l = lastName.Trim(), e = email.Trim(), h = hash,
                          p = string.IsNullOrWhiteSpace(phone) ? null : phone.Trim(),
                          g = string.IsNullOrWhiteSpace(gender) ? null : gender, s = studentId.Trim(), u = universityId }));
                tx.Exec("INSERT INTO dbo.Admin (UserID, AdminRole, AddedByAdminID) VALUES (@id, @r, @a)", new { id, r = role.Trim(), a = User.Id() });
                tx.Exec("UPDATE dbo.Users SET Verified = 1, VerifiedByAdminID = @a, VerificationDate = CAST(GETDATE() AS DATE) WHERE UserID = @id",
                        new { id, a = User.Id() });
            });
            TempData["Msg"] = "Admin account created.";
        }
        catch (SqlException ex) { TempData["Err"] = Sx.Of(ex); }
        return RedirectToPage();
    }

    // 4. Make an existing user an admin
    // (b) make an existing user an admin
    public IActionResult OnPostPromote(string email, string role)
    {
        try
        {
            var n = Db.Exec(@"INSERT INTO dbo.Admin (UserID, AdminRole, AddedByAdminID)
                              SELECT u.UserID, @r, @a FROM dbo.Users u
                              WHERE u.Email = @e AND NOT EXISTS (SELECT 1 FROM dbo.Admin x WHERE x.UserID = u.UserID)",
                            new { r = string.IsNullOrWhiteSpace(role) ? "Support Admin" : role.Trim(), a = User.Id(), e = (email ?? "").Trim() });
            TempData[n > 0 ? "Msg" : "Err"] = n > 0 ? "User is now an admin." : "No such user, or the user is already an admin.";
        }
        catch (SqlException ex) { TempData["Err"] = Sx.Of(ex); }
        return RedirectToPage();
    }
}
