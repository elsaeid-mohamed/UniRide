# UniRide - GUI (Plum & Soft Pink design system) (ASP.NET Core Razor Pages + SQL Server)

## Run it
1. In SSMS run, in this order: `UniRideDB_Schema.sql`, then `Seed.sql` (Seed must run on an empty database).
2. Open `appsettings.json` and fix the connection string if needed:
   - default SQL Server: `Server=.;Database=UniRideDB;Trusted_Connection=True;TrustServerCertificate=True;`
   - SQL Express: `Server=.\SQLEXPRESS;...`   LocalDB: `Server=(localdb)\MSSQLLocalDB;...`
3. `dotnet run` inside this folder, then open the address it prints.
   (The project targets `net8.0`. If you have a different SDK, change `TargetFramework` in `UniRide.Web.csproj`.)

## Demo accounts (password for all: `Password@123`)
| Role | Email |
|---|---|
| Admin (Super Admin) | mohamed.fathy@zewailcity.edu.eg |
| Admin | salma.ibrahim@zewailcity.edu.eg |
| Driver + Passenger (user 4) | ahmed.mostafa@cu.edu.eg |
| Passenger (user 16) | mariam.ashraf@asu.edu.eg |
| Driver (approved, user 15) | walid.essam@cu.edu.eg |
| Driver, unverified + license Pending (user 12) | tamer.wael@cu.edu.eg |
| Unverified user (user 38) | seif.elden@asu.edu.eg |

## Screens
| Screen | Page | What it does | Queries |
|---|---|---|---|
| Home | `/` | Landing page / role-based shortcuts | - |
| Log in / Sign up | `/Account/Login`, `/Account/Register` | Login with the Identity password hash; sign up as passenger and/or driver (email must match the university) | 1.1-1.3 |
| Profile | `/Profile` | Account data, change password, add passenger or driver role | 1.3, 1.4 |
| Find a ride | `/Passenger/Search` | Filter trips by area, university, direction, date, time, seats | 4.1 |
| Trip details + book | `/Passenger/Trip?id=` | Trip, driver rating, reviews, price before booking, request a seat | 4.2, 4.3, 4.9 |
| My bookings | `/Passenger/Bookings` | History, cost, cancel, pay, rate driver, report driver | 4.5, 4.6, 4.9-4.11 |
| Favorites | `/Passenger/Favorites` | Saved pickup points and routes, trips on saved routes | 4.4, 4.7, 4.8, 4.11 |
| Driver dashboard | `/Driver` | Rating, earnings, trips count, earnings by month | 3.3, 3.4 |
| Vehicles | `/Driver/Vehicles` | List and add vehicles | 3.1, 3.7 |
| Offer a trip | `/Driver/NewTrip` | Single trip or weekly repeating trips | 3.7 |
| My trips | `/Driver/Trips` | Start, finish, cancel, edit price and notes | 3.2, 3.7-3.9 |
| Seat requests | `/Driver/Requests` | Accept or reject pending requests | 3.5, 3.8 |
| Trip passengers | `/Driver/TripPassengers?id=` | Passengers, mark payment, rate or report a passenger | 3.6, 3.8, 3.9 |
| Admin dashboard | `/Admin` | System summary | 5.1, 5.2 |
| Verification | `/Admin/Verify` | Verify accounts, approve licenses, expiring licenses | 2.1-2.3, 2.7 |
| Complaints | `/Admin/Complaints` | Filter, review, resolve or reject | 2.4, 2.7 |
| Users | `/Admin/Users` | Search users, suspend / ban / reactivate | 2.5, 2.7 |
| Admins | `/Admin/Admins` | List admins, create an admin, promote a user | 2.6, 2.8 |
| Areas and points | `/Admin/Places` | Add, edit, delete areas and pickup points | 2.9 |
| Reports | `/Admin/Reports` | All the reports of section 5 | 5.2-5.21 |

## Code structure
Every page is split in two files:
- `Page.cshtml` : the HTML view only (`@model` + Razor markup).
- `Page.cshtml.cs` : the C# `PageModel` (page data, form fields, and the handlers `OnGet` / `OnPost...` that run the SQL).

Shared code: `Data/Db.cs` (database helper, login helper, error messages), `Data/Sql.cs` (SELECT queries and the 21 reports), `Program.cs` (setup, authentication, roles).

## Notes
- All SQL lives in `Data/Sql.cs` (the SELECT queries) and inside the PageModel handlers (the INSERT/UPDATE/DELETE statements). They are the same statements as `Queries.sql`.
- Business rules stay in the database (triggers and constraints). Their messages are shown to the user.
- Extra rule added in the app: an unverified account cannot book or offer trips.
- Passwords use `PasswordHasher` of ASP.NET Core Identity, the same format as `Seed.sql`.
