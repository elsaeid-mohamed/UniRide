/*
   UniRideDB - Seed data for Project Phase 1
   - All sample users have the password Password@123.
   - PasswordHash uses the ASP.NET Core Identity PasswordHasher format
     (PBKDF2-HMAC-SHA512), so the application can verify it.
*/
USE UniRideDB;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;

IF EXISTS (SELECT 1 FROM dbo.Users)
    THROW 51000, 'Seed.sql must run on an empty database. Re-create the schema first.', 1;

BEGIN TRANSACTION;

-- Part 1: University
SET IDENTITY_INSERT dbo.University ON;
INSERT INTO dbo.University (UniversityID, Name, City, EmailType) VALUES
  (1, N'Zewail City of Science, Technology and Innovation', N'Giza', N'zewailcity.edu.eg'),
  (2, N'Cairo University', N'Giza', N'cu.edu.eg'),
  (3, N'The American University in Cairo', N'New Cairo', N'aucegypt.edu'),
  (4, N'Ain Shams University', N'Cairo', N'asu.edu.eg'),
  (5, N'German University in Cairo', N'New Cairo', N'guc.edu.eg');
SET IDENTITY_INSERT dbo.University OFF;

-- Part 2: Areas
SET IDENTITY_INSERT dbo.Area ON;
INSERT INTO dbo.Area (AreaID, Name, City) VALUES
  (1, N'Maadi', N'Cairo'),
  (2, N'Nasr City', N'Cairo'),
  (3, N'Heliopolis', N'Cairo'),
  (4, N'New Cairo', N'Cairo'),
  (5, N'6th of October', N'Giza'),
  (6, N'Sheikh Zayed', N'Giza'),
  (7, N'Dokki', N'Giza'),
  (8, N'Mohandessin', N'Giza'),
  (9, N'Shubra', N'Cairo'),
  (10, N'Helwan', N'Cairo');
SET IDENTITY_INSERT dbo.Area OFF;

-- Part 3: Pickup points
SET IDENTITY_INSERT dbo.PickupPoint ON;
INSERT INTO dbo.PickupPoint (PointID, Name, Description, Latitude, Longitude, AreaID) VALUES
  (1, N'Maadi Metro Station', N'Near the main exit', 29.960000, 31.258000, 1),
  (2, N'Maadi Corniche Entrance', N'Public cafe area', 29.965000, 31.236000, 1),
  (3, N'Nasr City Main Square', N'Public square', 30.056000, 31.330000, 2),
  (4, N'Nasr City Stadium Gate', N'Public gate', 30.067000, 31.314000, 2),
  (5, N'Heliopolis Metro Station', N'Near the metro entrance', 30.091000, 31.322000, 3),
  (6, N'Heliopolis Main Square', N'Public square', 30.088000, 31.341000, 3),
  (7, N'New Cairo Fifth Settlement Gate', N'Public gate', 30.030000, 31.470000, 4),
  (8, N'New Cairo Ring Road Bridge', N'Under the bridge, public area', 30.045000, 31.500000, 4),
  (9, N'6th of October Central Axis', N'Public bus stop', 29.955000, 30.925000, 5),
  (10, N'6th of October Mall Parking', N'Public parking area', 29.940000, 30.915000, 5),
  (11, N'Sheikh Zayed Roundabout', N'Public roundabout', 30.020000, 30.975000, 6),
  (12, N'Sheikh Zayed Park Gate', N'Public gate', 30.035000, 30.960000, 6),
  (13, N'Dokki Metro Station', N'Near the metro entrance', 30.038000, 31.212000, 7),
  (14, N'Dokki Tahrir Street Corner', N'Public street corner', 30.043000, 31.205000, 7),
  (15, N'Mohandessin Gamet El Dowal', N'Public street corner', 30.057000, 31.200000, 8),
  (16, N'Mohandessin Sphinx Square', N'Public square', 30.052000, 31.197000, 8),
  (17, N'Shubra Metro Station', N'Near the metro entrance', 30.115000, 31.245000, 9),
  (18, N'Shubra Main Square', N'Public square', 30.110000, 31.240000, 9),
  (19, N'Helwan Metro Station', N'Near the metro entrance', 29.848000, 31.334000, 10),
  (20, N'Helwan University Gate', N'Public gate', 29.863000, 31.340000, 10);
SET IDENTITY_INSERT dbo.PickupPoint OFF;

