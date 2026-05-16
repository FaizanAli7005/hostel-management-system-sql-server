USE master;
GO

IF DB_ID('HostelManagementDB') IS NULL
BEGIN
    CREATE DATABASE HostelManagementDB;
END
GO

USE HostelManagementDB;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

IF OBJECT_ID('dbo.trg_Allocations_SyncRoomStudent', 'TR') IS NOT NULL DROP TRIGGER dbo.trg_Allocations_SyncRoomStudent;
IF OBJECT_ID('dbo.trg_Payments_SetStatus', 'TR') IS NOT NULL DROP TRIGGER dbo.trg_Payments_SetStatus;
IF OBJECT_ID('dbo.trg_Complaints_Audit', 'TR') IS NOT NULL DROP TRIGGER dbo.trg_Complaints_Audit;
GO

DROP VIEW IF EXISTS dbo.vwMessStudents;
DROP VIEW IF EXISTS dbo.vwStudentProfile;
DROP VIEW IF EXISTS dbo.vwComplaintReport;
DROP VIEW IF EXISTS dbo.vwRevenueReport;
DROP VIEW IF EXISTS dbo.vwOccupancyReport;
GO

DROP PROCEDURE IF EXISTS dbo.spEnrollMessStudent;
DROP PROCEDURE IF EXISTS dbo.spCreateMessCharge;
DROP PROCEDURE IF EXISTS dbo.spUpsertMessMenu;
DROP PROCEDURE IF EXISTS dbo.spCreateMessAttendance;
DROP PROCEDURE IF EXISTS dbo.spMarkPaymentPaid;
DROP PROCEDURE IF EXISTS dbo.spCreatePaymentWithAllocation;
DROP PROCEDURE IF EXISTS dbo.spCreatePayment;
DROP PROCEDURE IF EXISTS dbo.spUpdateComplaintStatus;
DROP PROCEDURE IF EXISTS dbo.spCreateComplaint;
DROP PROCEDURE IF EXISTS dbo.spDeallocateRoom;
DROP PROCEDURE IF EXISTS dbo.spAllocateRoom;
DROP PROCEDURE IF EXISTS dbo.spDeleteRoom;
DROP PROCEDURE IF EXISTS dbo.spUpdateRoom;
DROP PROCEDURE IF EXISTS dbo.spCreateRoom;
DROP PROCEDURE IF EXISTS dbo.spUpdateStudent;
DROP PROCEDURE IF EXISTS dbo.spCreateStudent;
DROP PROCEDURE IF EXISTS dbo.spDeleteNotice;
DROP PROCEDURE IF EXISTS dbo.spCreateNotice;
DROP PROCEDURE IF EXISTS dbo.spToggleUserStatus;
DROP PROCEDURE IF EXISTS dbo.spCreateUser;
DROP PROCEDURE IF EXISTS dbo.spSignupUser;
DROP PROCEDURE IF EXISTS dbo.spLoginUser;
DROP PROCEDURE IF EXISTS dbo.spGetMess;
DROP PROCEDURE IF EXISTS dbo.spGetReports;
DROP PROCEDURE IF EXISTS dbo.spGetPayments;
DROP PROCEDURE IF EXISTS dbo.spGetComplaints;
DROP PROCEDURE IF EXISTS dbo.spGetAllocations;
DROP PROCEDURE IF EXISTS dbo.spGetStudents;
DROP PROCEDURE IF EXISTS dbo.spGetRooms;
DROP PROCEDURE IF EXISTS dbo.spGetUsers;
DROP PROCEDURE IF EXISTS dbo.spGetNotices;
GO

DROP FUNCTION IF EXISTS dbo.fnRoomStatus;
DROP FUNCTION IF EXISTS dbo.fnPaymentStatus;
GO

DROP TABLE IF EXISTS dbo.AuditLog;
DROP TABLE IF EXISTS dbo.MessAttendance;
DROP TABLE IF EXISTS dbo.MessMenu;
DROP TABLE IF EXISTS dbo.MessEnrollments;
DROP TABLE IF EXISTS dbo.MessCharges;
DROP TABLE IF EXISTS dbo.Payments;
DROP TABLE IF EXISTS dbo.Complaints;
DROP TABLE IF EXISTS dbo.Notices;
DROP TABLE IF EXISTS dbo.Allocations;
DROP TABLE IF EXISTS dbo.Students;
DROP TABLE IF EXISTS dbo.Rooms;
DROP TABLE IF EXISTS dbo.Users;
GO

CREATE TABLE dbo.Users (
    UserId INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Username NVARCHAR(50) NOT NULL,
    PasswordHash NVARCHAR(255) NOT NULL,
    RoleName NVARCHAR(30) NOT NULL,
    Email NVARCHAR(120) NULL,
    StudentCode NVARCHAR(20) NULL,
    Status NVARCHAR(20) NOT NULL CONSTRAINT DF_Users_Status DEFAULT 'Active',
    CreatedAt DATETIME2 NOT NULL CONSTRAINT DF_Users_CreatedAt DEFAULT SYSDATETIME(),
    UpdatedAt DATETIME2 NULL,
    CONSTRAINT UQ_Users_Username UNIQUE (Username),
    CONSTRAINT CK_Users_Role CHECK (RoleName IN ('Admin','Warden','Student','Payment Clerk','Mess Staff')),
    CONSTRAINT CK_Users_Status CHECK (Status IN ('Active','Inactive'))
);

CREATE TABLE dbo.Rooms (
    RoomId INT IDENTITY(1,1) PRIMARY KEY,
    RoomNumber NVARCHAR(20) NOT NULL,
    Block NVARCHAR(20) NOT NULL,
    RoomType NVARCHAR(30) NOT NULL CONSTRAINT DF_Rooms_Type DEFAULT 'Standard',
    Capacity INT NOT NULL,
    Occupied INT NOT NULL CONSTRAINT DF_Rooms_Occupied DEFAULT 0,
    Status NVARCHAR(20) NOT NULL CONSTRAINT DF_Rooms_Status DEFAULT 'Vacant',
    CreatedAt DATETIME2 NOT NULL CONSTRAINT DF_Rooms_CreatedAt DEFAULT SYSDATETIME(),
    CONSTRAINT UQ_Rooms_RoomNumber UNIQUE (RoomNumber),
    CONSTRAINT CK_Rooms_Capacity CHECK (Capacity > 0),
    CONSTRAINT CK_Rooms_Occupied CHECK (Occupied >= 0 AND Occupied <= Capacity),
    CONSTRAINT CK_Rooms_Status CHECK (Status IN ('Vacant','Available','Full'))
);

CREATE TABLE dbo.Students (
    StudentId INT IDENTITY(1,1) PRIMARY KEY,
    StudentCode NVARCHAR(20) NOT NULL,
    StudentName NVARCHAR(100) NOT NULL,
    Course NVARCHAR(80) NULL,
    StudyYear NVARCHAR(20) NULL,
    Phone NVARCHAR(30) NULL,
    Email NVARCHAR(120) NULL,
    RoomNumber NVARCHAR(20) NULL,
    Block NVARCHAR(20) NULL,
    JoinDate DATE NULL,
    Status NVARCHAR(20) NOT NULL CONSTRAINT DF_Students_Status DEFAULT 'Active',
    CreatedAt DATETIME2 NOT NULL CONSTRAINT DF_Students_CreatedAt DEFAULT SYSDATETIME(),
    CONSTRAINT UQ_Students_StudentCode UNIQUE (StudentCode),
    CONSTRAINT CK_Students_Status CHECK (Status IN ('Active','Inactive'))
);

