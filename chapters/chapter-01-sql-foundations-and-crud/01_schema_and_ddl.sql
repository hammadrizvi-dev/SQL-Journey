-- Chapter 1: Schema, Data Types, SQL Subsets, and DDL (CREATE, CLONE, ALTER, DROP)
-- Runs cleanly in SQLite 3 (see mysql_reference.sql for MySQL-specific syntax)

PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS Engineering_Archive;
DROP TABLE IF EXISTS Employees_Backup;
DROP TABLE IF EXISTS Employees;
DROP TABLE IF EXISTS Demo_Subsets;
DROP TABLE IF EXISTS Precision_Check;

-- 1.5 SQL Command Subsets demo (DDL -> DML -> DQL)
CREATE TABLE Demo_Subsets (
    DemoID INT PRIMARY KEY,
    Label  TEXT
);

INSERT INTO Demo_Subsets (DemoID, Label) VALUES (1, 'DDL + DML + DQL');
SELECT DemoID, Label FROM Demo_Subsets;

-- 1.4 NULL vs 0 vs Empty String check
SELECT
    NULL IS NULL          AS Null_Is_Missing,
    0 IS NULL             AS Zero_Is_Not_Null,
    '' IS NULL            AS Empty_String_Is_Not_Null,
    COALESCE(NULL, 0) + 5 AS Safe_Addition,
    NULL + 5              AS Null_Propagates;

-- 1.6 Exact vs Floating-Point Arithmetic check
CREATE TABLE Precision_Check (
    ExactAmount   TEXT,
    FloatValA     REAL,
    FloatValB     REAL
);
INSERT INTO Precision_Check VALUES ('0.30', 0.1, 0.2);
SELECT
    ExactAmount                            AS Expected_Decimal,
    PRINTF('%.20f', FloatValA + FloatValB) AS Float_Sum_Expanded,
    ((FloatValA + FloatValB) = 0.3)        AS Float_Equals_0_Point_3
FROM Precision_Check;

-- 1.8 DDL Part I: Create main Employees table
CREATE TABLE Employees (
    EmployeeID   INT PRIMARY KEY,
    EmployeeName VARCHAR(60),
    DepartmentID INT,
    ManagerID    INT,
    City         VARCHAR(30),
    Salary       DECIMAL(10, 2),
    Bonus        DECIMAL(8, 2),
    JoinDate     DATE
);

-- Seed initial rows so cloning and ALTER queries work immediately
INSERT INTO Employees (EmployeeID, EmployeeName, DepartmentID, ManagerID, City, Salary, Bonus, JoinDate) VALUES
    (101, 'Hammad Rizvi', 10, NULL, 'Delhi',  95000.00, 10000.00, '2023-04-10'),
    (102, 'Priya Sharma', 20, 101,  'Mumbai', 65000.00, NULL,     '2024-08-15'),
    (103, 'Rahul Verma',  10, 101,  'Pune',   80000.00, 5000.00,  '2025-01-20'),
    (104, 'Aman Khan',    NULL, 102,'Delhi',  50000.00, NULL,     '2026-02-01');

-- 1.8 Clone structure + data into backup table
CREATE TABLE Employees_Backup AS
SELECT * FROM Employees;

SELECT COUNT(*) AS Backup_Row_Count FROM Employees_Backup;

-- 1.9 DDL Part II: ALTER TABLE (Add, Rename, Drop column, Rename table)
ALTER TABLE Employees ADD COLUMN Email VARCHAR(120);
ALTER TABLE Employees ADD COLUMN Phone VARCHAR(15);

ALTER TABLE Employees RENAME COLUMN Phone TO MobileNumber;
ALTER TABLE Employees DROP COLUMN Email;
ALTER TABLE Employees DROP COLUMN MobileNumber;

ALTER TABLE Employees RENAME TO Staff;
ALTER TABLE Staff RENAME TO Employees;

-- Inspect final table columns (degree = 8)
PRAGMA table_info(Employees);
