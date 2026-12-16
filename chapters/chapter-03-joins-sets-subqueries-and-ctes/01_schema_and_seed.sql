-- Chapter 3: Unified Reference Schema (1:1, 1:M, M:N Junction Table & Edge Cases)

PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS Assignments;
DROP TABLE IF EXISTS TaxProfiles;
DROP TABLE IF EXISTS Projects;
DROP TABLE IF EXISTS Employees;
DROP TABLE IF EXISTS Departments;
DROP TABLE IF EXISTS SalaryGrades;
DROP TABLE IF EXISTS Contractors;

-- 3.2 Departments (1 side — Dept 30 Marketing intentionally has 0 employees)
CREATE TABLE Departments (
    DepartmentID   INT PRIMARY KEY,
    DepartmentName VARCHAR(40) NOT NULL UNIQUE,
    Location       VARCHAR(40) NOT NULL,
    Budget         INT NOT NULL
);

-- 3.2 Employees (N side — Aman has DepartmentID NULL; Hammad has ManagerID NULL)
CREATE TABLE Employees (
    EmployeeID   INT PRIMARY KEY,
    EmployeeName VARCHAR(60) NOT NULL,
    DepartmentID INT,
    ManagerID    INT,
    Salary       INT NOT NULL,
    FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
);

-- 3.1 One-to-One (1:1) example using PRIMARY KEY + UNIQUE FOREIGN KEY
CREATE TABLE TaxProfiles (
    ProfileID  INT PRIMARY KEY,
    EmployeeID INT NOT NULL UNIQUE,
    TaxBracket VARCHAR(20) NOT NULL,
    FOREIGN KEY (EmployeeID) REFERENCES Employees(EmployeeID)
);

CREATE TABLE Projects (
    ProjectID    VARCHAR(10) PRIMARY KEY,
    ProjectName  VARCHAR(60) NOT NULL,
    DepartmentID INT NOT NULL,
    FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
);

-- 3.1 Many-to-Many (M:N) Junction Table linking Employees and Projects
CREATE TABLE Assignments (
    EmployeeID INT NOT NULL,
    ProjectID  VARCHAR(10) NOT NULL,
    PRIMARY KEY (EmployeeID, ProjectID),
    FOREIGN KEY (EmployeeID) REFERENCES Employees(EmployeeID),
    FOREIGN KEY (ProjectID)  REFERENCES Projects(ProjectID)
);

CREATE TABLE SalaryGrades (
    Grade         VARCHAR(10) PRIMARY KEY,
    MinimumSalary INT NOT NULL,
    MaximumSalary INT NOT NULL
);

CREATE TABLE Contractors (
    ContractorID INT PRIMARY KEY,
    FullName     VARCHAR(60) NOT NULL,
    Fee          INT NOT NULL
);

INSERT INTO Departments VALUES
    (10, 'IT',        'Delhi',  500000),
    (20, 'HR',        'Mumbai', 300000),
    (30, 'Marketing', 'Pune',   250000);

INSERT INTO Employees VALUES
    (101, 'Hammad', 10,   NULL, 95000),
    (102, 'Priya',  20,   101,  65000),
    (103, 'Rahul',  10,   101,  80000),
    (104, 'Aman',   NULL, 102,  50000);

INSERT INTO TaxProfiles VALUES
    (1, 101, 'Slab 30%'),
    (2, 102, 'Slab 20%');

INSERT INTO Projects VALUES
    ('P1', 'Cloud Migration', 10),
    ('P2', 'HR Portal',       20),
    ('P3', 'Brand Audit',     30);

INSERT INTO Assignments VALUES
    (101, 'P1'),
    (103, 'P1'),
    (102, 'P2');

INSERT INTO SalaryGrades VALUES
    ('L1', 0,      60000),
    ('L2', 60001,  85000),
    ('L3', 85001,  150000);

INSERT INTO Contractors VALUES
    (201, 'Zaid Khan', 55000),
    (202, 'Meera Nair', 70000);

SELECT EmployeeID, EmployeeName, DepartmentID, ManagerID, Salary FROM Employees ORDER BY EmployeeID;
SELECT DepartmentID, DepartmentName, Location, Budget FROM Departments ORDER BY DepartmentID;
SELECT ProjectID, ProjectName, DepartmentID FROM Projects ORDER BY ProjectID;
SELECT Grade, MinimumSalary, MaximumSalary FROM SalaryGrades ORDER BY MinimumSalary;
