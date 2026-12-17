IF DB_ID(N'UniRideDB') IS NULL
    CREATE DATABASE UniRideDB;
GO
USE UniRideDB;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* Part 1: University
   Part 3: Area and PickupPoint */

CREATE TABLE dbo.University (
    UniversityID INT IDENTITY(1,1) NOT NULL,
    Name         NVARCHAR(100) NOT NULL,
    City         NVARCHAR(50)  NOT NULL,
    EmailType    NVARCHAR(50)  NOT NULL,
    CONSTRAINT PK_University PRIMARY KEY (UniversityID)
);
GO

CREATE TABLE dbo.Area ( -- Part 3
    AreaID INT IDENTITY(1,1) NOT NULL,
    Name   NVARCHAR(100) NOT NULL,
    City   NVARCHAR(50)  NOT NULL,
    CONSTRAINT PK_Area PRIMARY KEY (AreaID)
);
GO

CREATE TABLE dbo.PickupPoint ( -- Part 3
    PointID     INT IDENTITY(1,1) NOT NULL,
    Name        NVARCHAR(100) NOT NULL,
    Description NVARCHAR(255) NULL,
    Latitude    DECIMAL(9,6)  NULL,
    Longitude   DECIMAL(9,6)  NULL,
    AreaID      INT           NOT NULL,
    CONSTRAINT PK_PickupPoint PRIMARY KEY (PointID),
    CONSTRAINT FK_PickupPoint_Area FOREIGN KEY (AreaID) REFERENCES dbo.Area(AreaID),
    CONSTRAINT CK_PickupPoint_Lat CHECK (Latitude  BETWEEN -90  AND 90),
    CONSTRAINT CK_PickupPoint_Lng CHECK (Longitude BETWEEN -180 AND 180),

    CONSTRAINT CK_PickupPoint_Coords CHECK (
        (Latitude IS NULL AND Longitude IS NULL) OR
        (Latitude IS NOT NULL AND Longitude IS NOT NULL))
);
GO

/* Part 1: Users and user types */

CREATE TABLE dbo.Users (
    UserID            INT IDENTITY(1,1) NOT NULL,
    FirstName         NVARCHAR(50)  NOT NULL,
    LastName          NVARCHAR(50)  NOT NULL,
    Email             NVARCHAR(100) NOT NULL,
    PasswordHash      NVARCHAR(255) NOT NULL,
    Phone             NVARCHAR(20)  NULL,
    Gender            NVARCHAR(10)  NULL,
    StudentID         NVARCHAR(20)  NOT NULL,
    Verified          BIT           NOT NULL CONSTRAINT DF_Users_Verified DEFAULT (0),
    AccountState      NVARCHAR(20)  NOT NULL CONSTRAINT DF_Users_State DEFAULT ('Active'),
    JoinDate          DATE          NOT NULL CONSTRAINT DF_Users_JoinDate DEFAULT (CAST(GETDATE() AS DATE)),
    Photo             NVARCHAR(255) NULL,
    UniversityID      INT           NOT NULL,
    VerifiedByAdminID INT           NULL,
    VerificationDate  DATE          NULL,
    CONSTRAINT PK_Users PRIMARY KEY (UserID),
    CONSTRAINT UQ_Users_Email     UNIQUE (Email),
    CONSTRAINT UQ_Users_Univ_StudentID UNIQUE (UniversityID, StudentID),
    CONSTRAINT FK_Users_University FOREIGN KEY (UniversityID) REFERENCES dbo.University(UniversityID),
    CONSTRAINT CK_Users_Gender CHECK (Gender IN ('Male','Female')),
    CONSTRAINT CK_Users_State  CHECK (AccountState IN ('Active','Suspended','Banned')),

    CONSTRAINT CK_Users_Verification CHECK (
        (Verified = 0 AND VerifiedByAdminID IS NULL     AND VerificationDate IS NULL) OR
        (Verified = 1 AND VerifiedByAdminID IS NOT NULL AND VerificationDate IS NOT NULL))
);
GO

