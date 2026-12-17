/* - The queries are grouped by user type: 0 General, 1 Auth, 2 Admin, 3 Driver, 4 Passenger, 5 Reports. */
USE UniRideDB;
GO

/* ===== 0. GENERAL LOOKUPS (dropdown lists used in many screens) ===== */
-- 0.1 Universities (used in the sign-up and search screens)
SELECT UniversityID, Name, City, EmailType
FROM dbo.University
ORDER BY Name;

-- 0.2 Areas with the number of pickup points in each one
SELECT a.AreaID, a.Name AS Area, a.City, COUNT(pp.PointID) AS PickupPoints
FROM dbo.Area a
LEFT JOIN dbo.PickupPoint pp ON pp.AreaID = a.AreaID
GROUP BY a.AreaID, a.Name, a.City
ORDER BY a.Name;

-- 0.3 Pickup points of one area
DECLARE @AreaID INT = 1;
SELECT PointID, Name, Description, Latitude, Longitude
FROM dbo.PickupPoint
WHERE AreaID = @AreaID
ORDER BY Name;

-- 0.4 All pickup points with the area name (dropdown: "Area - Point")
SELECT pp.PointID, CONCAT(ar.Name, N' - ', pp.Name) AS Label
FROM dbo.PickupPoint pp JOIN dbo.Area ar ON ar.AreaID = pp.AreaID
ORDER BY ar.Name, pp.Name;

-- 0.5 Drivers and passengers by name (dropdowns of the detailed reports 5.17 and 5.18)
SELECT d.UserID AS DriverID, CONCAT(u.FirstName, N' ', u.LastName) AS DriverName
FROM dbo.Driver d JOIN dbo.Users u ON u.UserID = d.UserID
ORDER BY u.FirstName, u.LastName;

SELECT p.UserID AS PassengerID, CONCAT(u.FirstName, N' ', u.LastName) AS PassengerName
FROM dbo.Passenger p JOIN dbo.Users u ON u.UserID = p.UserID
ORDER BY u.FirstName, u.LastName;
GO

/* ===== 1. AUTHENTICATION (all users) ===== */
-- 1.1 Login: get the user by email (the app compares the PasswordHash)
--     It also returns the roles, so the app can open the right dashboard.
DECLARE @Email NVARCHAR(100) = N'ahmed.mostafa@cu.edu.eg';
SELECT u.UserID, u.FirstName, u.LastName, u.Email, u.PasswordHash,
       u.Verified, u.AccountState,
       CASE WHEN EXISTS (SELECT 1 FROM dbo.Admin     x WHERE x.UserID = u.UserID) THEN 1 ELSE 0 END AS IsAdmin,
       CASE WHEN EXISTS (SELECT 1 FROM dbo.Driver    x WHERE x.UserID = u.UserID) THEN 1 ELSE 0 END AS IsDriver,
       CASE WHEN EXISTS (SELECT 1 FROM dbo.Passenger x WHERE x.UserID = u.UserID) THEN 1 ELSE 0 END AS IsPassenger
FROM dbo.Users u
WHERE u.Email = @Email;

-- 1.2 Sign-up check: is the email or the student ID already used?
DECLARE @UniversityID INT = 1, @StudentID NVARCHAR(20) = N'202599999';
SELECT COUNT(*) AS AlreadyUsed
FROM dbo.Users
WHERE Email = @Email
   OR (UniversityID = @UniversityID AND StudentID = @StudentID);
GO

-- 1.3 Sign up (as passenger and also as driver), change password   [TEST: rolled back]
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @PasswordHash NVARCHAR(255) = N'hash-from-the-application';

-- sign up as a new user (not verified until an admin verifies the account)
INSERT INTO dbo.Users (FirstName, LastName, Email, PasswordHash, Phone, Gender, StudentID, UniversityID)
VALUES (N'Test', N'Student', N'test.student@zewailcity.edu.eg', @PasswordHash,
        N'01000000000', N'Male', N'202599999', 1);
DECLARE @NewUserID INT = SCOPE_IDENTITY();

-- role: passenger
INSERT INTO dbo.Passenger (UserID, EmergencyPhone) VALUES (@NewUserID, N'01100000000');

-- role: driver (the license stays Pending until an admin approves it)
INSERT INTO dbo.Driver (UserID, LicenseNo, LicenseEndDate)
VALUES (@NewUserID, N'EG-DL-TEST-0001', '2030-01-01');

-- change password
UPDATE dbo.Users SET PasswordHash = N'new-hash-from-the-application' WHERE UserID = @NewUserID;

SELECT u.UserID, u.Email, u.Verified, d.LicenseStatus
FROM dbo.Users u JOIN dbo.Driver d ON d.UserID = u.UserID
WHERE u.UserID = @NewUserID;

ROLLBACK TRANSACTION;   -- remove this line in the app
GO

-- 1.4 User profile (for the "My profile" page)
DECLARE @UserID INT = 16;
SELECT u.UserID, CONCAT(u.FirstName, N' ', u.LastName) AS FullName, u.Email, u.Phone, u.Gender,
       u.StudentID, un.Name AS University, u.JoinDate, u.Verified, u.AccountState,
       CASE WHEN EXISTS (SELECT 1 FROM dbo.Driver x    WHERE x.UserID = u.UserID) THEN 1 ELSE 0 END AS IsDriver,
       CASE WHEN EXISTS (SELECT 1 FROM dbo.Passenger x WHERE x.UserID = u.UserID) THEN 1 ELSE 0 END AS IsPassenger
FROM dbo.Users u
JOIN dbo.University un ON un.UniversityID = u.UniversityID
WHERE u.UserID = @UserID;
GO

/* ===== 2. ADMIN ===== */
-- 2.1 Accounts that are waiting for verification
SELECT u.UserID, CONCAT(u.FirstName, N' ', u.LastName) AS FullName, u.Email, u.StudentID,
       un.Name AS University, u.JoinDate
FROM dbo.Users u
JOIN dbo.University un ON un.UniversityID = u.UniversityID
WHERE u.Verified = 0
ORDER BY u.JoinDate;

-- 2.2 Driver licenses that are waiting for approval
SELECT d.UserID AS DriverID, CONCAT(u.FirstName, N' ', u.LastName) AS DriverName,
       d.LicenseNo, d.LicenseEndDate, d.LicenseStatus
FROM dbo.Driver d
JOIN dbo.Users u ON u.UserID = d.UserID
WHERE d.LicenseStatus = 'Pending'
ORDER BY d.LicenseEndDate;

-- 2.3 Approved licenses that will expire in the next 90 days (alert list)
SELECT d.UserID AS DriverID, CONCAT(u.FirstName, N' ', u.LastName) AS DriverName,
       d.LicenseNo, d.LicenseEndDate,
       DATEDIFF(DAY, CAST(GETDATE() AS DATE), d.LicenseEndDate) AS DaysLeft
FROM dbo.Driver d
JOIN dbo.Users u ON u.UserID = d.UserID
WHERE d.LicenseStatus = 'Approved'
  AND d.LicenseEndDate <= DATEADD(DAY, 90, CAST(GETDATE() AS DATE))
ORDER BY d.LicenseEndDate;

-- 2.4 Complaints list (filter by status, NULL = all). Open complaints come first.
--     The trip and the booking are shown as text (date, direction, pickup point / passenger), not as IDs.
DECLARE @ComplaintStatus NVARCHAR(20) = NULL;
SELECT c.ComplaintID, c.Type, c.Status, c.SubmissionDate,
       CONCAT(rp.FirstName, N' ', rp.LastName) AS Reporter,
       CONCAT(rd.FirstName, N' ', rd.LastName) AS ReportedUser,
       CASE WHEN t.TripID IS NULL THEN NULL
            ELSE CONCAT(CONVERT(NVARCHAR(10), t.TripDate, 23), N' ', LEFT(CONVERT(NVARCHAR(8), t.DepartureTime), 5),
                        N', ', t.Direction, N', ', tp.Name) END AS TripInfo,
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
WHERE (@ComplaintStatus IS NULL OR c.Status = @ComplaintStatus)
ORDER BY CASE c.Status WHEN 'Open' THEN 1 WHEN 'Under Review' THEN 2 ELSE 3 END, c.SubmissionDate;

