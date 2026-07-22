-- ============================================================
-- University Relational Database
-- Schema Design (3NF), Table Creation, Sample Data, and Queries
-- ============================================================

-- ------------------------------------------------------------
-- STEP 1 & 2 - Schema Design / Table Creation
-- ------------------------------------------------------------
-- Normalization notes:
-- - Students, Courses, Instructors each store only attributes that
--   depend solely on their own primary key (2NF/3NF satisfied,
--   no transitive dependencies stored redundantly).
-- - Courses references Instructors via instructor_id (the instructor
--   teaching the course) instead of repeating instructor name/department.
-- - Enrollments is the associative (junction) table resolving the
--   many-to-many relationship between Students and Courses, storing
--   only the fact that depends on the (student_id, course_id) pair: grade.
-- ------------------------------------------------------------

DROP TABLE IF EXISTS Enrollments;
DROP TABLE IF EXISTS Courses;
DROP TABLE IF EXISTS Instructors;
DROP TABLE IF EXISTS Students;

CREATE TABLE Students (
    student_id      INTEGER PRIMARY KEY AUTOINCREMENT,
    name            TEXT NOT NULL,
    email           TEXT NOT NULL UNIQUE,
    age             INTEGER NOT NULL CHECK (age > 17)
);

CREATE TABLE Instructors (
    instructor_id   INTEGER PRIMARY KEY AUTOINCREMENT,
    name            TEXT NOT NULL,
    department      TEXT NOT NULL
);

CREATE TABLE Courses (
    course_id       INTEGER PRIMARY KEY AUTOINCREMENT,
    title           TEXT NOT NULL UNIQUE,
    credits         INTEGER NOT NULL CHECK (credits > 0),
    instructor_id   INTEGER NOT NULL,
    FOREIGN KEY (instructor_id) REFERENCES Instructors(instructor_id)
);

CREATE TABLE Enrollments (
    student_id      INTEGER NOT NULL,
    course_id       INTEGER NOT NULL,
    grade           TEXT CHECK (grade IN ('A','B','C','D','F') OR grade IS NULL),
    PRIMARY KEY (student_id, course_id),
    FOREIGN KEY (student_id) REFERENCES Students(student_id),
    FOREIGN KEY (course_id) REFERENCES Courses(course_id)
);

-- ------------------------------------------------------------
-- STEP 3 - Insert Sample Data
-- ------------------------------------------------------------

INSERT INTO Students (name, email, age) VALUES
    ('Alice Johnson', 'alice.johnson@example.com', 20),
    ('Bob Smith',      'bob.smith@example.com', 22),
    ('Carla Diaz',     'carla.diaz@example.com', 19),
    ('David Lee',      'david.lee@example.com', 21);   -- not enrolled in anything

INSERT INTO Instructors (name, department) VALUES
    ('Dr. Emily Carter', 'Computer Science'),
    ('Dr. Frank Wallace', 'Mathematics'),
    ('Dr. Grace Kim',     'Computer Science');

INSERT INTO Courses (title, credits, instructor_id) VALUES
    ('Database Systems',      4, 1),  -- taught by Dr. Emily Carter
    ('Linear Algebra',        3, 2),  -- taught by Dr. Frank Wallace
    ('Operating Systems',     4, 3);  -- taught by Dr. Grace Kim

INSERT INTO Enrollments (student_id, course_id, grade) VALUES
    (1, 1, 'A'),   -- Alice   -> Database Systems
    (2, 1, 'B'),   -- Bob     -> Database Systems
    (3, 2, 'A'),   -- Carla   -> Linear Algebra
    (1, 3, 'C');   -- Alice   -> Operating Systems
-- David Lee (student_id 4) intentionally has no enrollment record.

-- ------------------------------------------------------------
-- STEP 4 - Query Execution
-- ------------------------------------------------------------

-- 1. Retrieve all students enrolled in the course "Database Systems".
SELECT s.student_id, s.name, s.email
FROM Students s
JOIN Enrollments e ON e.student_id = s.student_id
JOIN Courses c ON c.course_id = e.course_id
WHERE c.title = 'Database Systems';

-- 2. List all courses along with the names of their instructors.
SELECT c.course_id, c.title, c.credits, i.name AS instructor_name
FROM Courses c
JOIN Instructors i ON i.instructor_id = c.instructor_id;

-- 3. Find students who are not enrolled in any course.
SELECT s.student_id, s.name, s.email
FROM Students s
LEFT JOIN Enrollments e ON e.student_id = s.student_id
WHERE e.student_id IS NULL;

-- 4. Update the email address of a student.
UPDATE Students
SET email = 'alice.johnson.new@example.com'
WHERE student_id = 1;

-- 5. Delete a course by its ID.
-- (Child enrollment rows for that course must be removed first,
--  since there is no ON DELETE CASCADE defined on the foreign key.)
DELETE FROM Enrollments WHERE course_id = 2;
DELETE FROM Courses WHERE course_id = 2;
