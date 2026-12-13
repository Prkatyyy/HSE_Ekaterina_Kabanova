CREATE DATABASE IF NOT EXISTS hse_university
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE hse_university;

DROP TABLE IF EXISTS grades;
DROP TABLE IF EXISTS course_enrollments;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS teachers;
DROP TABLE IF EXISTS subjects;
DROP TABLE IF EXISTS student_groups;


CREATE TABLE student_groups (
    id   INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE subjects (
    id       INT AUTO_INCREMENT PRIMARY KEY,
    name     VARCHAR(100) NOT NULL UNIQUE,
    category ENUM('Math', 'Humanities', 'Other') NOT NULL DEFAULT 'Other'
);

CREATE TABLE teachers (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    last_name   VARCHAR(50) NOT NULL,
    first_name  VARCHAR(50) NOT NULL,
    middle_name VARCHAR(50),
    email       VARCHAR(100) NOT NULL UNIQUE,
    phone       VARCHAR(20)
);

CREATE TABLE students (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    last_name   VARCHAR(50) NOT NULL,
    first_name  VARCHAR(50) NOT NULL,
    middle_name VARCHAR(50),
    birth_date  DATE,
    email       VARCHAR(100) NOT NULL UNIQUE,
    phone       VARCHAR(20),
    group_id    INT,
    CONSTRAINT fk_students_group
        FOREIGN KEY (group_id) REFERENCES student_groups(id)
        ON DELETE RESTRICT
);

CREATE TABLE grades (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    student_id    INT  NOT NULL,
    teacher_id    INT  NOT NULL,
    subject_id    INT  NOT NULL,
    grade         TINYINT NOT NULL,
    grade_date    DATE  NOT NULL,
    academic_year VARCHAR(9) NOT NULL,
    semester      TINYINT NOT NULL,

    CONSTRAINT chk_grade    CHECK (grade BETWEEN 1 AND 5),
    CONSTRAINT chk_semester CHECK (semester IN (1, 2)),

    CONSTRAINT fk_grades_student
        FOREIGN KEY (student_id) REFERENCES students(id)  ON DELETE CASCADE,
    CONSTRAINT fk_grades_teacher
        FOREIGN KEY (teacher_id) REFERENCES teachers(id)  ON DELETE CASCADE,
    CONSTRAINT fk_grades_subject
        FOREIGN KEY (subject_id) REFERENCES subjects(id)  ON DELETE CASCADE
);

CREATE TABLE course_enrollments (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    student_id    INT NOT NULL,
    subject_id    INT NOT NULL,
    teacher_id    INT NOT NULL,
    academic_year VARCHAR(9) NOT NULL,
    semester      TINYINT NOT NULL,

    CONSTRAINT chk_enrollment_semester CHECK (semester IN (1, 2)),
    
    CONSTRAINT unique_enrollment UNIQUE (student_id, subject_id, teacher_id, academic_year, semester),

    CONSTRAINT fk_enrollment_student
        FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
    CONSTRAINT fk_enrollment_subject
        FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE CASCADE,
    CONSTRAINT fk_enrollment_teacher
        FOREIGN KEY (teacher_id) REFERENCES teachers(id) ON DELETE CASCADE
);

SHOW TABLES