-- Part 4: Users (they are added as unverified until an admin is available)
SET IDENTITY_INSERT dbo.Users ON;
INSERT INTO dbo.Users (UserID, FirstName, LastName, Email, PasswordHash, Phone, Gender, StudentID, AccountState, JoinDate, UniversityID) VALUES
  (1, N'Mohamed', N'Fathy', N'mohamed.fathy@zewailcity.edu.eg', N'AQAAAAIAAYagAAAAEDpycv1ek0XUVonACuxy6avKosVuLse6JxnXmnaHJeFOLFejXTp5Nn4bt+PtIiqilA==', N'01067633606', N'Male', N'202505007', N'Active', '2026-09-12', 1),
  (2, N'Salma', N'Ibrahim', N'salma.ibrahim@zewailcity.edu.eg', N'AQAAAAIAAYagAAAAEJ+MY5lJ4P4e7R2xE+NVGtvCcf9Yj5LKS+uE79m8VRR8CNRp+4pjdKZw4tX7rlvmgw==', N'01070853379', N'Female', N'202505014', N'Active', '2026-09-17', 1),
  (3, N'Omar', N'Hassan', N'omar.hassan@zewailcity.edu.eg', N'AQAAAAIAAYagAAAAEL3+7ukA1qSTVkmVRBuhqt7H4D2Hov8qxgwyhCqlUhnnbpGXeM2ghfXGuN8OnNUmzg==', N'01036572670', N'Male', N'202505021', N'Active', '2026-09-17', 1),
  (4, N'Ahmed', N'Mostafa', N'ahmed.mostafa@cu.edu.eg', N'AQAAAAIAAYagAAAAEDVPgCDQz9Jqls0IWZwlk4YmJiJSOUp7zlrKokv6+3l+oudbAQGReD3vaVob7mVFTw==', N'01047774021', N'Male', N'202505028', N'Active', '2026-08-17', 2),
  (5, N'Youssef', N'Adel', N'youssef.adel@asu.edu.eg', N'AQAAAAIAAYagAAAAEBOLi6lG3sawfxiMcysCcEGXEzmZ9piS3NBGxC9SVUocsU8PN4mPjNIOJg8QZfCLOA==', N'01040233152', N'Male', N'202505035', N'Active', '2026-08-29', 4),
  (6, N'Karim', N'Nabil', N'karim.nabil@cu.edu.eg', N'AQAAAAIAAYagAAAAEDeokGIWYC3P83q+EIlk4o8LwhheKdo420SFrrt0HqvNNeAQsFWfe3Q5fhBSdv/wTw==', N'01063453445', N'Male', N'202505042', N'Active', '2026-09-13', 2),
  (7, N'Mahmoud', N'Samir', N'mahmoud.samir@cu.edu.eg', N'AQAAAAIAAYagAAAAEO5RTjD8GP0sH43VlQgB+XhnCzZozP70kH6+hyIwpfcZlwkXTtVdI9PWVLasddnB+g==', N'01050936689', N'Male', N'202505049', N'Active', '2026-09-06', 2),
  (8, N'Hossam', N'Tarek', N'hossam.tarek@aucegypt.edu', N'AQAAAAIAAYagAAAAEJbhQ6VE0wIrsh7N56R/Yh9qMljDwr1466Q9vF/uOJrJ/M0RyxFDYjQfcKuDBZgnYQ==', N'01062385513', N'Male', N'202505056', N'Active', '2026-09-04', 3),
  (9, N'Mostafa', N'Reda', N'mostafa.reda@zewailcity.edu.eg', N'AQAAAAIAAYagAAAAEKepf9FnbGZxV5ato6CMW63es0q2Ht7bwQxJvkKvWonO1yrf9v8hXCOq9c+vq/nyaw==', N'01018695142', N'Male', N'202505063', N'Active', '2026-08-31', 1),
  (10, N'Ali', N'Khaled', N'ali.khaled@guc.edu.eg', N'AQAAAAIAAYagAAAAEIqagQ2czg3i0l9J5pTV7oJBgYW4ptbTF3ZjBsJb7Y33XlaMcK9YRUhFCYRXxWODgA==', N'01042828727', N'Male', N'202505070', N'Active', '2026-08-18', 5),
  (11, N'Ziad', N'Hany', N'ziad.hany@zewailcity.edu.eg', N'AQAAAAIAAYagAAAAELJvJq1JtKl9r+jn1etlA9ybimwbY4uSHJuaWUp6ZOfRTpOIx7j6jXf5WkqjwfOXXw==', N'01025779207', N'Male', N'202505077', N'Active', '2026-08-21', 1),
  (12, N'Tamer', N'Wael', N'tamer.wael@cu.edu.eg', N'AQAAAAIAAYagAAAAEEd9W4SjeigjUxTrSERNbSjYwO1ttpqarmVF3X9nrFMarV+kHzIsK1B5VMb5E6Qcdg==', N'01092001760', N'Male', N'202505084', N'Active', '2026-09-07', 2),
  (13, N'Amr', N'Sherif', N'amr.sherif@cu.edu.eg', N'AQAAAAIAAYagAAAAEOaOl3GRKhZ2/sUSVhhi7arysiur7pG9cxo0ly6TYIC2X9xTOZ8PCF/nETT2CnDnZw==', N'01081367084', N'Male', N'202505091', N'Active', '2026-09-11', 2),
  (14, N'Hazem', N'Osama', N'hazem.osama@guc.edu.eg', N'AQAAAAIAAYagAAAAEJq+M50hpN4bmkt2qZBuiq4ddx7fmyRqEHbuqqa5Sjt3+OUeQeD264h11J7j7B9lfw==', N'01033792137', N'Male', N'202505098', N'Active', '2026-09-14', 5),
  (15, N'Walid', N'Essam', N'walid.essam@cu.edu.eg', N'AQAAAAIAAYagAAAAEL3JYAoCM+lZJOEqbX++XMgB9n1l7+s9wuSPjRowOYeSH38/CMZRtLGJfTgWHGegIg==', N'01018300605', N'Male', N'202505105', N'Active', '2026-09-16', 2),
  (16, N'Mariam', N'Ashraf', N'mariam.ashraf@asu.edu.eg', N'AQAAAAIAAYagAAAAEEWtyw/T+6dqeEAQVA+jR68rbX5Kq3Wlnkanj6DGJxdAjMIIn/Ey1obH7gBOq6iUUQ==', N'01069754233', N'Female', N'202505112', N'Active', '2026-08-21', 4),
  (17, N'Hana', N'Mahmoud', N'hana.mahmoud@guc.edu.eg', N'AQAAAAIAAYagAAAAEN+EByCd3RHKF+2ULaiQ6O2ManjAxggIKUXfONigGmhlbRtomoK++cK4KiEobngXeg==', N'01076881434', N'Female', N'202505119', N'Active', '2026-09-15', 5),
  (18, N'Farida', N'Samy', N'farida.samy@zewailcity.edu.eg', N'AQAAAAIAAYagAAAAEH1PMUh/DuOyjMpT6jTZ28Qlet89/V6sbU6DKal9TDvEr2K35hoPePgcwn/f4wypHA==', N'01094359697', N'Female', N'202505126', N'Active', '2026-08-24', 1),
  (19, N'Laila', N'Gamal', N'laila.gamal@zewailcity.edu.eg', N'AQAAAAIAAYagAAAAEOjd3HQ/xOaUYrqqojcJ30Wz/JtECQq9gfeDG6BkTCxWfqdfbQWwBiAX0mV7XvSHrw==', N'01098375539', N'Female', N'202505133', N'Active', '2026-08-28', 1),
  (20, N'Rana', N'Ehab', N'rana.ehab@cu.edu.eg', N'AQAAAAIAAYagAAAAEGGg/UB5Y0ptNyQFAz6jh/k4do3OtCTiNQDO0YmYrn95mWGx4ygfXsSgR5XSybCFeQ==', N'01015433432', N'Female', N'202505140', N'Active', '2026-09-12', 2),
  (21, N'Yara', N'Magdy', N'yara.magdy@zewailcity.edu.eg', N'AQAAAAIAAYagAAAAECl7Z4BlEXF6WQK/RDOPaX4N72EnaFEpPNmwdUtwSui5Lzqf7w7bM5ax1+XgnDAFbg==', N'01005453226', N'Female', N'202505147', N'Active', '2026-08-15', 1),
  (22, N'Dina', N'Salah', N'dina.salah@zewailcity.edu.eg', N'AQAAAAIAAYagAAAAENVyxoizanTCC4OfKKPsRUkxXFQ7esKgKQTaT77i8kZM5pBEUJpvzukbsBc+BQr1Ow==', N'01004652916', N'Female', N'202505154', N'Active', '2026-08-18', 1),
  (23, N'Jana', N'Emad', N'jana.emad@guc.edu.eg', N'AQAAAAIAAYagAAAAEL2172RWWcbVUyksyxDPU5IslAY/K2tZ4mUYVIajlM5EaBrtYsVFqBbe+V0Kq/wHIQ==', N'01052448652', N'Female', N'202505161', N'Active', '2026-08-27', 5),
  (24, N'Sara', N'Wagdy', N'sara.wagdy@cu.edu.eg', N'AQAAAAIAAYagAAAAENhZXyEubHJe2uDEyfmb0UiPX+W+75Ej1x7iOTdFhdbtoSN6b3XgNjJRVcIsKFmB8w==', N'01036573430', N'Female', N'202505168', N'Active', '2026-09-17', 2),
  (25, N'Nada', N'Fouad', N'nada.fouad@guc.edu.eg', N'AQAAAAIAAYagAAAAEB7+zfx++w+a44V7I1PytMK9fhGHH3youhxSjeV5kDRORfxPOlYPOWCO15lRfa8kiQ==', N'01033805531', N'Female', N'202505175', N'Active', '2026-09-17', 5),
  (26, N'Aya', N'Mansour', N'aya.mansour@cu.edu.eg', N'AQAAAAIAAYagAAAAEKvHc895oVtfNYLsdgKvwySMkUfxBbNibxCVHF92ofgnvpxT0TTbKJTss8lIcu8IfQ==', N'01054359427', N'Female', N'202505182', N'Active', '2026-09-08', 2),
  (27, N'Jumana', N'Rashad', N'jumana.rashad@aucegypt.edu', N'AQAAAAIAAYagAAAAEK++fiTlOj0RuNGTT32OqVAKhvvs4aYabom6SlqOtjQU8EMhgExGduCdn6MhoRnWmg==', N'01066948831', N'Female', N'202505189', N'Active', '2026-08-20', 3),
  (28, N'Malak', N'Zaki', N'malak.zaki@aucegypt.edu', N'AQAAAAIAAYagAAAAEMWhlauDE0a7pOu6GrxOrTMTt+eUQoHQCLXFT7ypBwASiF99q1aQxDxvwoKWm/WaOw==', N'01033203694', N'Female', N'202505196', N'Active', '2026-09-15', 3),
  (29, N'Reem', N'Anwar', N'reem.anwar@cu.edu.eg', N'AQAAAAIAAYagAAAAEBZhqZH2AAR1cmtroaMI10+RNGKGl4nPsTKFNBgBThET6a8tA0CIZ52umJsPnUn68A==', N'01001171056', N'Female', N'202505203', N'Active', '2026-09-05', 2),
  (30, N'Habiba', N'Lotfy', N'habiba.lotfy@cu.edu.eg', N'AQAAAAIAAYagAAAAEN949y0d1qGqLk18YC1MrPxVii9mHv7rmIcYd9YDL7O11G/CZ+EAW3gVsXYYw0N3ow==', N'01034053035', N'Female', N'202505210', N'Active', '2026-09-18', 2),
  (31, N'Mai', N'Abdelrahman', N'mai.abdelrahman@asu.edu.eg', N'AQAAAAIAAYagAAAAEAlm5JmpcCS0yZ3DLCW2JgGStefDrRxx2b1r6yka5hP5q4/KpSPGefJfMbRD4D5sAw==', N'01083852357', N'Female', N'202505217', N'Active', '2026-08-16', 4),
  (32, N'Salma', N'Kamel', N'salma.kamel@zewailcity.edu.eg', N'AQAAAAIAAYagAAAAEJADbNl+24jdrxaWLqos52Pt+9vK2SIQRur+5bVPe4LxU7dE6X6sZUpWNBQtbmvv5g==', N'01001293678', N'Female', N'202505224', N'Active', '2026-08-31', 1),
  (33, N'Nourhan', N'Said', N'nourhan.said@aucegypt.edu', N'AQAAAAIAAYagAAAAEP91oBhW1MmuBOqO24peRbETYl+BbmB/uPdNV/xJ4D6nq+XlWPFICn7Gq9O67vvIdw==', N'01047420559', N'Female', N'202505231', N'Active', '2026-08-28', 3),
  (34, N'Omar', N'Ragab', N'omar.ragab@aucegypt.edu', N'AQAAAAIAAYagAAAAEOQfpJ2J+izk91UXbNDqwSCGWLAeg/DoXEoqCacgWI1WHza7SvXEk5N+id1mDckNjA==', N'01070708986', N'Male', N'202505238', N'Active', '2026-09-14', 3),
  (35, N'Hassan', N'Gaber', N'hassan.gaber@guc.edu.eg', N'AQAAAAIAAYagAAAAEMLHE7ynIf06ylu10cpN9dzjl6I5AgMm0HqsVDy5CVDjpRyjya+/5nGB0c0z2iSkNQ==', N'01023264285', N'Male', N'202505245', N'Active', '2026-08-17', 5),
  (36, N'Mazen', N'Farouk', N'mazen.farouk@zewailcity.edu.eg', N'AQAAAAIAAYagAAAAEDbMiIT41hce5ccOgQpruZeGtIL0VhWCbVX57zsx0lipgMX3GfhZXAKCdL5jcfhKAQ==', N'01046152238', N'Male', N'202505252', N'Suspended', '2026-08-21', 1),
  (37, N'Adham', N'Yassin', N'adham.yassin@zewailcity.edu.eg', N'AQAAAAIAAYagAAAAEF9mh4YizwUisxDHuuQwRQQqVzP4wE29nf/W7/y11V0Wt/VlPwYlSEh/u3mkkyJFPQ==', N'01058011846', N'Male', N'202505259', N'Banned', '2026-09-02', 1),
  (38, N'Seif', N'Elden', N'seif.elden@asu.edu.eg', N'AQAAAAIAAYagAAAAEPtwhJSo2YndsUo+DayNW7iFBr8R/E58riNraDMhcqgmvO2QaER0cz7XgmKVZejgZA==', N'01083916400', N'Male', N'202505266', N'Active', '2026-09-19', 4),
  (39, N'Belal', N'Anis', N'belal.anis@asu.edu.eg', N'AQAAAAIAAYagAAAAEDr5t06t7pWiYbpXJaP3cl9c45Vr5M9hdyAF9qeQfhKga70W+BjLslZJAIczq3iNjw==', N'01036319208', N'Male', N'202505273', N'Active', '2026-09-05', 4),
  (40, N'Tarek', N'Salem', N'tarek.salem@asu.edu.eg', N'AQAAAAIAAYagAAAAEOxGbMvEkD61ll+yj/N0nN8rYEDLgEs2MbPPPClwhZL6tpO5N1INrYNl2Wu0g+HtqA==', N'01020568395', N'Male', N'202505280', N'Active', '2026-09-03', 4);