CREATE TABLE dbo.Allocations (
    AllocationId INT IDENTITY(1,1) PRIMARY KEY,
    StudentId INT NOT NULL,
    RoomId INT NOT NULL,
    AllocationDate DATE NOT NULL CONSTRAINT DF_Allocations_Date DEFAULT CONVERT(DATE, GETDATE()),
    Status NVARCHAR(20) NOT NULL CONSTRAINT DF_Allocations_Status DEFAULT 'Active',
    Reason NVARCHAR(250) NULL,
    DeallocatedAt DATETIME2 NULL,
    CreatedAt DATETIME2 NOT NULL CONSTRAINT DF_Allocations_CreatedAt DEFAULT SYSDATETIME(),
    CONSTRAINT FK_Allocations_Students FOREIGN KEY (StudentId) REFERENCES dbo.Students(StudentId),
    CONSTRAINT FK_Allocations_Rooms FOREIGN KEY (RoomId) REFERENCES dbo.Rooms(RoomId),
    CONSTRAINT CK_Allocations_Status CHECK (Status IN ('Active','Deallocated','Waitlisted'))
);
CREATE UNIQUE INDEX UX_Allocations_ActiveStudent ON dbo.Allocations(StudentId) WHERE Status = 'Active';

CREATE TABLE dbo.Notices (
    NoticeId INT IDENTITY(1,1) PRIMARY KEY,
    Title NVARCHAR(150) NOT NULL,
    Category NVARCHAR(50) NOT NULL CONSTRAINT DF_Notices_Category DEFAULT 'General',
    NoticeDate DATE NOT NULL,
    Content NVARCHAR(MAX) NULL,
    Author NVARCHAR(100) NOT NULL CONSTRAINT DF_Notices_Author DEFAULT 'Admin',
    Status NVARCHAR(20) NOT NULL CONSTRAINT DF_Notices_Status DEFAULT 'Active',
    Published BIT NOT NULL CONSTRAINT DF_Notices_Published DEFAULT 1,
    Important BIT NOT NULL CONSTRAINT DF_Notices_Important DEFAULT 0,
    CreatedAt DATETIME2 NOT NULL CONSTRAINT DF_Notices_CreatedAt DEFAULT SYSDATETIME(),
    CONSTRAINT CK_Notices_Status CHECK (Status IN ('Active','Expired','Inactive'))
);

CREATE TABLE dbo.Complaints (
    ComplaintId INT IDENTITY(1,1) PRIMARY KEY,
    StudentId INT NOT NULL,
    ComplaintType NVARCHAR(60) NOT NULL,
    Description NVARCHAR(500) NOT NULL,
    ComplaintDate DATE NOT NULL CONSTRAINT DF_Complaints_Date DEFAULT CONVERT(DATE, GETDATE()),
    Priority NVARCHAR(20) NOT NULL CONSTRAINT DF_Complaints_Priority DEFAULT 'Medium',
    Status NVARCHAR(20) NOT NULL CONSTRAINT DF_Complaints_Status DEFAULT 'Pending',
    CreatedAt DATETIME2 NOT NULL CONSTRAINT DF_Complaints_CreatedAt DEFAULT SYSDATETIME(),
    UpdatedAt DATETIME2 NULL,
    CONSTRAINT FK_Complaints_Students FOREIGN KEY (StudentId) REFERENCES dbo.Students(StudentId),
    CONSTRAINT CK_Complaints_Priority CHECK (Priority IN ('Low','Medium','High')),
    CONSTRAINT CK_Complaints_Status CHECK (Status IN ('Pending','In Progress','Resolved'))
);

CREATE TABLE dbo.Payments (
    PaymentId INT IDENTITY(1,1) PRIMARY KEY,
    StudentId INT NOT NULL,
    FeeMonth NVARCHAR(30) NOT NULL,
    Amount DECIMAL(12,2) NOT NULL,
    Paid DECIMAL(12,2) NOT NULL CONSTRAINT DF_Payments_Paid DEFAULT 0,
    Method NVARCHAR(40) NULL,
    PaymentDate DATE NULL,
    TransactionId NVARCHAR(80) NULL,
    Status NVARCHAR(20) NOT NULL CONSTRAINT DF_Payments_Status DEFAULT 'Unpaid',
    CreatedAt DATETIME2 NOT NULL CONSTRAINT DF_Payments_CreatedAt DEFAULT SYSDATETIME(),
    UpdatedAt DATETIME2 NULL,
    CONSTRAINT FK_Payments_Students FOREIGN KEY (StudentId) REFERENCES dbo.Students(StudentId),
    CONSTRAINT CK_Payments_Amount CHECK (Amount > 0),
    CONSTRAINT CK_Payments_Paid CHECK (Paid >= 0 AND Paid <= Amount),
    CONSTRAINT CK_Payments_Status CHECK (Status IN ('Paid','Partial','Unpaid','Overdue'))
);

CREATE TABLE dbo.MessCharges (
    ChargeId INT IDENTITY(1,1) PRIMARY KEY,
    PlanName NVARCHAR(60) NOT NULL,
    MonthlyAmount DECIMAL(12,2) NOT NULL,
    Description NVARCHAR(250) NULL,
    Status NVARCHAR(20) NOT NULL CONSTRAINT DF_MessCharges_Status DEFAULT 'Active',
    CONSTRAINT UQ_MessCharges_PlanName UNIQUE (PlanName),
    CONSTRAINT CK_MessCharges_Amount CHECK (MonthlyAmount >= 0),
    CONSTRAINT CK_MessCharges_Status CHECK (Status IN ('Active','Inactive'))
);

CREATE TABLE dbo.MessEnrollments (
    EnrollmentId INT IDENTITY(1,1) PRIMARY KEY,
    StudentId INT NOT NULL,
    ChargeId INT NOT NULL,
    FeeStatus NVARCHAR(20) NOT NULL CONSTRAINT DF_MessEnrollments_FeeStatus DEFAULT 'Unpaid',
    EnrolledDate DATE NOT NULL,
    Status NVARCHAR(20) NOT NULL CONSTRAINT DF_MessEnrollments_Status DEFAULT 'Active',
    CONSTRAINT FK_MessEnrollments_Students FOREIGN KEY (StudentId) REFERENCES dbo.Students(StudentId),
    CONSTRAINT FK_MessEnrollments_Charges FOREIGN KEY (ChargeId) REFERENCES dbo.MessCharges(ChargeId),
    CONSTRAINT CK_MessEnrollments_Status CHECK (Status IN ('Active','Inactive')),
    CONSTRAINT CK_MessEnrollments_FeeStatus CHECK (FeeStatus IN ('Paid','Partial','Unpaid'))
);
CREATE UNIQUE INDEX UX_MessEnrollments_ActiveStudent ON dbo.MessEnrollments(StudentId) WHERE Status = 'Active';

CREATE TABLE dbo.MessMenu (
    MenuId INT IDENTITY(1,1) PRIMARY KEY,
    MenuDay NVARCHAR(20) NOT NULL,
    Breakfast NVARCHAR(250) NULL,
    Lunch NVARCHAR(250) NULL,
    Snacks NVARCHAR(250) NULL,
    Dinner NVARCHAR(250) NULL,
    CONSTRAINT UQ_MessMenu_Day UNIQUE (MenuDay)
);

CREATE TABLE dbo.MessAttendance (
    AttendanceId INT IDENTITY(1,1) PRIMARY KEY,
    AttendanceDate DATE NOT NULL,
    Meal NVARCHAR(30) NOT NULL,
    PresentCount INT NOT NULL,
    AbsentCount INT NOT NULL,
    TotalCount INT NOT NULL,
    CreatedAt DATETIME2 NOT NULL CONSTRAINT DF_MessAttendance_CreatedAt DEFAULT SYSDATETIME(),
    CONSTRAINT CK_MessAttendance_Counts CHECK (PresentCount >= 0 AND AbsentCount >= 0 AND TotalCount >= 0 AND PresentCount + AbsentCount = TotalCount)
);

