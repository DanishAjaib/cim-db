

select * from dbo.Courses

DBCC CHECKIDENT ( dbo.CourseMajors )

create table  dbo.CourseMajors (
    Id integer identity (1,1) not null,
    Name varchar(max) null,
    constraint  PK_CourseMajors primary key clustered  (Id asc)
)

select *
from Students

select *
from Campuses

select *
from Programs;

select *
from StudyLevels;

select *
from CourseMajors

select * from Agents

select *
from Courses

select *
from ProgramDirectors

select * from dbo.SurveySubmissions
select * from canvas.users

select  distinct  _c.id as CourseId, _c.name as CourseName, _c.course_code as CourseCode, _et.name as TermName
from canvas.courses as _c
join canvas.enrollment_terms as _et on _c.enrollment_term_id = _et.id
where _et.name like 'Summer 2025'

select * from canvas.users

select distinct * from canvas.enrollments__workflow_state

select * from canvas.MissingAssessmentsView as ma left join canvas.users as cu on ma.[Student ID] = cu.id

select * from canvas.users
-- select distinct
--     _u.id as UserId,
--     _u.name as UserName
--
-- from canvas.courses as _c
-- join canvas.enrollment_terms as _et on _c.enrollment_term_id = _et.id
-- join canvas.enrollments as _e on _c.id = _e.course_id
-- join canvas.users as _u on _e.user_id = _u.id
-- where _e.type != 3 and _u.name not like '%Test%' and _u.name not like '%Example%'

select *
from instructure_dap.table_sync;

SELECT
    ma.*,
    cu.workflow_state AS UserStatus,
    cu.name           AS UserName
FROM
    canvas.MissingAssessmentsView AS ma
LEFT JOIN
    canvas.pseudonyms AS cp
    ON ma.[Student ID] = cp.integration_id
LEFT JOIN
    canvas.users AS cu
    ON cp.user_id = cu.id
WHERE
    cp.integration_id IS NOT NULL;

select *
from canvas.enrollments__workflow_state;
select * from canvas.enrollments

select COLUMN_NAME from INFORMATION_SCHEMA.COLUMNS where TABLE_NAME = 'attendance_records'


select * from canvas.pseudonyms__workflow_state

SELECT DISTINCT
    _p.integration_id   AS StudentID,
    _c.course_code      AS CourseCode,
    _et.name            AS EnrollmentTerm,
    _s.current_score    AS CurrentGrade,
    CASE _e.workflow_state
        WHEN 1 THEN 'creation_pending'
        WHEN 2 THEN 'inactive'
        WHEN 3 THEN 'active'       --
        WHEN 4 THEN 'rejected'
        WHEN 5 THEN 'deleted'
        WHEN 6 THEN 'invited'
        WHEN 7 THEN 'completed'
        ELSE 'unknown'
    END AS EnrollmentStatus
FROM
    canvas.enrollments AS _e
    INNER JOIN canvas.users AS _u
        ON _e.user_id = _u.id
    INNER JOIN canvas.pseudonyms AS _p
        ON _u.id = _p.user_id
    INNER JOIN canvas.courses AS _c
        ON _e.course_id = _c.id
    INNER JOIN canvas.enrollment_terms AS _et
        ON _c.enrollment_term_id = _et.id
    LEFT JOIN canvas.scores AS _s
        ON _e.id = _s.enrollment_id
        AND _s.course_score = 1
WHERE
    _e.type = 3 AND
    NOT _e.workflow_state = 5
    AND NOT _u.workflow_state = 3
    AND NOT _p.workflow_state = 2
    AND NOT _c.workflow_state = 3
    AND NOT _et.workflow_state = 2
    AND _p.integration_id IS NOT NULL
    AND NOT enrollment_term_id = 1
    AND _p.integration_id like  'CIM%'
    AND (
        _s.workflow_state IS NULL
        OR NOT _s.workflow_state = 2
    );

select * from canvas.courses

select  * from canvas.enrollments__workflow_state

select  * from canvas.enrollments
select  * from canvas.enrollment_terms
select * from canvas.enrollments__type



SELECT DISTINCT
    _p.integration_id AS StudentID,
    _c.course_code    AS CourseCode,
    _et.name          AS EnrollmentTerm,
    _s.current_score  AS CurrentGrade,
    _c.time_zone      AS Campus,

    CASE
        WHEN _c.course_code LIKE 'HOST%' THEN 'Hospitality Management'
        WHEN _c.course_code LIKE 'ACCT%' OR _c.course_code LIKE 'ACC%' THEN 'Accounting'
        WHEN _c.course_code LIKE 'ISBS%' OR _c.course_code LIKE 'ITIS%' THEN 'Information Systems'
        WHEN _c.course_code LIKE 'MGMT%' THEN 'Management'
        WHEN _c.course_code LIKE 'MKTG%' THEN 'Marketing'
        WHEN _c.course_code LIKE 'MPMG%' THEN 'Project Management'
        WHEN _c.course_code LIKE 'MSIT%' THEN 'Info & Comms Technology'
        WHEN _c.course_code LIKE 'MBIS%' THEN 'Business Info Systems'
        WHEN _c.course_code LIKE 'MRES%' THEN 'Business Research'
        WHEN _c.course_code LIKE 'ECON%' THEN 'Economics'
        WHEN _c.course_code LIKE 'BUSC%' THEN 'Business Communication'
        WHEN _c.course_code LIKE 'BUSE%' THEN 'Entrepreneurship'
        WHEN _c.course_code LIKE 'CGES%' THEN 'Corporate Governance'
        ELSE 'Other'
    END AS MajorName,

    CASE
        WHEN SUBSTRING(_c.course_code, 5, 1) IN ('1', '2', '3') THEN 'Undergraduate'
        WHEN SUBSTRING(_c.course_code, 5, 1) = '4' THEN 'Graduate'
        WHEN SUBSTRING(_c.course_code, 5, 1) = '9' THEN 'Research'
        ELSE 'Unknown'
    END AS StudyLevel,

    CASE
        -- Research Level
        WHEN SUBSTRING(_c.course_code, 5, 1) = '9' THEN 'Master of Business Research'

        -- Graduate Level (Level 4)
        WHEN SUBSTRING(_c.course_code, 5, 1) = '4' AND (_c.course_code LIKE 'MSIT%' OR _c.course_code LIKE 'MBIS%')
            THEN 'Master of Information and Communications Technology'
        WHEN SUBSTRING(_c.course_code, 5, 1) = '4'
            THEN 'Master of Business Administration' -- Default for ACCT, MGMT, MPMG, CGES at Level 4

        -- Undergraduate Level (Levels 1, 2, 3)
        WHEN SUBSTRING(_c.course_code, 5, 1) IN ('1', '2', '3')
            THEN 'Bachelor of Business'

        ELSE 'Unknown Program'
    END AS Degree,

    -- Decode Enrollment Type
    CASE _e.type
        WHEN 1 THEN 'DesignerEnrollment'
        WHEN 2 THEN 'ObserverEnrollment'
        WHEN 3 THEN 'StudentEnrollment'
        WHEN 4 THEN 'StudentViewEnrollment'
        WHEN 5 THEN 'TeacherEnrollment'
        WHEN 6 THEN 'TaEnrollment'
        ELSE 'unknown'
    END AS EnrollmentType,

    -- Decode Enrollment Status
    CASE _e.workflow_state
        WHEN 1 THEN 'creation_pending'
        WHEN 2 THEN 'inactive'
        WHEN 3 THEN 'active'
        WHEN 4 THEN 'rejected'
        WHEN 5 THEN 'deleted'
        WHEN 6 THEN 'invited'
        WHEN 7 THEN 'completed'
        ELSE 'unknown'
    END AS EnrollmentStatus

FROM canvas.enrollments AS _e
    INNER JOIN canvas.users AS _u ON _e.user_id = _u.id
    INNER JOIN canvas.pseudonyms AS _p ON _u.id = _p.user_id
    INNER JOIN canvas.courses AS _c ON _e.course_id = _c.id
    INNER JOIN canvas.enrollment_terms AS _et ON _c.enrollment_term_id = _et.id
    LEFT JOIN canvas.scores AS _s ON _e.id = _s.enrollment_id AND _s.course_score = 1

WHERE _e.type = 3
  AND NOT _e.workflow_state = 5
  AND NOT _u.workflow_state = 3
  AND NOT _p.workflow_state = 2
  AND NOT _c.workflow_state = 3
  AND NOT _et.workflow_state = 2
  AND _p.integration_id IS NOT NULL
  AND NOT enrollment_term_id = 1
  AND _p.integration_id like 'CIM%'
  AND (_s.workflow_state IS NULL OR NOT _s.workflow_state = 2);


select * from canvas.course



select * from canvas.submissions__workflow_state


select * from canvas.context_external_tools__context_type

select * from canvas.quiz_submissions

SELECT
    _qs.id AS SubmissionId,
    _q.title AS QuizTitle,
    _u.name AS StudentName,
    _p.integration_id AS StudentID,
    _c.course_code AS CourseCode, -- NEW: Select the course code
    _qs.attempt AS AttemptNumber,
    _qs.score AS SubmissionScore,
    _qs.kept_score AS KeptScore,
    _qs.workflow_state AS SubmissionWorkflowState,
    _qs.started_at AS StartedAt,
    _qs.finished_at AS FinishedAt,
    _qs.created_at AS CreatedAt,
    _qs.updated_at AS UpdatedAt
FROM
    canvas.quiz_submissions AS _qs
    JOIN canvas.quizzes AS _q ON _qs.quiz_id = _q.id
    JOIN canvas.users AS _u ON _qs.user_id = _u.id
    JOIN canvas.pseudonyms AS _p ON _p.user_id = _u.id
    -- NEW JOIN: Link quizzes to courses using context_id and context_type
    JOIN canvas.courses AS _c ON _q.context_id = _c.id AND _q.context_type = 1
WHERE
    _q.title LIKE 'Week%'
     AND NOT _q.workflow_state = 2
     AND NOT _c.workflow_state = 3
     AND _p.integration_id IS NOT NULL

select * from canvas.context_external_tools
select * from canvas.SubmissionsView where AssessmentName like 'Roll%'

select * from canvas.quiz_questions__workflow_state


select *
from canvas.SubmissionsView where SubmissionType = 'unsubmitted' and DueDate < CAST(GETDATE() AS DATE);

select *
from canvas.SubmissionsView where SubmissionType = 'unsubmitted' and DueDate < CAST(GETDATE() AS DATE)
group by  AssessmentName;

select
    _en.EnrollmentTerm,
    _s.StudentID,
    _s.StudentName,
    _c.CourseCode

select distinct * from canvas.EnrollmentsView


CREATE VIEW canvas.StudentRiskTrainingDataView AS
WITH
  StudentMetrics AS (
    SELECT
      s.StudentID,
      s.CourseCode,
      e.EnrollmentTerm,
      e.Campus,
      e.MajorName,
      e.StudyLevel,
      e.Degree,

      -- Assignment metrics
      COUNT(DISTINCT s.SubmissionID) AS TotalAssignments,
      COUNT(DISTINCT CASE WHEN s.SubmissionType = 'submitted' OR s.SubmissionType = 'graded' THEN s.SubmissionID END) AS CompletedAssignments,
      COUNT(DISTINCT CASE WHEN s.SubmissionType = 'unsubmitted' AND s.DueDate < CAST(GETDATE() AS DATE) THEN s.SubmissionID END) AS MissingAssignments,
      COUNT(DISTINCT CASE WHEN s.LatePolicyStatus = 'late' THEN s.SubmissionID END) AS LateSubmissions,

      -- Grade metrics
      AVG(CASE WHEN s.Grade IS NOT NULL THEN CAST(s.Grade AS FLOAT) END) AS AverageGrade,
      MIN(CASE WHEN s.Grade IS NOT NULL THEN CAST(s.Grade AS FLOAT) END) AS LowestGrade,
      MAX(CASE WHEN s.Grade IS NOT NULL THEN CAST(s.Grade AS FLOAT) END) AS HighestGrade,
      STDEV(CASE WHEN s.Grade IS NOT NULL THEN CAST(s.Grade AS FLOAT) END) AS GradeStdDev,

      -- Specific assessment grades (features)
      MAX(CASE WHEN s.AssessmentName LIKE '%AT1%' OR s.AssessmentName LIKE '%at1%' THEN CAST(s.Grade AS FLOAT) END) AS AT1_Grade,
      MAX(CASE WHEN s.AssessmentName LIKE '%AT2%' OR s.AssessmentName LIKE '%at2%' THEN CAST(s.Grade AS FLOAT) END) AS AT2_Grade,
      MAX(CASE WHEN s.AssessmentName LIKE '%AT3%' OR s.AssessmentName LIKE '%at3%' THEN CAST(s.Grade AS FLOAT) END) AS AT3_Grade,
      MAX(CASE WHEN s.AssessmentName LIKE '%AT4%' OR s.AssessmentName LIKE '%at4%' THEN CAST(s.Grade AS FLOAT) END) AS AT4_Grade,

      -- Time-based metrics
      DATEDIFF(DAY, MAX(s.SubmissionDate), GETDATE()) AS DaysSinceLastSubmission,
      AVG(CASE WHEN s.SubmissionDate IS NOT NULL AND s.DueDate IS NOT NULL
          THEN DATEDIFF(DAY, s.DueDate, s.SubmissionDate) END) AS AvgDaysFromDueDate,

      -- Submission patterns
      CASE
        WHEN COUNT(DISTINCT s.SubmissionID) > 0
        THEN CAST(COUNT(DISTINCT CASE WHEN s.SubmissionType IN ('submitted', 'graded') THEN s.SubmissionID END) AS FLOAT)
          / CAST(COUNT(DISTINCT s.SubmissionID) AS FLOAT) * 100.0
        ELSE 0.0
      END AS SubmissionRate,

      -- Early detection metrics (first 30 days of course)
      AVG(CASE
        WHEN s.DueDate <= DATEADD(DAY, 30, (SELECT MIN(s2.DueDate)
                                             FROM canvas.SubmissionsView s2
                                             WHERE s2.StudentID = s.StudentID
                                             AND s2.CourseCode = s.CourseCode))
        THEN CAST(s.Grade AS FLOAT)
      END) AS EarlyAssignmentAvg,

      -- Current grade (target variable)
      e.CurrentGrade AS FinalGrade,

      -- Risk label (target for classification)
      CASE
        WHEN e.CurrentGrade < 50 THEN 'High Risk'
        WHEN e.CurrentGrade < 65 THEN 'Medium Risk'
        WHEN e.CurrentGrade < 75 THEN 'Low Risk'
        ELSE 'On Track'
      END AS RiskCategory

    FROM
      canvas.SubmissionsView AS s
      INNER JOIN canvas.EnrollmentsView AS e ON s.StudentID = e.StudentID AND s.CourseCode = e.CourseCode
    WHERE
      e.EnrollmentStatus = 'active'
      AND s.AssessmentType = 'online_upload'
    GROUP BY
      s.StudentID,
      s.CourseCode,
      e.EnrollmentTerm,
      e.Campus,
      e.MajorName,
      e.StudyLevel,
      e.Degree,
      e.CurrentGrade
  )