CREATE TABLE dbo.Admin (
    UserID         INT NOT NULL,
    AdminRole      NVARCHAR(50) NOT NULL,
    StartDate      DATE NOT NULL CONSTRAINT DF_Admin_StartDate DEFAULT (CAST(GETDATE() AS DATE)),
    AddedByAdminID INT NULL,
    CONSTRAINT PK_Admin PRIMARY KEY (UserID),
    CONSTRAINT FK_Admin_Users FOREIGN KEY (UserID) REFERENCES dbo.Users(UserID) ON DELETE CASCADE,
    CONSTRAINT FK_Admin_AddedBy FOREIGN KEY (AddedByAdminID) REFERENCES dbo.Admin(UserID)
);
GO

CREATE TABLE dbo.Passenger (
    UserID         INT NOT NULL,
    EmergencyPhone NVARCHAR(20) NULL,
    CONSTRAINT PK_Passenger PRIMARY KEY (UserID),
    CONSTRAINT FK_Passenger_Users FOREIGN KEY (UserID) REFERENCES dbo.Users(UserID) ON DELETE CASCADE
);
GO

CREATE TABLE dbo.Driver (
    UserID                   INT NOT NULL,
    LicenseNo                NVARCHAR(30) NOT NULL,
    LicenseEndDate           DATE NOT NULL,
    LicenseStatus            NVARCHAR(20) NOT NULL CONSTRAINT DF_Driver_LicStatus DEFAULT ('Pending'),
    LicenseApprovedByAdminID INT  NULL,
    ApprovalDate             DATE NULL,
    CONSTRAINT PK_Driver PRIMARY KEY (UserID),
    CONSTRAINT UQ_Driver_LicenseNo UNIQUE (LicenseNo),
    CONSTRAINT FK_Driver_Users FOREIGN KEY (UserID) REFERENCES dbo.Users(UserID) ON DELETE CASCADE,
    CONSTRAINT FK_Driver_ApprovedBy FOREIGN KEY (LicenseApprovedByAdminID) REFERENCES dbo.Admin(UserID),
    CONSTRAINT CK_Driver_LicStatus CHECK (LicenseStatus IN ('Pending','Approved','Expired')),
    CONSTRAINT CK_Driver_Approval CHECK (
        (LicenseApprovedByAdminID IS NULL AND ApprovalDate IS NULL) OR
        (LicenseApprovedByAdminID IS NOT NULL AND ApprovalDate IS NOT NULL)),

    CONSTRAINT CK_Driver_ApprovedHasAdmin CHECK (
        LicenseStatus <> 'Approved' OR LicenseApprovedByAdminID IS NOT NULL)
);
GO

ALTER TABLE dbo.Users
    ADD CONSTRAINT FK_Users_VerifiedBy FOREIGN KEY (VerifiedByAdminID) REFERENCES dbo.Admin(UserID);
GO

/* Part 2: Trips and vehicles */

CREATE TABLE dbo.RecurringSchedule (
    ScheduleID INT IDENTITY(1,1) NOT NULL,
    StartDate  DATE NOT NULL,
    EndDate    DATE NOT NULL,
    CONSTRAINT PK_RecurringSchedule PRIMARY KEY (ScheduleID),
    CONSTRAINT CK_RecurringSchedule_Dates CHECK (EndDate >= StartDate)
);
GO

CREATE TABLE dbo.ScheduleDay (
    ScheduleID INT NOT NULL,
    DayOfWeek  NVARCHAR(10) NOT NULL,
    CONSTRAINT PK_ScheduleDay PRIMARY KEY (ScheduleID, DayOfWeek),
    CONSTRAINT FK_ScheduleDay_Schedule FOREIGN KEY (ScheduleID)
        REFERENCES dbo.RecurringSchedule(ScheduleID) ON DELETE CASCADE,
    CONSTRAINT CK_ScheduleDay_Day CHECK (DayOfWeek IN
        ('Saturday','Sunday','Monday','Tuesday','Wednesday','Thursday','Friday'))
);
GO

