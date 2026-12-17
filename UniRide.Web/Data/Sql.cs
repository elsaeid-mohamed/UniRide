namespace UniRide;

/// <summary>The SELECT queries used by the screens (taken from Queries.sql).</summary>
public static class Q
{
    // ---------- 0. lookups ----------
    public const string Universities = "SELECT UniversityID, Name, City, EmailType FROM dbo.University ORDER BY Name";
    public const string Areas = "SELECT AreaID, Name, City FROM dbo.Area ORDER BY Name";
    public const string PointLabels = @"SELECT pp.PointID, CONCAT(ar.Name, N' - ', pp.Name) AS Label
        FROM dbo.PickupPoint pp JOIN dbo.Area ar ON ar.AreaID = pp.AreaID ORDER BY ar.Name, pp.Name";

    // ---------- 1. profile ----------
    public const string Profile = @"SELECT u.UserID, CONCAT(u.FirstName, N' ', u.LastName) AS FullName, u.Email, u.Phone, u.Gender,
        u.StudentID, un.Name AS University, u.JoinDate, u.Verified, u.AccountState,
        CASE WHEN EXISTS (SELECT 1 FROM dbo.Admin x     WHERE x.UserID = u.UserID) THEN 1 ELSE 0 END AS IsAdmin,
        CASE WHEN EXISTS (SELECT 1 FROM dbo.Driver x    WHERE x.UserID = u.UserID) THEN 1 ELSE 0 END AS IsDriver,
        CASE WHEN EXISTS (SELECT 1 FROM dbo.Passenger x WHERE x.UserID = u.UserID) THEN 1 ELSE 0 END AS IsPassenger
        FROM dbo.Users u JOIN dbo.University un ON un.UniversityID = u.UniversityID WHERE u.UserID = @UserID";

    // ---------- 2. admin ----------
    public const string PendingUsers = @"SELECT u.UserID, CONCAT(u.FirstName, N' ', u.LastName) AS FullName, u.Email, u.StudentID,
        un.Name AS University, u.JoinDate
        FROM dbo.Users u JOIN dbo.University un ON un.UniversityID = u.UniversityID
        WHERE u.Verified = 0 ORDER BY u.JoinDate";

    public const string PendingLicenses = @"SELECT d.UserID AS DriverID, CONCAT(u.FirstName, N' ', u.LastName) AS DriverName,
        d.LicenseNo, d.LicenseEndDate, d.LicenseStatus
        FROM dbo.Driver d JOIN dbo.Users u ON u.UserID = d.UserID
        WHERE d.LicenseStatus = 'Pending' ORDER BY d.LicenseEndDate";

    public const string ExpiringLicenses = @"SELECT d.UserID AS DriverID, CONCAT(u.FirstName, N' ', u.LastName) AS DriverName,
        d.LicenseNo, d.LicenseEndDate, DATEDIFF(DAY, CAST(GETDATE() AS DATE), d.LicenseEndDate) AS DaysLeft
        FROM dbo.Driver d JOIN dbo.Users u ON u.UserID = d.UserID
        WHERE d.LicenseStatus = 'Approved' AND d.LicenseEndDate <= DATEADD(DAY, 90, CAST(GETDATE() AS DATE))
        ORDER BY d.LicenseEndDate";

    public const string Complaints = @"SELECT c.ComplaintID, c.Type, c.Status, c.SubmissionDate,
        CONCAT(rp.FirstName, N' ', rp.LastName) AS Reporter,
        CONCAT(rd.FirstName, N' ', rd.LastName) AS ReportedUser,
        CASE WHEN t.TripID IS NULL THEN NULL
             ELSE CONCAT(CONVERT(NVARCHAR(10), t.TripDate, 23), N' ', LEFT(CONVERT(NVARCHAR(8), t.DepartureTime), 5), N', ', t.Direction, N', ', tp.Name) END AS TripInfo,
        CASE WHEN b.BookingID IS NULL THEN NULL
             ELSE CONCAT(bp.FirstName, N' ', bp.LastName, N' - ', b.SeatsRequested, N' seat(s), ', b.Status) END AS BookingInfo,
        c.Description, c.ResolutionNote, c.ResolutionDate,
        CONCAT(ad.FirstName, N' ', ad.LastName) AS ResolvedBy
        FROM dbo.Complaint c
        JOIN dbo.Users rp      ON rp.UserID = c.ReporterID
        LEFT JOIN dbo.Users rd ON rd.UserID = c.ReportedUserID
        LEFT JOIN dbo.Users ad ON ad.UserID = c.ResolvedByAdminID
        LEFT JOIN dbo.Trip t   ON t.TripID = c.TripID
        LEFT JOIN dbo.PickupPoint tp ON tp.PointID = t.PointID
        LEFT JOIN dbo.Booking b ON b.BookingID = c.BookingID
        LEFT JOIN dbo.Users bp ON bp.UserID = b.PassengerID
        WHERE (@Status IS NULL OR c.Status = @Status)
        ORDER BY CASE c.Status WHEN 'Open' THEN 1 WHEN 'Under Review' THEN 2 ELSE 3 END, c.SubmissionDate";

