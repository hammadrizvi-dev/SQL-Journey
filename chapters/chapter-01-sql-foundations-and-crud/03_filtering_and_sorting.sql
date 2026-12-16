-- Chapter 1: Filtering (WHERE, Precedence, IN, BETWEEN, LIKE, IS NULL) & Sorting/Pagination

-- 1.15 WHERE Filtering & Three-Valued Logic
SELECT EmployeeName, Salary, DepartmentID
FROM Staff_Practice
WHERE DepartmentID <> 20 AND Salary >= 75000
ORDER BY EmployeeID;

-- Compare standard '=' vs NULL-safe 'IS' when checking Bonus
SELECT EmployeeName, Bonus
FROM Staff_Practice
WHERE Bonus IS NULL
ORDER BY EmployeeID;

-- 1.16 Operator Precedence: Why Brackets Matter
-- Goal: Employees in Dept 10 located in Noida OR Delhi
-- Wrong without brackets: (Dept 10 AND Noida) OR (anyone in Delhi, even Aman with Dept NULL!)
SELECT EmployeeName, DepartmentID, City
FROM Staff_Practice
WHERE DepartmentID = 10 AND City = 'Noida' OR City = 'Delhi'
ORDER BY EmployeeID;

-- Correct with brackets: Dept 10 AND (Noida OR Delhi)
SELECT EmployeeName, DepartmentID, City
FROM Staff_Practice
WHERE DepartmentID = 10 AND (City = 'Noida' OR City = 'Delhi')
ORDER BY EmployeeID;

-- 1.17 Special Filters I: IN, NOT IN (NULL Trap), and BETWEEN
SELECT EmployeeName, City, Salary
FROM Staff_Practice
WHERE City IN ('Delhi', 'Mumbai', 'Pune', 'Noida')
  AND Salary BETWEEN 50000 AND 90000
ORDER BY EmployeeID;

-- NOT IN returns 0 rows if the list or subquery contains NULL
SELECT EmployeeName
FROM Staff_Practice
WHERE DepartmentID NOT IN (10, NULL);

-- Safe alternative: filter out NULL first
SELECT EmployeeName, DepartmentID
FROM Staff_Practice
WHERE DepartmentID IS NOT NULL AND DepartmentID NOT IN (10);

-- 1.18 Special Filters II: LIKE Wildcards & ESCAPE
SELECT EmployeeName
FROM Staff_Practice
WHERE EmployeeName LIKE 'H%';

SELECT EmployeeName
FROM Staff_Practice
WHERE EmployeeName LIKE '_a%';

SELECT 'Aman' AS Sample_Name
WHERE 'Aman' LIKE '____';

SELECT '10% Discount' LIKE '10!%' ESCAPE '!' AS Literal_Percent_Prefix_Check,
       '10% Discount' LIKE '10!%%' ESCAPE '!' AS Literal_Percent_Full_Match;

-- 1.19 Multi-Column Sorting, Pagination, and 2nd Highest Distinct Salary
SELECT EmployeeID, EmployeeName, DepartmentID, Salary
FROM Staff_Practice
ORDER BY DepartmentID ASC, Salary DESC, EmployeeID ASC;

-- Page 2 (Skip first 2 rows, take next 2 rows)
SELECT EmployeeID, EmployeeName, DepartmentID, Salary
FROM Staff_Practice
ORDER BY DepartmentID ASC, Salary DESC, EmployeeID ASC
LIMIT 2 OFFSET 2;

-- 2nd Highest Distinct Salary
SELECT DISTINCT Salary
FROM Staff_Practice
WHERE Salary IS NOT NULL
ORDER BY Salary DESC
LIMIT 1 OFFSET 1;