SET IDENTITY_INSERT dbo.Users OFF;

-- Part 5: Admin
INSERT INTO dbo.Admin (UserID, AdminRole, AddedByAdminID) VALUES
  (1, N'Super Admin', NULL),
  (2, N'Support Admin', 1),
  (3, N'Operations Admin', 1);

-- Verify the users. The first admin verifies their own account.
UPDATE dbo.Users SET Verified = 1, VerifiedByAdminID = 1, VerificationDate = DATEADD(DAY, 1, JoinDate) WHERE UserID IN (1, 2, 3, 4, 7, 8, 11, 13, 21, 22, 25, 26, 31, 36);
UPDATE dbo.Users SET Verified = 1, VerifiedByAdminID = 2, VerificationDate = DATEADD(DAY, 1, JoinDate) WHERE UserID IN (5, 9, 15, 20, 23, 27, 29, 30, 32, 34);
UPDATE dbo.Users SET Verified = 1, VerifiedByAdminID = 3, VerificationDate = DATEADD(DAY, 1, JoinDate) WHERE UserID IN (6, 10, 14, 16, 17, 18, 19, 24, 28, 33, 35, 37);

-- Part 6: Passengers
INSERT INTO dbo.Passenger (UserID, EmergencyPhone) VALUES
  (4, N'01176934338'),
  (5, N'01138730634'),
  (6, N'01123788881'),
  (7, N'01193832427'),
  (8, N'01137714671'),
  (16, N'01182638087'),
  (17, N'01102004959'),
  (18, N'01127602759'),
  (19, N'01158636618'),
  (20, N'01158925466'),
  (21, N'01180339705'),
  (22, N'01193113869'),
  (23, N'01149403817'),
  (24, N'01106080926'),
  (25, N'01117230713'),
  (26, N'01157184411'),
  (27, N'01182719523'),
  (28, N'01155133742'),
  (29, N'01132582501'),
  (30, N'01125412396'),
  (31, N'01143632469'),
  (32, N'01170612317'),
  (33, N'01100511225'),
  (34, N'01132943986'),
  (35, N'01105358596'),
  (36, N'01152447776'),
  (37, N'01135173575'),
  (38, N'01161072464'),
  (39, N'01135422914'),
  (40, N'01142431797');

-- Part 7: Drivers
INSERT INTO dbo.Driver (UserID, LicenseNo, LicenseEndDate, LicenseStatus, LicenseApprovedByAdminID, ApprovalDate) VALUES
  (4, N'EG-DL-2025052', '2029-11-01', N'Approved', 1, '2026-08-19'),
  (5, N'EG-DL-2025065', '2028-10-27', N'Approved', 1, '2026-08-31'),
  (6, N'EG-DL-2025078', '2030-03-10', N'Approved', 2, '2026-09-15'),
  (7, N'EG-DL-2025091', '2029-05-20', N'Approved', 2, '2026-09-08'),
  (8, N'EG-DL-2025104', '2029-10-18', N'Approved', 2, '2026-09-06'),
  (9, N'EG-DL-2025117', '2030-08-02', N'Approved', 1, '2026-09-02'),
  (10, N'EG-DL-2025130', '2028-03-09', N'Approved', 2, '2026-08-20'),
  (11, N'EG-DL-2025143', '2029-07-15', N'Approved', 1, '2026-08-23'),
  (12, N'EG-DL-2025156', '2029-03-01', N'Pending', NULL, NULL),
  (13, N'EG-DL-2025169', '2026-06-30', N'Expired', 2, '2025-09-10'),
  (14, N'EG-DL-2025182', '2029-10-12', N'Approved', 2, '2026-09-16'),
  (15, N'EG-DL-2025195', '2030-11-28', N'Approved', 1, '2026-09-18');

-- Part 8: Vehicles
SET IDENTITY_INSERT dbo.Vehicle ON;
INSERT INTO dbo.Vehicle (VehicleID, PlateNumber, Brand, Model, Color, [Year], SeatCapacity, DriverID) VALUES
  (1, N'P A L 4033', N'Toyota', N'Corolla', N'White', 2019, 5, 4),
  (2, N'V D X 2523', N'Hyundai', N'Elantra', N'Silver', 2017, 5, 5),
  (3, N'V S H 1803', N'Kia', N'Cerato', N'Black', 2013, 5, 6),
  (4, N'X G M 7595', N'Nissan', N'Sunny', N'Grey', 2022, 5, 7),
  (5, N'X H Y 7636', N'Chevrolet', N'Optra', N'Blue', 2014, 5, 8),
  (6, N'F F V 5964', N'Skoda', N'Octavia', N'White', 2016, 5, 9),
  (7, N'T W F 8763', N'Honda', N'Civic', N'Red', 2019, 5, 10),
  (8, N'E T P 8971', N'Suzuki', N'Swift', N'Black', 2019, 5, 11),
  (9, N'G B J 8766', N'Hyundai', N'Verna', N'Silver', 2023, 5, 12),
  (10, N'U S A 9402', N'Fiat', N'Tipo', N'White', 2022, 5, 13),
  (11, N'Z N N 5900', N'Renault', N'Logan', N'Grey', 2014, 5, 14),
  (12, N'N Z Z 1130', N'MG', N'5', N'Blue', 2023, 5, 15),
  (13, N'D W U 8138', N'Kia', N'Carens', N'White', 2022, 7, 4),
  (14, N'V F A 9040', N'Toyota', N'Yaris', N'Red', 2024, 5, 9);
SET IDENTITY_INSERT dbo.Vehicle OFF;

-- Part 9: Recurring schedules
SET IDENTITY_INSERT dbo.RecurringSchedule ON;
INSERT INTO dbo.RecurringSchedule (ScheduleID, StartDate, EndDate) VALUES
  (1, '2026-10-04', '2027-01-15'),
  (2, '2026-10-03', '2027-01-14'),
  (3, '2026-10-10', '2026-12-31'),
  (4, '2026-11-01', '2027-01-31'),
  (5, '2026-10-05', '2027-01-10'),
  (6, '2026-11-15', '2027-02-15');
SET IDENTITY_INSERT dbo.RecurringSchedule OFF;

-- Part 10: Schedule days
INSERT INTO dbo.ScheduleDay (ScheduleID, DayOfWeek) VALUES
  (1, N'Sunday'),
  (1, N'Tuesday'),
  (1, N'Thursday'),
  (2, N'Saturday'),
  (2, N'Monday'),
  (2, N'Wednesday'),
  (3, N'Sunday'),
  (3, N'Wednesday'),
  (4, N'Monday'),
  (4, N'Thursday'),
  (5, N'Sunday'),
  (5, N'Monday'),
  (5, N'Tuesday'),
  (5, N'Wednesday'),
  (5, N'Thursday'),
  (6, N'Tuesday'),
  (6, N'Thursday');