    public const string UsersSearch = @"SELECT u.UserID, CONCAT(u.FirstName, N' ', u.LastName) AS FullName, u.Email, u.StudentID,
        un.Name AS University, u.Verified, u.AccountState,
        CASE WHEN EXISTS (SELECT 1 FROM dbo.Admin x     WHERE x.UserID = u.UserID) THEN 1 ELSE 0 END AS IsAdmin,
        CASE WHEN EXISTS (SELECT 1 FROM dbo.Driver x    WHERE x.UserID = u.UserID) THEN 1 ELSE 0 END AS IsDriver,
        CASE WHEN EXISTS (SELECT 1 FROM dbo.Passenger x WHERE x.UserID = u.UserID) THEN 1 ELSE 0 END AS IsPassenger
        FROM dbo.Users u JOIN dbo.University un ON un.UniversityID = u.UniversityID
        WHERE @Search IS NULL
           OR CONCAT(u.FirstName, N' ', u.LastName) LIKE CONCAT(N'%', @Search, N'%')
           OR u.Email LIKE CONCAT(N'%', @Search, N'%')
           OR u.StudentID LIKE CONCAT(N'%', @Search, N'%')
        ORDER BY u.FirstName, u.LastName";

    public const string AdminList = @"SELECT a.UserID, CONCAT(u.FirstName, N' ', u.LastName) AS AdminName, u.Email, a.AdminRole, a.StartDate,
        CONCAT(b.FirstName, N' ', b.LastName) AS AddedBy
        FROM dbo.Admin a JOIN dbo.Users u ON u.UserID = a.UserID
        LEFT JOIN dbo.Users b ON b.UserID = a.AddedByAdminID ORDER BY a.StartDate";

    public const string AreasWithPoints = @"SELECT a.AreaID, a.Name, a.City, COUNT(pp.PointID) AS PickupPoints
        FROM dbo.Area a LEFT JOIN dbo.PickupPoint pp ON pp.AreaID = a.AreaID
        GROUP BY a.AreaID, a.Name, a.City ORDER BY a.Name";

    public const string PointsOfArea = @"SELECT PointID, Name, Description, Latitude, Longitude
        FROM dbo.PickupPoint WHERE AreaID = @AreaID ORDER BY Name";

    public const string SystemSummary = @"SELECT
        (SELECT COUNT(*) FROM dbo.Users) AS TotalUsers,
        (SELECT COUNT(*) FROM dbo.Users WHERE Verified = 1) AS VerifiedUsers,
        (SELECT COUNT(*) FROM dbo.Driver WHERE LicenseStatus = 'Approved') AS ApprovedDrivers,
        (SELECT COUNT(*) FROM dbo.Passenger) AS Passengers,
        (SELECT COUNT(*) FROM dbo.Trip) AS TotalTrips,
        (SELECT COUNT(*) FROM dbo.Trip WHERE Status = 'Completed') AS CompletedTrips,
        (SELECT COUNT(*) FROM dbo.Booking) AS TotalBookings,
        (SELECT ISNULL(SUM(Amount), 0) FROM dbo.CostShare WHERE PaymentStatus = 'Paid') AS TotalMoneyPaid,
        (SELECT COUNT(*) FROM dbo.Complaint WHERE Status IN ('Open', 'Under Review')) AS OpenComplaints,
        (SELECT CAST(AVG(CAST(Score AS DECIMAL(4,2))) AS DECIMAL(3,2)) FROM dbo.Rating WHERE RatingType = 'PassengerToDriver') AS AverageDriverRating,
        (SELECT COUNT(*) FROM dbo.Users WHERE Verified = 0) AS WaitingVerification,
        (SELECT COUNT(*) FROM dbo.Driver WHERE LicenseStatus = 'Pending') AS WaitingLicenses";

    // ---------- 3. driver ----------
    public const string DriverVehicles = @"SELECT VehicleID, PlateNumber, Brand, Model, Color, [Year], SeatCapacity, SeatCapacity - 1 AS MaxSeatsToOffer
        FROM dbo.Vehicle WHERE DriverID = @DriverID ORDER BY Brand, Model";