CREATE TABLE dbo.AuditLog (
    AuditId INT IDENTITY(1,1) PRIMARY KEY,
    EntityName NVARCHAR(60) NOT NULL,
    EntityId INT NOT NULL,
    ActionName NVARCHAR(40) NOT NULL,
    Details NVARCHAR(500) NULL,
    CreatedAt DATETIME2 NOT NULL CONSTRAINT DF_AuditLog_CreatedAt DEFAULT SYSDATETIME()
);
GO

CREATE FUNCTION dbo.fnRoomStatus (@occupied INT, @capacity INT)
RETURNS NVARCHAR(20)
AS
BEGIN
    RETURN CASE
        WHEN ISNULL(@occupied, 0) <= 0 THEN 'Vacant'
        WHEN @occupied >= @capacity THEN 'Full'
        ELSE 'Available'
    END;
END;
GO

CREATE FUNCTION dbo.fnPaymentStatus (@amount DECIMAL(12,2), @paid DECIMAL(12,2))
RETURNS NVARCHAR(20)
AS
BEGIN
    RETURN CASE
        WHEN ISNULL(@paid, 0) >= ISNULL(@amount, 0) THEN 'Paid'
        WHEN ISNULL(@paid, 0) > 0 THEN 'Partial'
        ELSE 'Unpaid'
    END;
END;
GO

CREATE TRIGGER dbo.trg_Allocations_SyncRoomStudent
ON dbo.Allocations
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE r
    SET Occupied = x.ActiveCount,
        Status = dbo.fnRoomStatus(x.ActiveCount, r.Capacity)
    FROM dbo.Rooms r
    INNER JOIN (
        SELECT RoomId, COUNT(*) AS ActiveCount
        FROM dbo.Allocations
        WHERE Status = 'Active'
        GROUP BY RoomId
    ) x ON x.RoomId = r.RoomId
    WHERE r.RoomId IN (SELECT RoomId FROM inserted UNION SELECT RoomId FROM deleted);

    UPDATE r
    SET Occupied = 0,
        Status = dbo.fnRoomStatus(0, r.Capacity)
    FROM dbo.Rooms r
    WHERE r.RoomId IN (SELECT RoomId FROM inserted UNION SELECT RoomId FROM deleted)
      AND NOT EXISTS (SELECT 1 FROM dbo.Allocations a WHERE a.RoomId = r.RoomId AND a.Status = 'Active');

    UPDATE s
    SET RoomNumber = r.RoomNumber,
        Block = r.Block
    FROM dbo.Students s
    INNER JOIN inserted i ON i.StudentId = s.StudentId
    INNER JOIN dbo.Rooms r ON r.RoomId = i.RoomId
    WHERE i.Status = 'Active';

    UPDATE s
    SET RoomNumber = NULL,
        Block = NULL
    FROM dbo.Students s
    INNER JOIN inserted i ON i.StudentId = s.StudentId
    WHERE i.Status = 'Deallocated';
END;
GO

CREATE TRIGGER dbo.trg_Payments_SetStatus
ON dbo.Payments
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE p
    SET Status = dbo.fnPaymentStatus(p.Amount, p.Paid),
        UpdatedAt = SYSDATETIME()
    FROM dbo.Payments p
    INNER JOIN inserted i ON i.PaymentId = p.PaymentId;
END;
GO

CREATE TRIGGER dbo.trg_Complaints_Audit
ON dbo.Complaints
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.AuditLog (EntityName, EntityId, ActionName, Details)
    SELECT 'Complaint',
           i.ComplaintId,
           CASE WHEN d.ComplaintId IS NULL THEN 'INSERT' ELSE 'UPDATE' END,
           CONCAT('Status=', i.Status, '; Priority=', i.Priority)
    FROM inserted i
    LEFT JOIN deleted d ON d.ComplaintId = i.ComplaintId;
END;
GO

CREATE VIEW dbo.vwOccupancyReport AS
SELECT
    r.Block,
    COUNT(*) AS TotalRooms,
    SUM(r.Capacity) AS TotalCapacity,
    SUM(ISNULL(a.ActiveAllocations, 0)) AS TotalOccupied,
    SUM(r.Capacity - ISNULL(a.ActiveAllocations, 0)) AS AvailableBeds,
    CAST(CASE WHEN SUM(r.Capacity) = 0 THEN 0 ELSE SUM(ISNULL(a.ActiveAllocations, 0)) * 100.0 / SUM(r.Capacity) END AS DECIMAL(5,2)) AS OccupancyRate
FROM dbo.Rooms r
LEFT JOIN (
    SELECT RoomId, COUNT(*) AS ActiveAllocations
    FROM dbo.Allocations
    WHERE Status = 'Active'
    GROUP BY RoomId
) a ON a.RoomId = r.RoomId
GROUP BY r.Block;
GO

CREATE VIEW dbo.vwRevenueReport AS
SELECT
    FeeMonth,
    COUNT(*) AS PaymentRecords,
    SUM(Amount) AS ExpectedAmount,
    SUM(Paid) AS CollectedAmount,
    SUM(Amount - Paid) AS PendingAmount,
    CAST(CASE WHEN SUM(Amount) = 0 THEN 0 ELSE SUM(Paid) * 100.0 / SUM(Amount) END AS DECIMAL(5,2)) AS CollectionRate
FROM dbo.Payments
GROUP BY FeeMonth;
GO

CREATE VIEW dbo.vwComplaintReport AS
SELECT
    Status,
    Priority,
    COUNT(*) AS TotalComplaints
FROM dbo.Complaints
GROUP BY Status, Priority;
GO

CREATE VIEW dbo.vwStudentProfile AS
SELECT
    s.StudentId,
    s.StudentCode,
    s.StudentName,
    s.Course,
    s.StudyYear,
    s.Phone,
    s.Email,
    s.RoomNumber,
    s.Block,
    s.JoinDate,
    s.Status,
    ISNULL(SUM(p.Amount), 0) AS TotalFee,
    ISNULL(SUM(p.Paid), 0) AS PaidFee,
    ISNULL(SUM(p.Amount - p.Paid), 0) AS PendingFee
FROM dbo.Students s
LEFT JOIN dbo.Payments p ON p.StudentId = s.StudentId
GROUP BY s.StudentId, s.StudentCode, s.StudentName, s.Course, s.StudyYear, s.Phone, s.Email, s.RoomNumber, s.Block, s.JoinDate, s.Status;
GO

CREATE VIEW dbo.vwMessStudents AS
SELECT
    me.EnrollmentId,
    s.StudentCode,
    s.StudentName,
    s.RoomNumber,
    mc.PlanName,
    mc.MonthlyAmount,
    me.FeeStatus,
    me.EnrolledDate,
    me.Status
FROM dbo.MessEnrollments me
INNER JOIN dbo.Students s ON s.StudentId = me.StudentId
INNER JOIN dbo.MessCharges mc ON mc.ChargeId = me.ChargeId;
GO

CREATE PROCEDURE dbo.spLoginUser
    @Username NVARCHAR(50),
    @PasswordHash NVARCHAR(255),
    @RoleName NVARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;

    IF NULLIF(LTRIM(RTRIM(@Username)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@PasswordHash)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@RoleName)), '') IS NULL
    BEGIN
        RAISERROR('Invalid input data.', 16, 1);
        RETURN;
    END

    SELECT TOP 1 UserId, FullName, Username, RoleName, Email, StudentCode, Status
    FROM dbo.Users
    WHERE Username = @Username
      AND PasswordHash = @PasswordHash
      AND RoleName = @RoleName
      AND Status = 'Active';
END;
GO