CREATE TABLE dbo.Vehicle (
    VehicleID    INT IDENTITY(1,1) NOT NULL,
    PlateNumber  NVARCHAR(15) NOT NULL,
    Brand        NVARCHAR(50) NOT NULL,
    Model        NVARCHAR(50) NOT NULL,
    Color        NVARCHAR(30) NULL,
    [Year]       INT NULL,
    SeatCapacity INT NOT NULL,
    DriverID     INT NOT NULL,
    CONSTRAINT PK_Vehicle PRIMARY KEY (VehicleID),
    CONSTRAINT UQ_Vehicle_Plate UNIQUE (PlateNumber),
    CONSTRAINT UQ_Vehicle_VehicleDriver UNIQUE (VehicleID, DriverID),
    CONSTRAINT FK_Vehicle_Driver FOREIGN KEY (DriverID) REFERENCES dbo.Driver(UserID),
    CONSTRAINT CK_Vehicle_Seats CHECK (SeatCapacity >= 2),
    CONSTRAINT CK_Vehicle_Year  CHECK ([Year] BETWEEN 1980 AND 2100)
);
GO

CREATE TABLE dbo.Trip (
    TripID        INT IDENTITY(1,1) NOT NULL,
    TripDate      DATE NOT NULL,
    DepartureTime TIME NOT NULL,
    TotalSeats    INT NOT NULL,
    PricePerSeat  DECIMAL(8,2) NOT NULL,
    Status        NVARCHAR(20) NOT NULL CONSTRAINT DF_Trip_Status DEFAULT ('Scheduled'),
    Notes         NVARCHAR(255) NULL,
    Direction     NVARCHAR(20) NOT NULL,
    DriverID      INT NOT NULL,
    VehicleID     INT NOT NULL,
    ScheduleID    INT NULL,
    UniversityID  INT NOT NULL,
    PointID       INT NOT NULL,
    CONSTRAINT PK_Trip PRIMARY KEY (TripID),
    CONSTRAINT FK_Trip_Driver  FOREIGN KEY (DriverID) REFERENCES dbo.Driver(UserID),

    CONSTRAINT FK_Trip_VehicleDriver FOREIGN KEY (VehicleID, DriverID)
        REFERENCES dbo.Vehicle(VehicleID, DriverID),
    CONSTRAINT FK_Trip_Schedule   FOREIGN KEY (ScheduleID)   REFERENCES dbo.RecurringSchedule(ScheduleID),
    CONSTRAINT FK_Trip_University FOREIGN KEY (UniversityID) REFERENCES dbo.University(UniversityID),
    CONSTRAINT FK_Trip_Point      FOREIGN KEY (PointID)      REFERENCES dbo.PickupPoint(PointID),
    CONSTRAINT CK_Trip_Seats     CHECK (TotalSeats > 0),
    CONSTRAINT CK_Trip_Price     CHECK (PricePerSeat >= 0),
    CONSTRAINT CK_Trip_Status    CHECK (Status IN ('Scheduled','In Progress','Completed','Cancelled')),
    CONSTRAINT CK_Trip_Direction CHECK (Direction IN ('To Campus','From Campus'))
);
GO

/* Part 3: Pickup points and booking */

CREATE TABLE dbo.SavedPickupPoint (
    PassengerID INT NOT NULL,
    PointID     INT NOT NULL,
    SavedDate   DATE NOT NULL CONSTRAINT DF_Saved_Date DEFAULT (CAST(GETDATE() AS DATE)),
    CONSTRAINT PK_SavedPickupPoint PRIMARY KEY (PassengerID, PointID),
    CONSTRAINT FK_Saved_Passenger FOREIGN KEY (PassengerID) REFERENCES dbo.Passenger(UserID) ON DELETE CASCADE,
    CONSTRAINT FK_Saved_Point     FOREIGN KEY (PointID)     REFERENCES dbo.PickupPoint(PointID)
);
GO

CREATE TABLE dbo.SavedRoute ( -- Stores a passenger's favorite route details
    SavedRouteID INT IDENTITY(1,1) NOT NULL,
    PassengerID  INT NOT NULL,
    PointID      INT NOT NULL,
    UniversityID INT NOT NULL,
    Direction    NVARCHAR(20) NOT NULL,
    SavedDate    DATE NOT NULL CONSTRAINT DF_SavedRoute_Date DEFAULT (CAST(GETDATE() AS DATE)),
    CONSTRAINT PK_SavedRoute PRIMARY KEY (SavedRouteID),
    CONSTRAINT UQ_SavedRoute UNIQUE (PassengerID, PointID, UniversityID, Direction),
    CONSTRAINT FK_SavedRoute_Passenger  FOREIGN KEY (PassengerID)  REFERENCES dbo.Passenger(UserID) ON DELETE CASCADE,
    CONSTRAINT FK_SavedRoute_Point      FOREIGN KEY (PointID)      REFERENCES dbo.PickupPoint(PointID),
    CONSTRAINT FK_SavedRoute_University FOREIGN KEY (UniversityID) REFERENCES dbo.University(UniversityID),
    CONSTRAINT CK_SavedRoute_Direction  CHECK (Direction IN ('To Campus','From Campus'))
);
GO

