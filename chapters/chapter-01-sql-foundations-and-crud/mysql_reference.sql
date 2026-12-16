-- Chapter 1: MySQL 8+ Specific Syntax Reference

-- 1.1 Environment & Session Commands
CREATE DATABASE IF NOT EXISTS CompanyDB;
USE CompanyDB;
SELECT DATABASE() AS Active_Database;
SHOW TABLES;

CREATE TABLE IF NOT EXISTS Employees (
    EmployeeID   INT PRIMARY KEY,
    EmployeeName VARCHAR(60),
    DepartmentID INT,
    ManagerID    INT,
    City         VARCHAR(30),
    Salary       DECIMAL(10, 2),
    Bonus        DECIMAL(8, 2),
    JoinDate     DATE
);

DESCRIBE Employees;

-- 1.8 Empty Structure + Indexes Clone (MySQL syntax)
CREATE TABLE IF NOT EXISTS Employees_Empty LIKE Employees;

-- 1.9 MySQL-Specific Column Position & Type Changes
ALTER TABLE Employees ADD COLUMN Phone VARCHAR(15) AFTER EmployeeName;
ALTER TABLE Employees MODIFY COLUMN EmployeeName VARCHAR(100);
ALTER TABLE Employees CHANGE COLUMN Phone ContactNumber VARCHAR(20);
ALTER TABLE Employees DROP COLUMN ContactNumber;

-- 1.12 TRUNCATE TABLE (resets table data & AUTO_INCREMENT without row-by-row DELETE log)
CREATE TABLE IF NOT EXISTS Temp_Log (Id INT AUTO_INCREMENT PRIMARY KEY, Note VARCHAR(40));
INSERT INTO Temp_Log (Note) VALUES ('row 1'), ('row 2');
TRUNCATE TABLE Temp_Log;

-- 1.15 MySQL NULL-Safe Equality Operator (<=>)
SELECT EmployeeName, Bonus FROM Employees WHERE Bonus <=> NULL;