CREATE PROCEDURE dbo.spSignupUser
    @FullName NVARCHAR(100),
    @Username NVARCHAR(50),
    @PasswordHash NVARCHAR(255),
    @RoleName NVARCHAR(30),
    @Email NVARCHAR(120) = NULL,
    @StudentCode NVARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @NewUserId INT;

    IF NULLIF(LTRIM(RTRIM(@FullName)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@Username)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@PasswordHash)), '') IS NULL
    BEGIN
        RAISERROR('Full name, username and password are required.', 16, 1);
        RETURN;
    END

    IF NULLIF(LTRIM(RTRIM(ISNULL(@Email, ''))), '') IS NULL
    BEGIN
        RAISERROR('Email is required.', 16, 1);
        RETURN;
    END

    IF @RoleName NOT IN ('Admin','Warden','Student','Payment Clerk','Mess Staff')
    BEGIN
        RAISERROR('Invalid role selected.', 16, 1);
        RETURN;
    END

    IF @RoleName = 'Student' AND NULLIF(LTRIM(RTRIM(ISNULL(@StudentCode, ''))), '') IS NULL
    BEGIN
        RAISERROR('Student code is required for student users.', 16, 1);
        RETURN;
    END

    IF @RoleName <> 'Student'
    BEGIN
        SET @StudentCode = NULL;
    END

    IF EXISTS (SELECT 1 FROM dbo.Users WHERE Username = @Username)
    BEGIN
        RAISERROR('Username already exists.', 16, 1);
        RETURN;
    END

    IF @RoleName = 'Student' AND EXISTS (SELECT 1 FROM dbo.Users WHERE RoleName = 'Student' AND StudentCode = @StudentCode)
    BEGIN
        RAISERROR('A student account already exists for this student code.', 16, 1);
        RETURN;
    END

    INSERT INTO dbo.Users (FullName, Username, PasswordHash, RoleName, Email, StudentCode)
    VALUES (@FullName, @Username, @PasswordHash, @RoleName, @Email, @StudentCode);

    SET @NewUserId = SCOPE_IDENTITY();

    IF @RoleName = 'Student'
    BEGIN
        IF EXISTS (SELECT 1 FROM dbo.Students WHERE StudentCode = @StudentCode)
        BEGIN
            UPDATE dbo.Students
            SET StudentName = @FullName,
                Email = @Email,
                Status = 'Active'
            WHERE StudentCode = @StudentCode;
        END
        ELSE
        BEGIN
            INSERT INTO dbo.Students (StudentCode, StudentName, Email, JoinDate)
            VALUES (@StudentCode, @FullName, @Email, CONVERT(DATE, GETDATE()));
        END
    END

    INSERT INTO dbo.AuditLog (EntityName, EntityId, ActionName, Details)
    VALUES ('User', @NewUserId, 'CREATE', CONCAT('Username=', @Username, '; Role=', @RoleName));

    SELECT @NewUserId AS NewUserId;
END;
GO

CREATE PROCEDURE dbo.spGetNotices
    @IncludeInactive BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT *
    FROM dbo.Notices
    WHERE @IncludeInactive = 1 OR Status = 'Active'
    ORDER BY Important DESC, NoticeDate DESC, NoticeId DESC;
END;
GO
CREATE PROCEDURE dbo.spGetUsers AS BEGIN SET NOCOUNT ON; SELECT UserId, FullName, Username, RoleName, Email, StudentCode, Status, CreatedAt FROM dbo.Users ORDER BY Username; END;
GO
CREATE PROCEDURE dbo.spGetRooms AS BEGIN SET NOCOUNT ON; SELECT * FROM dbo.Rooms ORDER BY RoomNumber; END;
GO
CREATE PROCEDURE dbo.spGetStudents AS
BEGIN
    SET NOCOUNT ON;
    SELECT s.StudentId, s.StudentCode, s.StudentName, u.Username, s.Course, s.StudyYear, s.Phone, s.Email, s.RoomNumber, s.Block, s.JoinDate, s.Status, u.Status AS AccountStatus, s.CreatedAt
    FROM dbo.Students s
    LEFT JOIN dbo.Users u ON u.StudentCode = s.StudentCode AND u.RoleName = 'Student'
    ORDER BY s.StudentCode;
END;
GO
CREATE PROCEDURE dbo.spGetAllocations AS
BEGIN
    SET NOCOUNT ON;
    SELECT a.AllocationId, s.StudentCode, s.StudentName, r.RoomNumber, r.Block, a.AllocationDate, a.Status, a.Reason, a.DeallocatedAt
    FROM dbo.Allocations a
    INNER JOIN dbo.Students s ON s.StudentId = a.StudentId
    INNER JOIN dbo.Rooms r ON r.RoomId = a.RoomId
    ORDER BY a.CreatedAt DESC;
END;
GO
CREATE PROCEDURE dbo.spGetComplaints
    @StudentCode NVARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.ComplaintId, s.StudentCode, s.StudentName, s.RoomNumber, c.ComplaintType, c.Description, c.ComplaintDate, c.Priority, c.Status
    FROM dbo.Complaints c
    INNER JOIN dbo.Students s ON s.StudentId = c.StudentId
    WHERE @StudentCode IS NULL OR s.StudentCode = @StudentCode
    ORDER BY c.CreatedAt DESC;
END;
GO
CREATE PROCEDURE dbo.spGetPayments
    @StudentCode NVARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.PaymentId, s.StudentCode, s.StudentName, s.RoomNumber, p.FeeMonth, p.Amount, p.Paid, p.Method, p.PaymentDate, p.TransactionId, p.Status
    FROM dbo.Payments p
    INNER JOIN dbo.Students s ON s.StudentId = p.StudentId
    WHERE @StudentCode IS NULL OR s.StudentCode = @StudentCode
    ORDER BY p.CreatedAt DESC;
END;
GO
CREATE PROCEDURE dbo.spGetReports AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.vwOccupancyReport ORDER BY Block;
    SELECT * FROM dbo.vwRevenueReport ORDER BY FeeMonth;
    SELECT * FROM dbo.vwComplaintReport ORDER BY Status, Priority;
    SELECT TOP 100 AuditId, EntityName, EntityId, ActionName, Details, CreatedAt
    FROM dbo.AuditLog
    ORDER BY CreatedAt DESC, AuditId DESC;
END;
GO
CREATE PROCEDURE dbo.spGetMess AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.MessAttendance ORDER BY AttendanceDate DESC, AttendanceId DESC;
    SELECT * FROM dbo.MessMenu ORDER BY CASE MenuDay WHEN 'Monday' THEN 1 WHEN 'Tuesday' THEN 2 WHEN 'Wednesday' THEN 3 WHEN 'Thursday' THEN 4 WHEN 'Friday' THEN 5 WHEN 'Saturday' THEN 6 WHEN 'Sunday' THEN 7 ELSE 8 END;
    SELECT * FROM dbo.MessCharges ORDER BY PlanName;
    SELECT * FROM dbo.vwMessStudents ORDER BY StudentCode;
END;
GO

CREATE PROCEDURE dbo.spCreateUser
    @FullName NVARCHAR(100), @Username NVARCHAR(50), @PasswordHash NVARCHAR(255), @RoleName NVARCHAR(30), @Email NVARCHAR(120) = NULL, @StudentCode NVARCHAR(20) = NULL
AS
BEGIN
    EXEC dbo.spSignupUser @FullName, @Username, @PasswordHash, @RoleName, @Email, @StudentCode;
END;
GO

CREATE PROCEDURE dbo.spToggleUserStatus @UserId INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE UserId = @UserId)
    BEGIN
        RAISERROR('User not found.', 16, 1);
        RETURN;
    END
    UPDATE dbo.Users
    SET Status = CASE WHEN Status = 'Active' THEN 'Inactive' ELSE 'Active' END,
        UpdatedAt = SYSDATETIME()
    WHERE UserId = @UserId;

    INSERT INTO dbo.AuditLog (EntityName, EntityId, ActionName, Details)
    SELECT 'User', UserId, 'TOGGLE_STATUS', CONCAT('Username=', Username, '; Status=', Status)
    FROM dbo.Users
    WHERE UserId = @UserId;
