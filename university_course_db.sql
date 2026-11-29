-- ================================================================
-- UNIVERSITY COURSE REGISTRATION SYSTEM
-- Special Topics in Database System - MySQL / MariaDB (XAMPP)
--
-- IMPORTANT:
-- This setup script recreates the tables inside university_course_db.
-- If you import it again after using the database, the project tables
-- and their data will be replaced by the sample data below.
--
-- Recommended environment: XAMPP with MySQL or MariaDB and InnoDB.
-- ================================================================

CREATE DATABASE IF NOT EXISTS university_course_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE university_course_db;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS enrollments;
DROP TABLE IF EXISTS course_sections;
DROP TABLE IF EXISTS courses;
DROP TABLE IF EXISTS instructors;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS departments;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. DEPARTMENTS
-- One department can have many students, instructors, and courses.
CREATE TABLE departments (
    department_id SMALLINT UNSIGNED AUTO_INCREMENT,
    department_code VARCHAR(10) NOT NULL,
    department_name VARCHAR(100) NOT NULL,
    office_location VARCHAR(100) NULL,
    contact_phone VARCHAR(25) NULL,
    PRIMARY KEY (department_id),
    UNIQUE KEY uq_departments_code (department_code),
    UNIQUE KEY uq_departments_name (department_name)
) ENGINE=InnoDB;