-- Trips are added as Scheduled first because the Booking trigger checks this status.
-- The actual trip status is updated after adding the bookings.
-- Part 11: Trips
SET IDENTITY_INSERT dbo.Trip ON;
INSERT INTO dbo.Trip (TripID, TripDate, DepartureTime, TotalSeats, PricePerSeat, Status, Notes, Direction, DriverID, VehicleID, ScheduleID, UniversityID, PointID) VALUES
  (1, '2026-10-11', '09:45', 2, 40.00, 'Scheduled', NULL, N'To Campus', 6, 3, 5, 2, 14),
  (2, '2026-10-14', '07:45', 4, 40.00, 'Scheduled', N'Quiet ride preferred', N'To Campus', 14, 11, 1, 5, 9),
  (3, '2026-10-15', '17:15', 3, 45.00, 'Scheduled', N'Meet at the pickup point 5 minutes early', N'From Campus', 9, 6, 2, 1, 18),
  (4, '2026-10-17', '07:00', 4, 20.00, 'Scheduled', N'Please be on time', N'To Campus', 4, 1, 6, 2, 7),
  (5, '2026-10-18', '15:00', 2, 35.00, 'Scheduled', N'Quiet ride preferred', N'From Campus', 8, 5, 2, 3, 7),
  (6, '2026-10-22', '07:30', 2, 35.00, 'Scheduled', N'Music off please', N'To Campus', 14, 11, 2, 5, 19),
  (7, '2026-10-23', '15:00', 2, 45.00, 'Scheduled', N'Meet at the pickup point 5 minutes early', N'From Campus', 7, 4, NULL, 2, 13),
  (8, '2026-10-25', '09:15', 3, 70.00, 'Scheduled', NULL, N'To Campus', 10, 7, 3, 5, 16),
  (9, '2026-10-26', '07:15', 2, 70.00, 'Scheduled', N'Music off please', N'To Campus', 9, 14, 4, 1, 4),
  (10, '2026-11-09', '18:00', 3, 20.00, 'Scheduled', N'Air conditioning available', N'From Campus', 8, 5, NULL, 3, 1),
  (11, '2026-11-11', '17:30', 3, 60.00, 'Scheduled', N'Please be on time', N'From Campus', 7, 4, 3, 2, 14),
  (12, '2026-11-11', '18:30', 3, 50.00, 'Scheduled', NULL, N'From Campus', 11, 8, 6, 1, 11),
  (13, '2026-11-12', '09:30', 2, 25.00, 'Scheduled', N'Small bags only', N'To Campus', 5, 2, 4, 4, 20),
  (14, '2026-11-14', '15:45', 3, 20.00, 'Scheduled', N'Air conditioning available', N'From Campus', 14, 11, 3, 5, 20),
  (15, '2026-11-15', '07:00', 4, 35.00, 'Scheduled', N'Air conditioning available', N'To Campus', 14, 11, 1, 5, 10),
  (16, '2026-11-18', '18:00', 4, 30.00, 'Scheduled', N'Please be on time', N'From Campus', 5, 2, 3, 4, 2),
  (17, '2026-11-19', '08:15', 3, 30.00, 'Scheduled', N'Small bags only', N'To Campus', 9, 14, 6, 1, 5),
  (18, '2026-11-21', '09:00', 4, 40.00, 'Scheduled', N'Music off please', N'To Campus', 9, 6, 6, 1, 8),
  (19, '2026-11-22', '17:30', 2, 45.00, 'Scheduled', N'Please be on time', N'From Campus', 10, 7, NULL, 5, 7),
  (20, '2026-11-22', '18:00', 2, 20.00, 'Scheduled', N'Music off please', N'From Campus', 7, 4, 5, 2, 14),
  (21, '2026-11-22', '08:15', 3, 70.00, 'Scheduled', N'Meet at the pickup point 5 minutes early', N'To Campus', 10, 7, 3, 5, 13),
  (22, '2026-11-22', '07:00', 4, 45.00, 'Scheduled', N'Small bags only', N'To Campus', 9, 14, 5, 1, 13),
  (23, '2026-11-24', '15:30', 3, 20.00, 'Scheduled', NULL, N'From Campus', 5, 2, 5, 4, 18),
  (24, '2026-11-25', '18:15', 2, 45.00, 'Scheduled', N'Small bags only', N'From Campus', 8, 5, 4, 3, 2),
  (25, '2026-11-29', '08:45', 4, 50.00, 'Scheduled', N'Quiet ride preferred', N'To Campus', 9, 6, 1, 1, 17),
  (26, '2026-11-30', '07:30', 3, 25.00, 'Scheduled', N'Small bags only', N'To Campus', 15, 12, NULL, 2, 11),
  (27, '2026-12-02', '09:15', 3, 25.00, 'Scheduled', N'Small bags only', N'To Campus', 10, 7, 1, 5, 12),
  (28, '2026-12-05', '16:30', 4, 25.00, 'Scheduled', N'Please be on time', N'From Campus', 4, 1, 5, 2, 18),
  (29, '2026-12-07', '07:30', 3, 35.00, 'Scheduled', N'Air conditioning available', N'To Campus', 14, 11, 5, 5, 15),
  (30, '2026-12-08', '16:00', 4, 20.00, 'Scheduled', NULL, N'From Campus', 15, 12, 1, 2, 16),
  (31, '2026-12-12', '17:45', 4, 30.00, 'Scheduled', N'Small bags only', N'From Campus', 5, 2, 1, 4, 4),
  (32, '2026-12-12', '15:15', 3, 25.00, 'Scheduled', NULL, N'From Campus', 5, 2, 4, 4, 15),
  (33, '2026-12-13', '16:15', 3, 45.00, 'Scheduled', N'Quiet ride preferred', N'From Campus', 9, 6, 2, 1, 9),
  (34, '2026-12-16', '17:00', 3, 30.00, 'Scheduled', N'Music off please', N'From Campus', 9, 6, 1, 1, 12),
  (35, '2026-12-16', '18:00', 2, 25.00, 'Scheduled', NULL, N'From Campus', 5, 2, 2, 4, 2),
  (36, '2026-12-18', '18:30', 4, 40.00, 'Scheduled', N'Please be on time', N'From Campus', 15, 12, 1, 2, 18),
  (37, '2026-12-18', '16:00', 4, 40.00, 'Scheduled', N'Please be on time', N'From Campus', 6, 3, 6, 2, 11),
  (38, '2026-12-19', '07:30', 2, 40.00, 'Scheduled', N'Small bags only', N'To Campus', 6, 3, 3, 2, 12),
  (39, '2026-12-22', '15:30', 4, 40.00, 'Scheduled', N'Quiet ride preferred', N'From Campus', 14, 11, NULL, 5, 15),
  (40, '2026-12-22', '18:00', 4, 20.00, 'Scheduled', N'Music off please', N'From Campus', 9, 6, 4, 1, 17);
SET IDENTITY_INSERT dbo.Trip OFF;