END;
GO

CREATE PROCEDURE dbo.spCreateNotice
    @Title NVARCHAR(150), @Category NVARCHAR(50), @NoticeDate DATE, @Content NVARCHAR(MAX) = NULL, @Author NVARCHAR(100) = 'Admin', @Important BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    IF NULLIF(LTRIM(RTRIM(@Title)), '') IS NULL
    BEGIN
        RAISERROR('Notice title is required.', 16, 1);
        RETURN;
    END
    IF NULLIF(LTRIM(RTRIM(ISNULL(@Content, ''))), '') IS NULL
    BEGIN
        RAISERROR('Notice content is required.', 16, 1);
        RETURN;
    END
    INSERT INTO dbo.Notices (Title, Category, NoticeDate, Content, Author, Important)
    VALUES (@Title, ISNULL(NULLIF(@Category,''),'General'), @NoticeDate, @Content, ISNULL(NULLIF(@Author,''),'Admin'), @Important);

    INSERT INTO dbo.AuditLog (EntityName, EntityId, ActionName, Details)
    VALUES ('Notice', SCOPE_IDENTITY(), 'CREATE', CONCAT('Title=', @Title, '; Important=', @Important));
END;
GO

CREATE PROCEDURE dbo.spDeleteNotice @NoticeId INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.Notices WHERE NoticeId = @NoticeId)
    BEGIN
        RAISERROR('Notice not found.', 16, 1);
        RETURN;
    END
    UPDATE dbo.Notices SET Status = 'Inactive', Published = 0 WHERE NoticeId = @NoticeId;

    INSERT INTO dbo.AuditLog (EntityName, EntityId, ActionName, Details)
    VALUES ('Notice', @NoticeId, 'DEACTIVATE', 'Notice hidden from students.');
END;
GO

CREATE PROCEDURE dbo.spCreateStudent
    @StudentCode NVARCHAR(20), @StudentName NVARCHAR(100), @Course NVARCHAR(80) = NULL, @StudyYear NVARCHAR(20) = NULL, @Phone NVARCHAR(30) = NULL, @Email NVARCHAR(120) = NULL, @JoinDate DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NULLIF(LTRIM(RTRIM(@StudentCode)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@StudentName)), '') IS NULL
    BEGIN
        RAISERROR('Student code and name are required.', 16, 1);
        RETURN;
    END
    IF NULLIF(LTRIM(RTRIM(ISNULL(@Course, ''))), '') IS NULL
       OR NULLIF(LTRIM(RTRIM(ISNULL(@StudyYear, ''))), '') IS NULL
       OR NULLIF(LTRIM(RTRIM(ISNULL(@Phone, ''))), '') IS NULL
       OR NULLIF(LTRIM(RTRIM(ISNULL(@Email, ''))), '') IS NULL
       OR @JoinDate IS NULL
    BEGIN
        RAISERROR('All student fields are required.', 16, 1);
        RETURN;
    END
    IF EXISTS (SELECT 1 FROM dbo.Students WHERE StudentCode = @StudentCode)
    BEGIN
        RAISERROR('Student already exists.', 16, 1);
        RETURN;
    END
    IF @JoinDate > CONVERT(DATE, GETDATE())
    BEGIN
        RAISERROR('Join date cannot be in the future.', 16, 1);
        RETURN;
    END
    INSERT INTO dbo.Students (StudentCode, StudentName, Course, StudyYear, Phone, Email, JoinDate)
    VALUES (@StudentCode, @StudentName, @Course, @StudyYear, @Phone, @Email, @JoinDate);

    INSERT INTO dbo.AuditLog (EntityName, EntityId, ActionName, Details)
    VALUES ('Student', SCOPE_IDENTITY(), 'CREATE', CONCAT('StudentCode=', @StudentCode));
END;
GO

CREATE PROCEDURE dbo.spUpdateStudent
    @StudentId INT, @StudentCode NVARCHAR(20), @StudentName NVARCHAR(100), @Course NVARCHAR(80) = NULL, @StudyYear NVARCHAR(20) = NULL, @Phone NVARCHAR(30) = NULL, @Email NVARCHAR(120) = NULL, @Status NVARCHAR(20) = 'Active'
AS
BEGIN
    SET NOCOUNT ON;
    IF NULLIF(LTRIM(RTRIM(@StudentCode)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@StudentName)), '') IS NULL
    BEGIN
        RAISERROR('Student code and name are required.', 16, 1);
        RETURN;
    END
    IF @Status NOT IN ('Active','Inactive')
    BEGIN
        RAISERROR('Invalid student status.', 16, 1);
        RETURN;
    END
    UPDATE dbo.Students
    SET StudentCode = @StudentCode, StudentName = @StudentName, Course = @Course, StudyYear = @StudyYear, Phone = @Phone, Email = @Email, Status = @Status
    WHERE StudentId = @StudentId;
END;
GO

CREATE PROCEDURE dbo.spCreateRoom
    @RoomNumber NVARCHAR(20), @Block NVARCHAR(20), @RoomType NVARCHAR(30), @Capacity INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NULLIF(LTRIM(RTRIM(@RoomNumber)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@Block)), '') IS NULL OR NULLIF(LTRIM(RTRIM(ISNULL(@RoomType, ''))), '') IS NULL
    BEGIN
        RAISERROR('Room number, block and type are required.', 16, 1);
        RETURN;
    END
    IF @Capacity < 1
    BEGIN
        RAISERROR('Capacity must be greater than zero.', 16, 1);
        RETURN;
    END
    IF EXISTS (SELECT 1 FROM dbo.Rooms WHERE RoomNumber = @RoomNumber)
    BEGIN
        RAISERROR('Room already exists.', 16, 1);
        RETURN;
    END
    INSERT INTO dbo.Rooms (RoomNumber, Block, RoomType, Capacity, Status)
    VALUES (@RoomNumber, @Block, @RoomType, @Capacity, 'Vacant');

    INSERT INTO dbo.AuditLog (EntityName, EntityId, ActionName, Details)
    VALUES ('Room', SCOPE_IDENTITY(), 'CREATE', CONCAT('RoomNumber=', @RoomNumber, '; Capacity=', @Capacity));
END;
GO

CREATE PROCEDURE dbo.spUpdateRoom
    @RoomId INT, @RoomNumber NVARCHAR(20), @Block NVARCHAR(20), @RoomType NVARCHAR(30), @Capacity INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ActiveCount INT = (SELECT COUNT(*) FROM dbo.Allocations WHERE RoomId = @RoomId AND Status = 'Active');
    IF @Capacity < @ActiveCount
    BEGIN
        RAISERROR('Capacity cannot be less than active allocations.', 16, 1);
        RETURN;
    END
    UPDATE dbo.Rooms
    SET RoomNumber = @RoomNumber, Block = @Block, RoomType = @RoomType, Capacity = @Capacity, Status = dbo.fnRoomStatus(@ActiveCount, @Capacity)
    WHERE RoomId = @RoomId;
END;
GO

CREATE PROCEDURE dbo.spDeleteRoom @RoomId INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.Allocations WHERE RoomId = @RoomId AND Status = 'Active')
    BEGIN
        RAISERROR('Cannot delete room with active allocations.', 16, 1);
        RETURN;
    END
    IF NOT EXISTS (SELECT 1 FROM dbo.Rooms WHERE RoomId = @RoomId)
    BEGIN
        RAISERROR('Room not found.', 16, 1);
        RETURN;
    END
    DELETE FROM dbo.Rooms WHERE RoomId = @RoomId;

    INSERT INTO dbo.AuditLog (EntityName, EntityId, ActionName, Details)
    VALUES ('Room', @RoomId, 'DELETE', 'Room deleted.');
END;
GO

