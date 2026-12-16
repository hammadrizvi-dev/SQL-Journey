-- Chapter 3: Set Operations, Subqueries (Scalar, Derived, Correlated, EXISTS), CTEs & Recursive Trees

-- 3.14 & 3.15 Vertical Row Stacking with UNION ALL
SELECT
    Employees.EmployeeName AS PersonName,
    'Full-Time'            AS RoleType,
    Employees.Salary       AS Compensation
FROM Employees
UNION ALL
SELECT
    Contractors.FullName,
    'Contractor'           AS RoleType,
    Contractors.Fee
FROM Contractors
ORDER BY PersonName ASC;

-- 3.16 INTERSECT (Departments with both Employees and Projects: 10, 20)
SELECT Employees.DepartmentID FROM Employees WHERE Employees.DepartmentID IS NOT NULL
INTERSECT
SELECT Projects.DepartmentID FROM Projects;

-- 3.16 EXCEPT (Departments with Projects but NO Employees: 30)
SELECT Projects.DepartmentID FROM Projects
EXCEPT
SELECT Employees.DepartmentID FROM Employees WHERE Employees.DepartmentID IS NOT NULL;

-- Portable Join Equivalent for EXCEPT
SELECT DISTINCT Projects.DepartmentID
FROM Projects
LEFT JOIN Employees ON Projects.DepartmentID = Employees.DepartmentID
WHERE Employees.EmployeeID IS NULL;

-- 3.17 Scalar Subquery (Employees earning above company average 72,500)
SELECT Employees.EmployeeName, Employees.Salary
FROM Employees
WHERE Employees.Salary > (
    SELECT AVG(Employees.Salary) FROM Employees
)
ORDER BY Employees.EmployeeID;

-- 3.18 Multi-Row IN & > MIN / > MAX equivalents (ANY / ALL shown in mysql_reference.sql)
SELECT Employees.EmployeeName
FROM Employees
WHERE Employees.DepartmentID IN (
    SELECT Departments.DepartmentID FROM Departments WHERE Departments.Location = 'Delhi'
)
ORDER BY Employees.EmployeeID;

-- Equivalent of > ANY (Dept 10 salaries): greater than MIN(Dept 10 salary)
SELECT Employees.EmployeeName, Employees.Salary
FROM Employees
WHERE Employees.Salary > (
    SELECT MIN(Employees.Salary) FROM Employees WHERE Employees.DepartmentID = 10
);

-- 3.19 Derived Table (Subquery inside FROM with mandatory alias)
SELECT
    DepartmentAverages.DepartmentID,
    ROUND(DepartmentAverages.AverageSalary, 0) AS DepartmentAverage
FROM (
    SELECT Employees.DepartmentID, AVG(Employees.Salary) AS AverageSalary
    FROM Employees
    WHERE Employees.DepartmentID IS NOT NULL
    GROUP BY Employees.DepartmentID
) AS DepartmentAverages
WHERE DepartmentAverages.AverageSalary > 70000;

-- 3.20 Correlated Subquery (Employees earning above their OWN department average)
SELECT
    OuterEmployees.EmployeeName,
    OuterEmployees.DepartmentID,
    OuterEmployees.Salary
FROM Employees AS OuterEmployees
WHERE OuterEmployees.Salary > (
    SELECT AVG(InnerEmployees.Salary)
    FROM Employees AS InnerEmployees
    WHERE InnerEmployees.DepartmentID = OuterEmployees.DepartmentID
);

-- 3.21 NOT EXISTS (NULL-safe short-circuit semi-join: Empty Departments)
SELECT Departments.DepartmentID, Departments.DepartmentName
FROM Departments
WHERE NOT EXISTS (
    SELECT 1
    FROM Employees
    WHERE Employees.DepartmentID = Departments.DepartmentID
);

-- 3.22 Chained CTEs (Departments exceeding overall company average)
WITH
DepartmentStatistics AS (
    SELECT Employees.DepartmentID, AVG(Employees.Salary) AS DepartmentAverage
    FROM Employees
    WHERE Employees.DepartmentID IS NOT NULL
    GROUP BY Employees.DepartmentID
),
CompanyOverallAverage AS (
    SELECT AVG(Employees.Salary) AS OverallAverage
    FROM Employees
)
SELECT
    Departments.DepartmentName,
    ROUND(DepartmentStatistics.DepartmentAverage, 0) AS DepartmentAverage
FROM DepartmentStatistics
INNER JOIN Departments ON DepartmentStatistics.DepartmentID = Departments.DepartmentID
CROSS JOIN CompanyOverallAverage
WHERE DepartmentStatistics.DepartmentAverage > CompanyOverallAverage.OverallAverage;

-- 3.24 Recursive CTE: Generate number sequence 1 to 5
WITH RECURSIVE NumberSequence AS (
    SELECT 1 AS CurrentNumber
    UNION ALL
    SELECT PreviousRows.CurrentNumber + 1
    FROM NumberSequence AS PreviousRows
    WHERE PreviousRows.CurrentNumber < 5
)
SELECT NumberSequence.CurrentNumber FROM NumberSequence;

-- 3.25 Recursive CTE: Org-Chart Hierarchy Tree
WITH RECURSIVE OrganizationChart AS (
    SELECT
        Employees.EmployeeID,
        Employees.EmployeeName,
        Employees.ManagerID,
        1 AS HierarchyLevel
    FROM Employees
    WHERE Employees.ManagerID IS NULL

    UNION ALL

    SELECT
        ChildEmployees.EmployeeID,
        ChildEmployees.EmployeeName,
        ChildEmployees.ManagerID,
        ParentChart.HierarchyLevel + 1
    FROM Employees AS ChildEmployees
    INNER JOIN OrganizationChart AS ParentChart
        ON ChildEmployees.ManagerID = ParentChart.EmployeeID
)
SELECT
    OrganizationChart.EmployeeID,
    OrganizationChart.EmployeeName,
    OrganizationChart.ManagerID,
    OrganizationChart.HierarchyLevel
FROM OrganizationChart
ORDER BY OrganizationChart.HierarchyLevel, OrganizationChart.EmployeeID;
