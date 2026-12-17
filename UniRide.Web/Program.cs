using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.DataProtection;
using Microsoft.AspNetCore.DataProtection.KeyManagement;
using UniRide;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddSingleton<Db>();
builder.Services.AddSingleton<LoginGuard>();

// Keep the cookie encryption keys in the database so logins survive new containers.
builder.Services.AddDataProtection().SetApplicationName("UniRide");
builder.Services.AddOptions<KeyManagementOptions>()
    .Configure<Db>((o, db) => o.XmlRepository = new DbKeyRepository(db));

builder.Services.AddRazorPages(o =>
{
    o.Conventions.AuthorizeFolder("/Admin", "AdminOnly");
    o.Conventions.AuthorizeFolder("/Driver", "DriverOnly");
    o.Conventions.AuthorizeFolder("/Passenger", "PassengerOnly");
    o.Conventions.AuthorizePage("/Profile");
});

builder.Services.AddAuthentication(CookieAuthenticationDefaults.AuthenticationScheme)
    .AddCookie(o =>
    {
        o.LoginPath = "/Account/Login";
        o.AccessDeniedPath = "/Account/Denied";
        o.ExpireTimeSpan = TimeSpan.FromHours(8);
        // On every request: a suspended / banned (or deleted) account is signed out immediately.
        o.Events.OnValidatePrincipal = async ctx =>
        {
            var db = ctx.HttpContext.RequestServices.GetRequiredService<Db>();
            var state = db.Scalar("SELECT AccountState FROM dbo.Users WHERE UserID = @id", new { id = ctx.Principal.Id() }) as string;
            if (state != "Active")
            {
                ctx.RejectPrincipal();
                await ctx.HttpContext.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);
            }
        };
    });

builder.Services.AddAuthorization(o =>
{
    o.AddPolicy("AdminOnly", p => p.RequireRole("Admin"));
    o.AddPolicy("DriverOnly", p => p.RequireRole("Driver"));
    o.AddPolicy("PassengerOnly", p => p.RequireRole("Passenger"));
});

var app = builder.Build();

// Fixed culture so decimals (35.50) and dates always parse the same way.
app.UseRequestLocalization(new RequestLocalizationOptions()
    .SetDefaultCulture("en-US")
    .AddSupportedCultures("en-US")
    .AddSupportedUICultures("en-US"));

app.UseStaticFiles();
app.UseRouting();
app.UseAuthentication();
app.UseAuthorization();
app.MapRazorPages();
app.Run();