    public const string DriverTrips = @"SELECT t.TripID, t.TripDate, t.DepartureTime, t.Direction, t.Status, t.Notes,
        pp.Name AS PickupPoint, un.Name AS University, CONCAT(v.Brand, N' ', v.Model) AS Car,
        t.PricePerSeat, av.TotalSeats, av.AcceptedSeats, av.AvailableSeats,
        ISNULL((SELECT SUM(cs.Amount) FROM dbo.Booking b JOIN dbo.CostShare cs ON cs.BookingID = b.BookingID
                WHERE b.TripID = t.TripID AND b.Status = 'Completed' AND cs.PaymentStatus = 'Paid'), 0) AS MoneyEarned
        FROM dbo.Trip t
        JOIN dbo.vw_TripAvailability av ON av.TripID = t.TripID
        JOIN dbo.PickupPoint pp ON pp.PointID = t.PointID
        JOIN dbo.University un  ON un.UniversityID = t.UniversityID
        JOIN dbo.Vehicle v      ON v.VehicleID = t.VehicleID
        WHERE t.DriverID = @DriverID
        ORDER BY t.TripDate DESC, t.DepartureTime DESC";

    public const string DriverSummary = @"SELECT ds.DriverID, ds.DriverRating, ds.RatingsCount, ds.TotalMoney,
        (SELECT COUNT(*) FROM dbo.Trip t WHERE t.DriverID = ds.DriverID AND t.Status = 'Completed') AS CompletedTrips,
        (SELECT COUNT(*) FROM dbo.Trip t WHERE t.DriverID = ds.DriverID AND t.Status = 'Scheduled') AS UpcomingTrips
        FROM dbo.vw_DriverStats ds WHERE ds.DriverID = @DriverID";

    public const string DriverLicense = "SELECT LicenseNo, LicenseEndDate, LicenseStatus FROM dbo.Driver WHERE UserID = @DriverID";

    public const string DriverMonthly = @"SELECT YEAR(cs.PaymentDate) AS [Year], MONTH(cs.PaymentDate) AS [Month],
        COUNT(*) AS Payments, SUM(cs.Amount) AS Earned
        FROM dbo.CostShare cs JOIN dbo.Booking b ON b.BookingID = cs.BookingID JOIN dbo.Trip t ON t.TripID = b.TripID
        WHERE t.DriverID = @DriverID AND b.Status = 'Completed' AND cs.PaymentStatus = 'Paid'
        GROUP BY YEAR(cs.PaymentDate), MONTH(cs.PaymentDate) ORDER BY [Year] DESC, [Month] DESC";

    public const string DriverRequests = @"SELECT b.BookingID, b.RequestDate, b.SeatsRequested,
        t.TripID, t.TripDate, t.DepartureTime, av.AvailableSeats,
        CONCAT(pu.FirstName, N' ', pu.LastName) AS Passenger, pr.PassengerRating, pp.Name AS PickupPoint
        FROM dbo.Booking b
        JOIN dbo.Trip t                 ON t.TripID = b.TripID
        JOIN dbo.vw_TripAvailability av ON av.TripID = t.TripID
        JOIN dbo.Users pu               ON pu.UserID = b.PassengerID
        JOIN dbo.PickupPoint pp         ON pp.PointID = b.PointID
        OUTER APPLY (SELECT CAST(AVG(CAST(r.Score AS DECIMAL(4,2))) AS DECIMAL(3,2)) AS PassengerRating
                     FROM dbo.Rating r JOIN dbo.Booking b2 ON b2.BookingID = r.BookingID
                     WHERE b2.PassengerID = b.PassengerID AND r.RatingType = 'DriverToPassenger') pr
        WHERE t.DriverID = @DriverID AND t.Status = 'Scheduled' AND b.Status = 'Pending'
        ORDER BY t.TripDate, b.RequestDate";

    public const string TripHeader = @"SELECT t.TripID, t.TripDate, t.DepartureTime, t.Direction, t.Status, pp.Name AS PickupPoint
        FROM dbo.Trip t JOIN dbo.PickupPoint pp ON pp.PointID = t.PointID
        WHERE t.TripID = @TripID AND t.DriverID = @DriverID";

    public const string TripPassengers = @"SELECT b.BookingID, b.PassengerID, CONCAT(pu.FirstName, N' ', pu.LastName) AS Passenger, pu.Phone,
        b.SeatsRequested, b.Status, pp.Name AS PickupPoint,
        cs.Amount, cs.PaymentMethod, cs.PaymentStatus,
        (SELECT COUNT(*) FROM dbo.Rating r WHERE r.BookingID = b.BookingID AND r.RatingType = 'DriverToPassenger') AS Rated
        FROM dbo.Booking b
        JOIN dbo.Trip t         ON t.TripID = b.TripID
        JOIN dbo.Users pu       ON pu.UserID = b.PassengerID
        JOIN dbo.PickupPoint pp ON pp.PointID = b.PointID
        LEFT JOIN dbo.CostShare cs ON cs.BookingID = b.BookingID
        WHERE b.TripID = @TripID AND t.DriverID = @DriverID AND b.Status IN ('Accepted', 'Completed')
        ORDER BY pu.FirstName";