SELECT
  StudentID,
  CourseCode,
  EnrollmentTerm,
  Campus,
  MajorName,
  StudyLevel,
  Degree,
  TotalAssignments,
  CompletedAssignments,
  MissingAssignments,
  LateSubmissions,
  ISNULL(AverageGrade, 0.0) AS AverageGrade,
  ISNULL(LowestGrade, 0.0) AS LowestGrade,
  ISNULL(HighestGrade, 0.0) AS HighestGrade,
  ISNULL(GradeStdDev, 0.0) AS GradeStdDev,
  ISNULL(AT1_Grade, 0.0) AS AT1_Grade,
  ISNULL(AT2_Grade, 0.0) AS AT2_Grade,
  ISNULL(AT3_Grade, 0.0) AS AT3_Grade,
  ISNULL(AT4_Grade, 0.0) AS AT4_Grade,
  ISNULL(DaysSinceLastSubmission, 0) AS DaysSinceLastSubmission,
  ISNULL(AvgDaysFromDueDate, 0) AS AvgDaysFromDueDate,
  ISNULL(SubmissionRate, 0.0) AS SubmissionRate,
  ISNULL(EarlyAssignmentAvg, 0.0) AS EarlyAssignmentAvg,
  FinalGrade,
  RiskCategory
FROM
  StudentMetrics;

-- First, let's check what data we have
SELECT TOP 10
    StudentID,
    CourseCode,
    AssessmentType,
    SubmissionType,
    Grade,
    DueDate
FROM canvas.SubmissionsView;

-- Check enrollments
SELECT TOP 10
    StudentID,
    CourseCode,
    EnrollmentStatus,
    CurrentGrade
FROM canvas.EnrollmentsView;


CREATE VIEW canvas.StudentRiskTrainingDataView AS
WITH
  StudentMetrics AS (
    SELECT
      s.StudentID,
      s.CourseCode,
      e.EnrollmentTerm,
      e.Campus,
      e.MajorName,
      e.StudyLevel,
      e.Degree,

      -- Assignment metrics
      COUNT(DISTINCT s.SubmissionID) AS TotalAssignments,
      COUNT(DISTINCT CASE WHEN s.SubmissionType IN ('submitted', 'graded') THEN s.SubmissionID END) AS CompletedAssignments,
      COUNT(DISTINCT CASE WHEN s.SubmissionType = 'unsubmitted' AND s.DueDate < CAST(GETDATE() AS DATE) THEN s.SubmissionID END) AS MissingAssignments,
      COUNT(DISTINCT CASE WHEN s.LatePolicyStatus = 'late' THEN s.SubmissionID END) AS LateSubmissions,

      -- Grade metrics
      AVG(CASE WHEN s.Grade IS NOT NULL THEN CAST(s.Grade AS FLOAT) END) AS AverageGrade,
      MIN(CASE WHEN s.Grade IS NOT NULL THEN CAST(s.Grade AS FLOAT) END) AS LowestGrade,
      MAX(CASE WHEN s.Grade IS NOT NULL THEN CAST(s.Grade AS FLOAT) END) AS HighestGrade,
      STDEV(CASE WHEN s.Grade IS NOT NULL THEN CAST(s.Grade AS FLOAT) END) AS GradeStdDev,

      -- Specific assessment grades
      MAX(CASE WHEN s.AssessmentName LIKE '%AT1%' OR s.AssessmentName LIKE '%at1%' THEN CAST(s.Grade AS FLOAT) END) AS AT1_Grade,
      MAX(CASE WHEN s.AssessmentName LIKE '%AT2%' OR s.AssessmentName LIKE '%at2%' THEN CAST(s.Grade AS FLOAT) END) AS AT2_Grade,
      MAX(CASE WHEN s.AssessmentName LIKE '%AT3%' OR s.AssessmentName LIKE '%at3%' THEN CAST(s.Grade AS FLOAT) END) AS AT3_Grade,
      MAX(CASE WHEN s.AssessmentName LIKE '%AT4%' OR s.AssessmentName LIKE '%at4%' THEN CAST(s.Grade AS FLOAT) END) AS AT4_Grade,

      -- Time-based metrics
      DATEDIFF(DAY, MAX(s.SubmissionDate), GETDATE()) AS DaysSinceLastSubmission,
      AVG(CASE WHEN s.SubmissionDate IS NOT NULL AND s.DueDate IS NOT NULL
          THEN DATEDIFF(DAY, s.DueDate, s.SubmissionDate) END) AS AvgDaysFromDueDate,

      -- Submission rate
      CASE
        WHEN COUNT(DISTINCT s.SubmissionID) > 0
        THEN CAST(COUNT(DISTINCT CASE WHEN s.SubmissionType IN ('submitted', 'graded') THEN s.SubmissionID END) AS FLOAT)
          / CAST(COUNT(DISTINCT s.SubmissionID) AS FLOAT) * 100.0
        ELSE 0.0
      END AS SubmissionRate,

      -- Current grade
      MAX(e.CurrentGrade) AS FinalGrade,

      -- Risk category
      CASE
        WHEN MAX(e.CurrentGrade) < 50 THEN 'High Risk'
        WHEN MAX(e.CurrentGrade) < 65 THEN 'Medium Risk'
        WHEN MAX(e.CurrentGrade) < 75 THEN 'Low Risk'
        ELSE 'On Track'
      END AS RiskCategory

    FROM
      canvas.SubmissionsView AS s
      INNER JOIN canvas.EnrollmentsView AS e ON s.StudentID = e.StudentID AND s.CourseCode = e.CourseCode
    WHERE
      e.EnrollmentStatus = 'active'
    GROUP BY
      s.StudentID,
      s.CourseCode,
      e.EnrollmentTerm,
      e.Campus,
      e.MajorName,
      e.StudyLevel,
      e.Degree
  )
SELECT
  StudentID,
  CourseCode,
  EnrollmentTerm,
  Campus,
  MajorName,
  StudyLevel,
  Degree,
  TotalAssignments,
  CompletedAssignments,
  MissingAssignments,
  LateSubmissions,
  ISNULL(AverageGrade, 0.0) AS AverageGrade,
  ISNULL(LowestGrade, 0.0) AS LowestGrade,
  ISNULL(HighestGrade, 0.0) AS HighestGrade,
  ISNULL(GradeStdDev, 0.0) AS GradeStdDev,
  ISNULL(AT1_Grade, 0.0) AS AT1_Grade,
  ISNULL(AT2_Grade, 0.0) AS AT2_Grade,
  ISNULL(AT3_Grade, 0.0) AS AT3_Grade,
  ISNULL(AT4_Grade, 0.0) AS AT4_Grade,
  ISNULL(DaysSinceLastSubmission, 0) AS DaysSinceLastSubmission,
  ISNULL(AvgDaysFromDueDate, 0) AS AvgDaysFromDueDate,
  ISNULL(SubmissionRate, 0.0) AS SubmissionRate,
  FinalGrade,
  RiskCategory
FROM
  StudentMetrics;
select top 10 *
from canvas.StudentRiskTrainingDataView;
select top  *
from StudentRiskTrainingDataView;

select distinct * from canvas.users__workflow_state

CREATE TABLE dbo.ProgramDirectorUnitMapping (
    MappingID INT IDENTITY(1,1) PRIMARY KEY,
    ProgramDirectorID INT NOT NULL,
    UnitCode VARCHAR(50) NOT NULL,
    CreatedAt DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_ProgramDirector FOREIGN KEY (ProgramDirectorID)
        REFERENCES dbo.ProgramDirectors(DirectorID),
    CONSTRAINT UQ_DirectorUnit UNIQUE (ProgramDirectorID, UnitCode)
);


create table dbo.SessionDates (
    Year INT NOT NULL,
    Session INT NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    PRIMARY KEY (Year, Session)
)
select * from ProgramDirectorUnitMapping
INSERT INTO dbo.SessionDates (Year, Session, StartDate, EndDate)
VALUES
    (2025, 3, '2025-09-29', '2025-12-19'),
    (2026, 1, '2026-02-02', '2026-04-24'), -- Ends at 'End of Study Period'
    (2026, 2, '2026-06-15', '2026-09-04'), -- Ends at 'End of Study Period'
    (2026, 3, '2026-09-28', '2026-12-18'); -- Ends at 'End of Study Period'

INSERT INTO dbo.ProgramDirectorUnitMapping (ProgramDirectorID, UnitCode)
SELECT
    pd.DirectorID,
    u.UnitCode
FROM (VALUES
    ('Dr Arif Noor', 'ACCT401'), ('Dr Arif Noor', 'ACCT402'), ('Dr Arif Noor', 'ACCT403'), ('Dr Arif Noor', 'ACCT404'), ('Dr Arif Noor', 'ACCT405'),
    ('Dr Arif Noor', 'ACCT406'), ('Dr Arif Noor', 'ACCT407'), ('Dr Arif Noor', 'ACCT408'), ('Dr Arif Noor', 'ACCT409'), ('Dr Arif Noor', 'ACCT410'),
    ('Dr Arif Noor', 'ECON401'), ('Dr Arif Noor', 'CGES401'), ('Dr Arif Noor', 'LAWS401'),
    ('Mr Qaisar Khan', 'MGMT401'), ('Mr Qaisar Khan', 'MGMT402'), ('Mr Qaisar Khan', 'MGMT403'), ('Mr Qaisar Khan', 'MGMT404'),
    ('Dr Indra Seher', 'MBRES901'), ('Dr Indra Seher', 'MBRES902'), ('Dr Indra Seher', 'MBRES903'), ('Dr Indra Seher', 'MBRES904'),
    ('Dr Indra Seher', 'MBRES905'), ('Dr Indra Seher', 'MBRES906'),
    ('Mr Alexander Menge', 'HOST201'), ('Mr Alexander Menge', 'HOST202'), ('Mr Alexander Menge', 'HOST203'), ('Mr Alexander Menge', 'HOST204'),
    ('Mr Alexander Menge', 'HOST301'), ('Mr Alexander Menge', 'HOST302'), ('Mr Alexander Menge', 'HOST303'), ('Mr Alexander Menge', 'HOST304'),
    ('Dr Amandeep Sehmi', 'MGMT201'), ('Dr Amandeep Sehmi', 'MGMT202'), ('Dr Amandeep Sehmi', 'MGMT203'),
    ('Dr Amandeep Sehmi', 'MGMT301'), ('Dr Amandeep Sehmi', 'MGMT302'), ('Dr Amandeep Sehmi', 'MGMT303'),
    ('Dr Amandeep Sehmi', 'BUSE301'), ('Dr Amandeep Sehmi', 'BUSS101'), ('Dr Amandeep Sehmi', 'BUSC101'), ('Dr Amandeep Sehmi', 'MKTG101'),
    ('Dr Rekha C R', 'ITIS101'), ('Dr Rekha C R', 'ISBS201'), ('Dr Rekha C R', 'ISBS202'), ('Dr Rekha C R', 'ISBS203'), ('Dr Rekha C R', 'ISBS204'),
    ('Dr Rekha C R', 'ISBS301'), ('Dr Rekha C R', 'ISBS302'), ('Dr Rekha C R', 'ISBS303'), ('Dr Rekha C R', 'ISBS304'),
    ('Dr Arosha Senanayake', 'MBIS401'), ('Dr Arosha Senanayake', 'MBIS402'), ('Dr Arosha Senanayake', 'MBIS403'), ('Dr Arosha Senanayake', 'MBIS404'),
    ('Dr Arosha Senanayake', 'MBIS405'), ('Dr Arosha Senanayake', 'MBIS406'), ('Dr Arosha Senanayake', 'MSIT401'), ('Dr Arosha Senanayake', 'MSIT402'),
    ('Dr Arosha Senanayake', 'MSIT403'), ('Dr Arosha Senanayake', 'MSIT404'), ('Dr Arosha Senanayake', 'MSIT405'),
    ('Dr Emmanuel Tenakwah', 'ACCT101'), ('Dr Emmanuel Tenakwah', 'ACCT201'), ('Dr Emmanuel Tenakwah', 'ACCT202'), ('Dr Emmanuel Tenakwah', 'ACCT203'),
    ('Dr Emmanuel Tenakwah', 'ACCT301'), ('Dr Emmanuel Tenakwah', 'ACCT302'), ('Dr Emmanuel Tenakwah', 'ACCT303'), ('Dr Emmanuel Tenakwah', 'ACCT304'),
    ('Dr Emmanuel Tenakwah', 'ACCT305'), ('Dr Emmanuel Tenakwah', 'BUSE201'), ('Dr Emmanuel Tenakwah', 'FINC201'), ('Dr Emmanuel Tenakwah', 'LAWS101')
) AS u(DirectorName, UnitCode)
INNER JOIN dbo.ProgramDirectors pd ON pd.name = u.DirectorName;

