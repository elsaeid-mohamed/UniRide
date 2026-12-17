using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.Data.SqlClient;
using Microsoft.AspNetCore.Identity;

namespace UniRide.Pages.Account;

public class RegisterModel : PageModel
{
    private readonly Db Db;
    public RegisterModel(Db db) { Db = db; }

    [BindProperty] public string FirstName { get; set; }
    [BindProperty] public string LastName { get; set; }
    [BindProperty] public string Email { get; set; }
    [BindProperty] public string Password { get; set; }
    [BindProperty] public string Phone { get; set; }
    [BindProperty] public string Gender { get; set; }
    [BindProperty] public string StudentID { get; set; }
    [BindProperty] public int UniversityID { get; set; }
    [BindProperty] public bool AsPassenger { get; set; }
    [BindProperty] public string EmergencyPhone { get; set; }
    [BindProperty] public bool AsDriver { get; set; }
    [BindProperty] public string LicenseNo { get; set; }
    [BindProperty] public DateTime? LicenseEndDate { get; set; }

    public List<Row> Universities = new List<Row>();
    public string Error;

    // 1. Load the universities list
    void Load() { Universities = Db.Query(Q.Universities); }
    // 2. Show the sign-up form
    public void OnGet() { Load(); AsPassenger = true; }

    // 3. Turn empty text into null
    static string Blank(string s) { return string.IsNullOrWhiteSpace(s) ? null : s.Trim(); }

    // 4. Create an account
    public IActionResult OnPost()
    {
        Load();
        if (string.IsNullOrWhiteSpace(FirstName) || string.IsNullOrWhiteSpace(LastName) ||
            string.IsNullOrWhiteSpace(Email) || string.IsNullOrWhiteSpace(StudentID))
        { Error = "Please fill in your name, email and student ID."; return Page(); }
        { var pe = Rules.PasswordError(Password); if (pe != null) { Error = pe; return Page(); } }
        if (!AsPassenger && !AsDriver) { Error = "Choose at least one role: passenger or driver."; return Page(); }
        if (AsDriver && (string.IsNullOrWhiteSpace(LicenseNo) || LicenseEndDate == null))
        { Error = "Drivers must enter the license number and its end date."; return Page(); }

        var uni = Universities.FirstOrDefault(x => x.Int("UniversityID") == UniversityID);
        if (uni == null) { Error = "Choose your university."; return Page(); }
        if (!Email.Trim().EndsWith("@" + uni.Str("EmailType"), StringComparison.OrdinalIgnoreCase))
        { Error = "Use your university email (@" + uni.Str("EmailType") + ")."; return Page(); }

        try
        {
            var hash = new PasswordHasher<object>().HashPassword(null, Password);
            Db.Transaction(tx =>
            {
                var id = Convert.ToInt32(tx.Scalar(
                    @"INSERT INTO dbo.Users (FirstName, LastName, Email, PasswordHash, Phone, Gender, StudentID, UniversityID)
                      VALUES (@FirstName, @LastName, @Email, @hash, @Phone, @Gender, @StudentID, @UniversityID);
                      SELECT CAST(SCOPE_IDENTITY() AS INT);",
                    new { FirstName = FirstName.Trim(), LastName = LastName.Trim(), Email = Email.Trim(), hash,
                          Phone = Blank(Phone), Gender = Blank(Gender), StudentID = StudentID.Trim(), UniversityID }));
                if (AsPassenger)
                    tx.Exec("INSERT INTO dbo.Passenger (UserID, EmergencyPhone) VALUES (@id, @ep)", new { id, ep = Blank(EmergencyPhone) });
                if (AsDriver)
                    tx.Exec("INSERT INTO dbo.Driver (UserID, LicenseNo, LicenseEndDate) VALUES (@id, @no, @ends)",
                            new { id, no = LicenseNo.Trim(), ends = LicenseEndDate.Value });
            });
        }
        catch (SqlException ex) { Error = Sx.Of(ex); return Page(); }

        TempData["Msg"] = "Account created. An admin must verify it before you can book or offer trips. You can log in now.";
        return RedirectToPage("/Account/Login");
    }
}