    // ---------- 4. passenger ----------
    public const string TripSearch = @"SELECT t.TripID, t.TripDate, t.DepartureTime, t.Direction, t.PricePerSeat,
        pp.Name AS PickupPoint, ar.Name AS Area, un.Name AS University,
        CONCAT(du.FirstName, N' ', du.LastName) AS DriverName, ds.DriverRating, ds.RatingsCount,
        CONCAT(v.Brand, N' ', v.Model, N' (', v.Color, N')') AS Car, av.AvailableSeats
        FROM dbo.Trip t
        JOIN dbo.vw_TripAvailability av ON av.TripID = t.TripID
        JOIN dbo.PickupPoint pp ON pp.PointID = t.PointID
        JOIN dbo.Area ar        ON ar.AreaID = pp.AreaID
        JOIN dbo.University un  ON un.UniversityID = t.UniversityID
        JOIN dbo.Users du       ON du.UserID = t.DriverID
        JOIN dbo.vw_DriverStats ds ON ds.DriverID = t.DriverID
        JOIN dbo.Vehicle v      ON v.VehicleID = t.VehicleID
        WHERE t.Status = 'Scheduled' AND t.TripDate >= CAST(GETDATE() AS DATE)
          AND du.AccountState = 'Active' AND av.AvailableSeats >= @Seats AND t.DriverID <> @PassengerID
          AND (@AreaID IS NULL OR ar.AreaID = @AreaID)
          AND (@Date IS NULL OR t.TripDate = @Date)
          AND (@Direction IS NULL OR t.Direction = @Direction)
          AND (@UniversityID IS NULL OR t.UniversityID = @UniversityID)
          AND (@FromTime IS NULL OR t.DepartureTime >= @FromTime)
          AND NOT EXISTS (SELECT 1 FROM dbo.Booking b WHERE b.TripID = t.TripID AND b.PassengerID = @PassengerID
                          AND b.Status IN ('Pending', 'Accepted'))
        ORDER BY t.TripDate, t.DepartureTime";

    public const string TripDetails = @"SELECT t.TripID, t.TripDate, t.DepartureTime, t.Direction, t.Notes, t.Status, t.DriverID, t.PointID,
        pp.Name AS PickupPoint, pp.Description AS PickupDescription, pp.Latitude, pp.Longitude,
        un.Name AS University,
        CONCAT(du.FirstName, N' ', du.LastName) AS DriverName, ds.DriverRating, ds.RatingsCount,
        CONCAT(v.Brand, N' ', v.Model, N' (', v.Color, N')') AS Car,
        av.TotalSeats, av.AvailableSeats, t.PricePerSeat, t.PricePerSeat * @SeatsWanted AS MyCost
        FROM dbo.Trip t
        JOIN dbo.vw_TripAvailability av ON av.TripID = t.TripID
        JOIN dbo.PickupPoint pp ON pp.PointID = t.PointID
        JOIN dbo.University un  ON un.UniversityID = t.UniversityID
        JOIN dbo.Users du       ON du.UserID = t.DriverID
        JOIN dbo.vw_DriverStats ds ON ds.DriverID = t.DriverID
        JOIN dbo.Vehicle v      ON v.VehicleID = t.VehicleID
        WHERE t.TripID = @TripID";

    public const string DriverReviews = @"SELECT TOP (10) r.Score, r.Comment, r.RatingDate
        FROM dbo.Rating r JOIN dbo.Booking b ON b.BookingID = r.BookingID JOIN dbo.Trip t ON t.TripID = b.TripID
        WHERE r.RatingType = 'PassengerToDriver'
          AND t.DriverID = (SELECT DriverID FROM dbo.Trip WHERE TripID = @TripID)
        ORDER BY r.RatingDate DESC";

    public const string SavedRouteMatches = @"SELECT t.TripID, t.TripDate, t.DepartureTime, t.PricePerSeat, av.AvailableSeats,
        pp.Name AS PickupPoint, un.Name AS University, t.Direction
        FROM dbo.SavedRoute sr
        JOIN dbo.Trip t ON t.PointID = sr.PointID AND t.UniversityID = sr.UniversityID AND t.Direction = sr.Direction
        JOIN dbo.vw_TripAvailability av ON av.TripID = t.TripID
        JOIN dbo.PickupPoint pp ON pp.PointID = t.PointID
        JOIN dbo.University un  ON un.UniversityID = t.UniversityID
        WHERE sr.PassengerID = @PassengerID AND t.Status = 'Scheduled'
          AND t.TripDate >= CAST(GETDATE() AS DATE) AND av.AvailableSeats > 0 AND t.DriverID <> @PassengerID
        ORDER BY t.TripDate, t.DepartureTime";

