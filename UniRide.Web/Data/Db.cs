using System.Security.Claims;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.Data.SqlClient;

namespace UniRide;

/// <summary>One result row: column name -> value, with small helpers for the views.</summary>
public class Row : Dictionary<string, object>
{
    // 1. Get a value (null if empty)
    public object V(string k) { return TryGetValue(k, out var v) && v != DBNull.Value ? v : null; }

    // 2. Get a value as text
    public string Str(string k)
    {
        var v = V(k);
        if (v == null) return "";
        if (v is DateTime d) return d.TimeOfDay == TimeSpan.Zero ? d.ToString("yyyy\u2011MM\u2011dd") : d.ToString("yyyy\u2011MM\u2011dd HH:mm");
        if (v is TimeSpan t) return t.ToString(@"hh\:mm");
        if (v is decimal m) return m.ToString("0.##");
        return Convert.ToString(v) ?? "";
    }

    // 3. Get text or a dash
    public string Show(string k) { var s = Str(k); return s == "" ? "—" : s; }
    // 4. Get a value as int
    public int Int(string k) { var v = V(k); return v == null ? 0 : Convert.ToInt32(v); }
    // 5. Get a value as decimal
    public decimal Dec(string k) { var v = V(k); return v == null ? 0m : Convert.ToDecimal(v); }
    // 6. Get a value as true/false
    public bool Bool(string k) { var v = V(k); return v != null && Convert.ToBoolean(v); }
    // 7. Get a value as money (EGP)
    public string Money(string k) { return Dec(k).ToString("0.00") + " EGP"; }
}

internal static class Core
{
    // 8. Create a SQL command
    static SqlCommand Make(SqlConnection c, SqlTransaction t, string sql, object args)
    {
        var cmd = new SqlCommand(sql, c, t);
        if (args is IDictionary<string, object> dict)
        {
            foreach (var kv in dict) Add(cmd, kv.Key, kv.Value);
        }
        else if (args != null)
        {
            foreach (var p in args.GetType().GetProperties()) Add(cmd, p.Name, p.GetValue(args));
        }
        return cmd;
    }

    // 9. Add a SQL parameter
    static void Add(SqlCommand cmd, string name, object v)
    {
        if (v is DateOnly d) v = d.ToDateTime(TimeOnly.MinValue);
        else if (v is TimeOnly to) v = to.ToTimeSpan();
        cmd.Parameters.AddWithValue("@" + name, v ?? DBNull.Value);
    }

    // 10. Run a SELECT and return rows
    public static List<Row> Query(SqlConnection c, SqlTransaction t, string sql, object args)
    {
        using var cmd = Make(c, t, sql, args);
        using var rd = cmd.ExecuteReader();
        var list = new List<Row>();
        while (rd.Read())
        {
            var r = new Row();
            for (int i = 0; i < rd.FieldCount; i++) r[rd.GetName(i)] = rd.IsDBNull(i) ? null : rd.GetValue(i);
            list.Add(r);
        }
        return list;
    }

    // 11. Run a query and return one value
    public static object Scalar(SqlConnection c, SqlTransaction t, string sql, object args)
    {
        using var cmd = Make(c, t, sql, args);
        var v = cmd.ExecuteScalar();
        return v == DBNull.Value ? null : v;
    }

    // 12. Run INSERT / UPDATE / DELETE
    public static int Exec(SqlConnection c, SqlTransaction t, string sql, object args)
    {
        using var cmd = Make(c, t, sql, args);
        return cmd.ExecuteNonQuery();
    }
}

/// <summary>Same three methods, but inside one transaction.</summary>
public class Tx
{
    readonly SqlConnection _c; readonly SqlTransaction _t;
    // 13. Start a transaction scope
    internal Tx(SqlConnection c, SqlTransaction t) { _c = c; _t = t; }
    // 14. Run a SELECT and return rows
    public List<Row> Query(string sql, object args = null) { return Core.Query(_c, _t, sql, args); }
    // 15. Run a query and return one value
    public object Scalar(string sql, object args = null) { return Core.Scalar(_c, _t, sql, args); }
    // 16. Run INSERT / UPDATE / DELETE
    public int Exec(string sql, object args = null) { return Core.Exec(_c, _t, sql, args); }
}

