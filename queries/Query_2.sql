WITH
  _active_students AS (
    SELECT
      *
    FROM
      canvas.users
    WHERE
        workflow_state = 4

  ),
  _active_courses AS (
    SELECT
      id AS course_id,
      course_code,
      name AS course_name,
      workflow_state AS Course_State -- Added to output
    FROM
      canvas.courses
     WHERE workflow_state = 2 AND course_code not like '%Sandbox%' and course_code not like '%Test%' and course_code not like '%Canvas%'
    -- AND workflow_state NOT IN (5) -- Filter removed
  ),
  _active_enrollments AS (
    SELECT
      user_id,
      course_id,
      type,
      workflow_state AS Enrollment_State -- Added to output
    FROM
      canvas.enrollments
    WHERE
      type = 3 -- Keeping the 'StudentEnrollment' type filter (1) to keep the join valid
    -- AND workflow_state IN (3, 5) -- Filter removed
    -- AND workflow_state NOT IN (4) -- Filter removed
  ),
  _published_assignments AS (
    SELECT
      id AS assignment_id,
      context_id AS course_id
      -- Note: workflow_state filter removed here, but the CTE name '_published_assignments' is now misleading.
    FROM
      canvas.assignments
    WHERE
      -- workflow_state = 3 -- Filter removed
      context_type = 2 -- Keeping the 'Course' context type filter (2) to ensure valid course joins
    -- AND workflow_state NOT IN (5) -- Filter removed
  )
SELECT DISTINCT
  _as.student_id AS StudentID,
  _ac.course_code AS CourseCode,
  _ac.course_name AS CourseName,
  _s.submitted_at AS SubmissionDate,
  _s.submission_type AS SubmissionType,
  -- New Workflow State Columns:
  _as.User_State,
  _ac.Course_State,
  _ae.Enrollment_State,
  _s.workflow_state AS Submission_State -- Directly from submissions table
FROM
  canvas.submissions AS _s
  INNER JOIN _active_students AS _as ON _s.user_id = _as.student_id
  INNER JOIN _published_assignments AS _pa ON _s.assignment_id = _pa.assignment_id
  INNER JOIN _active_courses AS _ac ON _pa.course_id = _ac.course_id
  INNER JOIN _active_enrollments AS _ae ON _as.student_id = _ae.user_id
  AND _ac.course_id = _ae.course_id
-- WHERE _s.workflow_state NOT IN (5) -- Filter removed
ORDER BY
  StudentID,
  CourseCode,
  SubmissionDate;


SELECT * FROM canvas.enrollments__type
select  * from canvas.users__workflow_state
select  * from canvas.courses__workflow_state
select * from canvas.submissions__workflow_state