-- Part 12: Bookings
SET IDENTITY_INSERT dbo.Booking ON;
INSERT INTO dbo.Booking (BookingID, SeatsRequested, Status, RequestDate, ResponseDate, PassengerID, TripID, PointID) VALUES
  (1, 1, N'Completed', '2026-10-07T05:31:00', '2026-10-07T12:15:00', 31, 1, 14),
  (2, 1, N'Completed', '2026-10-07T11:23:00', '2026-10-07T15:39:00', 8, 1, 14),
  (3, 1, N'Cancelled', '2026-10-09T06:19:00', '2026-10-09T13:13:00', 7, 1, 14),
  (4, 2, N'Completed', '2026-10-10T08:10:00', '2026-10-11T05:07:00', 16, 2, 9),
  (5, 1, N'Completed', '2026-10-11T11:59:00', '2026-10-11T16:46:00', 18, 2, 9),
  (6, 1, N'Rejected', '2026-10-09T10:26:00', '2026-10-10T06:39:00', 35, 2, 9),
  (7, 1, N'Cancelled', '2026-10-13T07:31:00', '2026-10-13T09:47:00', 7, 2, 9),
  (8, 1, N'Completed', '2026-10-13T05:42:00', '2026-10-13T20:46:00', 39, 3, 17),
  (9, 1, N'Completed', '2026-10-13T08:29:00', '2026-10-14T02:00:00', 28, 3, 18),
  (10, 1, N'Cancelled', '2026-10-14T09:00:00', '2026-10-14T12:14:00', 38, 3, 17),
  (11, 1, N'Rejected', '2026-10-14T07:15:00', '2026-10-14T15:45:00', 8, 3, 18),
  (12, 1, N'Completed', '2026-10-13T09:15:00', '2026-10-13T11:21:00', 39, 4, 7),
  (13, 1, N'Completed', '2026-10-15T10:31:00', '2026-10-15T22:10:00', 6, 4, 7),
  (14, 2, N'Completed', '2026-10-13T06:04:00', '2026-10-13T22:08:00', 8, 4, 7),
  (15, 1, N'Rejected', '2026-10-15T05:07:00', '2026-10-15T08:27:00', 28, 4, 7),
  (16, 1, N'Rejected', '2026-10-15T10:31:00', '2026-10-15T12:04:00', 38, 4, 7),
  (17, 1, N'Completed', '2026-10-17T06:18:00', '2026-10-17T12:52:00', 30, 5, 8),
  (18, 1, N'Completed', '2026-10-13T08:43:00', '2026-10-13T16:56:00', 23, 5, 7),
  (19, 1, N'Completed', '2026-10-17T06:26:00', '2026-10-18T00:57:00', 7, 6, 19),
  (20, 1, N'Completed', '2026-10-17T06:48:00', '2026-10-17T12:49:00', 24, 6, 20),
  (21, 1, N'Rejected', '2026-10-21T09:10:00', '2026-10-22T04:36:00', 35, 6, 19),
  (22, 1, N'Completed', '2026-10-20T05:48:00', '2026-10-20T14:39:00', 20, 7, 13),
  (23, 1, N'Completed', '2026-10-20T09:01:00', '2026-10-20T15:41:00', 4, 7, 13),
  (24, 1, N'Rejected', '2026-10-20T09:04:00', '2026-10-21T00:07:00', 38, 7, 13),
  (25, 1, N'Cancelled', '2026-10-21T10:21:00', '2026-10-21T20:49:00', 27, 7, 13),
  (26, 1, N'Completed', '2026-10-23T08:39:00', '2026-10-24T02:09:00', 23, 8, 16),
  (27, 1, N'Completed', '2026-10-21T10:37:00', '2026-10-21T18:53:00', 7, 8, 16),
  (28, 1, N'Completed', '2026-10-20T06:18:00', '2026-10-20T12:11:00', 40, 8, 16),
  (29, 1, N'Completed', '2026-10-24T06:37:00', '2026-10-24T12:16:00', 37, 9, 4),
  (30, 1, N'Completed', '2026-10-22T06:24:00', '2026-10-22T18:42:00', 22, 9, 4),
  (31, 2, N'Completed', '2026-11-06T09:59:00', '2026-11-06T16:40:00', 29, 10, 1),
  (32, 1, N'Completed', '2026-11-06T05:51:00', '2026-11-06T09:01:00', 37, 10, 1),
  (33, 1, N'Cancelled', '2026-11-08T07:57:00', '2026-11-09T00:17:00', 23, 10, 1),
  (34, 1, N'Completed', '2026-11-06T05:53:00', '2026-11-06T21:46:00', 16, 11, 14),
  (35, 1, N'Completed', '2026-11-10T07:07:00', '2026-11-10T11:59:00', 27, 11, 14),
  (36, 1, N'Completed', '2026-11-08T09:30:00', '2026-11-08T20:40:00', 26, 12, 11),
  (37, 1, N'Completed', '2026-11-06T08:43:00', '2026-11-06T23:55:00', 18, 12, 11),
  (38, 1, N'Completed', '2026-11-07T07:01:00', '2026-11-08T02:29:00', 39, 12, 11),
  (39, 1, N'Rejected', '2026-11-08T07:50:00', '2026-11-08T23:20:00', 28, 13, 20),
  (40, 1, N'Rejected', '2026-11-09T10:52:00', '2026-11-10T01:00:00', 26, 13, 20),
  (41, 1, N'Completed', '2026-11-09T06:41:00', '2026-11-09T18:12:00', 30, 14, 19),
  (42, 1, N'Completed', '2026-11-12T09:43:00', '2026-11-13T00:39:00', 40, 14, 20),
  (43, 1, N'Completed', '2026-11-09T05:16:00', '2026-11-09T11:09:00', 36, 14, 20),
  (44, 1, N'Cancelled', '2026-11-12T06:42:00', '2026-11-12T11:31:00', 5, 14, 20),
  (45, 1, N'Rejected', '2026-11-09T08:50:00', '2026-11-09T18:56:00', 23, 14, 19),
  (46, 1, N'Completed', '2026-11-13T07:08:00', '2026-11-13T13:35:00', 4, 15, 10),
  (47, 1, N'Completed', '2026-11-14T10:04:00', '2026-11-15T06:05:00', 29, 15, 9),
  (48, 1, N'Completed', '2026-11-14T08:33:00', '2026-11-14T19:58:00', 34, 15, 10),
  (49, 1, N'Completed', '2026-11-13T11:49:00', '2026-11-13T22:04:00', 25, 15, 10),
  (50, 1, N'Completed', '2026-11-15T06:04:00', '2026-11-15T08:56:00', 18, 16, 2),
  (51, 1, N'Completed', '2026-11-15T10:44:00', '2026-11-16T05:41:00', 4, 16, 2),
  (52, 1, N'Cancelled', '2026-11-17T07:34:00', '2026-11-17T23:26:00', 40, 16, 2),
  (53, 1, N'Completed', '2026-11-16T11:10:00', '2026-11-16T14:09:00', 27, 17, 5),
  (54, 1, N'Completed', '2026-11-17T11:50:00', '2026-11-17T13:24:00', 33, 17, 5),
  (55, 1, N'Cancelled', '2026-11-18T07:28:00', '2026-11-18T10:33:00', 38, 17, 5),
  (56, 1, N'Rejected', '2026-11-18T06:13:00', '2026-11-18T12:06:00', 6, 17, 5),
  (57, 1, N'Completed', '2026-11-16T08:55:00', '2026-11-16T14:42:00', 30, 18, 7),
  (58, 1, N'Completed', '2026-11-19T11:12:00', '2026-11-20T03:14:00', 36, 18, 8),
  (59, 1, N'Rejected', '2026-11-16T05:33:00', '2026-11-16T11:34:00', 35, 18, 8),
  (60, 1, N'Completed', '2026-11-21T05:46:00', '2026-11-21T19:15:00', 7, 19, 7),
  (61, 1, N'Completed', '2026-11-20T10:24:00', '2026-11-20T15:47:00', 8, 19, 8),
  (62, 1, N'Cancelled', '2026-11-21T08:37:00', '2026-11-22T03:01:00', 22, 19, 7),
  (63, 1, N'Completed', '2026-11-20T08:18:00', '2026-11-20T22:13:00', 5, 20, 14),
  (64, 1, N'Completed', '2026-11-19T10:11:00', '2026-11-19T23:18:00', 29, 20, 14),
  (65, 1, N'Cancelled', '2026-11-18T06:38:00', '2026-11-18T12:59:00', 35, 20, 14),
  (66, 1, N'Cancelled', '2026-11-20T11:31:00', '2026-11-21T07:35:00', 24, 20, 14),
  (67, 2, N'Completed', '2026-11-18T11:25:00', '2026-11-18T23:48:00', 8, 21, 13),
  (68, 1, N'Completed', '2026-11-21T08:16:00', '2026-11-21T23:42:00', 33, 21, 13),
  (69, 1, N'Cancelled', '2026-11-18T07:10:00', '2026-11-19T02:16:00', 21, 21, 13),
  (70, 1, N'Completed', '2026-11-21T07:56:00', '2026-11-21T10:20:00', 37, 22, 13),
  (71, 1, N'Completed', '2026-11-17T11:25:00', '2026-11-18T00:09:00', 6, 22, 13),
  (72, 1, N'Rejected', '2026-11-18T08:09:00', '2026-11-18T10:33:00', 38, 22, 14),
  (73, 1, N'Completed', '2026-11-21T11:12:00', '2026-11-21T16:38:00', 38, 23, 17),
  (74, 2, N'Completed', '2026-11-20T08:19:00', '2026-11-20T17:45:00', 6, 23, 18),
  (75, 1, N'Rejected', '2026-11-22T07:08:00', '2026-11-23T01:54:00', 26, 23, 17),
  (76, 1, N'Rejected', '2026-11-20T06:59:00', '2026-11-21T02:00:00', 4, 24, 1),
  (77, 1, N'Rejected', '2026-11-23T05:11:00', '2026-11-24T01:35:00', 39, 24, 2),
  (78, 1, N'Rejected', '2026-11-22T09:46:00', '2026-11-23T06:45:00', 7, 24, 2),
  (79, 1, N'Completed', '2026-11-28T05:27:00', '2026-11-28T07:12:00', 32, 25, 17),
  (80, 1, N'Completed', '2026-11-25T09:59:00', '2026-11-25T16:59:00', 35, 25, 17),
  (81, 1, N'Completed', '2026-11-25T07:46:00', '2026-11-25T23:51:00', 22, 25, 17),
  (82, 1, N'Completed', '2026-11-24T10:31:00', '2026-11-24T17:38:00', 8, 25, 17),
  (83, 1, N'Completed', '2026-11-25T06:55:00', '2026-11-25T19:34:00', 36, 26, 12),
  (84, 1, N'Completed', '2026-11-26T06:55:00', '2026-11-26T11:25:00', 26, 26, 11),
  (85, 1, N'Rejected', '2026-11-27T10:17:00', '2026-11-28T01:34:00', 29, 26, 12),
  (86, 1, N'Cancelled', '2026-11-28T11:46:00', '2026-11-29T01:38:00', 6, 26, 11),
  (87, 1, N'Completed', '2026-12-01T07:16:00', '2026-12-01T17:21:00', 24, 27, 12),
  (88, 1, N'Completed', '2026-11-30T10:19:00', '2026-11-30T16:29:00', 26, 27, 12),
  (89, 1, N'Completed', '2026-12-01T07:42:00', '2026-12-02T01:42:00', 6, 27, 12),
  (90, 1, N'Rejected', '2026-12-01T08:59:00', '2026-12-01T10:55:00', 8, 27, 12),
  (91, 1, N'Completed', '2026-12-04T05:38:00', '2026-12-04T23:42:00', 5, 28, 18),
  (92, 1, N'Completed', '2026-12-04T05:53:00', '2026-12-04T23:53:00', 37, 28, 18),
  (93, 2, N'Completed', '2026-12-04T05:31:00', '2026-12-05T01:34:00', 27, 28, 18),
  (94, 1, N'Rejected', '2026-12-03T08:40:00', '2026-12-03T22:17:00', 23, 28, 18),
  (95, 1, N'Accepted', '2026-12-05T07:54:00', '2026-12-05T16:01:00', 16, 29, 15),
  (96, 1, N'Accepted', '2026-12-03T10:36:00', '2026-12-04T00:44:00', 24, 29, 15),
  (97, 1, N'Accepted', '2026-12-04T05:21:00', '2026-12-05T01:36:00', 7, 29, 15),
  (98, 1, N'Pending', '2026-12-04T08:44:00', NULL, 34, 30, 15),
  (99, 1, N'Accepted', '2026-12-05T07:17:00', '2026-12-05T10:42:00', 5, 30, 15),
  (100, 1, N'Pending', '2026-12-07T07:48:00', NULL, 21, 30, 16),
  (101, 1, N'Accepted', '2026-12-06T07:20:00', '2026-12-06T22:59:00', 37, 30, 16),
  (102, 1, N'Accepted', '2026-12-06T05:04:00', '2026-12-06T23:44:00', 25, 30, 16),
  (103, 1, N'Pending', '2026-12-06T08:15:00', NULL, 4, 31, 4),
  (104, 1, N'Accepted', '2026-12-06T20:45:00', '2026-12-07T09:07:00', 26, 31, 4),
  (105, 1, N'Cancelled', '2026-12-06T18:01:00', '2026-12-07T11:44:00', 38, 31, 4),
  (106, 1, N'Accepted', '2026-12-06T11:09:00', '2026-12-07T00:23:00', 16, 31, 4),
  (107, 1, N'Accepted', '2026-12-06T15:35:00', '2026-12-07T07:19:00', 24, 31, 4),
  (108, 1, N'Pending', '2026-12-06T15:48:00', NULL, 34, 31, 4),
  (109, 1, N'Rejected', '2026-12-06T18:25:00', '2026-12-07T05:25:00', 25, 32, 15),
  (110, 1, N'Rejected', '2026-12-06T12:26:00', '2026-12-07T07:59:00', 23, 32, 16),
  (111, 1, N'Rejected', '2026-12-06T22:20:00', '2026-12-07T01:36:00', 31, 32, 16),
  (112, 1, N'Rejected', '2026-12-06T10:45:00', '2026-12-07T02:05:00', 38, 33, 9),
  (113, 1, N'Cancelled', '2026-12-06T16:59:00', '2026-12-07T06:44:00', 39, 33, 9),
  (114, 1, N'Pending', '2026-12-06T22:09:00', NULL, 16, 33, 9),
  (115, 1, N'Rejected', '2026-12-06T13:40:00', '2026-12-06T18:27:00', 23, 33, 9),
  (116, 1, N'Accepted', '2026-12-06T17:45:00', '2026-12-06T20:11:00', 8, 34, 12),
  (117, 1, N'Accepted', '2026-12-06T17:50:00', '2026-12-07T04:58:00', 30, 34, 12),
  (118, 1, N'Cancelled', '2026-12-06T18:22:00', '2026-12-07T00:46:00', 19, 34, 12),
  (119, 1, N'Accepted', '2026-12-06T21:22:00', '2026-12-07T17:10:00', 33, 34, 12),
  (120, 1, N'Pending', '2026-12-06T10:20:00', NULL, 22, 34, 12),
  (121, 1, N'Cancelled', '2026-12-06T13:25:00', '2026-12-07T10:09:00', 40, 35, 2),
  (122, 1, N'Accepted', '2026-12-06T21:49:00', '2026-12-07T16:21:00', 39, 35, 2),
  (123, 1, N'Accepted', '2026-12-06T08:01:00', '2026-12-06T18:23:00', 24, 35, 2),
  (124, 1, N'Pending', '2026-12-06T16:13:00', NULL, 25, 35, 2),
  (125, 1, N'Pending', '2026-12-06T09:17:00', NULL, 19, 35, 1),
  (126, 1, N'Pending', '2026-12-06T08:36:00', NULL, 8, 35, 2),
  (127, 1, N'Cancelled', '2026-12-06T10:56:00', '2026-12-06T20:22:00', 27, 36, 18),
  (128, 1, N'Accepted', '2026-12-06T14:16:00', '2026-12-07T03:13:00', 30, 36, 17),
  (129, 1, N'Pending', '2026-12-06T14:51:00', NULL, 32, 36, 18),
  (130, 1, N'Cancelled', '2026-12-06T21:28:00', '2026-12-07T11:59:00', 5, 37, 11),
  (131, 1, N'Rejected', '2026-12-06T17:54:00', '2026-12-07T09:39:00', 7, 37, 11),
  (132, 1, N'Rejected', '2026-12-06T22:38:00', '2026-12-07T05:51:00', 40, 38, 12),
  (133, 1, N'Cancelled', '2026-12-06T22:10:00', '2026-12-07T13:19:00', 34, 38, 11),
  (134, 1, N'Rejected', '2026-12-06T15:45:00', '2026-12-07T04:03:00', 30, 38, 12),
  (135, 1, N'Pending', '2026-12-06T19:43:00', NULL, 7, 38, 12),
  (136, 1, N'Cancelled', '2026-12-06T09:22:00', '2026-12-06T14:53:00', 8, 38, 12),
  (137, 1, N'Rejected', '2026-12-06T17:50:00', '2026-12-07T03:11:00', 18, 38, 11),
  (138, 1, N'Rejected', '2026-12-06T17:19:00', '2026-12-07T13:49:00', 26, 39, 15),
  (139, 1, N'Accepted', '2026-12-06T17:04:00', '2026-12-07T01:46:00', 24, 39, 16),
  (140, 1, N'Rejected', '2026-12-06T17:40:00', '2026-12-07T02:15:00', 23, 39, 15),
  (141, 1, N'Pending', '2026-12-06T14:50:00', NULL, 18, 39, 15),
  (142, 1, N'Accepted', '2026-12-06T15:36:00', '2026-12-07T07:24:00', 20, 39, 16),
  (143, 1, N'Pending', '2026-12-06T14:02:00', NULL, 30, 39, 16),
  (144, 1, N'Cancelled', '2026-12-06T08:07:00', '2026-12-06T16:22:00', 30, 40, 17),
  (145, 1, N'Accepted', '2026-12-06T19:28:00', '2026-12-07T05:46:00', 8, 40, 17),
  (146, 1, N'Pending', '2026-12-06T19:27:00', NULL, 18, 40, 18),
  (147, 1, N'Pending', '2026-12-06T19:03:00', NULL, 19, 40, 17),
  (148, 1, N'Pending', '2026-12-06T11:43:00', NULL, 38, 40, 17),
  (149, 1, N'Pending', '2026-12-06T21:40:00', NULL, 20, 40, 17);