-- 2.5 Search for users to manage them (by name, email or student ID; NULL = all)
DECLARE @Search NVARCHAR(100) = NULL;
SELECT u.UserID, CONCAT(u.FirstName, N' ', u.LastName) AS FullName, u.Email, u.StudentID,
       un.Name AS University, u.Verified, u.AccountState,
       CASE WHEN EXISTS (SELECT 1 FROM dbo.Admin     x WHERE x.UserID = u.UserID) THEN 1 ELSE 0 END AS IsAdmin,
       CASE WHEN EXISTS (SELECT 1 FROM dbo.Driver    x WHERE x.UserID = u.UserID) THEN 1 ELSE 0 END AS IsDriver,
       CASE WHEN EXISTS (SELECT 1 FROM dbo.Passenger x WHERE x.UserID = u.UserID) THEN 1 ELSE 0 END AS IsPassenger
FROM dbo.Users u
JOIN dbo.University un ON un.UniversityID = u.UniversityID
WHERE @Search IS NULL
   OR CONCAT(u.FirstName, N' ', u.LastName) LIKE CONCAT(N'%', @Search, N'%')
   OR u.Email     LIKE CONCAT(N'%', @Search, N'%')
   OR u.StudentID LIKE CONCAT(N'%', @Search, N'%')
ORDER BY u.FirstName, u.LastName;

-- 2.6 List of the admins and who added each one
SELECT a.UserID, CONCAT(u.FirstName, N' ', u.LastName) AS AdminName, u.Email, a.AdminRole, a.StartDate,
       CONCAT(b.FirstName, N' ', b.LastName) AS AddedBy
FROM dbo.Admin a
JOIN dbo.Users u       ON u.UserID = a.UserID
LEFT JOIN dbo.Users b  ON b.UserID = a.AddedByAdminID
ORDER BY a.StartDate;
GO

-- 2.7 Admin actions on users, licenses and complaints   [TEST: rolled back]
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @AdminID INT = 2;

-- verify a student account
UPDATE dbo.Users
SET Verified = 1, VerifiedByAdminID = @AdminID, VerificationDate = CAST(GETDATE() AS DATE)
WHERE UserID = 38 AND Verified = 0;

-- approve a driver license (it must not be expired)
UPDATE dbo.Driver
SET LicenseStatus = 'Approved', LicenseApprovedByAdminID = @AdminID, ApprovalDate = CAST(GETDATE() AS DATE)
WHERE UserID = 12 AND LicenseStatus = 'Pending' AND LicenseEndDate > CAST(GETDATE() AS DATE);

-- maintenance: change approved licenses that already ended to Expired
UPDATE dbo.Driver
SET LicenseStatus = 'Expired'
WHERE LicenseStatus = 'Approved' AND LicenseEndDate < CAST(GETDATE() AS DATE);

-- suspend / ban / reactivate a user (admins cannot be changed)
UPDATE dbo.Users
SET AccountState = 'Suspended'          -- 'Active' | 'Suspended' | 'Banned'
WHERE UserID = 39 AND UserID NOT IN (SELECT UserID FROM dbo.Admin);

-- start reviewing an open complaint
UPDATE dbo.Complaint SET Status = 'Under Review' WHERE ComplaintID = 1 AND Status = 'Open';

-- resolve or reject a complaint ('Resolved' | 'Rejected')
UPDATE dbo.Complaint
SET Status = 'Resolved', ResolutionNote = N'Warning sent to the reported user.',
    ResolutionDate = SYSDATETIME(), ResolvedByAdminID = @AdminID
WHERE ComplaintID = 4 AND Status IN ('Open', 'Under Review');

SELECT 'User 38'      AS Item, CAST(Verified AS NVARCHAR(20))   AS Value FROM dbo.Users     WHERE UserID = 38
UNION ALL SELECT 'Driver 12',  LicenseStatus                              FROM dbo.Driver    WHERE UserID = 12
UNION ALL SELECT 'User 39',    AccountState                               FROM dbo.Users     WHERE UserID = 39
UNION ALL SELECT 'Complaint 1', Status                                    FROM dbo.Complaint WHERE ComplaintID = 1
UNION ALL SELECT 'Complaint 4', Status                                    FROM dbo.Complaint WHERE ComplaintID = 4;

ROLLBACK TRANSACTION;   -- remove this line in the app
GO

-- 2.8 Create a new admin / make an existing user an admin   [TEST: rolled back]
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @CreatedByAdminID INT = 1;

-- (a) a brand-new admin account
INSERT INTO dbo.Users (FirstName, LastName, Email, PasswordHash, Phone, Gender, StudentID, UniversityID)
VALUES (N'New', N'Admin', N'new.admin@zewailcity.edu.eg', N'hash-from-the-application',
        N'01200000000', N'Female', N'202588888', 1);
DECLARE @NewAdminID INT = SCOPE_IDENTITY();
INSERT INTO dbo.Admin (UserID, AdminRole, AddedByAdminID) VALUES (@NewAdminID, N'Support Admin', @CreatedByAdminID);
UPDATE dbo.Users
SET Verified = 1, VerifiedByAdminID = @CreatedByAdminID, VerificationDate = CAST(GETDATE() AS DATE)
WHERE UserID = @NewAdminID;

-- (b) make an existing user an admin
INSERT INTO dbo.Admin (UserID, AdminRole, AddedByAdminID) VALUES (16, N'Support Admin', @CreatedByAdminID);

SELECT UserID, AdminRole, AddedByAdminID FROM dbo.Admin ORDER BY UserID;

ROLLBACK TRANSACTION;   -- remove this line in the app
GO

-- 2.9 Manage the areas and the public pickup points   [TEST: rolled back]
SET XACT_ABORT ON;
BEGIN TRANSACTION;

-- add / edit / delete an area (it is deleted only if it has no pickup points)
INSERT INTO dbo.Area (Name, City) VALUES (N'Test Area', N'Cairo');
DECLARE @NewAreaID INT = SCOPE_IDENTITY();
UPDATE dbo.Area SET Name = N'Test Area Renamed', City = N'Giza' WHERE AreaID = @NewAreaID;

-- add / edit / delete a pickup point
INSERT INTO dbo.PickupPoint (Name, Description, Latitude, Longitude, AreaID)
VALUES (N'Test Point', N'Public meeting spot', 30.000000, 31.000000, @NewAreaID);
DECLARE @NewPointID INT = SCOPE_IDENTITY();
UPDATE dbo.PickupPoint SET Description = N'Public meeting spot - updated' WHERE PointID = @NewPointID;

-- delete the point only if nothing is using it
DELETE FROM dbo.PickupPoint
WHERE PointID = @NewPointID
  AND NOT EXISTS (SELECT 1 FROM dbo.Trip             WHERE PointID = @NewPointID)
  AND NOT EXISTS (SELECT 1 FROM dbo.Booking          WHERE PointID = @NewPointID)
  AND NOT EXISTS (SELECT 1 FROM dbo.SavedPickupPoint WHERE PointID = @NewPointID)
  AND NOT EXISTS (SELECT 1 FROM dbo.SavedRoute       WHERE PointID = @NewPointID);

-- delete the area only if it has no pickup points
DELETE FROM dbo.Area
WHERE AreaID = @NewAreaID
  AND NOT EXISTS (SELECT 1 FROM dbo.PickupPoint WHERE AreaID = @NewAreaID);

SELECT COUNT(*) AS AreasAfterTest FROM dbo.Area;   -- should be 10 again

ROLLBACK TRANSACTION;   -- remove this line in the app
GO