CREATE TABLE dbo.Booking (
    BookingID      INT IDENTITY(1,1) NOT NULL,
    SeatsRequested INT NOT NULL,
    Status         NVARCHAR(20)  NOT NULL CONSTRAINT DF_Booking_Status DEFAULT ('Pending'),
    RequestDate    DATETIME2     NOT NULL CONSTRAINT DF_Booking_ReqDate DEFAULT (SYSDATETIME()),
    ResponseDate   DATETIME2     NULL,
    PassengerID    INT NOT NULL,
    TripID         INT NOT NULL,
    PointID        INT NOT NULL,
    CONSTRAINT PK_Booking PRIMARY KEY (BookingID),
    CONSTRAINT FK_Booking_Passenger FOREIGN KEY (PassengerID) REFERENCES dbo.Passenger(UserID),
    CONSTRAINT FK_Booking_Trip      FOREIGN KEY (TripID)      REFERENCES dbo.Trip(TripID),
    CONSTRAINT FK_Booking_Point     FOREIGN KEY (PointID)     REFERENCES dbo.PickupPoint(PointID),
    CONSTRAINT CK_Booking_Seats  CHECK (SeatsRequested > 0),
    CONSTRAINT CK_Booking_Status CHECK (Status IN ('Pending','Accepted','Rejected','Cancelled','Completed')),
    CONSTRAINT CK_Booking_Dates  CHECK (ResponseDate IS NULL OR ResponseDate >= RequestDate)
);
GO

CREATE UNIQUE INDEX UX_Booking_Passenger_Trip
ON dbo.Booking (PassengerID, TripID)
WHERE Status IN ('Pending','Accepted','Completed');
GO

CREATE TABLE dbo.CostShare (
    PaymentID     INT IDENTITY(1,1) NOT NULL,
    Amount        DECIMAL(8,2) NOT NULL,
    PaymentMethod NVARCHAR(20) NOT NULL,
    PaymentStatus NVARCHAR(20) NOT NULL CONSTRAINT DF_CostShare_Status DEFAULT ('Pending'),
    PaymentDate   DATETIME2 NULL,
    BookingID     INT NOT NULL,
    CONSTRAINT PK_CostShare PRIMARY KEY (PaymentID),
    CONSTRAINT UQ_CostShare_Booking UNIQUE (BookingID),
    CONSTRAINT FK_CostShare_Booking FOREIGN KEY (BookingID) REFERENCES dbo.Booking(BookingID),
    CONSTRAINT CK_CostShare_Amount CHECK (Amount >= 0),
    CONSTRAINT CK_CostShare_Method CHECK (PaymentMethod IN ('Cash','Card','Wallet')),
    CONSTRAINT CK_CostShare_Status CHECK (PaymentStatus IN ('Pending','Paid','Refunded')),

    CONSTRAINT CK_CostShare_PaidDate CHECK (PaymentStatus <> 'Paid' OR PaymentDate IS NOT NULL)
);
GO

/* Part 4: Ratings and complaints */

CREATE TABLE dbo.Rating (
    RatingID   INT IDENTITY(1,1) NOT NULL,
    Score      INT NOT NULL,
    Comment    NVARCHAR(500) NULL,
    RatingDate DATETIME2 NOT NULL CONSTRAINT DF_Rating_Date DEFAULT (SYSDATETIME()),
    RatingType NVARCHAR(20) NOT NULL,
    BookingID  INT NOT NULL,
    CONSTRAINT PK_Rating PRIMARY KEY (RatingID),
    CONSTRAINT UQ_Rating_BookingType UNIQUE (BookingID, RatingType),
    CONSTRAINT FK_Rating_Booking FOREIGN KEY (BookingID) REFERENCES dbo.Booking(BookingID),
    CONSTRAINT CK_Rating_Score CHECK (Score BETWEEN 1 AND 5),
    CONSTRAINT CK_Rating_Type  CHECK (RatingType IN ('PassengerToDriver','DriverToPassenger'))
);
GO