-- 2. STUDENTS
-- Each student belongs to one department.
CREATE TABLE students (
    student_id INT UNSIGNED AUTO_INCREMENT,
    student_no VARCHAR(20) NOT NULL,
    first_name VARCHAR(60) NOT NULL,
    last_name VARCHAR(60) NOT NULL,
    email VARCHAR(150) NOT NULL,
    date_of_birth DATE NULL,
    admission_date DATE NOT NULL,
    student_status VARCHAR(15) NOT NULL DEFAULT 'Active',
    department_id SMALLINT UNSIGNED NOT NULL,
    PRIMARY KEY (student_id),
    UNIQUE KEY uq_students_student_no (student_no),
    UNIQUE KEY uq_students_email (email),
    KEY idx_students_department (department_id),
    CONSTRAINT chk_students_status
        CHECK (student_status IN ('Active', 'Graduated', 'Suspended', 'Withdrawn')),
    CONSTRAINT fk_students_department
        FOREIGN KEY (department_id)
        REFERENCES departments (department_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 3. INSTRUCTORS
-- Each instructor belongs to one department.
CREATE TABLE instructors (
    instructor_id INT UNSIGNED AUTO_INCREMENT,
    staff_no VARCHAR(20) NOT NULL,
    first_name VARCHAR(60) NOT NULL,
    last_name VARCHAR(60) NOT NULL,
    email VARCHAR(150) NOT NULL,
    hire_date DATE NOT NULL,
    department_id SMALLINT UNSIGNED NOT NULL,
    PRIMARY KEY (instructor_id),
    UNIQUE KEY uq_instructors_staff_no (staff_no),
    UNIQUE KEY uq_instructors_email (email),
    KEY idx_instructors_department (department_id),
    CONSTRAINT fk_instructors_department
        FOREIGN KEY (department_id)
        REFERENCES departments (department_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 4. COURSES
-- Each course is owned by one department.
CREATE TABLE courses (
    course_id INT UNSIGNED AUTO_INCREMENT,
    course_code VARCHAR(20) NOT NULL,
    course_title VARCHAR(120) NOT NULL,
    credits TINYINT UNSIGNED NOT NULL,
    department_id SMALLINT UNSIGNED NOT NULL,
    PRIMARY KEY (course_id),
    UNIQUE KEY uq_courses_course_code (course_code),
    KEY idx_courses_department (department_id),
    CONSTRAINT chk_courses_credits
        CHECK (credits BETWEEN 1 AND 6),
    CONSTRAINT fk_courses_department
        FOREIGN KEY (department_id)
        REFERENCES departments (department_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 5. COURSE_SECTIONS
-- A course may be offered in many terms/sections. Each section has one instructor.
CREATE TABLE course_sections (
    section_id INT UNSIGNED AUTO_INCREMENT,
    course_id INT UNSIGNED NOT NULL,
    instructor_id INT UNSIGNED NOT NULL,
    academic_year SMALLINT UNSIGNED NOT NULL,
    semester VARCHAR(10) NOT NULL,
    section_code VARCHAR(10) NOT NULL,
    classroom VARCHAR(50) NULL,
    capacity SMALLINT UNSIGNED NOT NULL DEFAULT 30,
    PRIMARY KEY (section_id),
    UNIQUE KEY uq_section_term (course_id, academic_year, semester, section_code),
    KEY idx_sections_instructor (instructor_id),
    CONSTRAINT chk_sections_semester
        CHECK (semester IN ('Spring', 'Summer', 'Fall', 'Winter')),
    CONSTRAINT chk_sections_capacity
        CHECK (capacity > 0),
    CONSTRAINT fk_sections_course
        FOREIGN KEY (course_id)
        REFERENCES courses (course_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_sections_instructor
        FOREIGN KEY (instructor_id)
        REFERENCES instructors (instructor_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 6. ENROLLMENTS
-- Bridge table resolving the many-to-many relationship between students
-- and course_sections. The composite primary key prevents duplicate
-- registration by the same student in the same section.
CREATE TABLE enrollments (
    student_id INT UNSIGNED NOT NULL,
    section_id INT UNSIGNED NOT NULL,
    enrollment_date DATE NOT NULL,
    enrollment_status VARCHAR(15) NOT NULL DEFAULT 'Enrolled',
    grade VARCHAR(2) NULL,
    PRIMARY KEY (student_id, section_id),
    KEY idx_enrollments_section (section_id),
    CONSTRAINT chk_enrollments_status
        CHECK (enrollment_status IN ('Enrolled', 'Completed', 'Dropped')),
    CONSTRAINT chk_enrollments_grade
        CHECK (grade IS NULL OR grade IN ('A+', 'A', 'A-', 'B+', 'B', 'B-', 'C+', 'C', 'C-', 'D', 'F')),
    CONSTRAINT fk_enrollments_student
        FOREIGN KEY (student_id)
        REFERENCES students (student_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_enrollments_section
        FOREIGN KEY (section_id)
        REFERENCES course_sections (section_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ================================================================
-- SAMPLE DATA
-- The records are fictional and are included for testing and presentation.
-- ================================================================

INSERT INTO departments
    (department_id, department_code, department_name, office_location, contact_phone)
VALUES
    (1, 'CSE', 'Computer Science and Engineering', 'Engineering Building 3F', '000-000-1001'),
    (2, 'IT',  'Information Technology',           'Science Building 2F',    '000-000-1002'),
    (3, 'EEE', 'Electrical and Electronic Engineering', 'Engineering Building 2F', '000-000-1003'),
    (4, 'BBA', 'Business Administration',           'Business Building 1F',   '000-000-1004');

INSERT INTO students
    (student_id, student_no, first_name, last_name, email, date_of_birth, admission_date, student_status, department_id)
VALUES
    (1001, 'STU-2024-001', 'Ayesha', 'Rahman', 'ayesha.rahman@example.edu', '2003-02-14', '2024-03-01', 'Active', 1),
    (1002, 'STU-2024-002', 'Tanvir', 'Hasan',  'tanvir.hasan@example.edu',  '2002-11-03', '2024-03-01', 'Active', 1),
    (1003, 'STU-2023-017', 'Nadia',  'Islam',  'nadia.islam@example.edu',   '2002-07-22', '2023-03-01', 'Active', 2),
    (1004, 'STU-2024-014', 'Sajid',  'Ahmed',  'sajid.ahmed@example.edu',   '2003-04-19', '2024-03-01', 'Active', 1),
    (1005, 'STU-2022-031', 'Maliha', 'Akter',  'maliha.akter@example.edu',  '2001-12-08', '2022-03-01', 'Active', 3),
    (1006, 'STU-2025-006', 'Rafi',   'Khan',   'rafi.khan@example.edu',     '2005-01-12', '2025-03-01', 'Active', 4);

INSERT INTO instructors
    (instructor_id, staff_no, first_name, last_name, email, hire_date, department_id)
VALUES
    (1, 'INS-010', 'Farhana', 'Rahman', 'farhana.rahman@example.edu', '2018-08-01', 1),
    (2, 'INS-014', 'Imran',   'Sultana','imran.sultana@example.edu',   '2020-01-15', 1),
    (3, 'INS-021', 'Kamal',   'Hossain','kamal.hossain@example.edu',   '2019-06-10', 2),
    (4, 'INS-033', 'Anika',   'Das',     'anika.das@example.edu',       '2017-02-20', 3),
    (5, 'INS-041', 'Nabil',   'Chowdhury', 'nabil.chowdhury@example.edu', '2021-09-01', 4);

INSERT INTO courses
    (course_id, course_code, course_title, credits, department_id)
VALUES
    (1, 'CSE101', 'Programming Fundamentals', 3, 1),
    (2, 'CSE220', 'Database Systems',         3, 1),
    (3, 'CSE310', 'Introduction to Machine Learning', 3, 1),
    (4, 'IT205',  'Data Communications',      3, 2),
    (5, 'EEE210', 'Circuit Analysis',         4, 3),
    (6, 'BBA110', 'Introduction to Management', 3, 4);

INSERT INTO course_sections
    (section_id, course_id, instructor_id, academic_year, semester, section_code, classroom, capacity)
VALUES
    (101, 2, 1, 2026, 'Spring', 'A', 'Room 402', 40),
    (102, 1, 2, 2026, 'Spring', 'A', 'Lab 201', 35),
    (103, 3, 2, 2026, 'Fall',   'A', 'AI Lab 301', 30),
    (104, 4, 3, 2026, 'Fall',   'B', 'Room 205', 40),
    (105, 5, 4, 2026, 'Fall',   'A', 'Lab E-02', 32),
    (106, 6, 5, 2026, 'Fall',   'A', 'Room 110', 45);

INSERT INTO enrollments
    (student_id, section_id, enrollment_date, enrollment_status, grade)
VALUES
    (1001, 101, '2026-02-02', 'Completed', 'A'),
    (1001, 102, '2026-02-02', 'Completed', 'A-'),
    (1001, 103, '2026-09-01', 'Enrolled', NULL),
    (1002, 101, '2026-02-03', 'Completed', 'B+'),
    (1002, 102, '2026-02-03', 'Completed', 'B'),
    (1002, 103, '2026-09-02', 'Enrolled', NULL),
    (1003, 101, '2026-02-03', 'Completed', 'B'),
    (1003, 104, '2026-09-03', 'Enrolled', NULL),
    (1004, 101, '2026-02-04', 'Completed', 'A-'),
    (1004, 103, '2026-09-04', 'Enrolled', NULL),
    (1005, 105, '2026-09-02', 'Enrolled', NULL);

-- Quick verification after import:
SELECT 'departments' AS table_name, COUNT(*) AS row_count FROM departments
UNION ALL
SELECT 'students', COUNT(*) FROM students
UNION ALL
SELECT 'instructors', COUNT(*) FROM instructors
UNION ALL
SELECT 'courses', COUNT(*) FROM courses
UNION ALL
SELECT 'course_sections', COUNT(*) FROM course_sections
UNION ALL
SELECT 'enrollments', COUNT(*) FROM enrollments;