/* ===== 3. DRIVER ===== */
-- 3.1 My vehicles
DECLARE @DriverID INT = 9;
SELECT VehicleID, PlateNumber, Brand, Model, Color, [Year], SeatCapacity,
       SeatCapacity - 1 AS MaxSeatsToOffer
FROM dbo.Vehicle
WHERE DriverID = @DriverID
ORDER BY Brand, Model;

-- 3.2 My trips (past and upcoming) with the seats and the money earned from each trip
SELECT t.TripID, t.TripDate, t.DepartureTime, t.Direction, t.Status,
       pp.Name AS PickupPoint, un.Name AS University,
       CONCAT(v.Brand, N' ', v.Model) AS Car,
       t.PricePerSeat, av.TotalSeats, av.AcceptedSeats, av.AvailableSeats,
       ISNULL((SELECT SUM(cs.Amount)
               FROM dbo.Booking b
               JOIN dbo.CostShare cs ON cs.BookingID = b.BookingID
               WHERE b.TripID = t.TripID AND b.Status = 'Completed' AND cs.PaymentStatus = 'Paid'), 0) AS MoneyEarned
FROM dbo.Trip t
JOIN dbo.vw_TripAvailability av ON av.TripID = t.TripID
JOIN dbo.PickupPoint pp ON pp.PointID = t.PointID
JOIN dbo.University un  ON un.UniversityID = t.UniversityID
JOIN dbo.Vehicle v      ON v.VehicleID = t.VehicleID
WHERE t.DriverID = @DriverID
ORDER BY t.TripDate DESC, t.DepartureTime DESC;

-- 3.3 My summary: rating, number of ratings, total earnings and completed trips
SELECT ds.DriverID, ds.DriverRating, ds.RatingsCount, ds.TotalMoney,
       (SELECT COUNT(*) FROM dbo.Trip t WHERE t.DriverID = ds.DriverID AND t.Status = 'Completed') AS CompletedTrips,
       (SELECT COUNT(*) FROM dbo.Trip t WHERE t.DriverID = ds.DriverID AND t.Status = 'Scheduled') AS UpcomingTrips
FROM dbo.vw_DriverStats ds
WHERE ds.DriverID = @DriverID;

-- 3.4 My earnings for each month (paid trips only)
SELECT YEAR(cs.PaymentDate) AS [Year], MONTH(cs.PaymentDate) AS [Month],
       COUNT(*) AS Payments, SUM(cs.Amount) AS Earned
FROM dbo.CostShare cs
JOIN dbo.Booking b ON b.BookingID = cs.BookingID
JOIN dbo.Trip t    ON t.TripID = b.TripID
WHERE t.DriverID = @DriverID AND b.Status = 'Completed' AND cs.PaymentStatus = 'Paid'
GROUP BY YEAR(cs.PaymentDate), MONTH(cs.PaymentDate)
ORDER BY [Year] DESC, [Month] DESC;
GO

-- 3.5 Seat requests that are waiting for my answer (with the passenger rating)
DECLARE @DriverID INT = 15;
SELECT b.BookingID, b.RequestDate, b.SeatsRequested,
       t.TripID, t.TripDate, t.DepartureTime, av.AvailableSeats,
       CONCAT(pu.FirstName, N' ', pu.LastName) AS Passenger,
       pr.PassengerRating,
       pp.Name AS PickupPoint
FROM dbo.Booking b
JOIN dbo.Trip t                 ON t.TripID = b.TripID
JOIN dbo.vw_TripAvailability av ON av.TripID = t.TripID
JOIN dbo.Users pu               ON pu.UserID = b.PassengerID
JOIN dbo.PickupPoint pp         ON pp.PointID = b.PointID
OUTER APPLY (SELECT CAST(AVG(CAST(r.Score AS DECIMAL(4,2))) AS DECIMAL(3,2)) AS PassengerRating
             FROM dbo.Rating r
             JOIN dbo.Booking b2 ON b2.BookingID = r.BookingID
             WHERE b2.PassengerID = b.PassengerID AND r.RatingType = 'DriverToPassenger') pr
WHERE t.DriverID = @DriverID AND t.Status = 'Scheduled' AND b.Status = 'Pending'
ORDER BY t.TripDate, b.RequestDate;

-- 3.6 Passengers of one trip (accepted or completed)
DECLARE @TripID INT = 30;
SELECT b.BookingID, CONCAT(pu.FirstName, N' ', pu.LastName) AS Passenger, pu.Phone,
       b.SeatsRequested, b.Status, pp.Name AS PickupPoint,
       cs.Amount, cs.PaymentMethod, cs.PaymentStatus
FROM dbo.Booking b
JOIN dbo.Trip t         ON t.TripID = b.TripID
JOIN dbo.Users pu       ON pu.UserID = b.PassengerID
JOIN dbo.PickupPoint pp ON pp.PointID = b.PointID
LEFT JOIN dbo.CostShare cs ON cs.BookingID = b.BookingID
WHERE b.TripID = @TripID AND t.DriverID = @DriverID AND b.Status IN ('Accepted', 'Completed')
ORDER BY pu.FirstName;
GO

-- 3.7 Add a vehicle, post a trip, repeat a trip every week, edit a trip,
--     cancel a trip   [TEST: rolled back]
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @DriverID INT = 9;

-- add a vehicle
INSERT INTO dbo.Vehicle (PlateNumber, Brand, Model, Color, [Year], SeatCapacity, DriverID)
VALUES (N'T E S 1234', N'Toyota', N'Corolla', N'White', 2022, 5, @DriverID);

-- post a trip (the trigger checks: seats <= capacity - 1, and the license is approved and valid on that date)
INSERT INTO dbo.Trip (TripDate, DepartureTime, TotalSeats, PricePerSeat, Notes, Direction,
                      DriverID, VehicleID, ScheduleID, UniversityID, PointID)
VALUES ('2026-12-30', '08:00', 3, 35.00, N'Please be on time', N'To Campus',
        @DriverID, 6, NULL, 1, 9);
DECLARE @NewTripID INT = SCOPE_IDENTITY();

-- repeat a trip on the chosen days of the week: first create the schedule ...
INSERT INTO dbo.RecurringSchedule (StartDate, EndDate) VALUES ('2026-12-14', '2027-01-04');
DECLARE @ScheduleID INT = SCOPE_IDENTITY();
INSERT INTO dbo.ScheduleDay (ScheduleID, DayOfWeek) VALUES (@ScheduleID, 'Sunday'), (@ScheduleID, 'Tuesday');

-- ... then create one trip for every chosen day, copied from a template trip
--     (the weekday name is calculated from the date, so it does not depend on the
--      server language; 2000-01-01 was a Saturday)
DECLARE @TemplateTripID INT = 33;
;WITH Dates AS (
    SELECT StartDate AS D, EndDate AS E FROM dbo.RecurringSchedule WHERE ScheduleID = @ScheduleID
    UNION ALL
    SELECT DATEADD(DAY, 1, D), E FROM Dates WHERE D < E
)
INSERT INTO dbo.Trip (TripDate, DepartureTime, TotalSeats, PricePerSeat, Notes, Direction,
                      DriverID, VehicleID, ScheduleID, UniversityID, PointID)
SELECT dt.D, t.DepartureTime, t.TotalSeats, t.PricePerSeat, t.Notes, t.Direction,
       t.DriverID, t.VehicleID, @ScheduleID, t.UniversityID, t.PointID
FROM Dates dt
JOIN dbo.Trip t ON t.TripID = @TemplateTripID AND t.DriverID = @DriverID
JOIN dbo.ScheduleDay sd ON sd.ScheduleID = @ScheduleID
     AND sd.DayOfWeek = CHOOSE(DATEDIFF(DAY, '2000-01-01', dt.D) % 7 + 1,
                               'Saturday', 'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday')
WHERE NOT EXISTS (SELECT 1 FROM dbo.Trip x
                  WHERE x.DriverID = t.DriverID AND x.TripDate = dt.D AND x.DepartureTime = t.DepartureTime)