CREATE TABLE dbo.Complaint (
    ComplaintID       INT IDENTITY(1,1) NOT NULL,
    Type              NVARCHAR(30)   NOT NULL,
    Description       NVARCHAR(1000) NOT NULL,
    Status            NVARCHAR(20)   NOT NULL CONSTRAINT DF_Complaint_Status DEFAULT ('Open'),
    SubmissionDate    DATETIME2      NOT NULL CONSTRAINT DF_Complaint_Date DEFAULT (SYSDATETIME()),
    ResolutionNote    NVARCHAR(500)  NULL,
    ResolutionDate    DATETIME2      NULL,
    ReporterID        INT NOT NULL,
    ReportedUserID    INT NULL,
    TripID            INT NULL,
    BookingID         INT NULL,
    ResolvedByAdminID INT NULL,
    CONSTRAINT PK_Complaint PRIMARY KEY (ComplaintID),
    CONSTRAINT FK_Complaint_Reporter FOREIGN KEY (ReporterID)        REFERENCES dbo.Users(UserID),
    CONSTRAINT FK_Complaint_Reported FOREIGN KEY (ReportedUserID)    REFERENCES dbo.Users(UserID),
    CONSTRAINT FK_Complaint_Trip     FOREIGN KEY (TripID)            REFERENCES dbo.Trip(TripID),
    CONSTRAINT FK_Complaint_Booking  FOREIGN KEY (BookingID)         REFERENCES dbo.Booking(BookingID),
    CONSTRAINT FK_Complaint_Admin    FOREIGN KEY (ResolvedByAdminID) REFERENCES dbo.Admin(UserID),
    CONSTRAINT CK_Complaint_Status CHECK (Status IN ('Open','Under Review','Resolved','Rejected')),
    CONSTRAINT CK_Complaint_NotSelf CHECK (ReportedUserID IS NULL OR ReporterID <> ReportedUserID),

    CONSTRAINT CK_Complaint_Resolution CHECK (
        (Status IN ('Open','Under Review')
            AND ResolvedByAdminID IS NULL     AND ResolutionDate IS NULL) OR
        (Status IN ('Resolved','Rejected')
            AND ResolvedByAdminID IS NOT NULL AND ResolutionDate IS NOT NULL)),
    CONSTRAINT CK_Complaint_Dates CHECK (ResolutionDate IS NULL OR ResolutionDate >= SubmissionDate)
);
GO

 -- Part 2: Check trip details before saving changes
CREATE TRIGGER dbo.trg_Trip_Validate
ON dbo.Trip
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1
               FROM inserted i
               JOIN dbo.Vehicle v ON v.VehicleID = i.VehicleID
               WHERE i.TotalSeats > v.SeatCapacity - 1)
        THROW 50001, 'TotalSeats must be <= vehicle SeatCapacity - 1 (the driver takes one seat).', 1;

    IF EXISTS (SELECT 1
               FROM inserted i
               LEFT JOIN deleted dl ON dl.TripID = i.TripID
               JOIN dbo.Driver d    ON d.UserID  = i.DriverID
               WHERE (dl.TripID IS NULL
                      OR dl.DriverID <> i.DriverID
                      OR dl.TripDate <> i.TripDate)
                 AND (d.LicenseStatus <> 'Approved'
                      OR d.LicenseEndDate < i.TripDate))
        THROW 50002, 'The driver license must be approved and valid on the trip date.', 1;

    IF EXISTS (SELECT 1
               FROM inserted i
               JOIN deleted dl ON dl.TripID = i.TripID
               WHERE i.TotalSeats < dl.TotalSeats
                 AND (SELECT ISNULL(SUM(b.SeatsRequested), 0)
                      FROM dbo.Booking b
                      WHERE b.TripID = i.TripID AND b.Status = 'Accepted') > i.TotalSeats)
        THROW 50008, 'TotalSeats cannot be less than the seats already accepted on the trip.', 1;
END;
GO

 -- Part 3: Check booking rules and available seats
