CREATE TABLE canvas.attendance_records_test (
    ID INT IDENTITY(1,1) PRIMARY KEY,
    Course_ID NVARCHAR(255),
    Section_ID NVARCHAR(255),
    Class_Date DATE,
    Attendance NVARCHAR(50),
    Student_ID NVARCHAR(255),
    Student_Name NVARCHAR(255),
    DateCreated DATETIME DEFAULT GETDATE(), -- Set once on insert
    DateModified DATETIME DEFAULT GETDATE() -- Updated on every change
);
CREATE INDEX IX_Attendance_Test_Course ON canvas.attendance_records_test (Course_ID);


create table silver.SurveySubmissionsTest
(
    SurveySubmissionID int identity,
    SurveyType         int          not null,
    Q1                 int          not null,
    Q2                 int          not null,
    Q3                 int          not null,
    Q4                 int          not null,
    Q5                 int,
    Q6                 int          not null,
    Q7                 int          not null,
    Q8                 varchar(max) not null,
    Q9                 varchar(max) not null,
    SurveyObjectName   varchar(max) not null
)
go

CREATE INDEX IX_Surveys_Test_Submission ON silver.SurveySubmissionsTest (SurveySubmissionID);

INSERT INTO canvas.attendance_records_test (
    Course_ID,
    Section_ID,
    Class_Date,
    Attendance,
    Student_ID,
    Student_Name,
    DateCreated,
    DateModified
)
SELECT
    CAST(Course_ID AS NVARCHAR(255)),
    CAST(Section_ID AS NVARCHAR(255)),
    Class_Date,
    Attendance,
    CAST(Student_ID AS NVARCHAR(255)),
    Student_Name,
    GETDATE(), -- Using current date as creation time for the migration
    GETDATE()  -- Using current date as modified time
FROM canvas.attendance_records;


TRUNCATE TABLE canvas.attendance_records_test;


-- Ensure the canvas schema exists
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'canvas')
BEGIN
    EXEC('CREATE SCHEMA canvas');
END

-- Create the self check-in table
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[canvas].[attendance_records_selfcheckin]') AND type in (N'U'))
BEGIN
    CREATE TABLE [canvas].[attendance_records_selfcheckin] (
        [ID] [int] IDENTITY(1,1) PRIMARY KEY,
        [SIS_Student_ID] [nvarchar](255) NOT NULL,
        [Student_Name] [nvarchar](255),
        [Checkin_Date] [date] NOT NULL,
        [Attendance] [nvarchar](50) DEFAULT 'Present',
        [Timestamp] [datetime2](7),           -- The browser/action timestamp
        [Inserted_At] [datetime2](7) DEFAULT GETDATE(), -- System record creation time

        -- Optional: Constraint to ensure one check-in per student per date
        CONSTRAINT UC_Student_Date UNIQUE (SIS_Student_ID, Checkin_Date)
    );
END
GO


CREATE TABLE canvas.group_assignments (
    Assignment_ID INT IDENTITY(1,1) PRIMARY KEY,
    Course_ID NVARCHAR(255) NOT NULL,
    Group_ID NVARCHAR(255) NOT NULL,
    Teacher_ID NVARCHAR(255) NOT NULL,
    DateCreated DATETIME DEFAULT GETDATE(),

    -- This constraint ensures that each group in a specific course
    -- can only be assigned to one teacher at a time.
    CONSTRAINT UC_CourseGroup UNIQUE (Course_ID, Group_ID)
);

-- Indexes for performance
CREATE INDEX IX_GroupAssignments_Course ON canvas.group_assignments (Course_ID);
CREATE INDEX IX_GroupAssignments_Teacher ON canvas.group_assignments (Teacher_ID);