OPTION (MAXRECURSION 400);

SELECT COUNT(*) AS TripsCreatedByTheSchedule FROM dbo.Trip WHERE ScheduleID = @ScheduleID;

-- edit my scheduled trip (NULL keeps the old value)
DECLARE @EditTripID INT = 33, @NewPrice DECIMAL(8,2) = 50.00, @NewNotes NVARCHAR(255) = NULL;
UPDATE dbo.Trip
SET PricePerSeat = COALESCE(@NewPrice, PricePerSeat),
    Notes        = COALESCE(@NewNotes, Notes)
WHERE TripID = @EditTripID AND DriverID = @DriverID AND Status = 'Scheduled';

-- cancel my scheduled trip: cancel its bookings, refund the paid money, then cancel the trip
DECLARE @CancelTripID INT = 34;
UPDATE dbo.Booking
SET Status = 'Cancelled'
WHERE TripID = @CancelTripID AND Status IN ('Pending', 'Accepted')
  AND EXISTS (SELECT 1 FROM dbo.Trip WHERE TripID = @CancelTripID AND DriverID = @DriverID AND Status = 'Scheduled');

UPDATE cs SET cs.PaymentStatus = 'Refunded'
FROM dbo.CostShare cs JOIN dbo.Booking b ON b.BookingID = cs.BookingID
WHERE b.TripID = @CancelTripID AND b.Status = 'Cancelled' AND cs.PaymentStatus = 'Paid';

DELETE cs
FROM dbo.CostShare cs JOIN dbo.Booking b ON b.BookingID = cs.BookingID
WHERE b.TripID = @CancelTripID AND b.Status = 'Cancelled' AND cs.PaymentStatus = 'Pending';

UPDATE dbo.Trip SET Status = 'Cancelled'
WHERE TripID = @CancelTripID AND DriverID = @DriverID AND Status = 'Scheduled';

SELECT TripID, TripDate, PricePerSeat, Status FROM dbo.Trip WHERE TripID IN (33, 34, @NewTripID);

ROLLBACK TRANSACTION;   -- remove this line in the app
GO

-- 3.8 Accept / reject a seat request, mark the payment, start a trip   [TEST: rolled back]
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @DriverID INT = 15, @BookingID INT = 98, @PaymentMethod NVARCHAR(20) = N'Cash';

-- accept the request (the trigger blocks it if the trip has no free seats)
UPDATE b
SET b.Status = 'Accepted', b.ResponseDate = SYSDATETIME()
FROM dbo.Booking b JOIN dbo.Trip t ON t.TripID = b.TripID
WHERE b.BookingID = @BookingID AND t.DriverID = @DriverID AND b.Status = 'Pending';

-- create the cost share for the accepted booking (price per seat x seats)
INSERT INTO dbo.CostShare (Amount, PaymentMethod, BookingID)
SELECT b.SeatsRequested * t.PricePerSeat, @PaymentMethod, b.BookingID
FROM dbo.Booking b JOIN dbo.Trip t ON t.TripID = b.TripID
WHERE b.BookingID = @BookingID AND b.Status = 'Accepted'
  AND NOT EXISTS (SELECT 1 FROM dbo.CostShare c WHERE c.BookingID = b.BookingID);

-- to reject instead of accept (use only one of the two):
-- UPDATE b SET b.Status = 'Rejected', b.ResponseDate = SYSDATETIME()
-- FROM dbo.Booking b JOIN dbo.Trip t ON t.TripID = b.TripID
-- WHERE b.BookingID = @BookingID AND t.DriverID = @DriverID AND b.Status = 'Pending';

-- mark the payment as received
UPDATE cs
SET cs.PaymentStatus = 'Paid', cs.PaymentDate = SYSDATETIME()
FROM dbo.CostShare cs
JOIN dbo.Booking b ON b.BookingID = cs.BookingID
JOIN dbo.Trip t    ON t.TripID = b.TripID
WHERE cs.BookingID = @BookingID AND t.DriverID = @DriverID AND cs.PaymentStatus = 'Pending';

-- start the trip
UPDATE dbo.Trip SET Status = 'In Progress'
WHERE TripID = 30 AND DriverID = @DriverID AND Status = 'Scheduled';

SELECT b.BookingID, b.Status AS BookingStatus, cs.Amount, cs.PaymentStatus,
       (SELECT Status FROM dbo.Trip WHERE TripID = 30) AS TripStatus
FROM dbo.Booking b LEFT JOIN dbo.CostShare cs ON cs.BookingID = b.BookingID
WHERE b.BookingID = @BookingID;

ROLLBACK TRANSACTION;   -- remove this line in the app
GO

-- 3.9 Finish a trip, rate a passenger, report a passenger   [TEST: rolled back]
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @DriverID INT = 14, @TripID INT = 29;

-- finish the trip: accepted bookings become Completed and pending payments become Paid
UPDATE dbo.Booking SET Status = 'Completed'
WHERE TripID = @TripID AND Status = 'Accepted'
  AND EXISTS (SELECT 1 FROM dbo.Trip WHERE TripID = @TripID AND DriverID = @DriverID AND Status = 'In Progress');

UPDATE cs SET cs.PaymentStatus = 'Paid', cs.PaymentDate = SYSDATETIME()
FROM dbo.CostShare cs JOIN dbo.Booking b ON b.BookingID = cs.BookingID
WHERE b.TripID = @TripID AND b.Status = 'Completed' AND cs.PaymentStatus = 'Pending';

UPDATE dbo.Trip SET Status = 'Completed'
WHERE TripID = @TripID AND DriverID = @DriverID AND Status = 'In Progress';

-- rate a passenger after the trip (only my own trip, only a Completed booking, only once)
DECLARE @BookingID INT = 95, @Score INT = 5, @Comment NVARCHAR(500) = N'On time and respectful';
INSERT INTO dbo.Rating (Score, Comment, RatingType, BookingID)
SELECT @Score, @Comment, 'DriverToPassenger', b.BookingID
FROM dbo.Booking b JOIN dbo.Trip t ON t.TripID = b.TripID
WHERE b.BookingID = @BookingID AND t.DriverID = @DriverID AND b.Status = 'Completed'
  AND NOT EXISTS (SELECT 1 FROM dbo.Rating r WHERE r.BookingID = b.BookingID AND r.RatingType = 'DriverToPassenger');

-- report a passenger of one of my trips
INSERT INTO dbo.Complaint (Type, Description, ReporterID, ReportedUserID, TripID, BookingID)
SELECT N'Late Arrival', N'The passenger arrived late at the pickup point.',
       @DriverID, b.PassengerID, b.TripID, b.BookingID
FROM dbo.Booking b JOIN dbo.Trip t ON t.TripID = b.TripID
WHERE b.BookingID = @BookingID AND t.DriverID = @DriverID;

SELECT (SELECT Status FROM dbo.Trip WHERE TripID = @TripID)                     AS TripStatus,
       (SELECT COUNT(*) FROM dbo.Booking WHERE TripID = @TripID AND Status = 'Completed') AS CompletedBookings,
       (SELECT COUNT(*) FROM dbo.Rating WHERE BookingID = @BookingID)            AS RatingsOnBooking,
       (SELECT COUNT(*) FROM dbo.Complaint)                                      AS ComplaintsNow;   -- 15

ROLLBACK TRANSACTION;   -- remove this line in the app
GO

/* ===== 4. PASSENGER ===== */
-- 4.1 Search for trips. Every filter is optional (NULL = ignore it).
--     It shows only upcoming Scheduled trips that have free seats and an active
--     driver, and it hides my own trips and the trips I already booked.
DECLARE @PassengerID INT = 16,
        @AreaID INT = NULL, @Date DATE = NULL, @Direction NVARCHAR(20) = NULL,
        @UniversityID INT = NULL, @FromTime TIME = NULL, @Seats INT = 1;