SET IDENTITY_INSERT dbo.Booking OFF;

-- Update the trips with their final status
UPDATE dbo.Trip SET Status = N'Completed' WHERE TripID IN (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 25, 26, 27, 28);
UPDATE dbo.Trip SET Status = N'Cancelled' WHERE TripID IN (13, 24, 32, 37);
UPDATE dbo.Trip SET Status = N'In Progress' WHERE TripID IN (29);

-- Part 13: Cost sharing
INSERT INTO dbo.CostShare (Amount, PaymentMethod, PaymentStatus, PaymentDate, BookingID) VALUES
  (40.00, N'Cash', N'Paid', '2026-10-11T10:09:00', 1),
  (40.00, N'Cash', N'Paid', '2026-10-11T10:36:00', 2),
  (40.00, N'Card', N'Refunded', '2026-10-09T15:13:00', 3),
  (80.00, N'Cash', N'Paid', '2026-10-14T08:12:00', 4),
  (40.00, N'Cash', N'Paid', '2026-10-14T08:14:00', 5),
  (45.00, N'Card', N'Paid', '2026-10-15T18:11:00', 8),
  (45.00, N'Cash', N'Paid', '2026-10-15T17:54:00', 9),
  (20.00, N'Cash', N'Paid', '2026-10-17T07:23:00', 12),
  (20.00, N'Cash', N'Paid', '2026-10-17T07:26:00', 13),
  (40.00, N'Cash', N'Paid', '2026-10-17T07:33:00', 14),
  (35.00, N'Cash', N'Paid', '2026-10-18T15:32:00', 17),
  (35.00, N'Cash', N'Paid', '2026-10-18T15:20:00', 18),
  (35.00, N'Cash', N'Paid', '2026-10-22T08:05:00', 19),
  (35.00, N'Wallet', N'Pending', NULL, 20),
  (45.00, N'Wallet', N'Pending', NULL, 22),
  (45.00, N'Cash', N'Paid', '2026-10-23T15:31:00', 23),
  (70.00, N'Card', N'Paid', '2026-10-25T09:51:00', 26),
  (70.00, N'Wallet', N'Paid', '2026-10-25T10:02:00', 27),
  (70.00, N'Wallet', N'Paid', '2026-10-25T09:53:00', 28),
  (70.00, N'Card', N'Paid', '2026-10-26T07:59:00', 29),
  (70.00, N'Cash', N'Paid', '2026-10-26T08:15:00', 30),
  (40.00, N'Card', N'Paid', '2026-11-09T18:22:00', 31),
  (20.00, N'Cash', N'Paid', '2026-11-09T18:43:00', 32),
  (60.00, N'Wallet', N'Paid', '2026-11-11T18:30:00', 34),
  (60.00, N'Card', N'Paid', '2026-11-11T18:16:00', 35),
  (50.00, N'Cash', N'Paid', '2026-11-11T19:14:00', 36),
  (50.00, N'Cash', N'Paid', '2026-11-11T19:30:00', 37),
  (50.00, N'Wallet', N'Paid', '2026-11-11T19:26:00', 38),
  (20.00, N'Cash', N'Paid', '2026-11-14T16:06:00', 41),
  (20.00, N'Wallet', N'Paid', '2026-11-14T16:21:00', 42),
  (20.00, N'Card', N'Paid', '2026-11-14T16:40:00', 43),
  (20.00, N'Wallet', N'Refunded', '2026-11-12T13:31:00', 44),
  (35.00, N'Wallet', N'Paid', '2026-11-15T07:51:00', 46),
  (35.00, N'Wallet', N'Paid', '2026-11-15T07:53:00', 47),
  (35.00, N'Cash', N'Paid', '2026-11-15T07:46:00', 48),
  (35.00, N'Cash', N'Paid', '2026-11-15T07:44:00', 49),
  (30.00, N'Card', N'Pending', NULL, 50),
  (30.00, N'Card', N'Paid', '2026-11-18T18:49:00', 51),
  (30.00, N'Wallet', N'Paid', '2026-11-19T09:13:00', 53),
  (30.00, N'Cash', N'Pending', NULL, 54),
  (40.00, N'Card', N'Pending', NULL, 57),
  (40.00, N'Wallet', N'Paid', '2026-11-21T09:22:00', 58),
  (45.00, N'Cash', N'Paid', '2026-11-22T18:27:00', 60),
  (45.00, N'Cash', N'Paid', '2026-11-22T18:25:00', 61),
  (20.00, N'Card', N'Paid', '2026-11-22T18:57:00', 63),
  (20.00, N'Wallet', N'Paid', '2026-11-22T18:41:00', 64),
  (20.00, N'Card', N'Refunded', '2026-11-18T14:59:00', 65),
  (140.00, N'Cash', N'Paid', '2026-11-22T09:07:00', 67),
  (70.00, N'Cash', N'Paid', '2026-11-22T09:12:00', 68),
  (45.00, N'Card', N'Paid', '2026-11-22T07:43:00', 70),
  (45.00, N'Cash', N'Paid', '2026-11-22T07:40:00', 71),
  (20.00, N'Wallet', N'Paid', '2026-11-24T16:01:00', 73),
  (40.00, N'Cash', N'Paid', '2026-11-24T15:55:00', 74),
  (50.00, N'Cash', N'Paid', '2026-11-29T09:13:00', 79),
  (50.00, N'Cash', N'Paid', '2026-11-29T09:39:00', 80),
  (50.00, N'Card', N'Pending', NULL, 81),
  (50.00, N'Card', N'Paid', '2026-11-29T09:09:00', 82),
  (25.00, N'Card', N'Paid', '2026-11-30T07:50:00', 83),
  (25.00, N'Cash', N'Paid', '2026-11-30T08:16:00', 84),
  (25.00, N'Cash', N'Paid', '2026-12-02T10:04:00', 87),
  (25.00, N'Card', N'Paid', '2026-12-02T09:54:00', 88),
  (25.00, N'Wallet', N'Paid', '2026-12-02T09:52:00', 89),
  (25.00, N'Wallet', N'Paid', '2026-12-05T17:04:00', 91),
  (25.00, N'Card', N'Paid', '2026-12-05T17:06:00', 92),
  (50.00, N'Cash', N'Paid', '2026-12-05T17:07:00', 93),
  (35.00, N'Card', N'Pending', NULL, 95),
  (35.00, N'Cash', N'Pending', NULL, 96),
  (35.00, N'Card', N'Pending', NULL, 97),
  (20.00, N'Cash', N'Pending', NULL, 99),
  (20.00, N'Wallet', N'Pending', NULL, 101),
  (20.00, N'Cash', N'Pending', NULL, 102),
  (30.00, N'Card', N'Pending', NULL, 104),
  (30.00, N'Card', N'Pending', NULL, 106),
  (30.00, N'Wallet', N'Pending', NULL, 107),
  (30.00, N'Cash', N'Pending', NULL, 116),
  (30.00, N'Cash', N'Pending', NULL, 117),
  (30.00, N'Wallet', N'Refunded', '2026-12-07T02:46:00', 118),
  (30.00, N'Cash', N'Pending', NULL, 119),
  (25.00, N'Card', N'Refunded', '2026-12-07T12:09:00', 121),
  (25.00, N'Cash', N'Pending', NULL, 122),
  (25.00, N'Wallet', N'Pending', NULL, 123),
  (40.00, N'Cash', N'Pending', NULL, 128),
  (40.00, N'Wallet', N'Refunded', '2026-12-06T16:53:00', 136),
  (40.00, N'Wallet', N'Pending', NULL, 139),
  (40.00, N'Wallet', N'Pending', NULL, 142),
  (20.00, N'Cash', N'Pending', NULL, 145);

