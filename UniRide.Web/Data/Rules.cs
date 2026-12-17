using System.Text.RegularExpressions;

namespace UniRide;

/// <summary>Simple input checks that run in C# before the SQL, so users see clear messages.</summary>
public static class Rules
{
    public static readonly string[] PaymentMethods = { "Cash", "Card", "Wallet" };

    // 1. Password policy: 8+ characters with an upper-case letter, a lower-case letter and a digit
    public const string PasswordHint = "Password must be at least 8 characters and contain an upper-case letter, a lower-case letter and a digit.";
    public const string PasswordPattern = "(?=.*\\d)(?=.*[a-z])(?=.*[A-Z]).{8,}";
    public static string PasswordError(string p)
    {
        p ??= "";
        if (p.Length < 8 || p.Length > 100 || !Regex.IsMatch(p, "[a-z]") || !Regex.IsMatch(p, "[A-Z]") || !Regex.IsMatch(p, "\\d"))
            return PasswordHint;
        return null;
    }

    // 2. Rating score must be 1..5
    public static string ScoreError(int score) { return score < 1 || score > 5 ? "The score must be between 1 and 5." : null; }

    // 3. Text length (the database columns have a maximum length)
    public static string TooLong(string text, int max, string name)
    {
        return text != null && text.Trim().Length > max ? name + " is too long (maximum " + max + " characters)." : null;
    }
}

/// <summary>Simple brute-force protection: 5 wrong passwords for the same email and IP lock the login for 10 minutes.
/// It is kept in memory, so it resets when the application restarts.</summary>
public class LoginGuard
{
    const int MaxFails = 5;
    static readonly TimeSpan LockTime = TimeSpan.FromMinutes(10);
    readonly Dictionary<string, (int Fails, DateTime Last, DateTime? LockedUntil)> _s = new();
    readonly object _gate = new();

    public static string Key(string email, HttpContext http)
    {
        return (email ?? "").Trim().ToLowerInvariant() + "|" + http.Connection.RemoteIpAddress;
    }

    // 4. Is this email + IP locked now? (minutes = time left)
    public bool IsLocked(string key, out int minutes)
    {
        lock (_gate)
        {
            minutes = 0;
            if (_s.TryGetValue(key, out var e) && e.LockedUntil.HasValue)
            {
                if (e.LockedUntil.Value > DateTime.UtcNow) { minutes = (int)Math.Ceiling((e.LockedUntil.Value - DateTime.UtcNow).TotalMinutes); return true; }
                _s.Remove(key);
            }
            return false;
        }
    }

    // 5. Count a wrong password
    public void Fail(string key)
    {
        lock (_gate)
        {
            _s.TryGetValue(key, out var e);
            var fails = (DateTime.UtcNow - e.Last > LockTime ? 0 : e.Fails) + 1;
            _s[key] = (fails, DateTime.UtcNow, fails >= MaxFails ? (DateTime?)(DateTime.UtcNow + LockTime) : null);
        }
    }

    // 6. A correct login clears the counter
    public void Reset(string key) { lock (_gate) { _s.Remove(key); } }
}