    public const string MyBookings = @"SELECT b.BookingID, b.TripID, t.TripDate, t.DepartureTime, t.Direction, t.Status AS TripStatus,
        b.Status AS BookingStatus, b.SeatsRequested, pp.Name AS PickupPoint,
        CONCAT(du.FirstName, N' ', du.LastName) AS DriverName,
        ISNULL(cs.Amount, b.SeatsRequested * t.PricePerSeat) AS Cost,
        cs.PaymentMethod, cs.PaymentStatus, rt.Score AS MyRatingOfDriver
        FROM dbo.Booking b
        JOIN dbo.Trip t         ON t.TripID = b.TripID
        JOIN dbo.PickupPoint pp ON pp.PointID = b.PointID
        JOIN dbo.Users du       ON du.UserID = t.DriverID
        LEFT JOIN dbo.CostShare cs ON cs.BookingID = b.BookingID
        LEFT JOIN dbo.Rating rt    ON rt.BookingID = b.BookingID AND rt.RatingType = 'PassengerToDriver'
        WHERE b.PassengerID = @PassengerID
        ORDER BY t.TripDate DESC, t.DepartureTime DESC";

    public const string PassengerSummary = @"SELECT ps.PassengerID, ps.TripsCount,
        ISNULL((SELECT SUM(cs.Amount) FROM dbo.Booking b JOIN dbo.CostShare cs ON cs.BookingID = b.BookingID
                WHERE b.PassengerID = ps.PassengerID AND b.Status = 'Completed' AND cs.PaymentStatus = 'Paid'), 0) AS TotalSpent,
        (SELECT CAST(AVG(CAST(r.Score AS DECIMAL(4,2))) AS DECIMAL(3,2))
         FROM dbo.Rating r JOIN dbo.Booking b ON b.BookingID = r.BookingID
         WHERE b.PassengerID = ps.PassengerID AND r.RatingType = 'DriverToPassenger') AS MyRating
        FROM dbo.vw_PassengerStats ps WHERE ps.PassengerID = @PassengerID";

    public const string SavedPoints = @"SELECT sp.PointID, pp.Name AS PickupPoint, ar.Name AS Area, sp.SavedDate
        FROM dbo.SavedPickupPoint sp JOIN dbo.PickupPoint pp ON pp.PointID = sp.PointID JOIN dbo.Area ar ON ar.AreaID = pp.AreaID
        WHERE sp.PassengerID = @PassengerID ORDER BY sp.SavedDate DESC";

    public const string SavedRoutes = @"SELECT sr.SavedRouteID, pp.Name AS PickupPoint, ar.Name AS Area, un.Name AS University, sr.Direction, sr.SavedDate
        FROM dbo.SavedRoute sr JOIN dbo.PickupPoint pp ON pp.PointID = sr.PointID JOIN dbo.Area ar ON ar.AreaID = pp.AreaID
        JOIN dbo.University un ON un.UniversityID = sr.UniversityID
        WHERE sr.PassengerID = @PassengerID ORDER BY sr.SavedDate DESC";
}

public class ReportDef
{
    public string Key, Title, Sql;
    public string[] Params = new string[0];
    public ReportDef(string key, string title, string sql, params string[] ps) { Key = key; Title = title; Sql = sql; Params = ps; }
}

/// <summary>Admin reports (section 5 of Queries.sql). Parameters are filled from the report screen.</summary>
public static class Reports
{
    const string Day = "CHOOSE(DATEDIFF(DAY, '2000-01-01', TripDate) % 7 + 1, 'Saturday', 'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday')";

