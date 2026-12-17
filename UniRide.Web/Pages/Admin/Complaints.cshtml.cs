using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.Data.SqlClient;

namespace UniRide.Pages.Admin;

public class ComplaintsModel : PageModel
{
    private readonly Db Db;
    public ComplaintsModel(Db db) { Db = db; }

    [BindProperty(SupportsGet = true)] public string Status { get; set; }
    public List<Row> Items;

    // 1. List complaints
    public void OnGet()
    {
        Items = Db.Query(Q.Complaints, new { Status = string.IsNullOrEmpty(Status) ? null : Status });
    }

    // 2. Mark a complaint as under review
    public IActionResult OnPostReview(int complaintId)
    {
        Db.Exec("UPDATE dbo.Complaint SET Status = 'Under Review' WHERE ComplaintID = @c AND Status = 'Open'", new { c = complaintId });
        TempData["Msg"] = "Complaint is now under review.";
        return RedirectToPage(new { status = Status });
    }

    // 3. Resolve or reject a complaint
    public IActionResult OnPostClose(int complaintId, string result, string note)
    {
        if (result != "Resolved" && result != "Rejected") { TempData["Err"] = "Invalid result."; return RedirectToPage(new { status = Status }); }
        try
        {
            var n = Db.Exec(@"UPDATE dbo.Complaint
                              SET Status = @r, ResolutionNote = @n, ResolutionDate = SYSDATETIME(), ResolvedByAdminID = @a
                              WHERE ComplaintID = @c AND Status IN ('Open', 'Under Review')",
                            new { r = result, n = string.IsNullOrWhiteSpace(note) ? null : note.Trim(), a = User.Id(), c = complaintId });
            TempData[n > 0 ? "Msg" : "Err"] = n > 0 ? "Complaint " + result.ToLower() + "." : "This complaint is already closed.";
        }
        catch (SqlException ex) { TempData["Err"] = Sx.Of(ex); }
        return RedirectToPage(new { status = Status });
    }
}
