-- Chapter 3: MySQL 8+ Specific Syntax Reference

-- 3.6 MySQL does not support FULL OUTER JOIN natively; emulate via UNION
SELECT Employees.EmployeeID, Employees.EmployeeName, Departments.DepartmentName
FROM Employees
LEFT JOIN Departments ON Employees.DepartmentID = Departments.DepartmentID
UNION
SELECT Employees.EmployeeID, Employees.EmployeeName, Departments.DepartmentName
FROM Employees
RIGHT JOIN Departments ON Employees.DepartmentID = Departments.DepartmentID;

-- 3.16 Older MySQL (< 8.0.31) lacked INTERSECT and EXCEPT (supported in MySQL 8.0.31+)
-- Portable INTERSECT equivalent:
SELECT DISTINCT Projects.DepartmentID
FROM Projects
INNER JOIN Employees ON Projects.DepartmentID = Employees.DepartmentID;

-- 3.18 Multi-row ANY and ALL comparison operators (supported in MySQL & PostgreSQL)
SELECT Employees.EmployeeName, Employees.Salary
FROM Employees
WHERE Employees.Salary > ANY (
    SELECT Employees.Salary FROM Employees WHERE Employees.DepartmentID = 10
);

SELECT Employees.EmployeeName, Employees.Salary
FROM Employees
WHERE Employees.Salary > ALL (
    SELECT Employees.Salary FROM Employees WHERE Employees.DepartmentID = 10
);

-- 3.24 MySQL recursion depth limit configuration
-- SET SESSION cte_max_recursion_depth = 1000;