CREATE TRIGGER dbo.trg_Booking_Validate
ON dbo.Booking
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1
               FROM inserted i
               LEFT JOIN deleted dl ON dl.BookingID = i.BookingID
               JOIN dbo.Trip t      ON t.TripID     = i.TripID
               WHERE (dl.BookingID IS NULL
                      OR dl.PassengerID <> i.PassengerID
                      OR dl.TripID      <> i.TripID)
                 AND t.DriverID = i.PassengerID)
        THROW 50003, 'A driver cannot book a seat on their own trip.', 1;

    IF EXISTS (SELECT 1
               FROM inserted i
               LEFT JOIN deleted dl ON dl.BookingID = i.BookingID
               JOIN dbo.Trip t      ON t.TripID     = i.TripID
               WHERE t.Status <> 'Scheduled'
                 AND (dl.BookingID IS NULL
                      OR dl.TripID <> i.TripID
                      OR (i.Status = 'Accepted' AND dl.Status <> 'Accepted')))
        THROW 50007, 'Bookings can be created or accepted only on Scheduled trips.', 1;

    IF EXISTS (SELECT 1
               FROM inserted i
               JOIN dbo.Trip t ON t.TripID = i.TripID
               WHERE i.SeatsRequested > t.TotalSeats)
        THROW 50004, 'SeatsRequested exceeds the total seats of the trip.', 1;

    IF EXISTS (SELECT 1
               FROM dbo.Trip t
               WHERE t.TripID IN (SELECT TripID FROM inserted)
                 AND (SELECT ISNULL(SUM(b.SeatsRequested), 0)
                      FROM dbo.Booking b
                      WHERE b.TripID = t.TripID AND b.Status = 'Accepted') > t.TotalSeats)
        THROW 50005, 'Accepted bookings exceed the available seats of the trip.', 1;
END;
GO

 -- Part 4: Ratings are allowed only for completed bookings
CREATE TRIGGER dbo.trg_Rating_Validate
ON dbo.Rating
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1
               FROM inserted i
               JOIN dbo.Booking b ON b.BookingID = i.BookingID
               WHERE b.Status <> 'Completed')
        THROW 50006, 'A rating is allowed only after the booking is Completed.', 1;
END;
GO

CREATE VIEW dbo.vw_TripAvailability
AS
SELECT t.TripID,
       t.TripDate,
       t.DepartureTime,
       t.Status,
       t.TotalSeats,
       ISNULL(a.AcceptedSeats, 0)                AS AcceptedSeats,
       t.TotalSeats - ISNULL(a.AcceptedSeats, 0) AS AvailableSeats
FROM dbo.Trip t
LEFT JOIN (SELECT TripID, SUM(SeatsRequested) AS AcceptedSeats
           FROM dbo.Booking
           WHERE Status = 'Accepted'
           GROUP BY TripID) a ON a.TripID = t.TripID;
GO

CREATE VIEW dbo.vw_PassengerStats
AS
SELECT p.UserID AS PassengerID,
       (SELECT COUNT(*)
        FROM dbo.Booking b
        WHERE b.PassengerID = p.UserID AND b.Status = 'Completed') AS TripsCount
FROM dbo.Passenger p;
GO

CREATE VIEW dbo.vw_DriverStats
AS
SELECT d.UserID AS DriverID,
       r.DriverRating,
       ISNULL(r.RatingsCount, 0) AS RatingsCount,
       ISNULL(m.TotalMoney, 0)   AS TotalMoney
FROM dbo.Driver d
LEFT JOIN (SELECT t.DriverID,
                  CAST(AVG(CAST(rt.Score AS DECIMAL(4,2))) AS DECIMAL(3,2)) AS DriverRating,
                  COUNT(*) AS RatingsCount
           FROM dbo.Rating rt
           JOIN dbo.Booking b ON b.BookingID = rt.BookingID
           JOIN dbo.Trip t    ON t.TripID    = b.TripID
           WHERE rt.RatingType = 'PassengerToDriver'
           GROUP BY t.DriverID) r ON r.DriverID = d.UserID
LEFT JOIN (SELECT t.DriverID, SUM(cs.Amount) AS TotalMoney
           FROM dbo.CostShare cs
           JOIN dbo.Booking b ON b.BookingID = cs.BookingID
           JOIN dbo.Trip t    ON t.TripID    = b.TripID
           WHERE b.Status = 'Completed' AND cs.PaymentStatus = 'Paid'
           GROUP BY t.DriverID) m ON m.DriverID = d.UserID;
GO