/* 1. Define Session Dates CTE */
WITH SessionDates (SessionYear, SessionInt, StartDate, EndDate) AS (
    SELECT 2025, 3, '2025-09-29', '2025-12-19'
    UNION ALL
    SELECT 2026, 1, '2026-02-02', '2026-04-24'
    UNION ALL
    SELECT 2026, 2, '2026-06-15', '2026-09-04'
    UNION ALL
    SELECT 2026, 3, '2026-09-28', '2026-12-18'
)

SELECT
    _s.id               AS SubmissionID,
    _u.name             AS StudentName,       -- Added Name to help verify
    _a.title            AS AssessmentName,
    _s.submitted_at     AS LastSyncedDate,    -- Renamed for clarity

    /* WEEK CALCULATION */
    CAST(
        CASE
            WHEN _s.submitted_at IS NULL THEN 0
            WHEN sd.StartDate IS NULL THEN -1 -- Returns -1 if date is outside session range
            ELSE FLOOR(DATEDIFF(DAY, sd.StartDate, _s.submitted_at) / 7.0) + 1
        END
    AS INT) AS WeekNumber

FROM canvas.submissions AS _s
    INNER JOIN canvas.assignments AS _a ON _s.assignment_id = _a.id
    INNER JOIN canvas.courses AS _c ON _a.context_id = _c.id AND _a.context_type = 1
    INNER JOIN canvas.users AS _u ON _s.user_id = _u.id
    INNER JOIN canvas.pseudonyms AS _p ON _u.id = _p.user_id

    /* JOIN SessionDates */
    LEFT JOIN SessionDates sd
        ON _s.submitted_at BETWEEN DATEADD(day, -7, sd.StartDate) AND DATEADD(day, 7, sd.EndDate)

WHERE
    /* CHANGED FILTER: Look for ANY attendance assignment, not just the standard tool */
    _a.title LIKE '%Attendance%'

    AND _p.integration_id IS NOT NULL


create schema silver;
go

CREATE TABLE silver.StudentEnrollments (
    EnrollmentID       BIGINT PRIMARY KEY, -- Assuming distinct enrollment ID
    StudentID          NVARCHAR(50),
    StudentName        NVARCHAR(255),
    TotalActivityTime  INT,
    CourseSection      NVARCHAR(255),
    CourseCode         NVARCHAR(50),
    EnrollmentTerm     NVARCHAR(50),
    CurrentGrade       DECIMAL(5,2),       -- Adjust precision as needed
    Campus             NVARCHAR(50),
    MajorName          NVARCHAR(100),
    StudyLevel         NVARCHAR(50),
    Degree             NVARCHAR(100),
    EnrollmentType     NVARCHAR(50),
    EnrollmentStatus   NVARCHAR(50),
    LastLoadedDate     DATETIME2 DEFAULT GETDATE()
);


EXEC gold.usp_CourseCampusAvailability;

CREATE OR ALTER PROCEDURE gold.usp_CourseCampusAvailability
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        CourseCode,
        EnrollmentTerm,
        SUM(CASE WHEN Sydney = 'Yes' THEN 1 ELSE 0 END) AS Sydney,
        SUM(CASE WHEN Haymarket = 'Yes' THEN 1 ELSE 0 END) AS Haymarket,
        SUM(CASE WHEN Darwin = 'Yes' THEN 1 ELSE 0 END) AS Darwin,
        SUM(CASE WHEN Melbourne = 'Yes' THEN 1 ELSE 0 END) AS Melbourne,
        MAX(LastLoadedDate) AS LastLoadedDate
    FROM
        silver.CourseCampusAvailability
    GROUP BY
        CourseCode,
        EnrollmentTerm;
END;
GO


SELECT
        CourseCode,
        EnrollmentTerm,
        SUM(CASE WHEN Sydney = 'Yes' THEN 1 ELSE 0 END) AS Sydney,
        SUM(CASE WHEN Haymarket = 'Yes' THEN 1 ELSE 0 END) AS Haymarket,
        SUM(CASE WHEN Darwin = 'Yes' THEN 1 ELSE 0 END) AS Darwin,
        SUM(CASE WHEN Melbourne = 'Yes' THEN 1 ELSE 0 END) AS Melbourne
    FROM
        silver.CourseCampusAvailability
    GROUP BY
        CourseCode,
        EnrollmentTerm;

CREATE OR ALTER PROCEDURE silver.usp_Load_StudentEnrollments
AS
BEGIN
    SET NOCOUNT ON;

    WITH CleanedEnrollments AS (
        SELECT DISTINCT
            _e.id                  AS EnrollmentID,
            _p.integration_id      AS StudentID,
            _u.name                AS StudentName,
            _e.total_activity_time AS TotalActivityTime,
            _cs.name               AS CourseSection,
            _c.course_code         AS CourseCode,
            _et.name               AS EnrollmentTerm,
            _s.current_score       AS CurrentGrade,

            CASE
                WHEN _cs.name LIKE '%Haymarket%' THEN 'Haymarket'
                WHEN _cs.name LIKE '%Darwin%' THEN 'Darwin'
                WHEN _cs.name LIKE '%Melbourne%' THEN 'Melbourne'
                WHEN _cs.name LIKE '%Darlinghurst%' THEN 'Darlinghurst'
                WHEN _cs.name LIKE '%Sydney%' OR _cs.name LIKE '%Redfern%' THEN 'Redfern'
                ELSE _cs.name
            END AS Campus,

            CASE
                WHEN _c.course_code LIKE 'HOST%' THEN 'Hospitality Management'
                WHEN _c.course_code LIKE 'ACCT%' OR _c.course_code LIKE 'ACC%' THEN 'Accounting'
                WHEN _c.course_code LIKE 'ISBS%' OR _c.course_code LIKE 'ITIS%' THEN 'Information Systems'
                WHEN _c.course_code LIKE 'MGMT%' THEN 'Management'
                WHEN _c.course_code LIKE 'MKTG%' THEN 'Marketing'
                WHEN _c.course_code LIKE 'MPMG%' THEN 'Project Management'
                WHEN _c.course_code LIKE 'MSIT%' OR _c.course_code LIKE 'MBIS%' THEN 'Info & Comms Technology'
                WHEN _c.course_code LIKE 'MRES%' THEN 'Business Research'
                WHEN _c.course_code LIKE 'ECON%' THEN 'Economics'
                WHEN _c.course_code LIKE 'BUSC%' THEN 'Business Communication'
                WHEN _c.course_code LIKE 'BUSE%' THEN 'Entrepreneurship'
                WHEN _c.course_code LIKE 'CGES%' THEN 'Corporate Governance'
                ELSE 'Other'
            END AS MajorName,

            CASE
                WHEN SUBSTRING(_c.course_code, 5, 1) IN ('1', '2', '3') THEN 'Undergraduate'
                WHEN SUBSTRING(_c.course_code, 5, 1) = '4' THEN 'Graduate'
                WHEN SUBSTRING(_c.course_code, 5, 1) = '9' THEN 'Research'
                ELSE 'Unknown'
            END AS StudyLevel,

            CASE
                WHEN SUBSTRING(_c.course_code, 5, 1) = '9' THEN 'Master of Business Research'
                WHEN SUBSTRING(_c.course_code, 5, 1) = '4' AND (_c.course_code LIKE 'MSIT%' OR _c.course_code LIKE 'MBIS%') THEN 'Master of Information and Communications Technology'
                WHEN SUBSTRING(_c.course_code, 5, 1) = '4' THEN 'Master of Business Administration'
                WHEN SUBSTRING(_c.course_code, 5, 1) IN ('1', '2', '3') THEN 'Bachelor of Business'
                ELSE 'Unknown Program'
            END AS Degree,

            CASE _e.type
                WHEN 1 THEN 'DesignerEnrollment'
                WHEN 2 THEN 'ObserverEnrollment'
                WHEN 3 THEN 'StudentEnrollment'
                WHEN 4 THEN 'StudentViewEnrollment'
                WHEN 5 THEN 'TeacherEnrollment'
                WHEN 6 THEN 'TaEnrollment'
                ELSE 'unknown'
            END AS EnrollmentType,

            CASE _e.workflow_state
                WHEN 1 THEN 'creation_pending'
                WHEN 2 THEN 'inactive'
                WHEN 3 THEN 'active'
                WHEN 4 THEN 'rejected'
                WHEN 5 THEN 'deleted'
                WHEN 6 THEN 'invited'
                WHEN 7 THEN 'completed'
                ELSE 'unknown'
            END AS EnrollmentStatus

        FROM canvas.enrollments AS _e
            INNER JOIN canvas.users AS _u ON _e.user_id = _u.id
            INNER JOIN canvas.pseudonyms AS _p ON _u.id = _p.user_id
            INNER JOIN canvas.courses AS _c ON _e.course_id = _c.id
            INNER JOIN canvas.enrollment_terms AS _et ON _c.enrollment_term_id = _et.id
            INNER JOIN canvas.course_sections AS _cs ON _e.course_section_id = _cs.id
            LEFT JOIN canvas.scores AS _s ON _e.id = _s.enrollment_id AND _s.course_score = 1

        WHERE _e.type = 3
          AND NOT _e.workflow_state = 5
          AND NOT _u.workflow_state = 3
          AND NOT _p.workflow_state = 2
          AND NOT _c.workflow_state = 3
          AND NOT _et.workflow_state = 2
          AND _et.name != 'Default Term'
          AND _p.integration_id IS NOT NULL
          AND _p.integration_id like 'CIM%'
          AND (_s.workflow_state IS NULL OR NOT _s.workflow_state = 2)
    )

    MERGE INTO silver.StudentEnrollments AS Target
    USING CleanedEnrollments AS Source
    ON Target.EnrollmentID = Source.EnrollmentID

    WHEN MATCHED THEN
        UPDATE SET
            Target.TotalActivityTime = Source.TotalActivityTime,
            Target.CurrentGrade      = Source.CurrentGrade,
            Target.EnrollmentStatus  = Source.EnrollmentStatus,
            Target.LastLoadedDate    = GETDATE()

    WHEN NOT MATCHED THEN
        INSERT (EnrollmentID, StudentID, StudentName, TotalActivityTime, CourseSection, CourseCode, EnrollmentTerm, CurrentGrade, Campus, MajorName, StudyLevel, Degree, EnrollmentType, EnrollmentStatus)
        VALUES (Source.EnrollmentID, Source.StudentID, Source.StudentName, Source.TotalActivityTime, Source.CourseSection, Source.CourseCode, Source.EnrollmentTerm, Source.CurrentGrade, Source.Campus, Source.MajorName, Source.StudyLevel, Source.Degree, Source.EnrollmentType, Source.EnrollmentStatus);
END;




    WITH EnrollmentCounts AS (SELECT StudentID,
                                     COUNT(DISTINCT CASE
                                                        WHEN EnrollmentStatus = 'completed'
                                                            THEN EnrollmentID END) AS CompletedEnrollments,
                                     COUNT(DISTINCT CASE
                                                        WHEN EnrollmentStatus = 'active'
                                                            THEN EnrollmentID END) AS ActiveEnrollments
                              FROM canvas.EnrollmentsView
                              GROUP BY StudentID)
    SELECT _u.name                                          AS StudentNamee,
           _p.integration_id                                AS StudentID,
           IIF(ActiveEnrollments > 0, 'active', 'inactive') AS CurrentStatus,

           MAX(_e.last_activity_at)                         AS LastActivityDate,
           MAX(_cv.Campus)                                  AS Campus,
           MAX(_cv.MajorName)                               AS Major,
           MAX(_cv.StudyLevel)                              AS StudyLevel,
           ISNULL(MAX(ec.CompletedEnrollments), 0)          AS CompletedEnrollments,
           ISNULL(MAX(ec.ActiveEnrollments), 0)             AS ActiveEnrollments
    FROM canvas.enrollments AS _e
             JOIN canvas.users AS _u ON _e.user_id = _u.id
             LEFT JOIN canvas.pseudonyms AS _p ON _u.id = _p.user_id
             LEFT JOIN canvas.EnrollmentsView AS _cv ON _cv.EnrollmentID = _e.id
             LEFT JOIN EnrollmentCounts AS ec ON ec.StudentID = _p.integration_id
             LEFT JOIN canvas.users__workflow_state AS _ws ON _u.workflow_state = _ws.id
    WHERE _e.type = 3
      AND _p.integration_id IS NOT NULL
    GROUP BY _u.name,
             _p.integration_id,
             ec.ActiveEnrollments,
             ec.CompletedEnrollments




exec silver.usp_Load_Students


CREATE TABLE silver.Student (
    StudentID            NVARCHAR(50) PRIMARY KEY,
    StudentNamee          NVARCHAR(255),
    CurrentStatus        NVARCHAR(20),
    LastActivityDate     DATETIME2,
    Campus               NVARCHAR(100),
    Major                NVARCHAR(100),
    StudyLevel           NVARCHAR(50),
    CompletedEnrollments INT DEFAULT 0,
    ActiveEnrollments    INT DEFAULT 0,
    LastLoadedDate       DATETIME2 DEFAULT GETDATE()
);


CREATE TABLE silver.Courses (
    CourseId             BIGINT PRIMARY KEY,
    CourseName           NVARCHAR(255),
    CourseCode           NVARCHAR(50),
    ProgramDirector      NVARCHAR(255),
    TermName             NVARCHAR(100),
    EnrollmentStartDate  DATETIME2,
    EnrollmentEndDate    DATETIME2,
    LastLoadedDate       DATETIME2 DEFAULT GETDATE()
);


    CREATE OR ALTER PROCEDURE silver.usp_Load_CourseDetails
