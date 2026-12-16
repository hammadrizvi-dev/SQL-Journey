-- Chapter 4: Normalization (1NF -> 2NF -> 3NF), EXPLAIN SARGable Tuning & Practical Interview Patterns

-- 4.19 & 4.20 Clean 3NF Normalized Tables (Students, Courses, Enrollments)
DROP TABLE IF EXISTS Enrollments_3NF;
DROP TABLE IF EXISTS Students_3NF;
DROP TABLE IF EXISTS Courses_3NF;

CREATE TABLE Students_3NF (
    StudentID   INT PRIMARY KEY,
    StudentName VARCHAR(60) NOT NULL
);

CREATE TABLE Courses_3NF (
    CourseID   VARCHAR(10) PRIMARY KEY,
    CourseName VARCHAR(60) NOT NULL,
    CourseFee  INT NOT NULL
);

CREATE TABLE Enrollments_3NF (
    StudentID INT NOT NULL,
    CourseID  VARCHAR(10) NOT NULL,
    Grade     CHAR(2),
    PRIMARY KEY (StudentID, CourseID),
    FOREIGN KEY (StudentID) REFERENCES Students_3NF(StudentID),
    FOREIGN KEY (CourseID)  REFERENCES Courses_3NF(CourseID)
);

INSERT INTO Students_3NF VALUES (1, 'Hammad'), (2, 'Priya');
INSERT INTO Courses_3NF  VALUES ('C1', 'SQL', 5000), ('C2', 'Python', 6000), ('C3', 'AI', 8000);
INSERT INTO Enrollments_3NF VALUES (1, 'C1', 'A'), (1, 'C2', 'A'), (2, 'C1', 'B');

-- Notice 'AI' exists cleanly in Courses_3NF with 0 enrolled students (No Insertion Anomaly!)
SELECT Courses_3NF.CourseID, Courses_3NF.CourseName, COUNT(Enrollments_3NF.StudentID) AS Enrolled_Count
FROM Courses_3NF
LEFT JOIN Enrollments_3NF ON Courses_3NF.CourseID = Enrollments_3NF.CourseID
GROUP BY Courses_3NF.CourseID, Courses_3NF.CourseName
ORDER BY Courses_3NF.CourseID;

-- 4.22 & 4.23 SARGable vs Non-SARGable Query Plan Proof
DROP TABLE IF EXISTS Orders_Tune;
CREATE TABLE Orders_Tune (OrderID INT PRIMARY KEY, JoinDate DATE NOT NULL, Amount INT NOT NULL);
CREATE INDEX index_orders_join_date ON Orders_Tune(JoinDate);
INSERT INTO Orders_Tune VALUES (1, '2024-12-31', 500), (2, '2025-03-10', 900), (3, '2025-11-20', 1100);

-- Non-SARGable: wrapping JoinDate in STRFTIME disables index -> SCAN
EXPLAIN QUERY PLAN
SELECT OrderID, Amount FROM Orders_Tune WHERE STRFTIME('%Y', JoinDate) = '2025';

-- SARGable: bare JoinDate uses B-Tree range seek -> SEARCH USING INDEX
EXPLAIN QUERY PLAN
SELECT OrderID, Amount FROM Orders_Tune WHERE JoinDate >= '2025-01-01' AND JoinDate < '2026-01-01';

-- 4.24 Pattern 1: Deduplicate Duplicate Emails Keeping Lowest EmployeeID
DROP TABLE IF EXISTS Email_Duplicates;
CREATE TABLE Email_Duplicates (EmployeeID INT PRIMARY KEY, EmployeeName VARCHAR(40), WorkEmail VARCHAR(80));
INSERT INTO Email_Duplicates VALUES
    (101, 'Hammad', 'hammad@co.com'),
    (105, 'Hammad Dup', 'hammad@co.com'),
    (102, 'Priya',  'priya@co.com');

WITH Deduplicated_Employees AS (
    SELECT
        EmployeeID,
        ROW_NUMBER() OVER(PARTITION BY WorkEmail ORDER BY EmployeeID) AS duplicate_rank
    FROM Email_Duplicates
)
DELETE FROM Email_Duplicates
WHERE EmployeeID IN (
    SELECT EmployeeID FROM Deduplicated_Employees WHERE duplicate_rank > 1
);

SELECT EmployeeID, EmployeeName, WorkEmail FROM Email_Duplicates ORDER BY EmployeeID;

-- 4.24 Pattern 2: Gap Days Between Consecutive Logins
DROP TABLE IF EXISTS UserLogins;
CREATE TABLE UserLogins (UserID INT, LoginDate DATE);
INSERT INTO UserLogins VALUES
    (1, '2026-12-01'), (1, '2026-12-02'), (1, '2026-12-05'),
    (2, '2026-12-03'), (2, '2026-12-04');

SELECT
    UserID,
    LoginDate,
    CAST(JULIANDAY(LoginDate) - JULIANDAY(
        LAG(LoginDate) OVER(PARTITION BY UserID ORDER BY LoginDate)
    ) AS INT) AS Gap_Days
FROM UserLogins
ORDER BY UserID, LoginDate;

-- 4.24 Pattern 3: Department Share Percentage of Total Payroll
SELECT
    DepartmentID,
    SUM(Salary) AS Department_Payroll,
    ROUND(SUM(Salary) * 100.0 / SUM(SUM(Salary)) OVER(), 2) AS Payroll_Percentage
FROM Employees_Win
WHERE DepartmentID IS NOT NULL
GROUP BY DepartmentID
ORDER BY DepartmentID;
