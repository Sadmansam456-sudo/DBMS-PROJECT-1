-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 01, 2026 at 01:59 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `school`
--

-- --------------------------------------------------------

--
-- Table structure for table `attendance_record`
--

CREATE TABLE `attendance_record` (
  `Attendance_ID` int(11) NOT NULL,
  `Student_ID` int(11) DEFAULT NULL,
  `Class_ID` int(11) DEFAULT NULL,
  `Attendance_Date` date DEFAULT NULL,
  `Attendance_Status` varchar(30) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `attendance_record`
--

INSERT INTO `attendance_record` (`Attendance_ID`, `Student_ID`, `Class_ID`, `Attendance_Date`, `Attendance_Status`) VALUES
(401, 101, 1, '2026-01-05', 'Present'),
(402, 102, 2, '2026-01-05', 'Absent'),
(403, 103, 3, '2026-01-06', 'Present'),
(404, 104, 4, '2026-01-06', 'Late'),
(405, 105, 5, '2026-01-07', 'Present');

--
-- Triggers `attendance_record`
--
DELIMITER $$
CREATE TRIGGER `Check_Student_Active` BEFORE INSERT ON `attendance_record` FOR EACH ROW BEGIN
    DECLARE student_status VARCHAR(100); 
    SELECT Status INTO student_status 
    FROM Student 
    WHERE Student_ID = NEW.Student_ID; 
    IF student_status = 'Inactive' THEN 
       SIGNAL SQLSTATE '45000' 
       SET MESSAGE_TEXT = 'Inactive student cannot give attendance';
      END IF;
    END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `class`
--

CREATE TABLE `class` (
  `Class_ID` int(11) NOT NULL,
  `Class_Name` varchar(100) DEFAULT NULL,
  `Academic_Year` int(11) DEFAULT NULL,
  `Section` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `class`
--

INSERT INTO `class` (`Class_ID`, `Class_Name`, `Academic_Year`, `Section`) VALUES
(1, 'Class 6', 2026, 'A'),
(2, 'Class 7', 2026, 'A'),
(3, 'Class 8', 2026, 'B'),
(4, 'Class 9', 2026, 'A'),
(5, 'Class 10', 2026, 'B');

-- --------------------------------------------------------

--
-- Table structure for table `examination`
--

CREATE TABLE `examination` (
  `Exam_ID` int(11) NOT NULL,
  `Exam_Name` varchar(30) DEFAULT NULL,
  `Exam_Date` date DEFAULT NULL,
  `Total_Marks` int(11) DEFAULT NULL,
  `Academic_Term` varchar(30) DEFAULT NULL,
  `Class_ID` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `examination`
--

INSERT INTO `examination` (`Exam_ID`, `Exam_Name`, `Exam_Date`, `Total_Marks`, `Academic_Term`, `Class_ID`) VALUES
(501, 'First Term Exam', '2026-03-10', 100, 'First Term', 1),
(502, 'First Term Exam', '2026-03-12', 100, 'First Term', 2),
(503, 'Mid Term Exam', '2026-06-15', 100, 'Second Term', 3),
(504, 'Final Exam', '2026-11-10', 100, 'Final Term', 4),
(505, 'Final Exam', '2026-11-15', 100, 'Final Term', 5);

--
-- Triggers `examination`
--
DELIMITER $$
CREATE TRIGGER `Store_Deleted_Exam` AFTER DELETE ON `examination` FOR EACH ROW BEGIN 
    INSERT INTO Exam_Log 
   (Exam_ID, Exam_Name, Exam_Date, Total_Marks, 
    Academic_Term, Class_ID, Deletion_DateTime) 
    VALUES 
   (OLD.Exam_ID, OLD.Exam_Name, OLD.Exam_Date, 
   OLD.Total_Marks,OLD.Academic_Term, OLD.Class_ID, 
   NOW());
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `exam_log`
--

CREATE TABLE `exam_log` (
  `Log_ID` int(11) NOT NULL,
  `Exam_ID` int(11) DEFAULT NULL,
  `Exam_Name` varchar(30) DEFAULT NULL,
  `Exam_Date` date DEFAULT NULL,
  `Total_Marks` int(11) DEFAULT NULL,
  `Academic_Term` varchar(30) DEFAULT NULL,
  `Class_ID` int(11) DEFAULT NULL,
  `Deletion_DateTime` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `exam_log`
--

INSERT INTO `exam_log` (`Log_ID`, `Exam_ID`, `Exam_Name`, `Exam_Date`, `Total_Marks`, `Academic_Term`, `Class_ID`, `Deletion_DateTime`) VALUES
(1, 501, 'First Term Exam', '2026-03-10', 100, 'First Term', 1, '2026-03-15 10:30:00'),
(2, 502, 'First Term Exam', '2026-03-12', 100, 'First Term', 2, '2026-03-16 11:00:00'),
(3, 503, 'Mid Term Exam', '2026-06-15', 100, 'Second Term', 3, '2026-06-20 12:15:00'),
(4, 504, 'Final Exam', '2026-11-10', 100, 'Final Term', 4, '2026-11-20 09:30:00'),
(5, 505, 'Final Exam', '2026-11-15', 100, 'Final Term', 5, '2026-11-21 14:00:00');

-- --------------------------------------------------------

--
-- Table structure for table `fee_payment`
--

CREATE TABLE `fee_payment` (
  `Payment_ID` int(11) NOT NULL,
  `Student_ID` int(11) DEFAULT NULL,
  `Fee_Type` varchar(100) DEFAULT NULL,
  `Amount` decimal(10,2) DEFAULT NULL,
  `Payment_Date` date DEFAULT NULL,
  `Payment_Status` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `fee_payment`
--

INSERT INTO `fee_payment` (`Payment_ID`, `Student_ID`, `Fee_Type`, `Amount`, `Payment_Date`, `Payment_Status`) VALUES
(701, 101, 'Tuition Fee', 5000.00, '2026-01-05', 'Paid'),
(702, 102, 'Admission Fee', 3000.00, '2026-01-06', 'Paid'),
(703, 103, 'Tuition Fee', 5000.00, '2026-02-05', 'Pending'),
(704, 104, 'Exam Fee', 1500.00, '2026-03-01', 'Paid'),
(705, 105, 'Tuition Fee', 5000.00, '2026-04-05', 'Unpaid');

-- --------------------------------------------------------

--
-- Table structure for table `guardian`
--

CREATE TABLE `guardian` (
  `Guardian_Name` varchar(100) DEFAULT NULL,
  `Guardian_Phone` int(11) DEFAULT NULL,
  `Student_ID` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `guardian`
--

INSERT INTO `guardian` (`Guardian_Name`, `Guardian_Phone`, `Student_ID`) VALUES
('Abdul Karim', 1712345678, 101),
('Mizanur Rahman', 1812345678, 102),
('Jamal Uddin', 1912345678, 103),
('Abdul Hakim', 1612345678, 104),
('Rafiqul Islam', 1512345678, 105);

-- --------------------------------------------------------

--
-- Table structure for table `result`
--

CREATE TABLE `result` (
  `Result_ID` int(11) NOT NULL,
  `Student_ID` int(11) DEFAULT NULL,
  `Exam_ID` int(11) DEFAULT NULL,
  `Subject_ID` int(11) DEFAULT NULL,
  `Marks_Obtained` decimal(6,2) DEFAULT NULL,
  `Grade` varchar(100) DEFAULT NULL,
  `GPA` decimal(3,2) DEFAULT NULL,
  `Remarks` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `result`
--

INSERT INTO `result` (`Result_ID`, `Student_ID`, `Exam_ID`, `Subject_ID`, `Marks_Obtained`, `Grade`, `GPA`, `Remarks`) VALUES
(601, 101, 501, 301, 85.00, 'A', 4.00, 'Excellent'),
(602, 102, 502, 302, 78.00, 'A-', 3.70, 'Very Good'),
(603, 103, 503, 303, 72.00, 'A-', 3.70, 'Very Good'),
(604, 104, 504, 304, 90.00, 'A+', 5.00, 'Outstanding'),
(605, 105, 505, 305, 65.00, 'B', 3.00, 'Good');

--
-- Triggers `result`
--
DELIMITER $$
CREATE TRIGGER `Calculate_GPA` BEFORE UPDATE ON `result` FOR EACH ROW BEGIN
    SET NEW.GPA = NEW.Marks_Obtained / 25;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `student`
--

CREATE TABLE `student` (
  `Student_ID` int(11) NOT NULL,
  `Full_Name` varchar(100) DEFAULT NULL,
  `DOB` date DEFAULT NULL,
  `Gender` enum('Male','Female','Other') DEFAULT NULL,
  `Address` varchar(250) DEFAULT NULL,
  `Admission_Date` date DEFAULT NULL,
  `Status` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `student`
--

INSERT INTO `student` (`Student_ID`, `Full_Name`, `DOB`, `Gender`, `Address`, `Admission_Date`, `Status`) VALUES
(101, 'Rahim Ahmed', '2013-05-12', 'Male', 'Dhaka', '2025-01-10', 'Active'),
(102, 'Nusrat Jahan', '2012-08-20', 'Female', 'Mirpur, Dhaka', '2025-01-12', 'Active'),
(103, 'Tanvir Hasan', '2011-03-15', 'Male', 'Uttara, Dhaka', '2024-01-15', 'Active'),
(104, 'Ayesha Akter', '2010-11-25', 'Female', 'Dhanmondi, Dhaka', '2024-01-20', 'Active'),
(105, 'Sakib Hossain', '2009-07-08', 'Male', 'Mohammadpur, Dhaka', '2023-01-10', 'Active');

-- --------------------------------------------------------

--
-- Table structure for table `subject`
--

CREATE TABLE `subject` (
  `Subject_ID` int(11) NOT NULL,
  `Subject_Name` varchar(100) DEFAULT NULL,
  `Subject_Code` varchar(100) DEFAULT NULL,
  `Credit_Hours` decimal(3,1) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `subject`
--

INSERT INTO `subject` (`Subject_ID`, `Subject_Name`, `Subject_Code`, `Credit_Hours`) VALUES
(301, 'Mathematics', 'MATH101', 4.0),
(302, 'English', 'ENG101', 3.0),
(303, 'Physics', 'PHY101', 4.0),
(304, 'Chemistry', 'CHEM101', 3.0),
(305, 'Biology', 'BIO101', 3.0);

-- --------------------------------------------------------

--
-- Table structure for table `subject_assignment`
--

CREATE TABLE `subject_assignment` (
  `Assignment_ID` int(11) NOT NULL,
  `Class_ID` int(11) DEFAULT NULL,
  `Subject_ID` int(11) DEFAULT NULL,
  `Teacher_ID` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `subject_assignment`
--

INSERT INTO `subject_assignment` (`Assignment_ID`, `Class_ID`, `Subject_ID`, `Teacher_ID`) VALUES
(801, 1, 301, 201),
(802, 2, 302, 202),
(803, 3, 303, 203),
(804, 4, 304, 204),
(805, 5, 305, 205);

-- --------------------------------------------------------

--
-- Table structure for table `teacher`
--

CREATE TABLE `teacher` (
  `Teacher_ID` int(11) NOT NULL,
  `Full_Name` varchar(100) DEFAULT NULL,
  `Qualification` varchar(100) DEFAULT NULL,
  `Specialization` varchar(100) DEFAULT NULL,
  `Phone_Number` int(11) DEFAULT NULL,
  `Email` varchar(100) DEFAULT NULL,
  `Joining_Date` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `teacher`
--

INSERT INTO `teacher` (`Teacher_ID`, `Full_Name`, `Qualification`, `Specialization`, `Phone_Number`, `Email`, `Joining_Date`) VALUES
(201, 'Mr. Kamal Hossain', 'MSc', 'Mathematics', 1711111111, 'kamal@gmail.com', '2020-01-10'),
(202, 'Ms. Farzana Begum', 'MSc', 'English', 1811111111, 'farzana@gmail.com', '2019-03-15'),
(203, 'Mr. Hasan Ali', 'BSc', 'Physics', 1911111111, 'hasan@gmail.com', '2021-06-20'),
(204, 'Ms. Nusrat Islam', 'MSc', 'Chemistry', 1611111111, 'nusrat@gmail.com', '2018-08-12'),
(205, 'Mr. Rahman Khan', 'BSc', 'Biology', 1511111111, 'rahman@gmail.com', '2022-02-05');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `attendance_record`
--
ALTER TABLE `attendance_record`
  ADD PRIMARY KEY (`Attendance_ID`),
  ADD KEY `Student_ID` (`Student_ID`),
  ADD KEY `Class_ID` (`Class_ID`);

--
-- Indexes for table `class`
--
ALTER TABLE `class`
  ADD PRIMARY KEY (`Class_ID`);

--
-- Indexes for table `examination`
--
ALTER TABLE `examination`
  ADD PRIMARY KEY (`Exam_ID`),
  ADD KEY `Class_ID` (`Class_ID`);

--
-- Indexes for table `exam_log`
--
ALTER TABLE `exam_log`
  ADD PRIMARY KEY (`Log_ID`);

--
-- Indexes for table `fee_payment`
--
ALTER TABLE `fee_payment`
  ADD PRIMARY KEY (`Payment_ID`),
  ADD KEY `Student_ID` (`Student_ID`);

--
-- Indexes for table `guardian`
--
ALTER TABLE `guardian`
  ADD PRIMARY KEY (`Student_ID`);

--
-- Indexes for table `result`
--
ALTER TABLE `result`
  ADD PRIMARY KEY (`Result_ID`),
  ADD KEY `Student_ID` (`Student_ID`),
  ADD KEY `Exam_ID` (`Exam_ID`),
  ADD KEY `Subject_ID` (`Subject_ID`);

--
-- Indexes for table `student`
--
ALTER TABLE `student`
  ADD PRIMARY KEY (`Student_ID`);

--
-- Indexes for table `subject`
--
ALTER TABLE `subject`
  ADD PRIMARY KEY (`Subject_ID`);

--
-- Indexes for table `subject_assignment`
--
ALTER TABLE `subject_assignment`
  ADD PRIMARY KEY (`Assignment_ID`),
  ADD KEY `Class_ID` (`Class_ID`),
  ADD KEY `Subject_ID` (`Subject_ID`),
  ADD KEY `Teacher_ID` (`Teacher_ID`);

--
-- Indexes for table `teacher`
--
ALTER TABLE `teacher`
  ADD PRIMARY KEY (`Teacher_ID`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `exam_log`
--
ALTER TABLE `exam_log`
  MODIFY `Log_ID` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `attendance_record`
--
ALTER TABLE `attendance_record`
  ADD CONSTRAINT `attendance_record_ibfk_1` FOREIGN KEY (`Student_ID`) REFERENCES `student` (`Student_ID`),
  ADD CONSTRAINT `attendance_record_ibfk_2` FOREIGN KEY (`Class_ID`) REFERENCES `class` (`Class_ID`);

--
-- Constraints for table `examination`
--
ALTER TABLE `examination`
  ADD CONSTRAINT `examination_ibfk_1` FOREIGN KEY (`Class_ID`) REFERENCES `class` (`Class_ID`);

--
-- Constraints for table `fee_payment`
--
ALTER TABLE `fee_payment`
  ADD CONSTRAINT `fee_payment_ibfk_1` FOREIGN KEY (`Student_ID`) REFERENCES `student` (`Student_ID`);

--
-- Constraints for table `guardian`
--
ALTER TABLE `guardian`
  ADD CONSTRAINT `guardian_ibfk_1` FOREIGN KEY (`Student_ID`) REFERENCES `student` (`Student_ID`);

--
-- Constraints for table `result`
--
ALTER TABLE `result`
  ADD CONSTRAINT `result_ibfk_1` FOREIGN KEY (`Student_ID`) REFERENCES `student` (`Student_ID`),
  ADD CONSTRAINT `result_ibfk_2` FOREIGN KEY (`Exam_ID`) REFERENCES `examination` (`Exam_ID`),
  ADD CONSTRAINT `result_ibfk_3` FOREIGN KEY (`Subject_ID`) REFERENCES `subject` (`Subject_ID`);

--
-- Constraints for table `subject_assignment`
--
ALTER TABLE `subject_assignment`
  ADD CONSTRAINT `subject_assignment_ibfk_1` FOREIGN KEY (`Class_ID`) REFERENCES `class` (`Class_ID`),
  ADD CONSTRAINT `subject_assignment_ibfk_2` FOREIGN KEY (`Subject_ID`) REFERENCES `subject` (`Subject_ID`),
  ADD CONSTRAINT `subject_assignment_ibfk_3` FOREIGN KEY (`Teacher_ID`) REFERENCES `teacher` (`Teacher_ID`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