AS
BEGIN
    SET NOCOUNT ON;

    -- 1. Define the Source Logic
    WITH SourceCourses AS (
        SELECT DISTINCT
            _c.id          AS CourseId,
            _pms.Name      AS ProgramDirector,
            _c.name        AS CourseName,
            _c.course_code AS CourseCode,
            _et.name       AS TermName,
            _et.start_at   AS EnrollmentStartDate,
            _et.end_at     AS EnrollmentEndDate
        FROM canvas.courses AS _c
            JOIN canvas.enrollment_terms AS _et ON _c.enrollment_term_id = _et.id
            -- Inner join filters out courses that don't have a mapped director
            JOIN canvas.ProgramDirectorUnitMapping AS _pm ON _pm.UnitCode = _c.course_code
            JOIN dbo.ProgramDirectors AS _pms ON _pm.ProgramDirectorID = _pms.DirectorID
        WHERE _c.name NOT LIKE '%Test%'
          AND _c.name NOT LIKE '%Sandbox%'
          AND _et.name NOT LIKE '%Default%'
    )

    -- 2. Merge into Silver Target
    MERGE INTO silver.Courses AS Target
    USING SourceCourses AS Source
    ON Target.CourseId = Source.CourseId

    -- Update details if the course exists (e.g. Director changed, dates changed)
    WHEN MATCHED THEN
        UPDATE SET
            Target.CourseName          = Source.CourseName,
            Target.CourseCode          = Source.CourseCode,
            Target.ProgramDirector     = Source.ProgramDirector,
            Target.TermName            = Source.TermName,
            Target.EnrollmentStartDate = Source.EnrollmentStartDate,
            Target.EnrollmentEndDate   = Source.EnrollmentEndDate,
            Target.LastLoadedDate      = GETDATE()

    -- Insert new courses
    WHEN NOT MATCHED THEN
        INSERT (CourseId, CourseName, CourseCode, ProgramDirector, TermName, EnrollmentStartDate, EnrollmentEndDate)
        VALUES (Source.CourseId, Source.CourseName, Source.CourseCode, Source.ProgramDirector, Source.TermName, Source.EnrollmentStartDate, Source.EnrollmentEndDate);

END;








CREATE OR ALTER PROCEDURE silver.usp_Load_Students
AS
BEGIN
    SET NOCOUNT ON;

    WITH EnrollmentCounts AS (
        SELECT
            StudentID,
            COUNT(DISTINCT CASE WHEN EnrollmentStatus = 'completed' THEN EnrollmentID END) AS CompletedEnrollments,
            COUNT(DISTINCT CASE WHEN EnrollmentStatus = 'active' THEN EnrollmentID END) AS ActiveEnrollments
        FROM canvas.EnrollmentsView
        GROUP BY StudentID
    ),
    SourceData AS (
        SELECT
            _u.name                                          AS StudentName,
            _p.integration_id                                AS StudentID,
            IIF(ISNULL(ec.ActiveEnrollments, 0) > 0, 'active', 'inactive') AS CurrentStatus,
            MAX(_e.last_activity_at)                         AS LastActivityDate,
            MAX(_cv.Campus)                                  AS Campus,
            MAX(_cv.MajorName)                               AS Major,
            MAX(_cv.StudyLevel)                              AS StudyLevel,
            ISNULL(MAX(ec.CompletedEnrollments), 0)          AS CompletedEnrollments,
            ISNULL(MAX(ec.ActiveEnrollments), 0)             AS ActiveEnrollments
        FROM canvas.enrollments AS _e
            JOIN canvas.users AS _u ON _e.user_id = _u.id
            LEFT JOIN canvas.pseudonyms AS _p ON _u.id = _p.user_id
            LEFT JOIN canvas.EnrollmentsView AS _cv ON _cv.EnrollmentID = _e.id
            LEFT JOIN EnrollmentCounts AS ec ON ec.StudentID = _p.integration_id
            LEFT JOIN canvas.users__workflow_state AS _ws ON _u.workflow_state = _ws.id
        WHERE _e.type = 3
          AND _p.integration_id IS NOT NULL
        GROUP BY _u.name,
                 _p.integration_id,
                 ec.ActiveEnrollments,
                 ec.CompletedEnrollments
    )

    MERGE INTO silver.Students AS Target
    USING SourceData AS Source
    ON Target.StudentID = Source.StudentID

    -- Update existing students with new activity dates or status changes
    WHEN MATCHED THEN
        UPDATE SET
            Target.StudentNamee          = Source.StudentName,
            Target.CurrentStatus        = Source.CurrentStatus,
            Target.LastActivityDate     = Source.LastActivityDate,
            Target.Campus               = Source.Campus,
            Target.Major                = Source.Major,
            Target.StudyLevel           = Source.StudyLevel,
            Target.CompletedEnrollments = Source.CompletedEnrollments,
            Target.ActiveEnrollments    = Source.ActiveEnrollments,
            Target.LastLoadedDate       = GETDATE()

    -- Insert new students
    WHEN NOT MATCHED THEN
        INSERT (StudentID, StudentName, CurrentStatus, LastActivityDate, Campus, Major, StudyLevel, CompletedEnrollments, ActiveEnrollments)
        VALUES (Source.StudentID, Source.StudentName, Source.CurrentStatus, Source.LastActivityDate, Source.Campus, Source.Major, Source.StudyLevel, Source.CompletedEnrollments, Source.ActiveEnrollments);

END;


    CREATE TABLE silver.StudentSubmissions (
    SubmissionID     BIGINT PRIMARY KEY,
    StudentID        NVARCHAR(50),
    CourseCode       NVARCHAR(50),
    Term             NVARCHAR(100),
    CourseID         BIGINT,
    AssessmentName   NVARCHAR(255),
    DueDate          DATETIME2,
    SubmissionDate   DATETIME2,
    SubmissionScore  DECIMAL(10,2), -- Flexible for various grading scales
    AssessmentType   NVARCHAR(255),
    WeekNumber       INT,
    SubmissionType   NVARCHAR(50),
    Grade            NVARCHAR(50),
    LastLoadedDate   DATETIME2 DEFAULT GETDATE()
);


    CREATE OR ALTER PROCEDURE silver.usp_Load_StudentSubmissions
AS
BEGIN
    SET NOCOUNT ON;

    -- 1. Define the Source Logic
    WITH SessionDates (SessionYear, SessionInt, StartDate, EndDate) AS (
        SELECT 2025, 3, '2025-09-29', '2025-12-19'
        UNION ALL
        SELECT 2026, 1, '2026-02-02', '2026-04-24'
        UNION ALL
        SELECT 2026, 2, '2026-06-15', '2026-09-04'
        UNION ALL
        SELECT 2026, 3, '2026-09-28', '2026-12-18'
    ),
    SourceSubmissions AS (
        SELECT
            _s.id               AS SubmissionID,
            _p.integration_id   AS StudentID,
            _c.course_code      AS CourseCode,
            _cv.TermName        AS Term,
            _c.id               AS CourseID,
            _a.title            AS AssessmentName,
            _s.cached_due_date  AS DueDate,
            _s.submitted_at     AS SubmissionDate,
            _s.score            AS SubmissionScore,
            _a.submission_types AS AssessmentType,

            -- Week Calculation
            CAST((DATEDIFF(DAY, sd.StartDate, _s.cached_due_date) / 7) + 1 AS INT) AS WeekNumber,

            -- Submission Type Mapping
            CASE _s.workflow_state
               WHEN 4 THEN 'deleted'
               WHEN 2 THEN 'graded'
               WHEN 5 THEN 'pending_review'
               WHEN 1 THEN 'submitted'
               WHEN 3 THEN 'unsubmitted'
               ELSE 'unknown'
            END AS SubmissionType,

            -- Grade Coalesce
            COALESCE(_s.published_grade, CAST(_s.score AS VARCHAR(50))) AS Grade

        FROM canvas.submissions AS _s
             INNER JOIN canvas.assignments AS _a ON _s.assignment_id = _a.id
             INNER JOIN canvas.courses AS _c ON _a.context_id = _c.id AND _a.context_type = 1
             INNER JOIN canvas.users AS _u ON _s.user_id = _u.id
             INNER JOIN canvas.pseudonyms AS _p ON _u.id = _p.user_id
             -- Assuming CoursesView is an existing view in your database
             INNER JOIN canvas.CoursesView AS _cv ON _cv.CourseId = _s.course_id

             -- Join Session Dates (Hardcoded CTE)
             LEFT JOIN SessionDates sd
                   ON _s.cached_due_date BETWEEN DATEADD(day, -2, sd.StartDate) AND DATEADD(day, 2, sd.EndDate)

        WHERE NOT _s.workflow_state = 44
          AND NOT _u.workflow_state = 3
          AND NOT _c.workflow_state = 3
          AND NOT _a.workflow_state = 2
          AND NOT _p.workflow_state = 2
          AND _p.integration_id IS NOT NULL
          AND _p.integration_id NOT LIKE '%@%'
          AND (SUBSTRING(_c.course_code, 1, 1) LIKE '[A-Z]')
          AND (SUBSTRING(_c.course_code, LEN(_c.course_code), 1) LIKE '[0-9]')
    )

    -- 2. Merge into Silver Target
    MERGE INTO silver.StudentSubmissions AS Target
    USING SourceSubmissions AS Source
    ON Target.SubmissionID = Source.SubmissionID

    -- Update records (e.g., student resubmitted, grade changed, or due date shifted)
    WHEN MATCHED THEN
        UPDATE SET
            Target.SubmissionScore = Source.SubmissionScore,
            Target.SubmissionDate  = Source.SubmissionDate,
            Target.DueDate         = Source.DueDate,
            Target.WeekNumber      = Source.WeekNumber,
            Target.Grade           = Source.Grade,
            Target.SubmissionType  = Source.SubmissionType,
            Target.LastLoadedDate  = GETDATE()

    -- Insert new submissions
    WHEN NOT MATCHED THEN
        INSERT (SubmissionID, StudentID, CourseCode, Term, CourseID, AssessmentName, DueDate, SubmissionDate, SubmissionScore, AssessmentType, WeekNumber, SubmissionType, Grade)
        VALUES (Source.SubmissionID, Source.StudentID, Source.CourseCode, Source.Term, Source.CourseID, Source.AssessmentName, Source.DueDate, Source.SubmissionDate, Source.SubmissionScore, Source.AssessmentType, Source.WeekNumber, Source.SubmissionType, Source.Grade);

END;


        CREATE TABLE silver.QuizSubmissions (
    SubmissionId            BIGINT PRIMARY KEY,
    QuizTitle               NVARCHAR(255),
    Week                    INT,
    StudentName             NVARCHAR(255),
    StudentID               NVARCHAR(50),
    CourseCode              NVARCHAR(50),
    CourseID                BIGINT,
    AttemptNumber           INT,
    SubmissionScore         DECIMAL(10,2),
    KeptScore               DECIMAL(10,2),
    SubmissionWorkflowState NVARCHAR(50), -- Storing raw state; map if needed
    StartedAt               DATETIME2,
    FinishedAt              DATETIME2,
    DueAt                   DATETIME2,
    CreatedAt               DATETIME2,
    UpdatedAt               DATETIME2,
    TermStartDate           DATETIME2,
    TermName                NVARCHAR(100),
    LastLoadedDate          DATETIME2 DEFAULT GETDATE()
);


        CREATE OR ALTER PROCEDURE silver.usp_Load_QuizSubmissions
AS
BEGIN
    SET NOCOUNT ON;

    -- 1. Define the Source Logic
    WITH SourceData AS (
        SELECT
            _qs.id                                                                          AS SubmissionId,
            _q.title                                                                        AS QuizTitle,
            -- Calculate Week number based on Term Start
            FLOOR(DATEDIFF(day, _et.start_at, COALESCE(_q.due_at, _qs.created_at)) / 7) + 1 AS Week,
            _u.name                                                                         AS StudentName,
            _p.integration_id                                                               AS StudentID,
            _c.course_code                                                                  AS CourseCode,
            _c.id                                                                           AS CourseID,
            _qs.attempt                                                                     AS AttemptNumber,
            _qs.score                                                                       AS SubmissionScore,
            _qs.kept_score                                                                  AS KeptScore,
            _qs.workflow_state                                                              AS SubmissionWorkflowState,
            _qs.started_at                                                                  AS StartedAt,
            _qs.finished_at                                                                 AS FinishedAt,
            _q.due_at                                                                       AS DueAt,
            _qs.created_at                                                                  AS CreatedAt,
            _qs.updated_at                                                                  AS UpdatedAt,
            _et.start_at                                                                    AS TermStartDate,
            _cv.TermName                                                                    AS TermName

        FROM canvas.quiz_submissions AS _qs
             JOIN canvas.quizzes AS _q ON _qs.quiz_id = _q.id
             JOIN canvas.users AS _u ON _qs.user_id = _u.id
             JOIN canvas.pseudonyms AS _p ON _p.user_id = _u.id
             JOIN canvas.courses AS _c ON _q.context_id = _c.id AND _q.context_type = 1

             JOIN canvas.enrollment_terms AS _et ON _c.enrollment_term_id = _et.id
             -- Inner Joins here act as filters: only courses with mapped directors are included
             JOIN canvas.ProgramDirectorUnitMapping AS _pm ON _pm.UnitCode = _c.course_code
             JOIN dbo.ProgramDirectors AS _pms ON _pm.ProgramDirectorID = _pms.DirectorID

             JOIN canvas.CoursesView AS _cv on _cv.CourseId = _c.id

        WHERE _q.title LIKE 'Week%'
          AND NOT _q.workflow_state = 2
          AND NOT _c.workflow_state = 3
          AND _p.integration_id IS NOT NULL

          -- Filters from CoursesView logic
          AND _c.name NOT LIKE '%Test%'
          AND _c.name NOT LIKE '%Sandbox%'
          AND _et.name NOT LIKE '%Default%'
    )

    -- 2. Merge into Silver Target
    MERGE INTO silver.QuizSubmissions AS Target
    USING SourceData AS Source
    ON Target.SubmissionId = Source.SubmissionId

    -- Update if re-attempted or graded
    WHEN MATCHED THEN
        UPDATE SET
            Target.QuizTitle               = Source.QuizTitle,
            Target.Week                    = Source.Week,
            Target.AttemptNumber           = Source.AttemptNumber,
            Target.SubmissionScore         = Source.SubmissionScore,
            Target.KeptScore               = Source.KeptScore,
            Target.SubmissionWorkflowState = Source.SubmissionWorkflowState,
            Target.StartedAt               = Source.StartedAt,
            Target.FinishedAt              = Source.FinishedAt,
            Target.UpdatedAt               = Source.UpdatedAt,
            Target.LastLoadedDate          = GETDATE()

    -- Insert new quiz submissions
    WHEN NOT MATCHED THEN
        INSERT (SubmissionId, QuizTitle, Week, StudentName, StudentID, CourseCode, CourseID, AttemptNumber, SubmissionScore, KeptScore, SubmissionWorkflowState, StartedAt, FinishedAt, DueAt, CreatedAt, UpdatedAt, TermStartDate, TermName)
        VALUES (Source.SubmissionId, Source.QuizTitle, Source.Week, Source.StudentName, Source.StudentID, Source.CourseCode, Source.CourseID, Source.AttemptNumber, Source.SubmissionScore, Source.KeptScore, Source.SubmissionWorkflowState, Source.StartedAt, Source.FinishedAt, Source.DueAt, Source.CreatedAt, Source.UpdatedAt, Source.TermStartDate, Source.TermName);