CREATE PROCEDURE dbo.spAllocateRoom
    @StudentCode NVARCHAR(20), @RoomNumber NVARCHAR(20), @AllocationDate DATE
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    BEGIN TRY
        DECLARE @StudentId INT = (SELECT StudentId FROM dbo.Students WHERE StudentCode = @StudentCode AND Status = 'Active');
        DECLARE @RoomId INT = (SELECT RoomId FROM dbo.Rooms WHERE RoomNumber = @RoomNumber);
        DECLARE @Capacity INT;
        DECLARE @ActiveCount INT;

        IF NULLIF(LTRIM(RTRIM(@StudentCode)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@RoomNumber)), '') IS NULL RAISERROR('Student code and room number are required.', 16, 1);
        IF @StudentId IS NULL RAISERROR('Invalid student ID.', 16, 1);
        IF @RoomId IS NULL RAISERROR('Room not found.', 16, 1);
        IF @AllocationDate > CONVERT(DATE, GETDATE()) RAISERROR('Allocation date cannot be in the future.', 16, 1);
        IF EXISTS (SELECT 1 FROM dbo.Allocations WHERE StudentId = @StudentId AND Status = 'Active') RAISERROR('Student already has an active allocation.', 16, 1);

        SELECT @Capacity = Capacity FROM dbo.Rooms WITH (UPDLOCK, HOLDLOCK) WHERE RoomId = @RoomId;
        SELECT @ActiveCount = COUNT(*) FROM dbo.Allocations WITH (UPDLOCK, HOLDLOCK) WHERE RoomId = @RoomId AND Status = 'Active';
        IF @ActiveCount >= @Capacity RAISERROR('Room is already full.', 16, 1);

        INSERT INTO dbo.Allocations (StudentId, RoomId, AllocationDate, Status)
        VALUES (@StudentId, @RoomId, ISNULL(@AllocationDate, CONVERT(DATE, GETDATE())), 'Active');

        INSERT INTO dbo.AuditLog (EntityName, EntityId, ActionName, Details)
        VALUES ('Allocation', SCOPE_IDENTITY(), 'CREATE', CONCAT('StudentCode=', @StudentCode, '; RoomNumber=', @RoomNumber));

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

CREATE PROCEDURE dbo.spDeallocateRoom
    @AllocationId INT,
    @Reason NVARCHAR(250) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Allocations WHERE AllocationId = @AllocationId AND Status = 'Active') RAISERROR('Active allocation not found.', 16, 1);
        UPDATE dbo.Allocations
        SET Status = 'Deallocated', Reason = @Reason, DeallocatedAt = SYSDATETIME()
        WHERE AllocationId = @AllocationId;

        INSERT INTO dbo.AuditLog (EntityName, EntityId, ActionName, Details)
        VALUES ('Allocation', @AllocationId, 'DEALLOCATE', ISNULL(@Reason, 'No reason provided.'));

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

CREATE PROCEDURE dbo.spCreateComplaint
    @StudentCode NVARCHAR(20), @ComplaintType NVARCHAR(60), @Description NVARCHAR(500), @Priority NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @StudentId INT = (SELECT StudentId FROM dbo.Students WHERE StudentCode = @StudentCode AND Status = 'Active');
    IF NULLIF(LTRIM(RTRIM(@ComplaintType)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@Description)), '') IS NULL
    BEGIN
        RAISERROR('Complaint type and description are required.', 16, 1);
        RETURN;
    END
    IF @Priority NOT IN ('Low','Medium','High')
    BEGIN
        RAISERROR('Invalid complaint priority.', 16, 1);
        RETURN;
    END
    IF @StudentId IS NULL
    BEGIN
        RAISERROR('Invalid student ID.', 16, 1);
        RETURN;
    END
    IF EXISTS (SELECT 1 FROM dbo.Complaints WHERE StudentId = @StudentId AND ComplaintType = @ComplaintType AND Description = @Description AND Status IN ('Pending','In Progress'))
    BEGIN
        RAISERROR('Complaint already exists.', 16, 1);
        RETURN;
    END
    INSERT INTO dbo.Complaints (StudentId, ComplaintType, Description, Priority)
    VALUES (@StudentId, @ComplaintType, @Description, ISNULL(NULLIF(@Priority,''),'Medium'));
END;
GO

CREATE PROCEDURE dbo.spUpdateComplaintStatus @ComplaintId INT, @Status NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.Complaints WHERE ComplaintId = @ComplaintId)
    BEGIN
        RAISERROR('Complaint not found.', 16, 1);
        RETURN;
    END
    IF EXISTS (SELECT 1 FROM dbo.Complaints WHERE ComplaintId = @ComplaintId AND Status = 'Resolved')
    BEGIN
        RAISERROR('Resolved complaints cannot be changed.', 16, 1);
        RETURN;
    END
    IF @Status NOT IN ('Pending','In Progress','Resolved')
    BEGIN
        RAISERROR('Invalid complaint status.', 16, 1);
        RETURN;
    END
    UPDATE dbo.Complaints SET Status = @Status, UpdatedAt = SYSDATETIME() WHERE ComplaintId = @ComplaintId;
END;
GO

CREATE PROCEDURE dbo.spCreatePayment
    @StudentCode NVARCHAR(20), @FeeMonth NVARCHAR(30), @Amount DECIMAL(12,2), @Paid DECIMAL(12,2), @Method NVARCHAR(40) = NULL, @PaymentDate DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @StudentId INT = (SELECT StudentId FROM dbo.Students WHERE StudentCode = @StudentCode AND Status = 'Active');
    DECLARE @PaymentId INT;
    DECLARE @GeneratedTransactionId NVARCHAR(80);
    IF @StudentId IS NULL
    BEGIN
        RAISERROR('Invalid student ID.', 16, 1);
        RETURN;
    END
    IF NULLIF(LTRIM(RTRIM(@FeeMonth)), '') IS NULL
    BEGIN
        RAISERROR('Fee month is required.', 16, 1);
        RETURN;
    END
    IF @Amount <= 0 OR @Paid < 0 OR @Paid > @Amount
    BEGIN
        RAISERROR('Invalid payment amount.', 16, 1);
        RETURN;
    END
    IF NULLIF(LTRIM(RTRIM(ISNULL(@Method, ''))), '') IS NULL OR @PaymentDate IS NULL
    BEGIN
        RAISERROR('Payment method and date are required.', 16, 1);
        RETURN;
    END
    IF @PaymentDate > CONVERT(DATE, GETDATE())
    BEGIN
        RAISERROR('Payment date cannot be in the future.', 16, 1);
        RETURN;
    END
    INSERT INTO dbo.Payments (StudentId, FeeMonth, Amount, Paid, Method, PaymentDate, TransactionId)
    VALUES (@StudentId, @FeeMonth, @Amount, @Paid, @Method, @PaymentDate, NULL);

    SET @PaymentId = SCOPE_IDENTITY();
    SET @GeneratedTransactionId = CONCAT('TXN', CONVERT(CHAR(8), GETDATE(), 112), RIGHT('000000' + CAST(@PaymentId AS VARCHAR(10)), 6));

    UPDATE dbo.Payments
    SET TransactionId = @GeneratedTransactionId
    WHERE PaymentId = @PaymentId;

    INSERT INTO dbo.AuditLog (EntityName, EntityId, ActionName, Details)
    VALUES ('Payment', @PaymentId, 'CREATE', CONCAT('StudentCode=', @StudentCode, '; FeeMonth=', @FeeMonth, '; Paid=', @Paid));
END;
GO

