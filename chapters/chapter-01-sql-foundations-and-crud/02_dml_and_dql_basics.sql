-- Chapter 1: DML (INSERT, UPDATE, DELETE) and DQL Basics (SELECT, DISTINCT, Aliases, NULL Math)

-- 1.10 DML Part I: All 4 INSERT patterns
-- Setup fresh staging table for clear demonstration
DROP TABLE IF EXISTS Staff_Practice;
CREATE TABLE Staff_Practice (
    EmployeeID   INT PRIMARY KEY,
    EmployeeName VARCHAR(60),
    DepartmentID INT,
    ManagerID    INT,
    City         VARCHAR(30),
    Salary       DECIMAL(10, 2),
    Bonus        DECIMAL(8, 2),
    JoinDate     DATE
);

-- Pattern 1: Named columns (omitted columns become NULL or DEFAULT)
INSERT INTO Staff_Practice (EmployeeID, EmployeeName, DepartmentID, City, Salary, JoinDate)
VALUES (101, 'Hammad Rizvi', 10, 'Delhi', 95000.00, '2023-04-10');

-- Pattern 2: Bulk multi-row insert in one statement
INSERT INTO Staff_Practice (EmployeeID, EmployeeName, DepartmentID, ManagerID, City, Salary, Bonus, JoinDate)
VALUES
    (102, 'Priya Sharma', 20, 101,  'Mumbai', 65000.00, NULL,    '2024-08-15'),
    (103, 'Rahul Verma',  10, 101,  'Pune',   80000.00, 5000.00, '2025-01-20'),
    (104, 'Aman Khan',    NULL, 102,'Delhi',  50000.00, NULL,    '2026-02-01');

-- Pattern 3: Positional insert (values match every column in order)
INSERT INTO Staff_Practice
VALUES (105, 'Sneha Patel', 30, 101, 'Delhi', 75000.00, 4000.00, '2025-11-05');

-- Pattern 4: INSERT INTO ... SELECT (copy filtered subset into another table)
DROP TABLE IF EXISTS Engineering_Archive;
CREATE TABLE Engineering_Archive (
    EmployeeID   INT PRIMARY KEY,
    EmployeeName VARCHAR(60),
    Salary       DECIMAL(10, 2)
);

INSERT INTO Engineering_Archive (EmployeeID, EmployeeName, Salary)
SELECT EmployeeID, EmployeeName, Salary
FROM Staff_Practice
WHERE DepartmentID = 10;

SELECT EmployeeID, EmployeeName, Salary FROM Engineering_Archive ORDER BY EmployeeID;

-- 1.11 DML Part II: Safe UPDATE and DELETE workflow
-- Step 1: Preview target rows before modifying
SELECT EmployeeID, EmployeeName, City, Salary FROM Staff_Practice WHERE EmployeeID = 101;

-- Step 2: Update multiple columns
UPDATE Staff_Practice
SET Salary = ROUND(Salary * 1.10, 2), City = 'Noida'
WHERE EmployeeID = 101;

SELECT EmployeeID, EmployeeName, City, Salary FROM Staff_Practice WHERE EmployeeID = 101;

-- Step 3: Delete a specific row
DELETE FROM Staff_Practice WHERE EmployeeID = 105;
SELECT COUNT(*) AS Rows_After_Delete FROM Staff_Practice;

-- 1.13 DQL Part I: Column Projection & DISTINCT
SELECT EmployeeName, DepartmentID, City
FROM Staff_Practice
ORDER BY EmployeeID;

SELECT DISTINCT City
FROM Staff_Practice
ORDER BY City;

SELECT DISTINCT DepartmentID, City
FROM Staff_Practice
ORDER BY DepartmentID, City;

-- 1.14 DQL Part II: Expressions, Aliases & NULL Arithmetic
SELECT
    EmployeeName                 AS Employee_Name,
    Salary                       AS Monthly_Pay,
    Salary * 12                  AS "Annual Salary",
    Salary + Bonus               AS Raw_Total_With_Null,
    Salary + COALESCE(Bonus, 0)  AS Safe_Total_Compensation
FROM Staff_Practice
ORDER BY EmployeeID;

-- Tableless expression evaluation
SELECT 100 * 15 AS Calculated_Result, CURRENT_DATE AS Today_Date;
