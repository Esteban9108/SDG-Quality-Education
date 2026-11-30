--Updated schema

CREATE DATABASE IF NOT EXISTS education_data;
USE education_data;


-- Regions table: Stores 5 regions and their type ('Urban', 'Suburban', 'Rural')
CREATE TABLE regions (
    region_id INT AUTO_INCREMENT PRIMARY KEY, -- Unique ID for each region
    region_name VARCHAR(100) NOT NULL,
    region_type ENUM('Urban', 'Suburban', 'Rural') NOT NULL
);


-- Schools table: Should belong to one region.
CREATE TABLE schools (
    school_id INT AUTO_INCREMENT PRIMARY KEY, -- unique ID for each school
    school_name VARCHAR(150) NOT NULL,
    region_id INT NOT NULL, -- LINKS TO REGIONS TABLE
    student_teacher_ratio DECIMAL(5,2), -- Average ratio between students and teacher 
    turnover_rate DECIMAL(5,2), -- Turnover rate is the percentage of teachers that leave per year.
    FOREIGN KEY (region_id) REFERENCES regions(region_id)
);

-- Teachers table: each teacher should belong to one school
CREATE TABLE teachers (
    teacher_id INT AUTO_INCREMENT PRIMARY KEY, 
    full_name VARCHAR(100) NOT NULL,
    school_id INT NOT NULL, -- LINKS TO SCHOOLS TABLE
    subject_taught VARCHAR(50) NOT NULL,
    years_experience INT DEFAULT 0,
    credentials ENUM('Bachelor', 'Master', 'PhD') DEFAULT 'Bachelor',
    salary DECIMAL(10,2), 
    class_size INT, -- number of students in their class
    hours_per_week INT,
    homework_load ENUM('Low', 'Medium', 'High') DEFAULT 'Medium',
    FOREIGN KEY (school_id) REFERENCES schools(school_id)
);

CREATE TABLE school_performance (
    performance_id INT AUTO_INCREMENT PRIMARY KEY,
    school_id INT NOT NULL, -- LINKS TO SCHOOLS TABLE
    avg_test_score DECIMAL(5,2), -- school wide average test score
    graduation_rate DECIMAL(5,2),
    attendance_rate DECIMAL(5,2),
    year YEAR NOT NULL,
    FOREIGN KEY (school_id) REFERENCES schools(school_id)
);