-- Part 14: Ratings
INSERT INTO dbo.Rating (Score, Comment, RatingDate, RatingType, BookingID) VALUES
  (3, N'Car was fine, route was long', '2026-10-11T12:45:00', N'PassengerToDriver', 1),
  (4, N'Respectful and friendly', '2026-10-12T13:45:00', N'DriverToPassenger', 1),
  (3, NULL, '2026-10-12T02:45:00', N'PassengerToDriver', 2),
  (4, N'Polite passenger', '2026-10-14T10:45:00', N'DriverToPassenger', 4),
  (4, NULL, '2026-10-14T20:45:00', N'DriverToPassenger', 5),
  (5, N'Good price and comfortable', '2026-10-16T07:15:00', N'PassengerToDriver', 8),
  (3, NULL, '2026-10-16T23:15:00', N'DriverToPassenger', 8),
  (4, N'Nice conversation, thank you', '2026-10-16T12:15:00', N'PassengerToDriver', 9),
  (5, N'Polite passenger', '2026-10-16T23:15:00', N'DriverToPassenger', 9),
  (4, N'Nice conversation, thank you', '2026-10-17T11:00:00', N'PassengerToDriver', 12),
  (5, N'Safe driving and friendly', '2026-10-18T12:00:00', N'PassengerToDriver', 13),
  (5, NULL, '2026-10-17T23:00:00', N'DriverToPassenger', 14),
  (3, N'Was a few minutes late', '2026-10-18T18:00:00', N'DriverToPassenger', 17),
  (3, N'Okay trip, a bit late', '2026-10-19T04:00:00', N'PassengerToDriver', 18),
  (5, N'Respectful and friendly', '2026-10-19T12:00:00', N'DriverToPassenger', 18),
  (5, NULL, '2026-10-22T15:30:00', N'PassengerToDriver', 19),
  (4, N'Polite passenger', '2026-10-24T05:00:00', N'DriverToPassenger', 23),
  (3, NULL, '2026-10-25T14:15:00', N'PassengerToDriver', 26),
  (5, N'Respectful and friendly', '2026-10-26T06:15:00', N'DriverToPassenger', 26),
  (3, NULL, '2026-10-25T13:15:00', N'PassengerToDriver', 27),
  (3, NULL, '2026-10-27T10:15:00', N'PassengerToDriver', 29),
  (4, N'On time and respectful', '2026-11-10T13:00:00', N'PassengerToDriver', 31),
  (4, N'Polite passenger', '2026-11-10T02:00:00', N'DriverToPassenger', 31),
  (4, NULL, '2026-11-10T14:00:00', N'PassengerToDriver', 32),
  (4, N'Great ride, very punctual', '2026-11-11T20:30:00', N'PassengerToDriver', 34),
  (5, NULL, '2026-11-12T16:30:00', N'DriverToPassenger', 34),
  (4, N'Safe driving and friendly', '2026-11-12T04:30:00', N'PassengerToDriver', 35),
  (4, NULL, '2026-11-11T20:30:00', N'DriverToPassenger', 35),
  (5, NULL, '2026-11-12T16:30:00', N'PassengerToDriver', 36),
  (5, N'Respectful and friendly', '2026-11-12T12:30:00', N'DriverToPassenger', 36),
  (5, N'Great ride, very punctual', '2026-11-12T15:30:00', N'PassengerToDriver', 37),
  (5, N'Safe driving and friendly', '2026-11-12T22:30:00', N'PassengerToDriver', 38),
  (4, NULL, '2026-11-15T12:45:00', N'PassengerToDriver', 41),
  (5, N'On time, no problems', '2026-11-15T16:45:00', N'DriverToPassenger', 41),
  (5, N'Good price and comfortable', '2026-11-15T20:45:00', N'PassengerToDriver', 42),
  (5, N'Good price and comfortable', '2026-11-15T03:45:00', N'PassengerToDriver', 43),
  (5, N'Polite passenger', '2026-11-16T07:00:00', N'DriverToPassenger', 46),
  (5, NULL, '2026-11-16T00:00:00', N'PassengerToDriver', 47),
  (5, N'Polite passenger', '2026-11-15T15:00:00', N'DriverToPassenger', 47),
  (5, NULL, '2026-11-15T13:00:00', N'PassengerToDriver', 48),
  (3, N'Was a few minutes late', '2026-11-16T06:00:00', N'DriverToPassenger', 49),
  (5, N'Clean car and smooth trip', '2026-11-19T20:00:00', N'PassengerToDriver', 50),
  (5, N'Safe driving and friendly', '2026-11-19T15:00:00', N'PassengerToDriver', 51),
  (4, NULL, '2026-11-20T10:15:00', N'PassengerToDriver', 53),
  (5, N'Good price and comfortable', '2026-11-20T05:15:00', N'PassengerToDriver', 54),
  (5, N'On time, no problems', '2026-11-20T09:15:00', N'DriverToPassenger', 54),
  (4, N'Good price and comfortable', '2026-11-21T17:00:00', N'PassengerToDriver', 57),
  (4, N'Good price and comfortable', '2026-11-23T21:30:00', N'PassengerToDriver', 60),
  (3, N'Car was fine, route was long', '2026-11-23T13:30:00', N'PassengerToDriver', 61),
  (5, N'Respectful and friendly', '2026-11-23T20:30:00', N'DriverToPassenger', 61),
  (4, N'On time and respectful', '2026-11-24T00:00:00', N'PassengerToDriver', 63),
  (3, N'Average ride', '2026-11-23T15:00:00', N'PassengerToDriver', 64),
  (5, N'Respectful and friendly', '2026-11-23T14:00:00', N'DriverToPassenger', 64),
  (3, N'Car was fine, route was long', '2026-11-23T00:15:00', N'PassengerToDriver', 68),
  (4, NULL, '2026-11-22T12:15:00', N'DriverToPassenger', 68),
  (4, N'Polite passenger', '2026-11-23T04:00:00', N'DriverToPassenger', 70),
  (4, NULL, '2026-11-22T13:00:00', N'PassengerToDriver', 71),
  (4, NULL, '2026-11-23T13:00:00', N'DriverToPassenger', 71),
  (4, NULL, '2026-11-25T16:30:00', N'PassengerToDriver', 73),
  (5, NULL, '2026-11-24T21:30:00', N'DriverToPassenger', 74),
  (3, N'Average ride', '2026-11-29T22:45:00', N'PassengerToDriver', 79),
  (4, NULL, '2026-11-29T12:45:00', N'PassengerToDriver', 80),
  (3, NULL, '2026-11-29T10:45:00', N'DriverToPassenger', 80),
  (5, N'Safe driving and friendly', '2026-11-30T09:45:00', N'PassengerToDriver', 81),
  (4, N'On time, no problems', '2026-11-30T13:45:00', N'DriverToPassenger', 81),
  (4, N'On time and respectful', '2026-11-29T21:45:00', N'PassengerToDriver', 82),
  (4, N'Respectful and friendly', '2026-11-30T07:45:00', N'DriverToPassenger', 82),
  (3, NULL, '2026-11-30T09:30:00', N'PassengerToDriver', 83),
  (3, N'Average ride', '2026-12-01T08:30:00', N'PassengerToDriver', 84),
  (5, NULL, '2026-12-01T13:30:00', N'DriverToPassenger', 84),
  (3, N'Okay trip, a bit late', '2026-12-03T15:15:00', N'PassengerToDriver', 87),
  (3, N'Average ride', '2026-12-03T10:15:00', N'PassengerToDriver', 89),
  (4, N'Clean car and smooth trip', '2026-12-06T12:30:00', N'PassengerToDriver', 91),
  (3, NULL, '2026-12-06T07:30:00', N'DriverToPassenger', 91),
  (5, N'Safe driving and friendly', '2026-12-06T14:30:00', N'PassengerToDriver', 92),
  (4, NULL, '2026-12-06T18:30:00', N'DriverToPassenger', 92),
  (4, N'Good price and comfortable', '2026-12-06T16:30:00', N'PassengerToDriver', 93),
  (4, N'On time, no problems', '2026-12-06T18:30:00', N'DriverToPassenger', 93);