CREATE PROCEDURE dbo.spCreatePaymentWithAllocation
    @StudentCode NVARCHAR(20),
    @RoomNumber NVARCHAR(20),
    @FeeMonth NVARCHAR(30),
    @Amount DECIMAL(12,2),
    @Paid DECIMAL(12,2),
    @Method NVARCHAR(40) = NULL,
    @PaymentDate DATE = NULL,
    @AllocationDate DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRANSACTION;
    BEGIN TRY
        DECLARE @StudentId INT = (SELECT StudentId FROM dbo.Students WHERE StudentCode = @StudentCode AND Status = 'Active');
        DECLARE @RoomId INT;
        DECLARE @Capacity INT;
        DECLARE @ActiveCount INT;
        DECLARE @ExistingRoomId INT;
        DECLARE @PaymentId INT;
        DECLARE @GeneratedTransactionId NVARCHAR(80);

        IF NULLIF(LTRIM(RTRIM(@StudentCode)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@RoomNumber)), '') IS NULL
            RAISERROR('Student code and room number are required.', 16, 1);
        IF NULLIF(LTRIM(RTRIM(@FeeMonth)), '') IS NULL
            RAISERROR('Fee month is required.', 16, 1);
        IF @StudentId IS NULL
            RAISERROR('Invalid student ID.', 16, 1);
        IF @Amount <= 0 OR @Paid < 0 OR @Paid > @Amount
            RAISERROR('Invalid payment amount.', 16, 1);
        IF NULLIF(LTRIM(RTRIM(ISNULL(@Method, ''))), '') IS NULL OR @PaymentDate IS NULL
            RAISERROR('Payment method and date are required.', 16, 1);
        IF @PaymentDate > CONVERT(DATE, GETDATE())
            RAISERROR('Payment date cannot be in the future.', 16, 1);

        SET @AllocationDate = ISNULL(@AllocationDate, CONVERT(DATE, GETDATE()));
        IF @AllocationDate > CONVERT(DATE, GETDATE())
            RAISERROR('Allocation date cannot be in the future.', 16, 1);

        SELECT @RoomId = RoomId, @Capacity = Capacity
        FROM dbo.Rooms WITH (UPDLOCK, HOLDLOCK)
        WHERE RoomNumber = @RoomNumber;

        IF @RoomId IS NULL
            RAISERROR('Room not found.', 16, 1);

        SELECT @ExistingRoomId = RoomId
        FROM dbo.Allocations WITH (UPDLOCK, HOLDLOCK)
        WHERE StudentId = @StudentId AND Status = 'Active';

        IF @ExistingRoomId IS NOT NULL AND @ExistingRoomId <> @RoomId
            RAISERROR('Student already has an active allocation in another room.', 16, 1);

        IF @ExistingRoomId IS NULL
        BEGIN
            SELECT @ActiveCount = COUNT(*)
            FROM dbo.Allocations WITH (UPDLOCK, HOLDLOCK)
            WHERE RoomId = @RoomId AND Status = 'Active';

            IF @ActiveCount >= @Capacity
                RAISERROR('Room is already full.', 16, 1);

            INSERT INTO dbo.Allocations (StudentId, RoomId, AllocationDate, Status)
            VALUES (@StudentId, @RoomId, @AllocationDate, 'Active');

            INSERT INTO dbo.AuditLog (EntityName, EntityId, ActionName, Details)
            VALUES ('Allocation', SCOPE_IDENTITY(), 'CREATE', CONCAT('StudentCode=', @StudentCode, '; RoomNumber=', @RoomNumber, '; Source=Payment'));
        END

        INSERT INTO dbo.Payments (StudentId, FeeMonth, Amount, Paid, Method, PaymentDate, TransactionId)
        VALUES (@StudentId, @FeeMonth, @Amount, @Paid, @Method, @PaymentDate, NULL);

        SET @PaymentId = SCOPE_IDENTITY();
        SET @GeneratedTransactionId = CONCAT('TXN', CONVERT(CHAR(8), GETDATE(), 112), RIGHT('000000' + CAST(@PaymentId AS VARCHAR(10)), 6));

        UPDATE dbo.Payments
        SET TransactionId = @GeneratedTransactionId
        WHERE PaymentId = @PaymentId;

        INSERT INTO dbo.AuditLog (EntityName, EntityId, ActionName, Details)
        VALUES ('Payment', @PaymentId, 'CREATE', CONCAT('StudentCode=', @StudentCode, '; FeeMonth=', @FeeMonth, '; Paid=', @Paid));

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

CREATE PROCEDURE dbo.spMarkPaymentPaid
    @PaymentId INT, @Paid DECIMAL(12,2), @Method NVARCHAR(40), @PaymentDate DATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.Payments WHERE PaymentId = @PaymentId)
    BEGIN
        RAISERROR('Payment not found.', 16, 1);
        RETURN;
    END
    IF @Paid < 0 OR @Paid > (SELECT Amount FROM dbo.Payments WHERE PaymentId = @PaymentId)
    BEGIN
        RAISERROR('Invalid paid amount.', 16, 1);
        RETURN;
    END
    IF NULLIF(LTRIM(RTRIM(ISNULL(@Method, ''))), '') IS NULL OR @PaymentDate IS NULL
    BEGIN
        RAISERROR('Payment method and date are required.', 16, 1);
        RETURN;
    END
    IF @PaymentDate > CONVERT(DATE, GETDATE())
    BEGIN
        RAISERROR('Payment date cannot be in the future.', 16, 1);
        RETURN;
    END
    UPDATE dbo.Payments
    SET Paid = @Paid,
        Method = @Method,
        PaymentDate = @PaymentDate,
        TransactionId = ISNULL(TransactionId, CONCAT('TXN', CONVERT(CHAR(8), GETDATE(), 112), RIGHT('000000' + CAST(@PaymentId AS VARCHAR(10)), 6)))
    WHERE PaymentId = @PaymentId;

    INSERT INTO dbo.AuditLog (EntityName, EntityId, ActionName, Details)
    VALUES ('Payment', @PaymentId, 'UPDATE_PAID', CONCAT('Paid=', @Paid, '; Method=', @Method));
END;
GO

CREATE PROCEDURE dbo.spCreateMessAttendance
    @AttendanceDate DATE, @Meal NVARCHAR(30), @PresentCount INT, @TotalCount INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @Meal NOT IN ('Breakfast','Lunch','Snacks','Dinner')
    BEGIN
        RAISERROR('Invalid meal selected.', 16, 1);
        RETURN;
    END
    IF @AttendanceDate > CONVERT(DATE, GETDATE())
    BEGIN
        RAISERROR('Attendance date cannot be in the future.', 16, 1);
        RETURN;
    END
    IF @PresentCount < 0 OR @TotalCount < 0 OR @PresentCount > @TotalCount
    BEGIN
        RAISERROR('Invalid attendance counts.', 16, 1);
        RETURN;
    END
    INSERT INTO dbo.MessAttendance (AttendanceDate, Meal, PresentCount, AbsentCount, TotalCount)
    VALUES (@AttendanceDate, @Meal, @PresentCount, @TotalCount - @PresentCount, @TotalCount);

    INSERT INTO dbo.AuditLog (EntityName, EntityId, ActionName, Details)
    VALUES ('MessAttendance', SCOPE_IDENTITY(), 'CREATE', CONCAT('Meal=', @Meal, '; Present=', @PresentCount, '; Total=', @TotalCount));
END;
GO

CREATE PROCEDURE dbo.spUpsertMessMenu
    @MenuDay NVARCHAR(20), @Breakfast NVARCHAR(250), @Lunch NVARCHAR(250), @Snacks NVARCHAR(250), @Dinner NVARCHAR(250)