END;


 CREATE TABLE silver.CourseCampusAvailability (
    CourseCode      NVARCHAR(50),
    EnrollmentTerm  NVARCHAR(100),
    Redfern         NVARCHAR(3), -- 'Yes' or 'No'
    Haymarket       NVARCHAR(3),
    Darwin          NVARCHAR(3),
    Melbourne       NVARCHAR(3),
    Darlinghurst    NVARCHAR(3),
    LastLoadedDate  DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT PK_CourseCampusAvailability PRIMARY KEY (CourseCode, EnrollmentTerm)
);



            CREATE OR ALTER PROCEDURE silver.usp_Load_CourseCampusAvailability
AS
BEGIN
    SET NOCOUNT ON;

    WITH CoursesBaseData AS (
        SELECT
            _c.course_code AS CourseCode,
            _et.name       AS EnrollmentTerm,
            CASE
                WHEN _cs.name LIKE '%Haymarket%' THEN 'Haymarket'
                WHEN _cs.name LIKE '%Darwin%' THEN 'Darwin'
                WHEN _cs.name LIKE '%Melbourne%' THEN 'Melbourne'
                WHEN _cs.name LIKE '%Darlinghurst%' THEN 'Darlinghurst'
                WHEN _cs.name LIKE '%Sydney%' OR _cs.name LIKE '%Redfern%' THEN 'Redfern'
                ELSE _cs.name
            END AS MappedCampus
        FROM canvas.enrollments AS _e
            INNER JOIN canvas.users AS _u ON _e.user_id = _u.id
            INNER JOIN canvas.pseudonyms AS _p ON _u.id = _p.user_id
            INNER JOIN canvas.courses AS _c ON _e.course_id = _c.id
            INNER JOIN canvas.enrollment_terms AS _et ON _c.enrollment_term_id = _et.id
            INNER JOIN canvas.course_sections AS _cs ON _e.course_section_id = _cs.id
            LEFT JOIN canvas.scores AS _s ON _e.id = _s.enrollment_id AND _s.course_score = 1
        WHERE _e.type = 3
          AND NOT _e.workflow_state = 5
          AND NOT _u.workflow_state = 3
          AND NOT _p.workflow_state = 2
          AND NOT _c.workflow_state = 3
          AND NOT _et.workflow_state = 2
          AND _p.integration_id IS NOT NULL
          AND NOT _c.enrollment_term_id = 1
          AND _p.integration_id LIKE 'CIM%'
          AND (_s.workflow_state IS NULL OR NOT _s.workflow_state = 2)
    ),
    PivotedData AS (
        SELECT
            CourseCode,
            EnrollmentTerm,
            MAX(IIF(MappedCampus = 'Redfern', 'Yes', 'No'))                       AS Redfern,
            MAX(IIF(MappedCampus = 'Haymarket', 'Yes', 'No'))                     AS Haymarket,
            MAX(IIF(MappedCampus = 'Darwin', 'Yes', 'No'))                        AS Darwin,
            MAX(IIF(MappedCampus = 'Melbourne', 'Yes', 'No'))                     AS Melbourne,
            MAX(IIF(MappedCampus = 'Darlinghurst', 'Yes', 'No')) AS Darlinghurst
        FROM CoursesBaseData
        GROUP BY CourseCode, EnrollmentTerm
    )

    MERGE INTO silver.CourseCampusAvailability AS Target
    USING PivotedData AS Source
    ON Target.CourseCode = Source.CourseCode AND Target.EnrollmentTerm = Source.EnrollmentTerm

    WHEN MATCHED THEN
        UPDATE SET
            Target.Redfern      = Source.Redfern,
            Target.Haymarket    = Source.Haymarket,
            Target.Darwin       = Source.Darwin,
            Target.Melbourne    = Source.Melbourne,
            Target.Darlinghurst = Source.Darlinghurst,
            Target.LastLoadedDate = GETDATE()

    WHEN NOT MATCHED THEN
        INSERT (CourseCode, EnrollmentTerm, Redfern, Haymarket, Darwin, Melbourne, Darlinghurst)
        VALUES (Source.CourseCode, Source.EnrollmentTerm, Source.Redfern, Source.Haymarket, Source.Darwin, Source.Melbourne, Source.Darlinghurst);

END;


                CREATE VIEW silver.vw_StudentSubmissionDistribution
AS
WITH WeeklyCounts AS (
    -- 1. Count submissions per Course, Assessment, and Week
    SELECT
        CourseCode,
        AssessmentName,
        WeekNumber,
        COUNT(SubmissionID) AS SubmissionsInWeek
    FROM silver.StudentSubmissions
    GROUP BY
        CourseCode,
        AssessmentName,
        WeekNumber
),
AssessmentTotals AS (
    -- 2. Calculate total submissions per Course and Assessment (to calculate %)
    SELECT
        CourseCode,
        AssessmentName,
        SUM(SubmissionsInWeek) AS TotalSubmissions
    FROM WeeklyCounts
    GROUP BY
        CourseCode,
        AssessmentName
),
FormattedStrings AS (
    -- 3. Calculate % and format the string "Week X: Y%"
    SELECT
        wc.CourseCode,
        wc.AssessmentName,
        wc.WeekNumber,
        CONCAT(
            'Week ', wc.WeekNumber, ': ',
            CAST(ROUND((1.0 * wc.SubmissionsInWeek / NULLIF(at.TotalSubmissions, 0)) * 100, 0) AS INT), '%'
        ) AS WeekInfo
    FROM WeeklyCounts wc
    INNER JOIN AssessmentTotals at
        ON wc.CourseCode = at.CourseCode
        AND wc.AssessmentName = at.AssessmentName
),
ConcatenatedText AS (
    -- 4. Combine all weeks for a single assessment into one cell
    -- Requires SQL Server 2017+. For older versions, use FOR XML PATH.
    SELECT
        CourseCode,
        AssessmentName,
        STRING_AGG(WeekInfo, ', ') WITHIN GROUP (ORDER BY WeekNumber) AS WeeklyBreakdown
    FROM FormattedStrings
    GROUP BY
        CourseCode,
        AssessmentName
)
-- 5. Pivot the results so AT1, AT2, etc. become columns
SELECT
    CourseCode,
    MAX(CASE WHEN AssessmentName LIKE '%AT1%' THEN WeeklyBreakdown END) AS AT1,
    MAX(CASE WHEN AssessmentName LIKE '%AT2%' THEN WeeklyBreakdown END) AS AT2,
    MAX(CASE WHEN AssessmentName LIKE '%AT3%' THEN WeeklyBreakdown END) AS AT3,
    MAX(CASE WHEN AssessmentName LIKE '%AT4%' THEN WeeklyBreakdown END) AS AT4
FROM ConcatenatedText
GROUP BY
    CourseCode;
GO


CREATE TABLE silver.SelfCheckins (
    SubmissionId            BIGINT PRIMARY KEY,
    QuizTitle               NVARCHAR(255),
    Week                    INT,
    StudentName             NVARCHAR(255),
    StudentID               NVARCHAR(100),
    CourseCode              NVARCHAR(50),
    CourseID                BIGINT,
    AttemptNumber           INT,
    SubmissionScore         FLOAT,
    KeptScore               FLOAT,
    SubmissionWorkflowState NVARCHAR(50),
    StartedAt               DATETIME2,
    FinishedAt              DATETIME2,
    DueAt                   DATETIME2,
    CreatedAt               DATETIME2,
    UpdatedAt               DATETIME2,
    TermStartDate           DATETIME2,
    TermName                NVARCHAR(100),
    LastLoadedDate          DATETIME2 DEFAULT GETDATE()
);
GO

CREATE PROCEDURE silver.usp_Load_SelfCheckins
AS
BEGIN
    SET NOCOUNT ON;

    -- 1. Define the Source Logic
    WITH SourceSelfCheckins AS (
        SELECT
           _qs.id                                                                          AS SubmissionId,
           _q.title                                                                        AS QuizTitle,
           FLOOR(DATEDIFF(day, _et.start_at, COALESCE(_q.due_at, _qs.created_at)) / 7) + 1 AS Week,
           _u.name                                                                         AS StudentName,
           _p.integration_id                                                               AS StudentID,
           _c.course_code                                                                  AS CourseCode,
           _c.id                                                                           AS CourseID,
           _qs.attempt                                                                     AS AttemptNumber,
           _qs.score                                                                       AS SubmissionScore,
           _qs.kept_score                                                                  AS KeptScore,
           _qs.workflow_state                                                              AS SubmissionWorkflowState,
           _qs.started_at                                                                  AS StartedAt,
           _qs.finished_at                                                                 AS FinishedAt,
           _q.due_at                                                                       AS DueAt,
           _qs.created_at                                                                  AS CreatedAt,
           _qs.updated_at                                                                  AS UpdatedAt,
           _et.start_at                                                                    AS TermStartDate,
           _cv.TermName                                                                    AS TermName

        FROM canvas.quiz_submissions AS _qs
             JOIN canvas.quizzes AS _q ON _qs.quiz_id = _q.id
             JOIN canvas.users AS _u ON _qs.user_id = _u.id
             JOIN canvas.pseudonyms AS _p ON _p.user_id = _u.id
             JOIN canvas.courses AS _c ON _q.context_id = _c.id AND _q.context_type = 1

             JOIN canvas.enrollment_terms AS _et ON _c.enrollment_term_id = _et.id
             JOIN canvas.ProgramDirectorUnitMapping AS _pm ON _pm.UnitCode = _c.course_code
             JOIN dbo.ProgramDirectors AS _pms ON _pm.ProgramDirectorID = _pms.DirectorID

             -- Assuming CoursesView is an existing view in your database
             JOIN canvas.CoursesView AS _cv on _cv.CourseId = _c.id

        WHERE _q.title LIKE 'Week%'
          AND NOT _q.workflow_state = 2
          AND NOT _c.workflow_state = 3
          AND _p.integration_id IS NOT NULL

          -- Filters from CoursesView logic
          AND _c.name NOT LIKE '%Test%'
          AND _c.name NOT LIKE '%Sandbox%'
          AND _et.name NOT LIKE '%Default%'
    )

    -- 2. Merge into Silver Target
    MERGE INTO silver.SelfCheckins AS Target
    USING SourceSelfCheckins AS Source
    ON Target.SubmissionId = Source.SubmissionId

    -- Update records (e.g. score changes, or re-attempts)
    WHEN MATCHED THEN
        UPDATE SET
            Target.QuizTitle               = Source.QuizTitle,
            Target.Week                    = Source.Week,
            Target.StudentName             = Source.StudentName,
            Target.StudentID               = Source.StudentID,
            Target.CourseCode              = Source.CourseCode,
            Target.AttemptNumber           = Source.AttemptNumber,
            Target.SubmissionScore         = Source.SubmissionScore,
            Target.KeptScore               = Source.KeptScore,
            Target.SubmissionWorkflowState = Source.SubmissionWorkflowState,
            Target.StartedAt               = Source.StartedAt,
            Target.FinishedAt              = Source.FinishedAt,
            Target.DueAt                   = Source.DueAt,
            Target.UpdatedAt               = Source.UpdatedAt,
            Target.LastLoadedDate          = GETDATE()

    -- Insert new submissions
    WHEN NOT MATCHED THEN
        INSERT (
            SubmissionId, QuizTitle, Week, StudentName, StudentID, CourseCode, CourseID,
            AttemptNumber, SubmissionScore, KeptScore, SubmissionWorkflowState,
            StartedAt, FinishedAt, DueAt, CreatedAt, UpdatedAt, TermStartDate, TermName, LastLoadedDate
        )
        VALUES (
            Source.SubmissionId, Source.QuizTitle, Source.Week, Source.StudentName, Source.StudentID, Source.CourseCode, Source.CourseID,
            Source.AttemptNumber, Source.SubmissionScore, Source.KeptScore, Source.SubmissionWorkflowState,
            Source.StartedAt, Source.FinishedAt, Source.DueAt, Source.CreatedAt, Source.UpdatedAt, Source.TermStartDate, Source.TermName, GETDATE()
        );

END;
GO



