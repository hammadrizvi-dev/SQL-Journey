-- Chapter 3: All 6 Join Types, Fan-Out Fix, Anti-Join, USING, SELF JOIN, Non-Equi & ON vs WHERE Trap

-- 3.4 INNER JOIN: Only matching rows (3 rows; Aman and Marketing dropped)
SELECT
    Employees.EmployeeID,
    Employees.EmployeeName,
    Departments.DepartmentName,
    Departments.Location
FROM Employees
INNER JOIN Departments
    ON Employees.DepartmentID = Departments.DepartmentID
ORDER BY Employees.EmployeeID;

-- 3.5 LEFT JOIN: Keeps all 4 Employees; Aman gets 'Unassigned' via COALESCE
SELECT
    Employees.EmployeeID,
    Employees.EmployeeName,
    COALESCE(Departments.DepartmentName, 'Unassigned') AS DepartmentStatus
FROM Employees
LEFT JOIN Departments
    ON Employees.DepartmentID = Departments.DepartmentID
ORDER BY Employees.EmployeeID;

-- 3.6 RIGHT JOIN: Keeps all Departments (Marketing gets 'No Employee Yet')
SELECT
    COALESCE(Employees.EmployeeName, 'No Employee Yet') AS EmployeeStatus,
    Departments.DepartmentName
FROM Employees
RIGHT JOIN Departments
    ON Employees.DepartmentID = Departments.DepartmentID
ORDER BY Departments.DepartmentID, Employees.EmployeeID;

-- 3.6 FULL OUTER JOIN (Native SQLite 3.39+ / Postgres)
SELECT
    Employees.EmployeeName,
    Departments.DepartmentName
FROM Employees
FULL OUTER JOIN Departments
    ON Employees.DepartmentID = Departments.DepartmentID
ORDER BY Employees.EmployeeID, Departments.DepartmentID;

-- 3.6 Portable FULL OUTER Emulation using LEFT JOIN UNION RIGHT JOIN (for MySQL)
SELECT Employees.EmployeeID, Employees.EmployeeName, Departments.DepartmentName
FROM Employees
LEFT JOIN Departments ON Employees.DepartmentID = Departments.DepartmentID
UNION
SELECT Employees.EmployeeID, Employees.EmployeeName, Departments.DepartmentName
FROM Employees
RIGHT JOIN Departments ON Employees.DepartmentID = Departments.DepartmentID;

-- 3.7 CROSS JOIN (4 Employees x 3 Departments = 12 rows)
SELECT Employees.EmployeeName, Departments.DepartmentName
FROM Employees
CROSS JOIN Departments
ORDER BY Employees.EmployeeID, Departments.DepartmentID;

-- 3.7 Fan-Out Join Bug vs CTE Fix
-- Bug: Dept 10 (IT) Budget=500000 appears twice -> inflated SUM = 1000000
SELECT SUM(Departments.Budget) AS Inflated_Budget_Bug
FROM Departments
INNER JOIN Employees ON Departments.DepartmentID = Employees.DepartmentID
WHERE Departments.DepartmentID = 10;

-- Fix: Aggregate N-side first in a CTE, then join 1:1
WITH DepartmentHeadcount AS (
    SELECT Employees.DepartmentID, COUNT(*) AS StaffCount
    FROM Employees
    WHERE Employees.DepartmentID IS NOT NULL
    GROUP BY Employees.DepartmentID
)
SELECT
    Departments.DepartmentID,
    Departments.DepartmentName,
    Departments.Budget,
    COALESCE(DepartmentHeadcount.StaffCount, 0) AS StaffCount
FROM Departments
LEFT JOIN DepartmentHeadcount
    ON Departments.DepartmentID = DepartmentHeadcount.DepartmentID
ORDER BY Departments.DepartmentID;

-- 3.8 Anti-Join: Empty Departments with 0 Employees (Marketing)
SELECT
    Departments.DepartmentID,
    Departments.DepartmentName,
    Departments.Location
FROM Departments
LEFT JOIN Employees
    ON Departments.DepartmentID = Employees.DepartmentID
WHERE Employees.EmployeeID IS NULL;

-- 3.9 USING shortcut (clean single DepartmentID column)
SELECT DepartmentID, Employees.EmployeeName, Departments.DepartmentName
FROM Employees
INNER JOIN Departments USING (DepartmentID)
ORDER BY Employees.EmployeeID;

-- 3.10 SELF JOIN I: Employee -> Manager hierarchy (LEFT JOIN keeps top boss Hammad)
SELECT
    EmployeeCopy.EmployeeName                       AS EmployeeName,
    COALESCE(ManagerCopy.EmployeeName, 'Top Head')  AS ManagerName
FROM Employees AS EmployeeCopy
LEFT JOIN Employees AS ManagerCopy
    ON EmployeeCopy.ManagerID = ManagerCopy.EmployeeID
ORDER BY EmployeeCopy.EmployeeID;

-- 3.11 SELF JOIN II: Employees earning more than their manager + unique teammate pairs (<)
SELECT
    EmployeeCopy.EmployeeName AS EmployeeName,
    EmployeeCopy.Salary       AS EmployeeSalary,
    ManagerCopy.EmployeeName  AS ManagerName,
    ManagerCopy.Salary        AS ManagerSalary
FROM Employees AS EmployeeCopy
INNER JOIN Employees AS ManagerCopy
    ON EmployeeCopy.ManagerID = ManagerCopy.EmployeeID
WHERE EmployeeCopy.Salary > ManagerCopy.Salary;

SELECT
    FirstEmployee.EmployeeName  AS FirstTeammate,
    SecondEmployee.EmployeeName AS SecondTeammate,
    FirstEmployee.DepartmentID
FROM Employees AS FirstEmployee
INNER JOIN Employees AS SecondEmployee
    ON  FirstEmployee.DepartmentID = SecondEmployee.DepartmentID
    AND FirstEmployee.EmployeeID < SecondEmployee.EmployeeID;

-- 3.12 Multi-Table 3-Way LEFT JOIN Chain + Non-Equi Range Join
SELECT
    Employees.EmployeeName,
    Departments.DepartmentName,
    Projects.ProjectName
FROM Employees
LEFT JOIN Departments ON Employees.DepartmentID = Departments.DepartmentID
LEFT JOIN Projects    ON Departments.DepartmentID = Projects.DepartmentID
ORDER BY Employees.EmployeeID;

SELECT
    Employees.EmployeeName,
    Employees.Salary,
    SalaryGrades.Grade
FROM Employees
INNER JOIN SalaryGrades
    ON Employees.Salary BETWEEN SalaryGrades.MinimumSalary AND SalaryGrades.MaximumSalary
ORDER BY Employees.EmployeeID;

-- 3.13 Critical Trap: Filter in WHERE vs Filter in ON inside a LEFT JOIN
-- WHERE filter runs AFTER join and drops Priya and Aman (silently acts like INNER JOIN)
SELECT Employees.EmployeeName, Departments.DepartmentName
FROM Employees
LEFT JOIN Departments ON Employees.DepartmentID = Departments.DepartmentID
WHERE Departments.Location = 'Delhi'
ORDER BY Employees.EmployeeID;

-- ON condition keeps all 4 Employees and shows NULL for non-Delhi matches
SELECT Employees.EmployeeName, Departments.DepartmentName
FROM Employees
LEFT JOIN Departments
    ON  Employees.DepartmentID = Departments.DepartmentID
    AND Departments.Location = 'Delhi'
ORDER BY Employees.EmployeeID;