AS
BEGIN
    SET NOCOUNT ON;
    IF @MenuDay NOT IN ('Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday')
    BEGIN
        RAISERROR('Invalid menu day.', 16, 1);
        RETURN;
    END
    IF NULLIF(LTRIM(RTRIM(ISNULL(@Breakfast, ''))), '') IS NULL
       OR NULLIF(LTRIM(RTRIM(ISNULL(@Lunch, ''))), '') IS NULL
       OR NULLIF(LTRIM(RTRIM(ISNULL(@Snacks, ''))), '') IS NULL
       OR NULLIF(LTRIM(RTRIM(ISNULL(@Dinner, ''))), '') IS NULL
    BEGIN
        RAISERROR('All menu items are required.', 16, 1);
        RETURN;
    END
    IF EXISTS (SELECT 1 FROM dbo.MessMenu WHERE MenuDay = @MenuDay)
        UPDATE dbo.MessMenu SET Breakfast = @Breakfast, Lunch = @Lunch, Snacks = @Snacks, Dinner = @Dinner WHERE MenuDay = @MenuDay;
    ELSE
        INSERT INTO dbo.MessMenu (MenuDay, Breakfast, Lunch, Snacks, Dinner) VALUES (@MenuDay, @Breakfast, @Lunch, @Snacks, @Dinner);

    INSERT INTO dbo.AuditLog (EntityName, EntityId, ActionName, Details)
    VALUES ('MessMenu', 0, 'UPSERT', CONCAT('MenuDay=', @MenuDay));
END;
GO

CREATE PROCEDURE dbo.spCreateMessCharge
    @PlanName NVARCHAR(60), @MonthlyAmount DECIMAL(12,2), @Description NVARCHAR(250) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NULLIF(LTRIM(RTRIM(@PlanName)), '') IS NULL OR @MonthlyAmount <= 0
    BEGIN
        RAISERROR('Plan name and positive monthly amount are required.', 16, 1);
        RETURN;
    END
    IF EXISTS (SELECT 1 FROM dbo.MessCharges WHERE PlanName = @PlanName)
    BEGIN
        RAISERROR('Mess charge already exists.', 16, 1);
        RETURN;
    END
    INSERT INTO dbo.MessCharges (PlanName, MonthlyAmount, Description) VALUES (@PlanName, @MonthlyAmount, @Description);

    INSERT INTO dbo.AuditLog (EntityName, EntityId, ActionName, Details)
    VALUES ('MessCharge', SCOPE_IDENTITY(), 'CREATE', CONCAT('PlanName=', @PlanName));
END;
GO

CREATE PROCEDURE dbo.spEnrollMessStudent
    @StudentCode NVARCHAR(20), @PlanName NVARCHAR(60), @EnrolledDate DATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @StudentId INT = (SELECT StudentId FROM dbo.Students WHERE StudentCode = @StudentCode AND Status = 'Active');
    DECLARE @ChargeId INT = (SELECT ChargeId FROM dbo.MessCharges WHERE PlanName = @PlanName AND Status = 'Active');
    IF @EnrolledDate > CONVERT(DATE, GETDATE())
    BEGIN
        RAISERROR('Enrollment date cannot be in the future.', 16, 1);
        RETURN;
    END
    IF @StudentId IS NULL
    BEGIN
        RAISERROR('Invalid student ID.', 16, 1);
        RETURN;
    END
    IF @ChargeId IS NULL
    BEGIN
        RAISERROR('Mess charge not found.', 16, 1);
        RETURN;
    END
    IF EXISTS (SELECT 1 FROM dbo.MessEnrollments WHERE StudentId = @StudentId AND Status = 'Active')
    BEGIN
        RAISERROR('Student is already enrolled.', 16, 1);
        RETURN;
    END
    INSERT INTO dbo.MessEnrollments (StudentId, ChargeId, EnrolledDate) VALUES (@StudentId, @ChargeId, @EnrolledDate);

    INSERT INTO dbo.AuditLog (EntityName, EntityId, ActionName, Details)
    VALUES ('MessEnrollment', SCOPE_IDENTITY(), 'CREATE', CONCAT('StudentCode=', @StudentCode, '; PlanName=', @PlanName));
END;
GO

INSERT INTO dbo.Users (FullName, Username, PasswordHash, RoleName, Email, StudentCode) VALUES
('System Admin', 'admin1', 'admin123', 'Admin', 'admin@hostel.edu', NULL),
('Hostel Warden', 'warden1', 'warden123', 'Warden', 'warden@hostel.edu', NULL),
('Payment Clerk', 'finance1', 'finance123', 'Payment Clerk', 'finance@hostel.edu', NULL),
('Mess Staff', 'mess1', 'mess123', 'Mess Staff', 'mess@hostel.edu', NULL),
('Ali Khan', 'ali2025', 'student123', 'Student', 'ali@student.edu', 'STU001');

INSERT INTO dbo.Rooms (RoomNumber, Block, RoomType, Capacity) VALUES
('A-101', 'A', 'Standard', 2),
('A-102', 'A', 'Standard', 2),
('B-201', 'B', 'Deluxe', 3),
('C-301', 'C', 'Single', 1);

INSERT INTO dbo.Students (StudentCode, StudentName, Course, StudyYear, Phone, Email, JoinDate) VALUES
('STU001', 'Ali Khan', 'BSCS', '2nd', '03001234567', 'ali@student.edu', '2025-01-10'),
('STU002', 'Ahmed Raza', 'BBA', '3rd', '03011234567', 'ahmed@student.edu', '2025-01-12'),
('STU003', 'Usman Tariq', 'MBA', '1st', '03021234567', 'usman@student.edu', '2025-02-01'),
('STU004', 'Fatima Noor', 'BS Physics', '2nd', '03031234567', 'fatima@student.edu', '2025-02-07'),
('STU005', 'Hassan Ali', 'BS Mechanical', '4th', '03041234567', 'hassan@student.edu', '2025-03-01');

EXEC dbo.spAllocateRoom 'STU001', 'A-101', '2025-01-10';
EXEC dbo.spAllocateRoom 'STU002', 'A-101', '2025-01-12';
EXEC dbo.spAllocateRoom 'STU003', 'B-201', '2025-02-01';

INSERT INTO dbo.Notices (Title, Category, NoticeDate, Content, Author, Important) VALUES
('Hostel Rules', 'General', '2025-05-01', 'Maintain discipline and follow hostel timings.', 'Admin', 1),
('Mess Timing', 'Mess', '2025-05-02', 'Dinner will be served at 8 PM.', 'Mess Staff', 0);

EXEC dbo.spCreateComplaint 'STU001', 'Plumbing', 'Water leakage in washroom.', 'High';
EXEC dbo.spCreateComplaint 'STU002', 'Electrical', 'Fan is not working.', 'Medium';
EXEC dbo.spUpdateComplaintStatus 2, 'Resolved';

EXEC dbo.spCreatePayment 'STU001', 'January 2025', 10000, 10000, 'Online', '2025-01-05';
EXEC dbo.spCreatePayment 'STU002', 'January 2025', 10000, 5000, 'Cash', '2025-01-07';
EXEC dbo.spCreatePayment 'STU003', 'January 2025', 10000, 0, 'Pending', '2025-01-31';

INSERT INTO dbo.MessCharges (PlanName, MonthlyAmount, Description) VALUES
('Full Board', 12000, 'Breakfast, lunch, snacks and dinner'),
('Lunch & Dinner', 8500, 'Lunch and dinner only'),
('Dinner Only', 4500, 'Dinner service only');

EXEC dbo.spEnrollMessStudent 'STU001', 'Full Board', '2025-01-10';
EXEC dbo.spEnrollMessStudent 'STU002', 'Full Board', '2025-01-12';
EXEC dbo.spEnrollMessStudent 'STU003', 'Lunch & Dinner', '2025-02-01';

EXEC dbo.spUpsertMessMenu 'Monday', 'Paratha, Omelette, Tea', 'Chicken Biryani, Raita', 'Samosa, Tea', 'Daal, Rice, Salad';
EXEC dbo.spUpsertMessMenu 'Tuesday', 'Bread, Egg, Tea', 'Vegetable Rice, Raita', 'Biscuits, Tea', 'Chicken Karahi, Roti';
EXEC dbo.spCreateMessAttendance '2025-05-01', 'Dinner', 42, 50;
GO