SELECT t.TripID, t.TripDate, t.DepartureTime, t.Direction, t.PricePerSeat,
       pp.Name AS PickupPoint, ar.Name AS Area, un.Name AS University,
       CONCAT(du.FirstName, N' ', du.LastName) AS DriverName,
       ds.DriverRating, ds.RatingsCount,
       CONCAT(v.Brand, N' ', v.Model, N' (', v.Color, N')') AS Car,
       av.AvailableSeats
FROM dbo.Trip t
JOIN dbo.vw_TripAvailability av ON av.TripID = t.TripID
JOIN dbo.PickupPoint pp ON pp.PointID = t.PointID
JOIN dbo.Area ar        ON ar.AreaID = pp.AreaID
JOIN dbo.University un  ON un.UniversityID = t.UniversityID
JOIN dbo.Users du       ON du.UserID = t.DriverID
JOIN dbo.vw_DriverStats ds ON ds.DriverID = t.DriverID
JOIN dbo.Vehicle v      ON v.VehicleID = t.VehicleID
WHERE t.Status = 'Scheduled'
  AND t.TripDate >= CAST(GETDATE() AS DATE)
  AND du.AccountState = 'Active'
  AND av.AvailableSeats >= @Seats
  AND t.DriverID <> @PassengerID
  AND (@AreaID       IS NULL OR ar.AreaID = @AreaID)
  AND (@Date         IS NULL OR t.TripDate = @Date)
  AND (@Direction    IS NULL OR t.Direction = @Direction)
  AND (@UniversityID IS NULL OR t.UniversityID = @UniversityID)
  AND (@FromTime     IS NULL OR t.DepartureTime >= @FromTime)
  AND NOT EXISTS (SELECT 1 FROM dbo.Booking b
                  WHERE b.TripID = t.TripID AND b.PassengerID = @PassengerID
                    AND b.Status IN ('Pending', 'Accepted'))
ORDER BY t.TripDate, t.DepartureTime;

-- 4.2 Trip details + the price I will pay for the seats I want (before booking)
DECLARE @TripID INT = 33, @SeatsWanted INT = 2;
SELECT t.TripID, t.TripDate, t.DepartureTime, t.Direction, t.Notes,
       pp.Name AS PickupPoint, pp.Description AS PickupDescription, pp.Latitude, pp.Longitude,
       CONCAT(du.FirstName, N' ', du.LastName) AS DriverName, ds.DriverRating, ds.RatingsCount,
       CONCAT(v.Brand, N' ', v.Model, N' (', v.Color, N')') AS Car,
       av.TotalSeats, av.AvailableSeats,
       t.PricePerSeat,
       t.PricePerSeat * @SeatsWanted AS MyCost
FROM dbo.Trip t
JOIN dbo.vw_TripAvailability av ON av.TripID = t.TripID
JOIN dbo.PickupPoint pp ON pp.PointID = t.PointID
JOIN dbo.Users du       ON du.UserID = t.DriverID
JOIN dbo.vw_DriverStats ds ON ds.DriverID = t.DriverID
JOIN dbo.Vehicle v      ON v.VehicleID = t.VehicleID
WHERE t.TripID = @TripID;

-- 4.3 Latest reviews of the driver of that trip
SELECT TOP (10) r.Score, r.Comment, r.RatingDate
FROM dbo.Rating r
JOIN dbo.Booking b ON b.BookingID = r.BookingID
JOIN dbo.Trip t    ON t.TripID = b.TripID
WHERE r.RatingType = 'PassengerToDriver'
  AND t.DriverID = (SELECT DriverID FROM dbo.Trip WHERE TripID = @TripID)
ORDER BY r.RatingDate DESC;

-- 4.4 Trips that match my saved routes (pickup point + university + direction)
SELECT t.TripID, t.TripDate, t.DepartureTime, t.PricePerSeat, av.AvailableSeats,
       pp.Name AS PickupPoint, un.Name AS University, t.Direction
FROM dbo.SavedRoute sr
JOIN dbo.Trip t ON t.PointID = sr.PointID AND t.UniversityID = sr.UniversityID AND t.Direction = sr.Direction
JOIN dbo.vw_TripAvailability av ON av.TripID = t.TripID
JOIN dbo.PickupPoint pp ON pp.PointID = t.PointID
JOIN dbo.University un  ON un.UniversityID = t.UniversityID
WHERE sr.PassengerID = @PassengerID
  AND t.Status = 'Scheduled' AND t.TripDate >= CAST(GETDATE() AS DATE) AND av.AvailableSeats > 0
ORDER BY t.TripDate, t.DepartureTime;
GO

-- 4.5 My bookings: history and the cost of each trip
DECLARE @PassengerID INT = 16;
SELECT b.BookingID, t.TripDate, t.DepartureTime, t.Direction, t.Status AS TripStatus,
       b.Status AS BookingStatus, b.SeatsRequested,
       pp.Name AS PickupPoint,
       CONCAT(du.FirstName, N' ', du.LastName) AS DriverName,
       ISNULL(cs.Amount, b.SeatsRequested * t.PricePerSeat) AS Cost,
       cs.PaymentMethod, cs.PaymentStatus,
       rt.Score AS MyRatingOfDriver
FROM dbo.Booking b
JOIN dbo.Trip t         ON t.TripID = b.TripID
JOIN dbo.PickupPoint pp ON pp.PointID = b.PointID
JOIN dbo.Users du       ON du.UserID = t.DriverID
LEFT JOIN dbo.CostShare cs ON cs.BookingID = b.BookingID
LEFT JOIN dbo.Rating rt    ON rt.BookingID = b.BookingID AND rt.RatingType = 'PassengerToDriver'
WHERE b.PassengerID = @PassengerID
ORDER BY t.TripDate DESC, t.DepartureTime DESC;

-- 4.6 My summary: number of trips, money spent and the rating I got from drivers
SELECT ps.PassengerID, ps.TripsCount,
       ISNULL((SELECT SUM(cs.Amount)
               FROM dbo.Booking b JOIN dbo.CostShare cs ON cs.BookingID = b.BookingID
               WHERE b.PassengerID = ps.PassengerID AND b.Status = 'Completed'
                 AND cs.PaymentStatus = 'Paid'), 0) AS TotalSpent,
       (SELECT CAST(AVG(CAST(r.Score AS DECIMAL(4,2))) AS DECIMAL(3,2))
        FROM dbo.Rating r JOIN dbo.Booking b ON b.BookingID = r.BookingID
        WHERE b.PassengerID = ps.PassengerID AND r.RatingType = 'DriverToPassenger') AS MyRating
FROM dbo.vw_PassengerStats ps
WHERE ps.PassengerID = @PassengerID;

-- 4.7 My saved pickup points
SELECT sp.PointID, pp.Name AS PickupPoint, ar.Name AS Area, sp.SavedDate
FROM dbo.SavedPickupPoint sp
JOIN dbo.PickupPoint pp ON pp.PointID = sp.PointID
JOIN dbo.Area ar        ON ar.AreaID = pp.AreaID
WHERE sp.PassengerID = @PassengerID
ORDER BY sp.SavedDate DESC;

-- 4.8 My saved (favorite) routes
SELECT sr.SavedRouteID, pp.Name AS PickupPoint, ar.Name AS Area,
       un.Name AS University, sr.Direction, sr.SavedDate
FROM dbo.SavedRoute sr
JOIN dbo.PickupPoint pp ON pp.PointID = sr.PointID
JOIN dbo.Area ar        ON ar.AreaID = pp.AreaID
JOIN dbo.University un  ON un.UniversityID = sr.UniversityID
WHERE sr.PassengerID = @PassengerID
ORDER BY sr.SavedDate DESC;
GO

-- 4.9 Request a seat, then cancel the request   [TEST: rolled back]
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @PassengerID INT = 4, @TripID INT = 33, @PointID INT = 9, @Seats INT = 1;