public class Db
{
    readonly string _cs;
    // 17. Create the database helper
    public Db(IConfiguration config)
    {
        _cs = config.GetConnectionString("UniRide") ?? throw new Exception("Connection string 'UniRide' is missing in appsettings.json");
    }

    // 18. Run a SELECT and return rows
    public List<Row> Query(string sql, object args = null)
    {
        using var c = new SqlConnection(_cs); c.Open();
        return Core.Query(c, null, sql, args);
    }

    // 19. Run a query and return one value
    public object Scalar(string sql, object args = null)
    {
        using var c = new SqlConnection(_cs); c.Open();
        return Core.Scalar(c, null, sql, args);
    }

    // 20. Run INSERT / UPDATE / DELETE
    public int Exec(string sql, object args = null)
    {
        using var c = new SqlConnection(_cs); c.Open();
        return Core.Exec(c, null, sql, args);
    }

    // 21. Run several statements in one transaction
    public void Transaction(Action<Tx> work)
    {
        using var c = new SqlConnection(_cs); c.Open();
        using var t = c.BeginTransaction();
        try { work(new Tx(c, t)); t.Commit(); }
        catch { t.Rollback(); throw; }
    }
}

public static class UserExt
{
    // 22. Get the signed-in user id
    public static int Id(this ClaimsPrincipal u)
    {
        var s = u.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        return int.TryParse(s, out var id) ? id : 0;
    }
}

public static class Sx
{
    // 23. Turn a SQL error into a clear message
    /// <summary>Turns a SQL error (trigger / constraint) into a message the user can read.</summary>
    public static string Of(SqlException ex)
    {
        if (ex.Number == 2601 || ex.Number == 2627)
        {
            var m = ex.Message;
            if (m.Contains("UX_Booking_Passenger_Trip")) return "You already have an active booking on this trip.";
            if (m.Contains("UQ_Vehicle_Plate")) return "A vehicle with this plate number already exists.";
            if (m.Contains("UQ_Users_Email") || m.Contains("UQ_Users_Univ_StudentID")) return "This email or student ID is already registered.";
            if (m.Contains("UQ_Driver_LicenseNo")) return "This license number is already registered.";
            if (m.Contains("UQ_SavedRoute")) return "This route is already saved.";
            return "This record already exists.";
        }
        if (ex.Number == 547) return "This action is not allowed. Please check the values you entered.";
        if (ex.Number == 8152 || ex.Number == 2628) return "One of the texts is too long.";
        // Our own business rules (THROW 50001..50008 in the triggers) have clear messages for users.
        if (ex.Number >= 50000) return ex.Message;
        return "Something went wrong. Please try again.";
    }
}

public static class Auth
{
    // 24. Sign the user in with the roles from the database
    /// <summary>Reads the user's roles from the database and signs the cookie in again.</summary>
    public static async Task SignInAsync(HttpContext http, Db db, int userId)
    {
        var r = db.Query(@"SELECT u.FirstName, u.LastName,
            CASE WHEN EXISTS (SELECT 1 FROM dbo.Admin     x WHERE x.UserID = u.UserID) THEN 1 ELSE 0 END AS IsAdmin,
            CASE WHEN EXISTS (SELECT 1 FROM dbo.Driver    x WHERE x.UserID = u.UserID) THEN 1 ELSE 0 END AS IsDriver,
            CASE WHEN EXISTS (SELECT 1 FROM dbo.Passenger x WHERE x.UserID = u.UserID) THEN 1 ELSE 0 END AS IsPassenger
            FROM dbo.Users u WHERE u.UserID = @id", new { id = userId }).First();

        var claims = new List<Claim>
        {
            new Claim(ClaimTypes.NameIdentifier, userId.ToString()),
            new Claim(ClaimTypes.Name, r.Str("FirstName") + " " + r.Str("LastName"))
        };
        if (r.Bool("IsAdmin")) claims.Add(new Claim(ClaimTypes.Role, "Admin"));
        if (r.Bool("IsDriver")) claims.Add(new Claim(ClaimTypes.Role, "Driver"));
        if (r.Bool("IsPassenger")) claims.Add(new Claim(ClaimTypes.Role, "Passenger"));

        var identity = new ClaimsIdentity(claims, CookieAuthenticationDefaults.AuthenticationScheme);
        await http.SignInAsync(CookieAuthenticationDefaults.AuthenticationScheme,
            new ClaimsPrincipal(identity), new AuthenticationProperties { IsPersistent = true });
    }
}
