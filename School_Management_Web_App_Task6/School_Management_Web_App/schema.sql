CREATE DATABASE IF NOT EXISTS School
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE School;

CREATE TABLE IF NOT EXISTS App_User (
    User_ID INT AUTO_INCREMENT PRIMARY KEY,
    Username VARCHAR(50) NOT NULL UNIQUE,
    Email VARCHAR(100) NOT NULL UNIQUE,
    Password_Hash VARCHAR(255) NOT NULL,
    Created_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Student (
    Student_ID INT PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    DOB DATE NOT NULL,
    Gender ENUM('Male','Female','Other') NOT NULL,
    Address VARCHAR(250) NOT NULL,
    Guardian_Name VARCHAR(100) NOT NULL,
    Guardian_Phone VARCHAR(20) NOT NULL,
    Admission_Date DATE NOT NULL,
    Status ENUM('Active','Inactive','Graduated') NOT NULL DEFAULT 'Active',
    Created_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Updated_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Create a dedicated least-privilege application account.
-- Change the password before running this statement.
CREATE USER IF NOT EXISTS 'school_app'@'localhost' IDENTIFIED BY 'CHANGE_THIS_PASSWORD';
GRANT SELECT, INSERT, UPDATE, DELETE ON School.* TO 'school_app'@'localhost';
FLUSH PRIVILEGES;
