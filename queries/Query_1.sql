create table dbo.Agents
(
    AgentID      int identity
        primary key,
    AgentCode    varchar(100),
    AgentName    varchar(500) not null,
    Country      varchar(100),
    ContactName  varchar(200),
    Email        varchar(200),
    Phone        varchar(100),
    CreatedDate  datetime2 default sysutcdatetime(),
    LastModified datetime2 default sysutcdatetime()
)
go

create unique index UX_Agents_AgentCode
    on dbo.Agents (AgentCode)
    where [AgentCode] IS NOT NULL
go

create index IX_Agents_AgentName
    on dbo.Agents (AgentName)
go

create table dbo.AssessmentSubmissions
(
    SubmissionID   int identity
        constraint PK_AssessmentSubmissions
            primary key,
    StudentID      varchar(50),
    CourseID       int,
    SubmissionName varchar(max),
    DueDate        datetime,
    SubmissionDate datetime,
    Grade          varchar(50),
    Score          int,
    CourseCode     varchar(50),
    CreatedDate  datetime2 default sysutcdatetime(),
    LastModified datetime2 default sysutcdatetime()
)
go

create table dbo.Attendance
(
    AttendanceID   int identity
        constraint PK_Attendance
            primary key,
    StudentID      varchar(50),
    AttendanceDate datetime,
    Status         varchar(50),
    CourseID       int,
    RecordedDate   datetime,
    CreatedDate  datetime2 default sysutcdatetime(),
    LastModified datetime2 default sysutcdatetime()
)
go

create table dbo.CourseMajors
(
    Id   int identity
        constraint PK_CourseMajors
            primary key,
    Name varchar(max),
    CreatedDate  datetime2 default sysutcdatetime(),
    LastModified datetime2 default sysutcdatetime()
)
go

create table dbo.Courses
(
    CourseID          int identity
        constraint PK_Courses
            primary key,
    CourseCode        varchar(50) not null,
    CourseName        varchar(50) not null,
    ProgramDirectorID int         not null,
    ProgramID         int         not null,
    CreatedDate  datetime2 default sysutcdatetime(),
    LastModified datetime2 default sysutcdatetime()
)
go

create table dbo.DimCampus
(
    CampusId     int identity
        primary key ,
    CampusCode   nvarchar(50),
    CampusName   nvarchar(200)              not null,
    Location     nvarchar(100),
    Capacity     int                        not null,
    IsActive     bit      default 1         not null,
    CreatedDate  datetime default getdate() not null,
    LastModified datetime default getdate() not null,
)
go

create table dbo.DimStudent
(
    StudentID            nvarchar(50)               not null
        unique primary key,
    FirstName            nvarchar(100)              not null,
    LastName             nvarchar(100)              not null,
    FullName             as [FirstName] + ' ' + [LastName] not null,
    DateOfBirth          date,
    Age                  as datediff(year, [DateOfBirth], getdate()),
    Gender               nvarchar(20),
    Nationality          nvarchar(100),
    StudentType          nvarchar(50),
    EmailAddress         nvarchar(255),
    EmailAddressPersonal nvarchar(255),
    PhoneNumber          nvarchar(50),
    EffectiveDate        datetime default getdate() not null,
    EndDate              datetime,
    IsCurrent            bit      default 1         not null,
    CreatedDate          datetime default getdate() not null,
    LastModified         datetime default getdate() not null,
    CourseMajorID        int                        not null,

)
go

create table dbo.Enrollments
(
    EnrollmentID   int identity
        constraint PK_Enrollments
            primary key,
    StudentID      varchar(50) not null,
    CourseID       int         not null,
    CampusID       int         not null,
    EnrollmentDate datetime,
    Status         varchar(50),
    CreatedDate          datetime default getdate() not null,
    LastModified         datetime default getdate() not null,

)
go

create table dbo.ProgramDirectors
(
    DirectorID int identity
        constraint PK_ProgramDirectors
            primary key,
    Name       varchar(50),
    ProgramID  int not null,
)
go

create table dbo.Programs
(
    ProgramID    int identity
        constraint PK_Programs
            primary key,
    Name         varchar(50),
    StudyLevelID int,
    Code         varchar(200)
)
go

create table dbo.SelfCheckins
(
    CheckinID   int identity
        constraint PK_SelfCheckins
            primary key,
    CheckinDate datetime2   not null,
    StudentID   varchar(50) not null,
    CourseID    int         not null,
    Status      varchar(50)
)
go

create table dbo.StudyLevels
(
    ID   int identity constraint ,
    Name varchar(max)
)
go

create table dbo.Tickets
(
    TicketID     int identity
        constraint PK_Tickets
            primary key,
    TicketNumber int         not null,
    StudentID    varchar(50) not null,
    DateCreated  int,
    Keywords     varbinary(max),
    AgentName    varbinary(max)
)
go