-- request a seat (the status starts as Pending; the triggers check the rules)
INSERT INTO dbo.Booking (SeatsRequested, PassengerID, TripID, PointID)
VALUES (@Seats, @PassengerID, @TripID, @PointID);
DECLARE @BookingID INT = SCOPE_IDENTITY();

-- cancel it before the trip starts (the unpaid cost share is deleted and a paid one is refunded)
UPDATE b SET b.Status = 'Cancelled'
FROM dbo.Booking b JOIN dbo.Trip t ON t.TripID = b.TripID
WHERE b.BookingID = @BookingID AND b.PassengerID = @PassengerID
  AND b.Status IN ('Pending', 'Accepted') AND t.Status = 'Scheduled';

DELETE cs FROM dbo.CostShare cs JOIN dbo.Booking b ON b.BookingID = cs.BookingID
WHERE b.BookingID = @BookingID AND b.Status = 'Cancelled' AND cs.PaymentStatus = 'Pending';

UPDATE cs SET cs.PaymentStatus = 'Refunded'
FROM dbo.CostShare cs JOIN dbo.Booking b ON b.BookingID = cs.BookingID
WHERE b.BookingID = @BookingID AND b.Status = 'Cancelled' AND cs.PaymentStatus = 'Paid';

SELECT BookingID, Status FROM dbo.Booking WHERE BookingID = @BookingID;   -- Cancelled

ROLLBACK TRANSACTION;   -- remove this line in the app
GO

-- 4.10 Cancel an ACCEPTED booking (its unpaid cost share is deleted)   [TEST: rolled back]
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @PassengerID INT = 5, @BookingID INT = 99;

UPDATE b SET b.Status = 'Cancelled'
FROM dbo.Booking b JOIN dbo.Trip t ON t.TripID = b.TripID
WHERE b.BookingID = @BookingID AND b.PassengerID = @PassengerID
  AND b.Status IN ('Pending', 'Accepted') AND t.Status = 'Scheduled';

DELETE cs FROM dbo.CostShare cs JOIN dbo.Booking b ON b.BookingID = cs.BookingID
WHERE b.BookingID = @BookingID AND b.Status = 'Cancelled' AND cs.PaymentStatus = 'Pending';

SELECT b.BookingID, b.Status, (SELECT COUNT(*) FROM dbo.CostShare WHERE BookingID = b.BookingID) AS CostShareRows
FROM dbo.Booking b WHERE b.BookingID = @BookingID;

ROLLBACK TRANSACTION;   -- remove this line in the app
GO

-- 4.11 Rate the driver, report a driver, save / remove favorites   [TEST: rolled back]
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @PassengerID INT = 16, @BookingID INT = 4;

-- rate the driver (only my own Completed booking, only once)
INSERT INTO dbo.Rating (Score, Comment, RatingType, BookingID)
SELECT 5, N'Safe driving and friendly', 'PassengerToDriver', b.BookingID
FROM dbo.Booking b
WHERE b.BookingID = @BookingID AND b.PassengerID = @PassengerID AND b.Status = 'Completed'
  AND NOT EXISTS (SELECT 1 FROM dbo.Rating r WHERE r.BookingID = b.BookingID AND r.RatingType = 'PassengerToDriver');

-- report the driver of that trip
INSERT INTO dbo.Complaint (Type, Description, ReporterID, ReportedUserID, TripID, BookingID)
SELECT N'Unsafe Driving', N'The driver drove too fast.', @PassengerID, t.DriverID, t.TripID, b.BookingID
FROM dbo.Booking b JOIN dbo.Trip t ON t.TripID = b.TripID
WHERE b.BookingID = @BookingID AND b.PassengerID = @PassengerID;

-- save a pickup point (only once) and then remove it
INSERT INTO dbo.SavedPickupPoint (PassengerID, PointID)
SELECT @PassengerID, 1
WHERE NOT EXISTS (SELECT 1 FROM dbo.SavedPickupPoint WHERE PassengerID = @PassengerID AND PointID = 1);
DELETE FROM dbo.SavedPickupPoint WHERE PassengerID = @PassengerID AND PointID = 1;

-- save a favorite route (pickup point + university + direction) and then remove it
INSERT INTO dbo.SavedRoute (PassengerID, PointID, UniversityID, Direction)
SELECT @PassengerID, 8, 4, N'To Campus'
WHERE NOT EXISTS (SELECT 1 FROM dbo.SavedRoute
                  WHERE PassengerID = @PassengerID AND PointID = 8 AND UniversityID = 4 AND Direction = N'To Campus');
DELETE FROM dbo.SavedRoute
WHERE PassengerID = @PassengerID AND PointID = 8 AND UniversityID = 4 AND Direction = N'To Campus';
-- (the app usually deletes by the route id: WHERE SavedRouteID = @SavedRouteID AND PassengerID = @PassengerID)

SELECT (SELECT COUNT(*) FROM dbo.Rating WHERE BookingID = @BookingID) AS RatingsOnBooking,
       (SELECT COUNT(*) FROM dbo.Complaint)                          AS ComplaintsNow;   -- 15

ROLLBACK TRANSACTION;   -- remove this line in the app
GO

-- 4.12 Pay the cost share of an ACCEPTED booking (the passenger chooses Cash / Card / Wallet)   [TEST: rolled back]
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @PassengerID INT = 5, @BookingID INT = 99, @PaymentMethod NVARCHAR(20) = N'Card';

UPDATE cs
SET cs.PaymentMethod = @PaymentMethod, cs.PaymentStatus = 'Paid', cs.PaymentDate = SYSDATETIME()
FROM dbo.CostShare cs JOIN dbo.Booking b ON b.BookingID = cs.BookingID
WHERE cs.BookingID = @BookingID AND b.PassengerID = @PassengerID
  AND b.Status = 'Accepted' AND cs.PaymentStatus = 'Pending';

SELECT BookingID, Amount, PaymentMethod, PaymentStatus FROM dbo.CostShare WHERE BookingID = @BookingID;

ROLLBACK TRANSACTION;   -- remove this line in the app
GO

/* ===== 5. REPORTS =====
   5A. Managerial reports for the admin (the whole application) */
-- 5.1 Overall system summary (one row with the main numbers)
SELECT
  (SELECT COUNT(*) FROM dbo.Users)                                              AS TotalUsers,
  (SELECT COUNT(*) FROM dbo.Users WHERE Verified = 1)                           AS VerifiedUsers,
  (SELECT COUNT(*) FROM dbo.Driver WHERE LicenseStatus = 'Approved')            AS ApprovedDrivers,
  (SELECT COUNT(*) FROM dbo.Passenger)                                          AS Passengers,
  (SELECT COUNT(*) FROM dbo.Trip)                                               AS TotalTrips,
  (SELECT COUNT(*) FROM dbo.Trip WHERE Status = 'Completed')                    AS CompletedTrips,
  (SELECT COUNT(*) FROM dbo.Booking)                                            AS TotalBookings,
  (SELECT ISNULL(SUM(Amount), 0) FROM dbo.CostShare WHERE PaymentStatus = 'Paid') AS TotalMoneyPaid,
  (SELECT COUNT(*) FROM dbo.Complaint WHERE Status IN ('Open', 'Under Review')) AS OpenComplaints,
  (SELECT CAST(AVG(CAST(Score AS DECIMAL(4,2))) AS DECIMAL(3,2))
   FROM dbo.Rating WHERE RatingType = 'PassengerToDriver')                      AS AverageDriverRating;

-- 5.2 Trips by status
SELECT Status, COUNT(*) AS Trips,
       CAST(100.0 * COUNT(*) / (SELECT COUNT(*) FROM dbo.Trip) AS DECIMAL(5,2)) AS Percentage
FROM dbo.Trip
GROUP BY Status
ORDER BY Trips DESC;

