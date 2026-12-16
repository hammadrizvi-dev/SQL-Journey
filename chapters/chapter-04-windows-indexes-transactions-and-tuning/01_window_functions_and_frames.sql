-- Chapter 4: Window Functions, Ranking, LAG/LEAD, Frames, Running Totals & Moving Averages

DROP TABLE IF EXISTS Employees_Win;
DROP TABLE IF EXISTS Monthly_Sales;
DROP TABLE IF EXISTS DailyRevenue;

CREATE TABLE Employees_Win (
    EmployeeID   INT PRIMARY KEY,
    EmployeeName VARCHAR(60) NOT NULL,
    DepartmentID INT,
    Salary       INT NOT NULL,
    WorkEmail    VARCHAR(120)
);

INSERT INTO Employees_Win VALUES
    (101, 'Hammad', 10, 90000, 'hammad@company.com'),
    (102, 'Rahul',  10, 70000, 'rahul@company.com'),
    (103, 'Priya',  20, 60000, 'priya@company.com'),
    (104, 'Aman',   20, 40000, 'aman@company.com');

-- 4.1 GROUP BY (collapses to 2 rows) vs Window OVER() (keeps all 4 rows)
SELECT DepartmentID, ROUND(AVG(Salary), 2) AS Department_Average
FROM Employees_Win
GROUP BY DepartmentID
ORDER BY DepartmentID;

SELECT
    EmployeeName,
    DepartmentID,
    Salary,
    ROUND(AVG(Salary) OVER(PARTITION BY DepartmentID), 2) AS Department_Average
FROM Employees_Win
ORDER BY EmployeeID;

-- 4.2 Empty OVER() vs PARTITION BY in one SELECT
SELECT
    EmployeeName,
    DepartmentID,
    Salary,
    ROUND(AVG(Salary) OVER(), 2)                                          AS Company_Average,
    ROUND(AVG(Salary) OVER(PARTITION BY DepartmentID), 2)                 AS Department_Average,
    ROUND(Salary - AVG(Salary) OVER(PARTITION BY DepartmentID), 2)        AS Difference_From_Department
FROM Employees_Win
ORDER BY EmployeeID;

-- 4.3 Ranking tie-handling (ROW_NUMBER, RANK, DENSE_RANK, NTILE)
DROP TABLE IF EXISTS Tie_Sample;
CREATE TABLE Tie_Sample (EmployeeName VARCHAR(40), DepartmentID INT, Salary INT);
INSERT INTO Tie_Sample VALUES
    ('Hammad', 10, 95000),
    ('Rahul',  10, 80000),
    ('Sneha',  10, 80000),
    ('Priya',  20, 65000);

SELECT
    EmployeeName,
    Salary,
    ROW_NUMBER() OVER(ORDER BY Salary DESC) AS RowNum,
    RANK()       OVER(ORDER BY Salary DESC) AS RankWithGap,
    DENSE_RANK() OVER(ORDER BY Salary DESC) AS DenseRankNoGap,
    NTILE(2)     OVER(ORDER BY Salary DESC) AS HalfBucket
FROM Tie_Sample
ORDER BY Salary DESC, EmployeeName;

-- Top 2 highest-paid salary tiers per department (CTE + DENSE_RANK)
WITH Ranked_Employees AS (
    SELECT
        EmployeeName,
        DepartmentID,
        Salary,
        DENSE_RANK() OVER(PARTITION BY DepartmentID ORDER BY Salary DESC) AS SalaryRank
    FROM Tie_Sample
)
SELECT EmployeeName, DepartmentID, Salary, SalaryRank
FROM Ranked_Employees
WHERE SalaryRank <= 2
ORDER BY DepartmentID, SalaryRank, EmployeeName;

-- 4.4 Value Windows I: LAG() & LEAD()
CREATE TABLE Monthly_Sales (MonthOrder INT PRIMARY KEY, SalesMonth VARCHAR(20), Revenue INT);
INSERT INTO Monthly_Sales VALUES (1, 'January', 100), (2, 'February', 140), (3, 'March', 125);

SELECT
    SalesMonth,
    Revenue,
    LAG(Revenue, 1, 0) OVER(ORDER BY MonthOrder)            AS Previous_Month,
    LEAD(Revenue, 1)   OVER(ORDER BY MonthOrder)            AS Next_Month,
    Revenue - LAG(Revenue) OVER(ORDER BY MonthOrder)        AS Month_Difference
FROM Monthly_Sales
ORDER BY MonthOrder;

-- 4.5 Value Windows II: FIRST_VALUE() & LAST_VALUE() Frame Fix
DROP TABLE IF EXISTS Frame_Sample;
CREATE TABLE Frame_Sample (EmployeeName VARCHAR(40), Salary INT);
INSERT INTO Frame_Sample VALUES ('Hammad', 95000), ('Priya', 80000), ('Aman', 50000);

SELECT
    EmployeeName,
    Salary,
    FIRST_VALUE(EmployeeName) OVER(ORDER BY Salary DESC) AS Highest_Earner,
    LAST_VALUE(EmployeeName)  OVER(ORDER BY Salary DESC) AS Default_Frame_Bug,
    LAST_VALUE(EmployeeName)  OVER(
        ORDER BY Salary DESC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS Lowest_Earner_Fixed
FROM Frame_Sample
ORDER BY Salary DESC;

-- 4.6 Running Totals & 3-Day Moving Average
CREATE TABLE DailyRevenue (OrderDate DATE PRIMARY KEY, DailySales INT);
INSERT INTO DailyRevenue VALUES
    ('2026-12-01', 100),
    ('2026-12-02', 200),
    ('2026-12-03', 300),
    ('2026-12-04', 400);

SELECT
    OrderDate,
    DailySales,
    SUM(DailySales) OVER(
        ORDER BY OrderDate
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS Running_Total,
    ROUND(AVG(DailySales) OVER(
        ORDER BY OrderDate
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2) AS Moving_Average_3_Days
FROM DailyRevenue
ORDER BY OrderDate;