    public static readonly ReportDef[] All = new[]
    {
        new ReportDef("status", "Trips by status", @"SELECT Status, COUNT(*) AS Trips,
            CAST(100.0 * COUNT(*) / (SELECT COUNT(*) FROM dbo.Trip) AS DECIMAL(5,2)) AS Percentage
            FROM dbo.Trip GROUP BY Status ORDER BY Trips DESC"),
        new ReportDef("tripsMonth", "Trips for each month", @"SELECT YEAR(TripDate) AS [Year], MONTH(TripDate) AS [Month], COUNT(*) AS Trips,
            SUM(CASE WHEN Status = 'Completed' THEN 1 ELSE 0 END) AS Completed,
            SUM(CASE WHEN Status = 'Cancelled' THEN 1 ELSE 0 END) AS Cancelled,
            SUM(CASE WHEN Status IN ('Scheduled', 'In Progress') THEN 1 ELSE 0 END) AS Upcoming
            FROM dbo.Trip GROUP BY YEAR(TripDate), MONTH(TripDate) ORDER BY [Year], [Month]"),
        new ReportDef("areas", "Busiest areas", @"SELECT ar.Name AS Area, ar.City, COUNT(DISTINCT t.TripID) AS Trips, COUNT(b.BookingID) AS Bookings,
            ISNULL(SUM(CASE WHEN b.Status = 'Completed' THEN b.SeatsRequested END), 0) AS SeatsUsed
            FROM dbo.Area ar JOIN dbo.PickupPoint pp ON pp.AreaID = ar.AreaID JOIN dbo.Trip t ON t.PointID = pp.PointID
            LEFT JOIN dbo.Booking b ON b.TripID = t.TripID
            GROUP BY ar.AreaID, ar.Name, ar.City ORDER BY Trips DESC, Bookings DESC"),
        new ReportDef("routes", "Most popular routes", @"SELECT TOP (10) pp.Name AS PickupPoint, un.Name AS University, t.Direction,
            COUNT(DISTINCT t.TripID) AS Trips, COUNT(b.BookingID) AS Bookings
            FROM dbo.Trip t JOIN dbo.PickupPoint pp ON pp.PointID = t.PointID JOIN dbo.University un ON un.UniversityID = t.UniversityID
            LEFT JOIN dbo.Booking b ON b.TripID = t.TripID AND b.Status IN ('Accepted', 'Completed')
            GROUP BY pp.Name, un.Name, t.Direction ORDER BY Bookings DESC, Trips DESC"),
        new ReportDef("days", "Busiest days of the week", "SELECT " + Day + " AS DayName, COUNT(*) AS Trips FROM dbo.Trip GROUP BY " + Day + " ORDER BY Trips DESC"),
        new ReportDef("hours", "Busiest hours of the day", @"SELECT DATEPART(HOUR, DepartureTime) AS HourOfDay, Direction, COUNT(*) AS Trips
            FROM dbo.Trip GROUP BY DATEPART(HOUR, DepartureTime), Direction ORDER BY HourOfDay, Direction"),
        new ReportDef("passengers", "Most active passengers", @"SELECT TOP (10) ps.PassengerID, CONCAT(u.FirstName, N' ', u.LastName) AS Passenger,
            un.Name AS University, ps.TripsCount,
            ISNULL((SELECT SUM(cs.Amount) FROM dbo.Booking b JOIN dbo.CostShare cs ON cs.BookingID = b.BookingID
                    WHERE b.PassengerID = ps.PassengerID AND b.Status = 'Completed' AND cs.PaymentStatus = 'Paid'), 0) AS MoneySpent
            FROM dbo.vw_PassengerStats ps JOIN dbo.Users u ON u.UserID = ps.PassengerID JOIN dbo.University un ON un.UniversityID = u.UniversityID
            ORDER BY ps.TripsCount DESC, MoneySpent DESC"),
        new ReportDef("drivers", "Most active drivers", @"SELECT TOP (10) ds.DriverID, CONCAT(u.FirstName, N' ', u.LastName) AS Driver,
            (SELECT COUNT(*) FROM dbo.Trip t WHERE t.DriverID = ds.DriverID AND t.Status = 'Completed') AS CompletedTrips,
            ds.TotalMoney, ds.DriverRating, ds.RatingsCount
            FROM dbo.vw_DriverStats ds JOIN dbo.Users u ON u.UserID = ds.DriverID ORDER BY CompletedTrips DESC, ds.TotalMoney DESC"),
        new ReportDef("bestDrivers", "Best rated drivers (3+ ratings)", @"SELECT TOP (10) ds.DriverID, CONCAT(u.FirstName, N' ', u.LastName) AS Driver, ds.DriverRating, ds.RatingsCount
            FROM dbo.vw_DriverStats ds JOIN dbo.Users u ON u.UserID = ds.DriverID
            WHERE ds.RatingsCount >= 3 ORDER BY ds.DriverRating DESC, ds.RatingsCount DESC"),
        new ReportDef("occupancy", "Seat occupancy of completed trips", @"SELECT t.DriverID, CONCAT(u.FirstName, N' ', u.LastName) AS Driver,
            COUNT(*) AS CompletedTrips, SUM(t.TotalSeats) AS SeatsOffered, SUM(ISNULL(x.SeatsUsed, 0)) AS SeatsUsed,
            CAST(100.0 * SUM(ISNULL(x.SeatsUsed, 0)) / NULLIF(SUM(t.TotalSeats), 0) AS DECIMAL(5,2)) AS OccupancyPercent
            FROM dbo.Trip t JOIN dbo.Users u ON u.UserID = t.DriverID
            OUTER APPLY (SELECT SUM(b.SeatsRequested) AS SeatsUsed FROM dbo.Booking b WHERE b.TripID = t.TripID AND b.Status = 'Completed') x
            WHERE t.Status = 'Completed' GROUP BY t.DriverID, u.FirstName, u.LastName ORDER BY OccupancyPercent DESC"),
        new ReportDef("moneyMonth", "Money paid for each month", @"SELECT YEAR(PaymentDate) AS [Year], MONTH(PaymentDate) AS [Month], COUNT(*) AS Payments, SUM(Amount) AS TotalPaid
            FROM dbo.CostShare WHERE PaymentStatus = 'Paid' GROUP BY YEAR(PaymentDate), MONTH(PaymentDate) ORDER BY [Year], [Month]"),
        new ReportDef("moneyMethod", "Payments by method and status", @"SELECT PaymentMethod, PaymentStatus, COUNT(*) AS Payments, SUM(Amount) AS Total
            FROM dbo.CostShare GROUP BY PaymentMethod, PaymentStatus ORDER BY PaymentMethod, PaymentStatus"),
        new ReportDef("bookingsMonth", "Booking status for each month", @"SELECT YEAR(RequestDate) AS [Year], MONTH(RequestDate) AS [Month], COUNT(*) AS Requests,
            SUM(CASE WHEN Status = 'Completed' THEN 1 ELSE 0 END) AS Completed,
            SUM(CASE WHEN Status = 'Accepted'  THEN 1 ELSE 0 END) AS Accepted,
            SUM(CASE WHEN Status = 'Pending'   THEN 1 ELSE 0 END) AS Pending,
            SUM(CASE WHEN Status = 'Rejected'  THEN 1 ELSE 0 END) AS Rejected,
            SUM(CASE WHEN Status = 'Cancelled' THEN 1 ELSE 0 END) AS Cancelled,
            CAST(100.0 * SUM(CASE WHEN Status IN ('Cancelled', 'Rejected') THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2)) AS CancelOrRejectPercent
            FROM dbo.Booking GROUP BY YEAR(RequestDate), MONTH(RequestDate) ORDER BY [Year], [Month]"),
        new ReportDef("universities", "Users in each university", @"SELECT un.Name AS University, COUNT(u.UserID) AS Users,
            SUM(CASE WHEN u.Verified = 1 THEN 1 ELSE 0 END) AS Verified,
            SUM(CASE WHEN d.UserID IS NOT NULL THEN 1 ELSE 0 END) AS Drivers,
            SUM(CASE WHEN p.UserID IS NOT NULL THEN 1 ELSE 0 END) AS Passengers
            FROM dbo.University un LEFT JOIN dbo.Users u ON u.UniversityID = un.UniversityID
            LEFT JOIN dbo.Driver d ON d.UserID = u.UserID LEFT JOIN dbo.Passenger p ON p.UserID = u.UserID
            GROUP BY un.UniversityID, un.Name ORDER BY Users DESC"),
        new ReportDef("complaintsType", "Complaints by type and status", @"SELECT Type, COUNT(*) AS Complaints,
            SUM(CASE WHEN Status = 'Open' THEN 1 ELSE 0 END) AS [Open],
            SUM(CASE WHEN Status = 'Under Review' THEN 1 ELSE 0 END) AS UnderReview,
            SUM(CASE WHEN Status = 'Resolved' THEN 1 ELSE 0 END) AS Resolved,
            SUM(CASE WHEN Status = 'Rejected' THEN 1 ELSE 0 END) AS Rejected,
            AVG(CASE WHEN ResolutionDate IS NOT NULL THEN DATEDIFF(HOUR, SubmissionDate, ResolutionDate) END) AS AvgResolutionHours
            FROM dbo.Complaint GROUP BY Type ORDER BY Complaints DESC"),
        new ReportDef("reported", "Users with the most complaints against them", @"SELECT TOP (10) u.UserID, CONCAT(u.FirstName, N' ', u.LastName) AS ReportedUser, u.AccountState,
            COUNT(*) AS ComplaintsAgainst, SUM(CASE WHEN c.Status = 'Resolved' THEN 1 ELSE 0 END) AS ResolvedAgainstThem
            FROM dbo.Complaint c JOIN dbo.Users u ON u.UserID = c.ReportedUserID
            GROUP BY u.UserID, u.FirstName, u.LastName, u.AccountState ORDER BY ComplaintsAgainst DESC, ResolvedAgainstThem DESC"),
        new ReportDef("adminWork", "Admin workload", @"SELECT a.UserID AS AdminID, CONCAT(u.FirstName, N' ', u.LastName) AS AdminName, a.AdminRole,
            (SELECT COUNT(*) FROM dbo.Complaint c WHERE c.ResolvedByAdminID = a.UserID) AS ComplaintsHandled,
            (SELECT COUNT(*) FROM dbo.Users x WHERE x.VerifiedByAdminID = a.UserID) AS UsersVerified,
            (SELECT COUNT(*) FROM dbo.Driver d WHERE d.LicenseApprovedByAdminID = a.UserID) AS LicensesApproved
            FROM dbo.Admin a JOIN dbo.Users u ON u.UserID = a.UserID ORDER BY ComplaintsHandled DESC"),

        // detailed reports (they need a parameter)
        new ReportDef("oneDriver", "One driver in detail", @"SELECT ds.DriverID, CONCAT(u.FirstName, N' ', u.LastName) AS Driver, d.LicenseStatus, d.LicenseEndDate,
            ds.DriverRating, ds.RatingsCount, ds.TotalMoney,
            (SELECT COUNT(*) FROM dbo.Trip t WHERE t.DriverID = ds.DriverID) AS TotalTrips,
            (SELECT COUNT(*) FROM dbo.Trip t WHERE t.DriverID = ds.DriverID AND t.Status = 'Completed') AS CompletedTrips,
            (SELECT COUNT(*) FROM dbo.Trip t WHERE t.DriverID = ds.DriverID AND t.Status = 'Cancelled') AS CancelledTrips,
            (SELECT COUNT(*) FROM dbo.Complaint c WHERE c.ReportedUserID = ds.DriverID) AS ComplaintsAgainst
            FROM dbo.vw_DriverStats ds JOIN dbo.Driver d ON d.UserID = ds.DriverID JOIN dbo.Users u ON u.UserID = ds.DriverID
            WHERE ds.DriverID = @DriverID", "DriverID"),
        new ReportDef("onePassenger", "One passenger: bookings by status", @"SELECT b.Status, COUNT(*) AS Bookings, SUM(b.SeatsRequested) AS Seats, ISNULL(SUM(cs.Amount), 0) AS Amount
            FROM dbo.Booking b LEFT JOIN dbo.CostShare cs ON cs.BookingID = b.BookingID
            WHERE b.PassengerID = @PassengerID GROUP BY b.Status ORDER BY Bookings DESC", "PassengerID"),
        new ReportDef("oneArea", "One area: pickup points, trips and bookings", @"SELECT pp.PointID, pp.Name AS PickupPoint,
            COUNT(DISTINCT t.TripID) AS Trips, COUNT(b.BookingID) AS Bookings,
            (SELECT COUNT(*) FROM dbo.SavedPickupPoint sp WHERE sp.PointID = pp.PointID) AS SavedByPassengers
            FROM dbo.PickupPoint pp LEFT JOIN dbo.Trip t ON t.PointID = pp.PointID LEFT JOIN dbo.Booking b ON b.TripID = t.TripID
            WHERE pp.AreaID = @AreaID GROUP BY pp.PointID, pp.Name ORDER BY Trips DESC", "AreaID"),
        new ReportDef("oneUniversity", "One university", @"SELECT un.Name AS University,
            (SELECT COUNT(*) FROM dbo.Users u WHERE u.UniversityID = un.UniversityID) AS Users,
            (SELECT COUNT(*) FROM dbo.Trip t WHERE t.UniversityID = un.UniversityID) AS Trips,
            (SELECT COUNT(*) FROM dbo.Trip t WHERE t.UniversityID = un.UniversityID AND t.Direction = 'To Campus') AS TripsToCampus,
            (SELECT COUNT(*) FROM dbo.Trip t WHERE t.UniversityID = un.UniversityID AND t.Direction = 'From Campus') AS TripsFromCampus,
            (SELECT ISNULL(SUM(cs.Amount), 0) FROM dbo.CostShare cs JOIN dbo.Booking b ON b.BookingID = cs.BookingID
             JOIN dbo.Trip t ON t.TripID = b.TripID WHERE t.UniversityID = un.UniversityID AND cs.PaymentStatus = 'Paid') AS MoneyPaid
            FROM dbo.University un WHERE un.UniversityID = @UniversityID", "UniversityID"),
        new ReportDef("range", "Date range: trips and money", @"SELECT COUNT(*) AS Trips, SUM(CASE WHEN Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedTrips,
            (SELECT ISNULL(SUM(cs.Amount), 0) FROM dbo.CostShare cs JOIN dbo.Booking b ON b.BookingID = cs.BookingID
             JOIN dbo.Trip t2 ON t2.TripID = b.TripID WHERE cs.PaymentStatus = 'Paid' AND t2.TripDate BETWEEN @FromDate AND @ToDate) AS MoneyPaid
            FROM dbo.Trip WHERE TripDate BETWEEN @FromDate AND @ToDate", "FromDate", "ToDate"),
    };
}
