# University Relational Database

Schema for a university information system storing students, instructors, courses, and enrollments, normalized to 3NF.

## Entity-Relationship Diagram

```mermaid
erDiagram
    STUDENTS {
        int student_id PK
        string name
        string email UK
        int age
    }

    INSTRUCTORS {
        int instructor_id PK
        string name
        string department
    }

    COURSES {
        int course_id PK
        string title UK
        int credits
        int instructor_id FK
    }

    ENROLLMENTS {
        int student_id PK, FK
        int course_id PK, FK
        string grade
    }

    STUDENTS ||--o{ ENROLLMENTS : "enrolls in"
    COURSES ||--o{ ENROLLMENTS : "has enrollment"
    INSTRUCTORS ||--o{ COURSES : "teaches"
```

## Design Notes

- **Enrollments** is the junction table resolving the many-to-many relationship between Students and Courses; its composite primary key is `(student_id, course_id)`.
- **Courses** references **Instructors** via `instructor_id` instead of repeating instructor name/department on every course row (avoids transitive dependency, satisfies 3NF).
- Each table stores only attributes that depend solely on its own primary key.

## Constraints

| Table | Constraint |
|---|---|
| Students | `email` UNIQUE, `age > 17`, all fields NOT NULL |
| Courses | `title` UNIQUE, `credits > 0`, `instructor_id` FK → Instructors |
| Enrollments | `grade` CHECK IN ('A','B','C','D','F') or NULL, FK → Students, FK → Courses |

## Files

- [university.sql](university.sql) — table creation, sample data (3 students + 1 unenrolled, 3 instructors, 3 courses, 4 enrollments), and the four required queries (students in a course, courses with instructor names, unenrolled students, update email, delete course).