-- 5.3 Trips for each month (by status)
SELECT YEAR(TripDate) AS [Year], MONTH(TripDate) AS [Month], COUNT(*) AS Trips,
       SUM(CASE WHEN Status = 'Completed' THEN 1 ELSE 0 END) AS Completed,
       SUM(CASE WHEN Status = 'Cancelled' THEN 1 ELSE 0 END) AS Cancelled,
       SUM(CASE WHEN Status IN ('Scheduled', 'In Progress') THEN 1 ELSE 0 END) AS Upcoming
FROM dbo.Trip
GROUP BY YEAR(TripDate), MONTH(TripDate)
ORDER BY [Year], [Month];

-- 5.4 Busiest areas (trips, bookings and seats really used)
SELECT ar.Name AS Area, ar.City,
       COUNT(DISTINCT t.TripID) AS Trips,
       COUNT(b.BookingID)       AS Bookings,
       ISNULL(SUM(CASE WHEN b.Status = 'Completed' THEN b.SeatsRequested END), 0) AS SeatsUsed
FROM dbo.Area ar
JOIN dbo.PickupPoint pp ON pp.AreaID = ar.AreaID
JOIN dbo.Trip t         ON t.PointID = pp.PointID
LEFT JOIN dbo.Booking b ON b.TripID = t.TripID
GROUP BY ar.AreaID, ar.Name, ar.City
ORDER BY Trips DESC, Bookings DESC;

-- 5.5 Most popular routes (pickup point + university + direction)
SELECT TOP (10) pp.Name AS PickupPoint, un.Name AS University, t.Direction,
       COUNT(DISTINCT t.TripID) AS Trips, COUNT(b.BookingID) AS Bookings
FROM dbo.Trip t
JOIN dbo.PickupPoint pp ON pp.PointID = t.PointID
JOIN dbo.University un  ON un.UniversityID = t.UniversityID
LEFT JOIN dbo.Booking b ON b.TripID = t.TripID AND b.Status IN ('Accepted', 'Completed')
GROUP BY pp.Name, un.Name, t.Direction
ORDER BY Bookings DESC, Trips DESC;

-- 5.6 Busiest days of the week and hours of the day
SELECT CHOOSE(DATEDIFF(DAY, '2000-01-01', TripDate) % 7 + 1,
              'Saturday', 'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday') AS DayName,
       COUNT(*) AS Trips
FROM dbo.Trip
GROUP BY CHOOSE(DATEDIFF(DAY, '2000-01-01', TripDate) % 7 + 1,
                'Saturday', 'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday')
ORDER BY Trips DESC;

SELECT DATEPART(HOUR, DepartureTime) AS HourOfDay, Direction, COUNT(*) AS Trips
FROM dbo.Trip
GROUP BY DATEPART(HOUR, DepartureTime), Direction
ORDER BY HourOfDay, Direction;

-- 5.7 Most active passengers (completed trips and money spent)
SELECT TOP (10) ps.PassengerID, CONCAT(u.FirstName, N' ', u.LastName) AS Passenger,
       un.Name AS University, ps.TripsCount,
       ISNULL((SELECT SUM(cs.Amount)
               FROM dbo.Booking b JOIN dbo.CostShare cs ON cs.BookingID = b.BookingID
               WHERE b.PassengerID = ps.PassengerID AND b.Status = 'Completed'
                 AND cs.PaymentStatus = 'Paid'), 0) AS MoneySpent
FROM dbo.vw_PassengerStats ps
JOIN dbo.Users u       ON u.UserID = ps.PassengerID
JOIN dbo.University un ON un.UniversityID = u.UniversityID
ORDER BY ps.TripsCount DESC, MoneySpent DESC;

-- 5.8 Most active drivers (completed trips, earnings and rating)
SELECT TOP (10) ds.DriverID, CONCAT(u.FirstName, N' ', u.LastName) AS Driver,
       (SELECT COUNT(*) FROM dbo.Trip t WHERE t.DriverID = ds.DriverID AND t.Status = 'Completed') AS CompletedTrips,
       ds.TotalMoney, ds.DriverRating, ds.RatingsCount
FROM dbo.vw_DriverStats ds
JOIN dbo.Users u ON u.UserID = ds.DriverID
ORDER BY CompletedTrips DESC, ds.TotalMoney DESC;

-- 5.9 Best rated drivers (at least 3 ratings)
SELECT TOP (10) ds.DriverID, CONCAT(u.FirstName, N' ', u.LastName) AS Driver,
       ds.DriverRating, ds.RatingsCount
FROM dbo.vw_DriverStats ds
JOIN dbo.Users u ON u.UserID = ds.DriverID
WHERE ds.RatingsCount >= 3
ORDER BY ds.DriverRating DESC, ds.RatingsCount DESC;

-- 5.10 Seat occupancy of the completed trips for each driver (used seats / offered seats)
SELECT t.DriverID, CONCAT(u.FirstName, N' ', u.LastName) AS Driver,
       COUNT(*) AS CompletedTrips,
       SUM(t.TotalSeats) AS SeatsOffered,
       SUM(ISNULL(x.SeatsUsed, 0)) AS SeatsUsed,
       CAST(100.0 * SUM(ISNULL(x.SeatsUsed, 0)) / NULLIF(SUM(t.TotalSeats), 0) AS DECIMAL(5,2)) AS OccupancyPercent
FROM dbo.Trip t
JOIN dbo.Users u ON u.UserID = t.DriverID
OUTER APPLY (SELECT SUM(b.SeatsRequested) AS SeatsUsed
             FROM dbo.Booking b WHERE b.TripID = t.TripID AND b.Status = 'Completed') x
WHERE t.Status = 'Completed'
GROUP BY t.DriverID, u.FirstName, u.LastName
ORDER BY OccupancyPercent DESC;

-- 5.11 Money: paid for each month and for each payment method
SELECT YEAR(PaymentDate) AS [Year], MONTH(PaymentDate) AS [Month],
       COUNT(*) AS Payments, SUM(Amount) AS TotalPaid
FROM dbo.CostShare
WHERE PaymentStatus = 'Paid'
GROUP BY YEAR(PaymentDate), MONTH(PaymentDate)
ORDER BY [Year], [Month];

SELECT PaymentMethod, PaymentStatus, COUNT(*) AS Payments, SUM(Amount) AS Total
FROM dbo.CostShare
GROUP BY PaymentMethod, PaymentStatus
ORDER BY PaymentMethod, PaymentStatus;

-- 5.12 Booking status for each month (and the cancel / reject percentage)
SELECT YEAR(RequestDate) AS [Year], MONTH(RequestDate) AS [Month], COUNT(*) AS Requests,
       SUM(CASE WHEN Status = 'Completed' THEN 1 ELSE 0 END) AS Completed,
       SUM(CASE WHEN Status = 'Accepted'  THEN 1 ELSE 0 END) AS Accepted,
       SUM(CASE WHEN Status = 'Pending'   THEN 1 ELSE 0 END) AS Pending,
       SUM(CASE WHEN Status = 'Rejected'  THEN 1 ELSE 0 END) AS Rejected,
       SUM(CASE WHEN Status = 'Cancelled' THEN 1 ELSE 0 END) AS Cancelled,
       CAST(100.0 * SUM(CASE WHEN Status IN ('Cancelled', 'Rejected') THEN 1 ELSE 0 END)
            / COUNT(*) AS DECIMAL(5,2)) AS CancelOrRejectPercent
FROM dbo.Booking
GROUP BY YEAR(RequestDate), MONTH(RequestDate)
ORDER BY [Year], [Month];

-- 5.13 Users in each university (and how many are drivers / passengers)

WITH UserRoleFlags AS
(
    SELECT
        u.UserID,
        u.UniversityID,
        u.Verified,
        CASE WHEN d.UserID IS NOT NULL THEN 1 ELSE 0 END AS IsDriver,
        CASE WHEN p.UserID IS NOT NULL THEN 1 ELSE 0 END AS IsPassenger
    FROM dbo.Users u
    LEFT JOIN dbo.Driver d
        ON d.UserID = u.UserID
    LEFT JOIN dbo.Passenger p
        ON p.UserID = u.UserID
)
SELECT
    un.Name AS University,
    COUNT(urf.UserID) AS Users,
    SUM(CASE WHEN urf.Verified = 1 THEN 1 ELSE 0 END) AS Verified,
    SUM(COALESCE(urf.IsDriver, 0)) AS Drivers,
    SUM(COALESCE(urf.IsPassenger, 0)) AS Passengers