CREATE OR ALTER VIEW dbo.WeeklySelfCheckinsReport AS
SELECT
    StudentID,
    StudentName,
    CourseCode,
    TermName,
    ISNULL(MAX(CASE WHEN Week = 1 THEN 'P' END), 'A')  AS Week1,
    ISNULL(MAX(CASE WHEN Week = 2 THEN 'P' END), 'A')  AS Week2,
    ISNULL(MAX(CASE WHEN Week = 3 THEN 'P' END), 'A')  AS Week3,
    ISNULL(MAX(CASE WHEN Week = 4 THEN 'P' END), 'A')  AS Week4,
    ISNULL(MAX(CASE WHEN Week = 5 THEN 'P' END), 'A')  AS Week5,
    ISNULL(MAX(CASE WHEN Week = 6 THEN 'P' END), 'A')  AS Week6,
    ISNULL(MAX(CASE WHEN Week = 7 THEN 'P' END), 'A')  AS Week7,
    ISNULL(MAX(CASE WHEN Week = 8 THEN 'P' END), 'A')  AS Week8,
    ISNULL(MAX(CASE WHEN Week = 9 THEN 'P' END), 'A')  AS Week9,
    ISNULL(MAX(CASE WHEN Week = 10 THEN 'P' END), 'A') AS Week10,
    ISNULL(MAX(CASE WHEN Week = 11 THEN 'P' END), 'A') AS Week11,
    ISNULL(MAX(CASE WHEN Week = 12 THEN 'P' END), 'A') AS Week12,
    ISNULL(MAX(CASE WHEN Week = 13 THEN 'P' END), 'A') AS Week13,

    -- Percentage calculation
    ROUND(CAST(COUNT(DISTINCT CASE WHEN Week BETWEEN 1 AND 13 THEN Week END) AS FLOAT) / 13.0 * 100, 0) AS AttendancePercent

FROM silver.SelfCheckins
GROUP BY
    StudentID,
    StudentName,
    CourseCode,
    TermName;

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'gold')
BEGIN
    EXEC('CREATE SCHEMA [gold]')
END
GO


select CourseCode AS CourseCode, _d.Name from silver.StudentEnrollments AS Enrollments
INNER JOIN dbo.ProgramDirectorUnitMapping AS _m ON _m.UnitCode = Enrollments.CourseCode
INNER JOIN dbo.ProgramDirectors AS _d ON _d.DirectorID = _m.ProgramDirectorID




CREATE TABLE silver.attendance_records_test (
    Course_ID VARCHAR(50),
    SIS_Course_ID VARCHAR(100),
    Course_Code VARCHAR(100),
    Course_Name VARCHAR(500),
    Section_Name VARCHAR(500),
    Section_ID VARCHAR(50),
    SIS_Section_ID VARCHAR(100),
    Teacher_ID VARCHAR(50),
    SIS_Teacher_ID VARCHAR(100),
    Teacher_Name VARCHAR(500),
    Student_ID VARCHAR(50),
    SIS_Student_ID VARCHAR(100),
    Student_Name VARCHAR(500),
    Class_Date DATE,
    Week TINYINT,
    Attendance VARCHAR(50),
    [Timestamp] DATETIME DEFAULT GETDATE(),
    Inserted_At DATETIME DEFAULT GETDATE(),
    CONSTRAINT PK_attendance_text PRIMARY KEY (Course_ID, Section_ID, Class_Date, Student_ID)
);

INSERT INTO silver.attendance_records_test (
    Course_ID,
    Section_ID,
    Student_ID,
    Student_Name,
    Class_Date,
    Attendance,
    [Timestamp],
    Inserted_At
)
SELECT
    CAST(Course_ID AS VARCHAR(50)),
    CAST(Section_ID AS VARCHAR(50)),
    CAST(Student_ID AS VARCHAR(50)),
    Student_Name,
    Class_Date,
    Attendance,
    GETDATE(), -- Sets current timestamp for migration
    GETDATE()  -- Sets current insertion time
FROM canvas.attendance_records;

