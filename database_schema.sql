-- Student Verification Assistant (SVA) Terminal Database Schema
-- This file documents the database schema for the SVA Terminal system

-- Students table: Stores student information and biometric data
CREATE TABLE student (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    student_id VARCHAR(20) UNIQUE NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(120) UNIQUE NOT NULL,
    face_encoding TEXT,  -- JSON string of face encoding data
    fingerprint_id INTEGER,  -- ID in R307 sensor (1-1000)
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Courses table: Stores course information
CREATE TABLE course (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    course_code VARCHAR(20) UNIQUE NOT NULL,
    course_name VARCHAR(200) NOT NULL,
    instructor VARCHAR(100) NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Enrollments table: Links students to courses
CREATE TABLE enrollment (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    student_id INTEGER NOT NULL,
    course_id INTEGER NOT NULL,
    enrollment_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES student (id),
    FOREIGN KEY (course_id) REFERENCES course (id),
    UNIQUE(student_id, course_id)
);

-- Exam Sessions table: Stores exam session information
CREATE TABLE exam_session (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    course_id INTEGER NOT NULL,
    exam_name VARCHAR(200) NOT NULL,
    exam_date DATETIME NOT NULL,
    start_time DATETIME NOT NULL,
    end_time DATETIME NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (course_id) REFERENCES course (id)
);

-- Verification Logs table: Stores all verification attempts
CREATE TABLE verification_log (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    student_id INTEGER NOT NULL,
    exam_session_id INTEGER NOT NULL,
    verification_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    face_recognition_success BOOLEAN NOT NULL,
    fingerprint_verification_success BOOLEAN NOT NULL,
    course_validation_success BOOLEAN NOT NULL,
    overall_success BOOLEAN NOT NULL,
    terminal_id VARCHAR(50),  -- Identifier for the SVA terminal
    FOREIGN KEY (student_id) REFERENCES student (id),
    FOREIGN KEY (exam_session_id) REFERENCES exam_session (id)
);

-- Users table: For admin web portal authentication (existing from template)
CREATE TABLE user (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    username VARCHAR(80) UNIQUE NOT NULL,
    email VARCHAR(120) UNIQUE NOT NULL
);

-- Indexes for better performance
CREATE INDEX idx_student_student_id ON student(student_id);
CREATE INDEX idx_student_email ON student(email);
CREATE INDEX idx_course_course_code ON course(course_code);
CREATE INDEX idx_enrollment_student_course ON enrollment(student_id, course_id);
CREATE INDEX idx_exam_session_course ON exam_session(course_id);
CREATE INDEX idx_exam_session_date ON exam_session(exam_date);
CREATE INDEX idx_verification_log_student ON verification_log(student_id);
CREATE INDEX idx_verification_log_exam ON verification_log(exam_session_id);
CREATE INDEX idx_verification_log_time ON verification_log(verification_time);

-- Sample data for testing
INSERT INTO student (student_id, first_name, last_name, email, fingerprint_id) VALUES
('DEMO001', 'John', 'Doe', 'john.doe@university.edu', 1),
('DEMO002', 'Jane', 'Smith', 'jane.smith@university.edu', 2),
('DEMO003', 'Bob', 'Johnson', 'bob.johnson@university.edu', 3);

INSERT INTO course (course_code, course_name, instructor) VALUES
('CS101', 'Introduction to Computer Science', 'Dr. Alice Brown'),
('MATH201', 'Calculus II', 'Prof. David Wilson'),
('PHYS101', 'General Physics I', 'Dr. Sarah Davis');

INSERT INTO enrollment (student_id, course_id) VALUES
(1, 1), (1, 2),  -- John Doe enrolled in CS101 and MATH201
(2, 1), (2, 3),  -- Jane Smith enrolled in CS101 and PHYS101
(3, 2), (3, 3);  -- Bob Johnson enrolled in MATH201 and PHYS101

INSERT INTO exam_session (course_id, exam_name, exam_date, start_time, end_time) VALUES
(1, 'Midterm Exam', '2024-03-15', '2024-03-15 09:00:00', '2024-03-15 11:00:00'),
(2, 'Final Exam', '2024-05-20', '2024-05-20 14:00:00', '2024-05-20 17:00:00'),
(3, 'Quiz 1', '2024-02-28', '2024-02-28 10:00:00', '2024-02-28 10:50:00');