-- Part 15: Complaints
INSERT INTO dbo.Complaint (Type, Description, Status, SubmissionDate, ResolutionNote, ResolutionDate, ReporterID, ReportedUserID, TripID, BookingID, ResolvedByAdminID) VALUES
  (N'Wrong Pickup Point', N'The pickup was not at the public point shown in the trip.', N'Open', '2026-11-26T00:00:00', NULL, NULL, 6, 5, 23, 74, NULL),
  (N'Wrong Pickup Point', N'The pickup was not at the public point shown in the trip.', N'Open', '2026-11-26T11:00:00', NULL, NULL, 38, 5, 23, 73, NULL),
  (N'Rude Behavior', N'The behavior during the trip was disrespectful.', N'Open', '2026-10-24T03:00:00', NULL, NULL, 4, 7, 7, 23, NULL),
  (N'Late Arrival', N'The other party arrived much later than the agreed time.', N'Under Review', '2026-11-22T22:00:00', NULL, NULL, 29, 7, 20, 64, NULL),
  (N'Payment Issue', N'There was a disagreement about the amount paid for the trip.', N'Under Review', '2026-10-19T12:00:00', NULL, NULL, 39, 4, 4, 12, NULL),
  (N'Payment Issue', N'There was a disagreement about the amount paid for the trip.', N'Resolved', '2026-11-13T02:00:00', N'Warning sent to the reported user.', '2026-11-14T05:00:00', 7, 16, 11, 34, 1),
  (N'No Show', N'The other party did not show up at the pickup point.', N'Resolved', '2026-10-18T19:00:00', N'Warning sent to the reported user.', '2026-10-22T22:00:00', 6, 4, 4, 13, 3),
  (N'Unsafe Driving', N'The driving was unsafe and made the passengers uncomfortable.', N'Resolved', '2026-10-25T02:00:00', N'Warning sent to the reported user.', '2026-10-29T05:00:00', 20, 7, 7, 22, 3),
  (N'Rude Behavior', N'The behavior during the trip was disrespectful.', N'Resolved', '2026-11-30T22:00:00', N'Warning sent to the reported user.', '2026-12-05T01:00:00', 9, 22, 25, 81, 1),
  (N'Late Arrival', N'The other party arrived much later than the agreed time.', N'Resolved', '2026-11-23T08:00:00', N'Warning sent to the reported user.', '2026-11-26T11:00:00', 9, 36, 18, 58, 3),
  (N'Late Arrival', N'The other party arrived much later than the agreed time.', N'Rejected', '2026-11-16T17:00:00', N'No violation found after review.', '2026-11-18T20:00:00', 25, 14, 15, 49, 1),
  (N'Payment Issue', N'There was a disagreement about the amount paid for the trip.', N'Rejected', '2026-10-23T02:00:00', N'No violation found after review.', '2026-10-25T05:00:00', 24, 14, 6, 20, 1),
  (N'Other', N'User profile photo and details look suspicious.', N'Open', '2026-12-05T18:30:00', NULL, NULL, 20, 37, NULL, NULL, NULL),
  (N'Rude Behavior', N'Rude messages were sent after the trip ended.', N'Under Review', '2026-12-04T13:10:00', NULL, NULL, 18, 36, NULL, NULL, NULL);

-- Part 16: Saved pickup points
INSERT INTO dbo.SavedPickupPoint (PassengerID, PointID) VALUES
  (4, 7),
  (4, 11),
  (4, 19),
  (7, 4),
  (7, 14),
  (8, 2),
  (16, 8),
  (16, 12),
  (16, 19),
  (17, 2),
  (17, 10),
  (18, 9),
  (18, 11),
  (18, 19),
  (19, 9),
  (19, 19),
  (21, 3),
  (21, 6),
  (22, 1),
  (22, 10),
  (23, 7),
  (23, 19),
  (25, 10),
  (25, 19),
  (25, 20),
  (27, 1),
  (27, 6),
  (27, 15),
  (28, 16),
  (31, 7),
  (31, 10),
  (31, 17),
  (32, 7),
  (32, 10),
  (32, 12),
  (33, 16),
  (34, 19),
  (35, 14),
  (36, 13),
  (37, 2),
  (37, 10),
  (39, 19),
  (40, 1),
  (40, 7);

-- Part 17: Saved routes
INSERT INTO dbo.SavedRoute (PassengerID, PointID, UniversityID, Direction) VALUES
  (4, 7, 2, N'To Campus'),
  (7, 3, 2, N'To Campus'),
  (7, 13, 2, N'To Campus'),
  (8, 13, 3, N'To Campus'),
  (17, 16, 5, N'From Campus'),
  (19, 15, 1, N'From Campus'),
  (21, 16, 1, N'From Campus'),
  (22, 8, 1, N'To Campus'),
  (23, 15, 5, N'From Campus'),
  (24, 17, 2, N'From Campus'),
  (25, 4, 5, N'From Campus'),
  (25, 19, 5, N'From Campus'),
  (26, 3, 2, N'To Campus'),
  (26, 8, 2, N'From Campus'),
  (28, 6, 3, N'From Campus'),
  (31, 9, 4, N'To Campus'),
  (33, 5, 3, N'To Campus'),
  (35, 9, 5, N'To Campus'),
  (36, 2, 1, N'From Campus'),
  (36, 5, 1, N'To Campus'),
  (38, 20, 4, N'To Campus'),
  (40, 11, 4, N'From Campus');

COMMIT TRANSACTION;
GO

-- Check the number of rows in each table
SELECT 'University' AS TableName, COUNT(*) AS [Rows] FROM dbo.University
UNION ALL
SELECT 'Area' AS TableName, COUNT(*) AS [Rows] FROM dbo.Area
UNION ALL
SELECT 'PickupPoint' AS TableName, COUNT(*) AS [Rows] FROM dbo.PickupPoint
UNION ALL
SELECT 'Users' AS TableName, COUNT(*) AS [Rows] FROM dbo.Users
UNION ALL
SELECT 'Admin' AS TableName, COUNT(*) AS [Rows] FROM dbo.Admin
UNION ALL
SELECT 'Passenger' AS TableName, COUNT(*) AS [Rows] FROM dbo.Passenger
UNION ALL
SELECT 'Driver' AS TableName, COUNT(*) AS [Rows] FROM dbo.Driver
UNION ALL
SELECT 'Vehicle' AS TableName, COUNT(*) AS [Rows] FROM dbo.Vehicle
UNION ALL
SELECT 'RecurringSchedule' AS TableName, COUNT(*) AS [Rows] FROM dbo.RecurringSchedule
UNION ALL
SELECT 'ScheduleDay' AS TableName, COUNT(*) AS [Rows] FROM dbo.ScheduleDay
UNION ALL
SELECT 'Trip' AS TableName, COUNT(*) AS [Rows] FROM dbo.Trip
UNION ALL
SELECT 'Booking' AS TableName, COUNT(*) AS [Rows] FROM dbo.Booking
UNION ALL
SELECT 'CostShare' AS TableName, COUNT(*) AS [Rows] FROM dbo.CostShare
UNION ALL
SELECT 'Rating' AS TableName, COUNT(*) AS [Rows] FROM dbo.Rating
UNION ALL
SELECT 'Complaint' AS TableName, COUNT(*) AS [Rows] FROM dbo.Complaint
UNION ALL
SELECT 'SavedPickupPoint' AS TableName, COUNT(*) AS [Rows] FROM dbo.SavedPickupPoint
UNION ALL
SELECT 'SavedRoute' AS TableName, COUNT(*) AS [Rows] FROM dbo.SavedRoute;