create table silver.SurveySubmissionsTest
(
    SurveySubmissionID int identity,
    SurveyType         varchar not null,
    CreatedAt           timestamp,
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

create index IX_Surveys_Test_Submission
    on silver.SurveySubmissionsTest (SurveySubmissionID)
go

CREATE OR ALTER VIEW gold.vw_CourseCampusAvailabilityReport
AS
-- This view generates a live, aggregated report of campus enrollments.
-- It counts 'Yes' values and includes a 'Total' row at the end.

-- CTE to hold the main aggregated data
WITH AggregatedData AS (
    SELECT
        CourseCode,
        EnrollmentTerm,
        SUM(CASE WHEN Sydney = 'Yes' THEN 1 ELSE 0 END) AS Sydney,
        SUM(CASE WHEN Haymarket = 'Yes' THEN 1 ELSE 0 END) AS Haymarket,
        SUM(CASE WHEN Darwin = 'Yes' THEN 1 ELSE 0 END) AS Darwin,
        SUM(CASE WHEN Melbourne = 'Yes' THEN 1 ELSE 0 END) AS Melbourne,
        MAX(LastLoadedDate) AS LastLoadedDate
    FROM
        silver.CourseCampusAvailability
    GROUP BY
        CourseCode,
        EnrollmentTerm
)

-- Select the main data
SELECT
    CourseCode,
    EnrollmentTerm,
    Sydney,
    Haymarket,
    Darwin,
    Melbourne,
    LastLoadedDate
FROM
    AggregatedData

UNION ALL

-- Select the total row
SELECT
    'Total' AS CourseCode,
    '' AS EnrollmentTerm, -- Using an empty string for the total row
    SUM(Sydney) AS Sydney,
    SUM(Haymarket) AS Haymarket,
    SUM(Darwin) AS Darwin,
    SUM(Melbourne) AS Melbourne,
    MAX(LastLoadedDate) AS LastLoadedDate -- Get the latest date overall
FROM
    AggregatedData;
GO

CREATE OR ALTER PROCEDURE gold.usp_CourseCampusAvailability
AS
BEGIN
    SET NOCOUNT ON;

    -- CTE to hold the main aggregated data
    WITH AggregatedData AS (
        SELECT
            CourseCode,
            EnrollmentTerm,
            SUM(CASE WHEN Sydney = 'Yes' THEN 1 ELSE 0 END) AS Sydney,
            SUM(CASE WHEN Haymarket = 'Yes' THEN 1 ELSE 0 END) AS Haymarket,
            SUM(CASE WHEN Darwin = 'Yes' THEN 1 ELSE 0 END) AS Darwin,
            SUM(CASE WHEN Melbourne = 'Yes' THEN 1 ELSE 0 END) AS Melbourne,
            MAX(LastLoadedDate) AS LastLoadedDate
        FROM
            silver.CourseCampusAvailability
        GROUP BY
            CourseCode,
            EnrollmentTerm
    )

    -- Select the main data
    SELECT
        CourseCode,
        EnrollmentTerm,
        Sydney,
        Haymarket,
        Darwin,
        Melbourne,
        LastLoadedDate
    FROM
        AggregatedData

    UNION ALL

    -- Select the total row
    SELECT
        'Total' AS CourseCode,
        '' AS EnrollmentTerm,
        SUM(Sydney) AS Sydney,
        SUM(Haymarket) AS Haymarket,
        SUM(Darwin) AS Darwin,
        SUM(Melbourne) AS Melbourne,
        MAX(LastLoadedDate) AS LastLoadedDate -- Get the latest date overall
    FROM
        AggregatedData;

END;
GO


WITH AssessmentGrades AS (SELECT s.StudentID,
                                     s.CourseCode,
                                     -- Get grades for AT1-AT4
                                     MAX(CASE
                                             WHEN (s.AssessmentName LIKE '%AT1%') -- simplified LIKE
                                                 AND s.DueDate < CAST(GETDATE() AS DATE)
                                                 THEN s.Grade
                                         END) AS AT1,
                                     MAX(CASE
                                             WHEN (s.AssessmentName LIKE '%AT2%')
                                                 AND s.DueDate < CAST(GETDATE() AS DATE)
                                                 THEN s.Grade
                                         END) AS AT2,
                                     MAX(CASE
                                             WHEN (s.AssessmentName LIKE '%AT3%')
                                                 AND s.DueDate < CAST(GETDATE() AS DATE)
                                                 THEN s.Grade
                                         END) AS AT3,
                                     MAX(CASE
                                             WHEN (s.AssessmentName LIKE '%AT4%')
                                                 AND s.DueDate < CAST(GETDATE() AS DATE)
                                                 THEN s.Grade
                                         END) AS AT4
                              FROM canvas.SubmissionsView AS s
                              GROUP BY s.StudentID,
                                       s.CourseCode),
         MissingAssessments AS (SELECT s.StudentID,
                                       s.CourseCode,
                                       COUNT(*) AS MissedAssessments
                                FROM canvas.SubmissionsView AS s
                                WHERE s.DueDate < CAST(GETDATE() AS DATE)
                                  AND s.AssessmentType = 'online_upload'
                                  -- FIX: Only count if the student has NOT submitted
                                  AND (s.SubmissionDate IS NULL OR s.SubmissionScore IS NULL)
                                GROUP BY s.StudentID,
                                         s.CourseCode)
    SELECT DISTINCT e.StudentID                     AS "Student ID",
                    e.CourseCode                    AS "Course Code",
                    e.EnrollmentTerm                AS "Enrollment Term",
                    ISNULL(ag.AT1, 0.0)             AS AT1,
                    ISNULL(ag.AT2, 0.0)             AS AT2,
                    ISNULL(ag.AT3, 0.0)             AS AT3,
                    ISNULL(ag.AT4, 0.0)             AS AT4,
                    ISNULL(ma.MissedAssessments, 0) AS "Missed Assessments",
                    ISNULL(e.CurrentGrade, 0.0)     AS "Final Grade"
    FROM canvas.EnrollmentsView AS e
             LEFT JOIN AssessmentGrades AS ag
                       ON e.StudentID = ag.StudentID AND e.CourseCode = ag.CourseCode
             LEFT JOIN MissingAssessments AS ma
                       ON e.StudentID = ma.StudentID AND e.CourseCode = ma.CourseCode
    WHERE e.EnrollmentStatus = 'active'

CREATE VIEW gold.vw_AtRiskStudentsView AS
WITH AssessmentGrades AS (SELECT s.StudentID,
                                     s.CourseCode,
                                     -- Get grades for AT1-AT4
                                     MAX(CASE
                                             WHEN (s.AssessmentName LIKE '%AT1%') -- simplified LIKE
                                                 AND s.DueDate < CAST(GETDATE() AS DATE)
                                                 THEN s.Grade
                                         END) AS AT1,
                                     MAX(CASE
                                             WHEN (s.AssessmentName LIKE '%AT2%')
                                                 AND s.DueDate < CAST(GETDATE() AS DATE)
                                                 THEN s.Grade
                                         END) AS AT2,
                                     MAX(CASE
                                             WHEN (s.AssessmentName LIKE '%AT3%')
                                                 AND s.DueDate < CAST(GETDATE() AS DATE)
                                                 THEN s.Grade
                                         END) AS AT3,
                                     MAX(CASE
                                             WHEN (s.AssessmentName LIKE '%AT4%')
                                                 AND s.DueDate < CAST(GETDATE() AS DATE)
                                                 THEN s.Grade
                                         END) AS AT4
                              FROM silver.StudentSubmissions AS s
                              GROUP BY s.StudentID,
                                       s.CourseCode),
         MissingAssessments AS (SELECT s.StudentID,
                                       s.CourseCode,
                                       COUNT(*) AS MissedAssessments
                                FROM silver.StudentSubmissions AS s
                                WHERE s.DueDate < CAST(GETDATE() AS DATE)
                                  AND s.AssessmentType = 'online_upload'
                                  -- FIX: Only count if the student has NOT submitted
                                  AND (s.SubmissionDate IS NULL OR s.SubmissionScore IS NULL)
                                GROUP BY s.StudentID,
                                         s.CourseCode)
    SELECT DISTINCT e.StudentID                     AS "Student ID",
                    e.CourseCode                    AS "Course Code",
                    e.EnrollmentTerm                AS "Enrollment Term",
                    ISNULL(ag.AT1, 0.0)             AS AT1,
                    ISNULL(ag.AT2, 0.0)             AS AT2,
                    ISNULL(ag.AT3, 0.0)             AS AT3,
                    ISNULL(ag.AT4, 0.0)             AS AT4,
                    ISNULL(ma.MissedAssessments, 0) AS "Missed Assessments",
                    ISNULL(e.CurrentGrade, 0.0)     AS "Final Grade"
    FROM silver.StudentEnrollments AS e
             LEFT JOIN AssessmentGrades AS ag
                       ON e.StudentID = ag.StudentID AND e.CourseCode = ag.CourseCode
             LEFT JOIN MissingAssessments AS ma
                       ON e.StudentID = ma.StudentID AND e.CourseCode = ma.CourseCode
    WHERE e.EnrollmentStatus = 'active'


CREATE  VIEW gold.vw_StudentCountView AS
SELECT
        COALESCE(EnrollmentTerm, 'Grand Total')               AS EnrollmentTerm,

        CASE
            WHEN EnrollmentTerm IS NULL THEN '' -- For the Grand Total row
            WHEN CourseCode IS NULL THEN 'Term Total' -- For the term subtotal row
            ELSE CourseCode
            END                                               AS CourseCode,

        SUM(CASE WHEN Campus = 'Redfern' THEN 1 ELSE 0 END)   AS Sydney,
        SUM(CASE WHEN Campus = 'Darwin' THEN 1 ELSE 0 END)    AS Darwin,
        SUM(CASE WHEN Campus = 'Melbourne' THEN 1 ELSE 0 END) AS Melbourne,
        SUM(CASE WHEN Campus = 'Haymarket' THEN 1 ELSE 0 END) AS Haymarket,
        COUNT(*)                                              AS Total
    FROM silver.StudentEnrollments
    WHERE EnrollmentStatus = 'active'
    GROUP BY
        ROLLUP (EnrollmentTerm, CourseCode)



CREATE VIEW gold.vw_StudentSubmissionDistribution AS
WITH WeeklyCounts AS (
        SELECT CourseCode,
               Term,
               AssessmentName,
               WeekNumber,
               COUNT(SubmissionID) AS SubmissionsInWeek
        FROM silver.StudentSubmissions
        GROUP BY CourseCode,
                 Term,
                 AssessmentName,
                 WeekNumber),
         AssessmentTotals AS (
             SELECT CourseCode,
                    Term,
                    AssessmentName,
                    SUM(SubmissionsInWeek) AS TotalSubmissions
             FROM WeeklyCounts
             GROUP BY CourseCode,
                      Term,
                      AssessmentName),
         FormattedStrings AS (
             SELECT wc.CourseCode,
                    wc.Term,
                    wc.AssessmentName,
                    wc.WeekNumber,
                    CONCAT(
                            'Week ', wc.WeekNumber, ': ',
                            CAST(ROUND((1.0 * wc.SubmissionsInWeek / NULLIF(at.TotalSubmissions, 0)) * 100, 0) AS INT),
                            '%'
                    ) AS WeekInfo
             FROM WeeklyCounts wc
                      INNER JOIN AssessmentTotals at
                                 ON wc.CourseCode = at.CourseCode
                                     AND wc.AssessmentName = at.AssessmentName),
         ConcatenatedText AS (
             -- Combine all weeks for a single assessment into one cell
             SELECT CourseCode,
                    Term,
                    AssessmentName,
                    STRING_AGG(WeekInfo, ', ') WITHIN GROUP (ORDER BY WeekNumber) AS WeeklyBreakdown
             FROM FormattedStrings
             GROUP BY CourseCode,
                      Term,
                      AssessmentName)
-- Pivot the results so AT1, AT2, etc. become columns
    SELECT CourseCode,
           Term,
           MAX(CASE WHEN AssessmentName LIKE '%AT1%' THEN WeeklyBreakdown END) AS AT1,
           MAX(CASE WHEN AssessmentName LIKE '%AT2%' THEN WeeklyBreakdown END) AS AT2,
           MAX(CASE WHEN AssessmentName LIKE '%AT3%' THEN WeeklyBreakdown END) AS AT3,
           MAX(CASE WHEN AssessmentName LIKE '%AT4%' THEN WeeklyBreakdown END) AS AT4
    FROM ConcatenatedText
    GROUP BY Term,
             CourseCode

UPDATE ar
SET
    ar.Term = sd.Term,
    ar.Week = DATEDIFF(week, sd.StartDate, ar.Class_Date) + 1
FROM
    silver.AttendanceRecords ar
INNER JOIN
    dbo.SessionDates sd
    ON ar.Class_Date >= sd.StartDate
    AND ar.Class_Date <= sd.EndDate
WHERE
    ar.[Year] IS NULL;



CREATE TRIGGER trg_UpdateSelfCheckinCampus
ON silver.SelfCheckins
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE sc
    SET sc.Campus = s.Campus
    FROM silver.SelfCheckins sc
    INNER JOIN inserted i ON sc.StudentID = i.StudentID
        AND sc.CourseID = i.CourseID
        AND sc.Week = i.Week
    INNER JOIN silver.Students s ON i.StudentID = s.StudentID
    WHERE sc.Campus IS NULL;
END;


CREATE TRIGGER silver.trg_UpdateAttendanceCampus
            ON silver.AttendanceRecords
            AFTER INSERT
            AS
            BEGIN
                SET NOCOUNT ON;
                UPDATE ar
                SET ar.Campus = s.Campus
                FROM silver.AttendanceRecords ar
                INNER JOIN inserted i ON ar.Student_ID = i.Student_ID
                INNER JOIN silver.Students s ON (
                    LTRIM(RTRIM(s.StudentID)) = LTRIM(RTRIM(i.Student_ID)) OR
                    LTRIM(RTRIM(s.StudentID)) = 'CIM' + LTRIM(RTRIM(i.Student_ID))
                )
                WHERE (ar.Campus IS NULL OR ar.Campus = '');
            END;

            go
UPDATE ar
SET ar.Campus = s.Campus
FROM silver.AttendanceRecords ar
INNER JOIN silver.Students s ON (
    -- Matches exact ID (trimmed)
    LTRIM(RTRIM(s.StudentID)) = LTRIM(RTRIM(ar.Student_ID))
    OR
    -- Matches ID if CIM prefix is missing in SelfCheckins
    LTRIM(RTRIM(s.StudentID)) = 'CIM' + LTRIM(RTRIM(ar.Student_ID))
)
WHERE (ar.Campus IS NULL OR ar.Campus = '');


SELECT TOP 50
    ar.Student_ID AS AR_ID,
    ar.SIS_Student_ID AS AR_SIS_ID,
    s.StudentID AS Stu_Table_ID,
    s.Campus AS Found_Campus
FROM silver.AttendanceRecords ar
INNER JOIN silver.Students s ON (
    LTRIM(RTRIM(s.StudentID)) = LTRIM(RTRIM(ar.Student_ID))
    OR
    LTRIM(RTRIM(s.StudentID)) = 'CIM' + LTRIM(RTRIM(ar.Student_ID))
    OR
    LTRIM(RTRIM(s.StudentID)) = LTRIM(RTRIM(ar.SIS_Student_ID))
)
WHERE (ar.Campus IS NULL OR ar.Campus = '')

ALTER TABLE silver.AttendanceRecords
ALTER COLUMN Campus NVARCHAR(100);



UPDATE ar
SET ar.Campus = s.Campus
FROM silver.AttendanceRecords ar
INNER JOIN silver.Students s ON (
    -- 1. Try direct match on Student_ID
    LTRIM(RTRIM(s.StudentID)) = LTRIM(RTRIM(ar.Student_ID))
    OR
    -- 2. Try adding prefix to Student_ID
    LTRIM(RTRIM(s.StudentID)) = 'CIM' + LTRIM(RTRIM(ar.Student_ID))
    OR
    -- 3. Extract ID from email (e.g. CIM12567@ciom.edu.au -> CIM12567)
    LTRIM(RTRIM(s.StudentID)) = LTRIM(RTRIM(
        CASE
            WHEN CHARINDEX('@', ar.SIS_Student_ID) > 0
            THEN LEFT(ar.SIS_Student_ID, CHARINDEX('@', ar.SIS_Student_ID) - 1)
            ELSE ar.SIS_Student_ID
        END
    ))
)
WHERE (ar.Campus IS NULL OR ar.Campus = '');


CREATE OR ALTER PROCEDURE gold.sp_GetDynamicWeeklyAttendance
    @CourseCode NVARCHAR(100) = NULL,
    @Term NVARCHAR(100) = NULL
AS
BEGIN
    DECLARE @cols AS NVARCHAR(MAX),
            @select_cols AS NVARCHAR(MAX),
            @query  AS NVARCHAR(MAX),
            @TotalWeeksInFilter INT;

    -- Identify the specific weeks that exist for this filter and count them
    SELECT @TotalWeeksInFilter = COUNT(DISTINCT Week)
    FROM silver.AttendanceRecords
    WHERE Week IS NOT NULL
      AND (@CourseCode IS NULL OR Course_Code = @CourseCode)
      AND (@Term IS NULL OR Term = @Term);

    -- Exit if no data found
    IF ISNULL(@TotalWeeksInFilter, 0) = 0
    BEGIN
        PRINT 'No records found for the specified filters.';
        RETURN;
    END

    -- enerate the column lists for PIVOT and the final SELECT (to handle NULLs)
    SELECT
        @cols = STUFF((
            SELECT ',' + QUOTENAME('Week_' + CAST(Week AS VARCHAR))
            FROM (SELECT DISTINCT Week FROM silver.AttendanceRecords WHERE Week IS NOT NULL AND (@CourseCode IS NULL OR Course_Code = @CourseCode) AND (@Term IS NULL OR Term = @Term)) AS W
            ORDER BY Week
            FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, ''),

        @select_cols = STUFF((
            SELECT ',' + 'ISNULL(' + QUOTENAME('Week_' + CAST(Week AS VARCHAR)) + ', ''A'') AS ' + QUOTENAME('Week_' + CAST(Week AS VARCHAR))
            FROM (SELECT DISTINCT Week FROM silver.AttendanceRecords WHERE Week IS NOT NULL AND (@CourseCode IS NULL OR Course_Code = @CourseCode) AND (@Term IS NULL OR Term = @Term)) AS W
            ORDER BY Week
            FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '');

    -- Build the Dynamic SQL query
    SET @query = '
    WITH AttendanceData AS (
        SELECT
            -- Clean SIS_Student_ID by removing the domain
            REPLACE(SIS_Student_ID, ''@ciom.edu.au'', '''') AS Clean_SIS_ID,
            Course_Code,
            Section_Name AS [Campus Name],
            Term,
            Campus,
            ''Week_'' + CAST(Week AS VARCHAR) AS WeekLabel,
            CASE WHEN LOWER(Attendance) = ''present'' THEN ''P'' ELSE ''A'' END AS Status,
            CASE WHEN LOWER(Attendance) = ''present'' THEN 1 ELSE 0 END AS IsPresent
        FROM silver.AttendanceRecords
        WHERE (@CourseCode IS NULL OR Course_Code = @CourseCode)
          AND (@Term IS NULL OR Term = @Term)
    ),
    DynamicTotals AS (
        SELECT
            Clean_SIS_ID,
            Course_Code,
            [Campus Name],
            SUM(IsPresent) AS Total_Presents,
            ' + CAST(@TotalWeeksInFilter AS VARCHAR) + ' AS Total_Weeks
        FROM AttendanceData
        GROUP BY Clean_SIS_ID, Course_Code, [Campus Name]
    )
    SELECT
        PVT.[Student ID],
        PVT.[Course Code],
        PVT.[Campus Name],
        ' + @select_cols + ',
        T.Total_Presents,
        CAST((T.Total_Presents * 100.0 / T.Total_Weeks) AS INT) AS [Percentage_Presents],
        PVT.Term,
        PVT.Campus
    FROM (
        SELECT
            Clean_SIS_ID AS [Student ID],
            Course_Code AS [Course Code],
            [Campus Name],
            Term,
            Campus,
            WeekLabel,
            Status
        FROM AttendanceData
    ) AS SourceTable
    PIVOT (
        MAX(Status)
        FOR WeekLabel IN (' + @cols + ')
    ) AS PVT
    JOIN DynamicTotals T ON PVT.[Student ID] = T.Clean_SIS_ID
                        AND PVT.[Course Code] = T.Course_Code
                        AND PVT.[Campus Name] = T.[Campus Name]
    ORDER BY PVT.[Student ID], PVT.[Course Code]';

    -- 4. Execute
    EXEC sp_executesql @query,
         N'@CourseCode NVARCHAR(100), @Term NVARCHAR(100)',
         @CourseCode, @Term;
END
GO


EXEC gold.sp_GetDynamicWeeklyAttendance;
EXEC gold.sp_GetDynamicWeeklyAttendance @Term = 'Semester 0 2026';
EXEC gold.sp_GetDynamicWeeklyAttendance @CourseCode = 'HOST301';
EXEC gold.sp_GetDynamicWeeklySelfCheckins @CourseCode = 'My Sandbox';



CREATE OR ALTER PROCEDURE gold.sp_GetDynamicWeeklySelfCheckins
    @CourseCode NVARCHAR(100) = NULL,
    @TermName NVARCHAR(100) = NULL
AS
BEGIN
    DECLARE @cols AS NVARCHAR(MAX),
            @select_cols AS NVARCHAR(MAX),
            @query  AS NVARCHAR(MAX),
            @TotalWeeksInFilter INT;

    SELECT @TotalWeeksInFilter = COUNT(DISTINCT Week)
    FROM silver.SelfCheckins
    WHERE Week IS NOT NULL
      AND (@CourseCode IS NULL OR CourseCode = @CourseCode)
      AND (@TermName IS NULL OR TermName = @TermName);

    IF ISNULL(@TotalWeeksInFilter, 0) = 0
    BEGIN
        PRINT 'No self-checkin records found for the specified filters.';
        RETURN;
    END

    SELECT
        @cols = STUFF((
            SELECT ',' + QUOTENAME('Week_' + CAST(Week AS VARCHAR))
            FROM (SELECT DISTINCT Week FROM silver.SelfCheckins WHERE Week IS NOT NULL AND (@CourseCode IS NULL OR CourseCode = @CourseCode) AND (@TermName IS NULL OR TermName = @TermName)) AS W
            ORDER BY Week
            FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, ''),

        @select_cols = STUFF((
            SELECT ',' + 'ISNULL(' + QUOTENAME('Week_' + CAST(Week AS VARCHAR)) + ', ''A'') AS ' + QUOTENAME('Week_' + CAST(Week AS VARCHAR))
            FROM (SELECT DISTINCT Week FROM silver.SelfCheckins WHERE Week IS NOT NULL AND (@CourseCode IS NULL OR CourseCode = @CourseCode) AND (@TermName IS NULL OR TermName = @TermName)) AS W
            ORDER BY Week
            FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '');

    SET @query = '
    WITH CheckinData AS (
        -- Map existence of record to ''P''
        SELECT
            REPLACE(StudentID, ''@ciom.edu.au'', '''') AS [Student ID],
            CourseCode,
            Campus,
            TermName,
            ''Week_'' + CAST(Week AS VARCHAR) AS WeekLabel,
            ''P'' AS Status, -- If a record exists in SelfCheckins, they are present
            1 AS IsPresent
        FROM silver.SelfCheckins
        WHERE (@CourseCode IS NULL OR CourseCode = @CourseCode)
          AND (@TermName IS NULL OR TermName = @TermName)
    ),
    DynamicTotals AS (
        SELECT
            [Student ID],
            CourseCode,
            Campus,
            SUM(IsPresent) AS Total_Presents,
            ' + CAST(@TotalWeeksInFilter AS VARCHAR) + ' AS Total_Weeks
        FROM CheckinData
        GROUP BY [Student ID], CourseCode, Campus
    )
    SELECT
        PVT.[Student ID],
        PVT.CourseCode AS [Course Code],
        PVT.Campus AS [Campus Name],
        ' + @select_cols + ',
        T.Total_Presents,
        CAST((T.Total_Presents * 100.0 / T.Total_Weeks) AS INT) AS [Percentage_Presents],
        PVT.TermName AS [Term]
    FROM (
        SELECT
            [Student ID],
            CourseCode,
            Campus,
            TermName,
            WeekLabel,
            Status
        FROM CheckinData
    ) AS SourceTable
    PIVOT (
        MAX(Status)
        FOR WeekLabel IN (' + @cols + ')
    ) AS PVT
    JOIN DynamicTotals T ON PVT.[Student ID] = T.[Student ID]
                        AND PVT.CourseCode = T.CourseCode
                        AND PVT.Campus = T.Campus
    ORDER BY PVT.[Student ID], PVT.CourseCode';

    EXEC sp_executesql @query,
         N'@CourseCode NVARCHAR(100), @TermName NVARCHAR(100)',
         @CourseCode, @TermName;
END
GO

EXEC gold.sp_GetDynamicWeeklySelfCheckins;


SELECT
    s.workflow_state,
    s.submitted_at,
    s.score,
    s.published_grade,
    a.title
FROM canvas.submissions s
JOIN canvas.assignments a ON s.assignment_id = a.id
JOIN canvas.pseudonyms p ON s.user_id = p.user_id
WHERE p.integration_id = 'CIM8722'
  AND a.title LIKE '%AT3 Xero Project%'



SELECT
    _s.id AS SubID,
    _s.workflow_state AS SubStatus,
    _p.workflow_state AS PseudonymStatus,
    _u.workflow_state AS UserStatus,
    _cv.TermName,
    _c.course_code
FROM canvas.submissions AS _s
LEFT JOIN canvas.users AS _u ON _s.user_id = _u.id
LEFT JOIN canvas.pseudonyms AS _p ON _u.id = _p.user_id
LEFT JOIN canvas.courses AS _c ON _s.course_id = _c.id
LEFT JOIN canvas.courses AS _cv ON _cv.id = _s.course_id
WHERE _s.id = 26931 -- The ID from your results

EXEC silver.usp_Load_StudentSubmissions;


CREATE VIEW gold.vw_GradeDistributionReport AS
WITH AssessmentGrades AS (
    SELECT s.StudentID, s.CourseCode,
           SUM(CASE WHEN (s.AssessmentName LIKE '%AT1%') AND s.DueDate < CAST(GETDATE() AS DATE) THEN TRY_CAST(s.Grade AS DECIMAL(10, 2)) ELSE 0 END) AS AT1_Sum,
           SUM(CASE WHEN (s.AssessmentName LIKE '%AT2%') AND s.DueDate < CAST(GETDATE() AS DATE) THEN TRY_CAST(s.Grade AS DECIMAL(10, 2)) ELSE 0 END) AS AT2_Sum,
           SUM(CASE WHEN (s.AssessmentName LIKE '%AT3%') AND s.DueDate < CAST(GETDATE() AS DATE) THEN TRY_CAST(s.Grade AS DECIMAL(10, 2)) ELSE 0 END) AS AT3_Sum,
           MAX(CASE WHEN s.AssessmentName LIKE '%AT4%' THEN 1 ELSE 0 END) AS HasAT4
    FROM silver.StudentSubmissions AS s
    GROUP BY s.StudentID, s.CourseCode
),
StudentGrades AS (
    SELECT
        e.EnrollmentTerm AS Term,
        -- Determining the Grade for every student enrollment
        CASE
            WHEN e.CurrentScore >= 85 THEN 'HD'
            WHEN e.CurrentScore >= 75 THEN 'DI'
            WHEN e.CurrentScore >= 65 THEN 'CR'
            WHEN e.CurrentScore >= 50 THEN 'PA'
            ELSE 'F'
        END AS Grade
    FROM silver.StudentEnrollments AS e
    WHERE e.EnrollmentStatus = 'active'
),
GradeMetadata (Grade, Description, Scale, SortOrder) AS (
    SELECT 'HD', 'High Distinction', '>85', 1 UNION ALL
    SELECT 'DI', 'Distinction',      '75-84', 2 UNION ALL
    SELECT 'CR', 'Credit',           '65-74', 3 UNION ALL
    SELECT 'PA', 'Pass',             '50-64', 4 UNION ALL
    SELECT 'F',  'Fail',             '0-49', 5
)
SELECT
    sg.Term,
    m.Grade,
    m.Description,
    m.Scale,
    COUNT(sg.Grade) AS StudentCount,
    -- Calculate percentage based on the total students in that specific Term
    CAST(COUNT(sg.Grade) * 100.0 / SUM(COUNT(sg.Grade)) OVER (PARTITION BY sg.Term) AS DECIMAL(10, 2)) AS Percentage
FROM StudentGrades sg
JOIN GradeMetadata m ON sg.Grade = m.Grade
GROUP BY sg.Term, m.Grade, m.Description, m.Scale, m.SortOrder;
GO

EXEC  gold.sp_GetDynamicWeeklyAttendance


SELECT DISTINCT type
FROM canvas.enrollments
ORDER BY type;

select * from canvas.enrollment_terms
SELECT DISTINCT name
FROM canvas.course_sections
WHERE name IS NOT NULL
ORDER BY name;

SELECT DISTINCT name
FROM canvas.course_sections
WHERE name NOT LIKE '%Haymarket%'
  AND name NOT LIKE '%Darwin%'
  AND name NOT LIKE '%Melbourne%'
  AND name NOT LIKE '%Darlinghurst%'
  AND name NOT LIKE '%Sydney%'
  AND name NOT LIKE '%Redfern%'
ORDER BY name;

SELECT DISTINCT name AS UnmappedSectionName
FROM canvas.course_sections
WHERE name IS NOT NULL
  -- This excludes everything your CASE statement currently handles
  AND NOT (
      name LIKE '%Haymarket%' OR
      name LIKE '%Darwin%' OR
      name LIKE '%Melbourne%' OR
      name LIKE '%Darlinghurst%' OR
      name LIKE '%Sydney%' OR
      name LIKE '%Redfern%'
  )
ORDER BY name;

SELECT COUNT(*) as RawTotal FROM silver.StudentEnrollments;

SELECT SUM(Sydney + Darwin + Melbourne + Haymarket) as SumOfColumns, COUNT(*) as ActualTotal
FROM (
    SELECT
        SUM(CASE WHEN Campus = 'Redfern' THEN 1 ELSE 0 END) AS Sydney,
        SUM(CASE WHEN Campus = 'Darwin' THEN 1 ELSE 0 END) AS Darwin,
        SUM(CASE WHEN Campus = 'Melbourne' THEN 1 ELSE 0 END) AS Melbourne,
        SUM(CASE WHEN Campus = 'Haymarket' THEN 1 ELSE 0 END) AS Haymarket
    FROM silver.StudentEnrollments
) as Sub;

SELECT DISTINCT
    workflow_state AS StateID,
    CASE
        WHEN workflow_state = 1 THEN 'creation_pending'
        WHEN workflow_state = 2 THEN 'completed'
        WHEN workflow_state = 3 THEN 'active'
        WHEN workflow_state = 4 THEN 'inactive'
        WHEN workflow_state = 5 THEN 'deleted'
        WHEN workflow_state = 6 THEN 'invited'
        WHEN workflow_state = 7 THEN 'rejected'
        ELSE 'Other/Unknown'
    END AS StateName,
    COUNT(*) AS TotalEnrollments
FROM canvas.enrollments
GROUP BY workflow_state
ORDER BY workflow_state;

SELECT _u.name, _e.workflow_state, _p.integration_id, _e.course_id
FROM canvas.enrollments _e
JOIN canvas.users _u ON _e.user_id = _u.id
JOIN canvas.pseudonyms _p ON _u.id = _p.user_id
WHERE _e.workflow_state = 6
  AND _p.integration_id LIKE 'CIM%';

SELECT
    _c.course_code AS CourseCode,
    _u.name AS StudentName,
    _e.workflow_state AS EnrollmentState, -- Should be 6
    _u.workflow_state AS UserState,       -- Check if this is 3
    _p.workflow_state AS PseudonymState, -- Check if this is 2
    _p.integration_id AS IntegrationID,   -- Check if this is NULL or doesn't start with 'CIM'
    _c.workflow_state AS CourseState,     -- Check if this is 3
    _et.name AS TermName
FROM canvas.enrollments AS _e
INNER JOIN canvas.users AS _u ON _e.user_id = _u.id
LEFT JOIN canvas.pseudonyms AS _p ON _u.id = _p.user_id
LEFT JOIN canvas.courses AS _c ON _e.course_id = _c.id
LEFT JOIN canvas.enrollment_terms AS _et ON _c.enrollment_term_id = _et.id
WHERE _e.type = 3
  AND _e.workflow_state = 6 -- Focus only on Invited status
ORDER BY _c.course_code;

SELECT
    '[' + _p.integration_id + ']' AS ID_With_Brackets,
    LEN(_p.integration_id) AS Length,
    _e.workflow_state AS EnrollmentState,
    _u.workflow_state AS UserState
FROM canvas.enrollments AS _e
JOIN canvas.users AS _u ON _e.user_id = _u.id
JOIN canvas.pseudonyms AS _p ON _u.id = _p.user_id
WHERE _u.name LIKE '%Nguyen Khanh Vinh TRAN%';

SELECT
    e.id AS EnrollmentID,
    u.name AS UserName,
    p.sis_user_id,
    p.integration_id,
    p.workflow_state AS PseudonymState,
    u.workflow_state AS UserState
FROM canvas.enrollments e
JOIN canvas.users u ON e.user_id = u.id
LEFT JOIN canvas.pseudonyms p ON u.id = p.user_id
JOIN canvas.courses c ON e.course_id = c.id
WHERE c.course_code = 'ACCT201'
  AND u.name LIKE '%Nguyen Khanh Vinh%';

SELECT
    _u.name AS StudentName,
    _e.workflow_state AS EnrollmentState, -- This will be 1
    _cs.name AS SectionName               -- This will likely be NULL
FROM canvas.enrollments AS _e
INNER JOIN canvas.users AS _u ON _e.user_id = _u.id
-- Change to LEFT JOIN to see 'Pending' students
LEFT JOIN canvas.course_sections AS _cs ON _e.course_section_id = _cs.id
WHERE _u.name LIKE '%Nguyen Khanh Vinh TRAN%';

-- Step 1: Get the Course ID
SELECT id, course_code, name FROM canvas.courses WHERE course_code = 'ACCT201';

-- Step 2: Look for the 'Ghost' using the Course ID (Replace 1234 with the ID from Step 1)
SELECT
    e.id AS EnrollmentID,
    e.user_id,
    u.name AS StudentName,
    e.workflow_state AS EnrollmentState,
    e.type AS EnrollmentTypeID -- Should be 3
FROM canvas.enrollments e
LEFT JOIN canvas.users u ON e.user_id = u.id
WHERE e.course_id = (SELECT id FROM canvas.courses WHERE course_code = 'ACCT201')
  AND e.type = 3           -- This is the "Bouncer" that keeps Teachers/TAs out
  AND e.workflow_state != 5 -- Excludes deleted enrollments
ORDER BY u.name;

EXEC silver.usp_Load_StudentSubmissions


CREATE TABLE #ExclusionStaging (
    CsvIndex VARCHAR(50),
    StudentID VARCHAR(50),
    StudentName NVARCHAR(255),
    CourseSection NVARCHAR(255),
    CourseCode VARCHAR(50),
    EnrollmentTerm NVARCHAR(255),
    Campus NVARCHAR(100),
    MajorName NVARCHAR(255),
    EnrollmentStartRaw VARCHAR(100), -- Raw date string
    CourseStartRaw VARCHAR(100),     -- Raw date string
    StudyLevel NVARCHAR(50),
    Degree NVARCHAR(255),
    EnrollmentType NVARCHAR(50),
    EnrollmentStatus NVARCHAR(50),
    LastLoadedDateRaw VARCHAR(100),  -- Raw date string
    ProgramDirector NVARCHAR(255),
    CurrentScore VARCHAR(50),
    CurrentGrade VARCHAR(50),
    TotalActivityTime VARCHAR(50)
);

-- 2. Bulk insert the CSV data
-- NOTE: The file path must be accessible by the SQL SERVER process, not just your client.
BULK INSERT #ExclusionStaging
FROM 'C:\Users\DanishAjaib\Desktop\Moodle Data Migration\enrollments_moodle_output.csv'
WITH (
    FORMAT = 'CSV',            -- Handles quotes correctly
    FIELDQUOTE = '"',          -- Specifies double quotes as text qualifier
    FIRSTROW = 2,              -- Skip header
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    TABLOCK
);

-- 3. Insert into the actual table with data transformation
-- Adjust 'silver.StudentEnrollments' columns to match your actual schema
INSERT INTO silver.StudentEnrollments (
    StudentID,
    StudentName,
    CourseSection,
    CourseCode,
    EnrollmentTerm,
    Campus,
    MajorName,
    EnrollmentStart,
    CourseStart,
    StudyLevel,
    Degree,
    EnrollmentType,
    EnrollmentStatus,
    LastLoadedDate,
    ProgramDirector,
    CurrentScore,
    CurrentGrade,
    TotalActivityTime
)
SELECT
    StudentID,
    StudentName,
    CourseSection,
    CourseCode,
    EnrollmentTerm,
    Campus,
    MajorName,
    -- Try parsing the date format "26/5/2025, 9:23 AM"
    TRY_PARSE(EnrollmentStartRaw AS DATETIME USING 'en-AU'),
    TRY_PARSE(CourseStartRaw AS DATETIME USING 'en-AU'),
    StudyLevel,
    Degree,
    EnrollmentType,
    EnrollmentStatus,
    TRY_PARSE(LastLoadedDateRaw AS DATETIME USING 'en-AU'),
    ProgramDirector,
    TRY_CAST(CurrentScore AS DECIMAL(5,2)),
    CurrentGrade,
    TotalActivityTime -- Keep as string or cast if needed (contains comma "35,211")
FROM #ExclusionStaging;

-- 4. Clean up
DROP TABLE #ExclusionStaging;