FROM dbo.University un
LEFT JOIN UserRoleFlags urf
    ON urf.UniversityID = un.UniversityID
GROUP BY un.UniversityID, un.Name
ORDER BY Users DESC;

-- 5.14 Complaints by type and status, and the average time to resolve them
SELECT Type, COUNT(*) AS Complaints,
       SUM(CASE WHEN Status = 'Open'         THEN 1 ELSE 0 END) AS [Open],
       SUM(CASE WHEN Status = 'Under Review' THEN 1 ELSE 0 END) AS UnderReview,
       SUM(CASE WHEN Status = 'Resolved'     THEN 1 ELSE 0 END) AS Resolved,
       SUM(CASE WHEN Status = 'Rejected'     THEN 1 ELSE 0 END) AS Rejected,
       AVG(CASE WHEN ResolutionDate IS NOT NULL
                THEN DATEDIFF(HOUR, SubmissionDate, ResolutionDate) END) AS AvgResolutionHours
FROM dbo.Complaint
GROUP BY Type
ORDER BY Complaints DESC;

-- 5.15 Users with the most complaints against them (they may need a suspension)
SELECT TOP (10) u.UserID, CONCAT(u.FirstName, N' ', u.LastName) AS ReportedUser, u.AccountState,
       COUNT(*) AS ComplaintsAgainst,
       SUM(CASE WHEN c.Status = 'Resolved' THEN 1 ELSE 0 END) AS ResolvedAgainstThem
FROM dbo.Complaint c
JOIN dbo.Users u ON u.UserID = c.ReportedUserID
GROUP BY u.UserID, u.FirstName, u.LastName, u.AccountState
ORDER BY ComplaintsAgainst DESC, ResolvedAgainstThem DESC;

-- 5.16 Admin workload: complaints handled and users verified by each admin
SELECT a.UserID AS AdminID, CONCAT(u.FirstName, N' ', u.LastName) AS AdminName, a.AdminRole,
       (SELECT COUNT(*) FROM dbo.Complaint c WHERE c.ResolvedByAdminID = a.UserID) AS ComplaintsHandled,
       (SELECT COUNT(*) FROM dbo.Users x WHERE x.VerifiedByAdminID = a.UserID)    AS UsersVerified,
       (SELECT COUNT(*) FROM dbo.Driver d WHERE d.LicenseApprovedByAdminID = a.UserID) AS LicensesApproved
FROM dbo.Admin a
JOIN dbo.Users u ON u.UserID = a.UserID
ORDER BY ComplaintsHandled DESC;
GO

/* ===== 5B. Detailed reports for specific parts of the database ===== */
-- 5.17 One driver in detail: summary + trips for each month
DECLARE @DriverID INT = 14;
SELECT ds.DriverID, CONCAT(u.FirstName, N' ', u.LastName) AS Driver, d.LicenseStatus, d.LicenseEndDate,
       ds.DriverRating, ds.RatingsCount, ds.TotalMoney,
       (SELECT COUNT(*) FROM dbo.Trip t WHERE t.DriverID = ds.DriverID)                       AS TotalTrips,
       (SELECT COUNT(*) FROM dbo.Trip t WHERE t.DriverID = ds.DriverID AND t.Status = 'Completed') AS CompletedTrips,
       (SELECT COUNT(*) FROM dbo.Trip t WHERE t.DriverID = ds.DriverID AND t.Status = 'Cancelled') AS CancelledTrips,
       (SELECT COUNT(*) FROM dbo.Complaint c WHERE c.ReportedUserID = ds.DriverID)             AS ComplaintsAgainst
FROM dbo.vw_DriverStats ds
JOIN dbo.Driver d ON d.UserID = ds.DriverID
JOIN dbo.Users u  ON u.UserID = ds.DriverID
WHERE ds.DriverID = @DriverID;

SELECT YEAR(t.TripDate) AS [Year], MONTH(t.TripDate) AS [Month], COUNT(*) AS Trips,
       ISNULL(SUM(x.SeatsUsed), 0) AS SeatsUsed
FROM dbo.Trip t
OUTER APPLY (SELECT SUM(b.SeatsRequested) AS SeatsUsed
             FROM dbo.Booking b WHERE b.TripID = t.TripID AND b.Status = 'Completed') x
WHERE t.DriverID = @DriverID
GROUP BY YEAR(t.TripDate), MONTH(t.TripDate)
ORDER BY [Year], [Month];

-- 5.18 One passenger in detail: all the bookings by status + money spent
DECLARE @PassengerID INT = 16;
SELECT b.Status, COUNT(*) AS Bookings, SUM(b.SeatsRequested) AS Seats,
       ISNULL(SUM(cs.Amount), 0) AS Amount
FROM dbo.Booking b
LEFT JOIN dbo.CostShare cs ON cs.BookingID = b.BookingID
WHERE b.PassengerID = @PassengerID
GROUP BY b.Status
ORDER BY Bookings DESC;

-- 5.19 One area in detail: its pickup points with their trips and bookings
DECLARE @AreaID INT = 1;
SELECT pp.PointID, pp.Name AS PickupPoint,
       COUNT(DISTINCT t.TripID) AS Trips, COUNT(b.BookingID) AS Bookings,
       (SELECT COUNT(*) FROM dbo.SavedPickupPoint sp WHERE sp.PointID = pp.PointID) AS SavedByPassengers
FROM dbo.PickupPoint pp
LEFT JOIN dbo.Trip t    ON t.PointID = pp.PointID
LEFT JOIN dbo.Booking b ON b.TripID = t.TripID
WHERE pp.AreaID = @AreaID
GROUP BY pp.PointID, pp.Name
ORDER BY Trips DESC;

-- 5.20 One university in detail: users, trips to / from it, and money
DECLARE @UniversityID INT = 1;
SELECT un.Name AS University,
       (SELECT COUNT(*) FROM dbo.Users u WHERE u.UniversityID = un.UniversityID)  AS Users,
       (SELECT COUNT(*) FROM dbo.Trip t  WHERE t.UniversityID = un.UniversityID)  AS Trips,
       (SELECT COUNT(*) FROM dbo.Trip t  WHERE t.UniversityID = un.UniversityID AND t.Direction = 'To Campus')   AS TripsToCampus,
       (SELECT COUNT(*) FROM dbo.Trip t  WHERE t.UniversityID = un.UniversityID AND t.Direction = 'From Campus') AS TripsFromCampus,
       (SELECT ISNULL(SUM(cs.Amount), 0)
        FROM dbo.CostShare cs JOIN dbo.Booking b ON b.BookingID = cs.BookingID
        JOIN dbo.Trip t ON t.TripID = b.TripID
        WHERE t.UniversityID = un.UniversityID AND cs.PaymentStatus = 'Paid')    AS MoneyPaid
FROM dbo.University un
WHERE un.UniversityID = @UniversityID;

-- 5.21 One date range: trips and money (for any period the admin chooses)
DECLARE @FromDate DATE = '2026-10-01', @ToDate DATE = '2026-12-31';
SELECT COUNT(*) AS Trips,
       SUM(CASE WHEN Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedTrips,
       (SELECT ISNULL(SUM(cs.Amount), 0)
        FROM dbo.CostShare cs JOIN dbo.Booking b ON b.BookingID = cs.BookingID
        JOIN dbo.Trip t2 ON t2.TripID = b.TripID
        WHERE cs.PaymentStatus = 'Paid' AND t2.TripDate BETWEEN @FromDate AND @ToDate) AS MoneyPaid
FROM dbo.Trip
WHERE TripDate BETWEEN @FromDate AND @ToDate;
GO