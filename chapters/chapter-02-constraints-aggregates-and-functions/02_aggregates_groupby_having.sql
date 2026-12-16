-- Chapter 2: Aggregates, GROUP BY, Rollup Summary, HAVING vs WHERE & Execution Order

DROP TABLE IF EXISTS Staff_Analytics;
CREATE TABLE Staff_Analytics (
    EmployeeID   INT PRIMARY KEY,
    EmployeeName VARCHAR(60) NOT NULL,
    Department   VARCHAR(30),
    City         VARCHAR(30),
    Salary       DECIMAL(10, 2),
    Bonus        DECIMAL(8, 2),
    JoinDate     DATE
);

INSERT INTO Staff_Analytics VALUES
    (101, 'Hammad Rizvi', 'Engineering', 'Delhi',  95000.00, 10000.00, '2023-04-10'),
    (102, 'Priya Sharma', 'HR',          'Mumbai', 65000.00, NULL,     '2024-08-15'),
    (103, 'Rahul Verma',  'Engineering', 'Pune',   80000.00, 5000.00,  '2025-01-20'),
    (104, 'Aman Khan',    NULL,          'Delhi',  50000.00, NULL,     '2026-02-01'),
    (105, 'Sneha Patel',  'Engineering', 'Delhi',  90000.00, 6000.00,  '2024-03-11'),
    (106, 'Neha Gupta',   'HR',          NULL,     70000.00, NULL,     '2025-06-22');

-- 2.6 COUNT(*), COUNT(col), COUNT(DISTINCT col)
SELECT
    COUNT(*)                   AS Total_Rows,
    COUNT(Department)          AS Assigned_Staff,
    COUNT(DISTINCT Department) AS Unique_Departments
FROM Staff_Analytics;

-- 2.7 SUM, AVG (ignores NULLs vs COALESCE 0), MIN, MAX, GROUP_CONCAT
SELECT
    SUM(Bonus)                           AS Total_Bonus,
    ROUND(AVG(Bonus), 2)                 AS Average_Among_Recipients,
    ROUND(AVG(COALESCE(Bonus, 0)), 2)    AS Average_Across_All_Staff,
    MIN(JoinDate)                        AS First_Hire_Date,
    MAX(Salary)                          AS Top_Salary,
    GROUP_CONCAT(EmployeeName, ', ')     AS All_Staff_Names
FROM Staff_Analytics;

-- 2.8 Single-Column GROUP BY (Note NULL forms its own bucket)
SELECT
    COALESCE(Department, 'Unassigned') AS Department_Bucket,
    COUNT(*)                           AS Staff_Count,
    SUM(Salary)                        AS Total_Pay
FROM Staff_Analytics
GROUP BY Department
ORDER BY Total_Pay DESC;

-- 2.9 Multi-Column GROUP BY + Grand Total Summary (ROLLUP equivalent)
SELECT
    COALESCE(City, 'Unknown')       AS City_Bucket,
    COALESCE(Department, 'None')    AS Department_Bucket,
    COUNT(*)                        AS Staff_Count,
    SUM(Salary)                     AS Payroll
FROM Staff_Analytics
GROUP BY City, Department
ORDER BY City_Bucket, Department_Bucket;

-- Rollup-style summary (Department totals + ALL DEPARTMENTS grand total)
SELECT COALESCE(Department, 'Unassigned') AS Department_Label, SUM(Salary) AS Total_Pay
FROM Staff_Analytics
GROUP BY Department
UNION ALL
SELECT 'ALL DEPARTMENTS', SUM(Salary) FROM Staff_Analytics;

-- 2.10 & 2.11 Valid GROUP BY + HAVING vs WHERE
-- Invalid under ONLY_FULL_GROUP_BY: SELECT Department, EmployeeName, COUNT(*) FROM Staff_Analytics GROUP BY Department;
SELECT
    Department,
    COUNT(*)                AS Staff_Count,
    ROUND(AVG(Salary), 2)   AS Average_Salary
FROM Staff_Analytics
WHERE City IS NOT NULL AND Department IS NOT NULL
GROUP BY Department
HAVING COUNT(*) >= 2
ORDER BY Average_Salary DESC;
