-- Chapter 2: SQL Constraints, Primary/Foreign Keys, Composite Keys & Referential Actions

PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS ProjectAssignments;
DROP TABLE IF EXISTS Employees_Constrained;
DROP TABLE IF EXISTS Departments_Parent;
DROP TABLE IF EXISTS StaffRules;

-- 2.1 Column-level constraints (PRIMARY KEY, NOT NULL, UNIQUE, CHECK, DEFAULT)
CREATE TABLE StaffRules (
    EmployeeID   INTEGER PRIMARY KEY AUTOINCREMENT,
    EmployeeName VARCHAR(60) NOT NULL,
    WorkEmail    VARCHAR(120) UNIQUE,
    Age          INT CHECK (Age >= 18),
    City         VARCHAR(30) DEFAULT 'Delhi'
);

-- City omitted -> falls back to 'Delhi'
INSERT INTO StaffRules (EmployeeName, WorkEmail, Age)
VALUES ('Hammad Rizvi', 'hammad@company.com', 22);

INSERT INTO StaffRules (EmployeeName, WorkEmail, Age, City)
VALUES ('Priya Sharma', 'priya@company.com', 24, 'Mumbai');

SELECT EmployeeID, EmployeeName, WorkEmail, Age, City FROM StaffRules;

-- 2.2 & 2.4 Parent/Child tables with ON DELETE SET NULL & ON UPDATE CASCADE
CREATE TABLE Departments_Parent (
    DepartmentID   INT PRIMARY KEY,
    DepartmentName VARCHAR(40) NOT NULL UNIQUE
);

CREATE TABLE Employees_Constrained (
    EmployeeID   INT PRIMARY KEY,
    EmployeeName VARCHAR(60) NOT NULL,
    DepartmentID INT,
    Salary       DECIMAL(10, 2) CHECK (Salary >= 15000),
    CONSTRAINT fk_employee_department
        FOREIGN KEY (DepartmentID)
        REFERENCES Departments_Parent(DepartmentID)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

INSERT INTO Departments_Parent VALUES (10, 'Engineering'), (20, 'HR'), (30, 'Marketing');
INSERT INTO Employees_Constrained VALUES
    (101, 'Hammad Rizvi', 10, 95000.00),
    (102, 'Priya Sharma', 20, 65000.00),
    (103, 'Rahul Verma',  30, 80000.00);

-- Test ON UPDATE CASCADE: changing parent 10 -> 100 updates child automatically
UPDATE Departments_Parent SET DepartmentID = 100 WHERE DepartmentID = 10;
SELECT EmployeeID, EmployeeName, DepartmentID FROM Employees_Constrained ORDER BY EmployeeID;

-- Test ON DELETE SET NULL: deleting parent 30 sets Rahul's DepartmentID to NULL
DELETE FROM Departments_Parent WHERE DepartmentID = 30;
SELECT EmployeeID, EmployeeName, DepartmentID FROM Employees_Constrained ORDER BY EmployeeID;

-- 2.3 Composite Primary Key + Named Constraints
CREATE TABLE ProjectAssignments (
    EmployeeID  INT NOT NULL,
    ProjectID   INT NOT NULL,
    WeeklyHours INT NOT NULL,
    CONSTRAINT pk_project_assignments PRIMARY KEY (EmployeeID, ProjectID),
    CONSTRAINT chk_weekly_hours       CHECK (WeeklyHours BETWEEN 1 AND 60),
    CONSTRAINT fk_assignment_employee FOREIGN KEY (EmployeeID) REFERENCES Employees_Constrained(EmployeeID) ON DELETE CASCADE
);

INSERT INTO ProjectAssignments VALUES (101, 1, 25), (101, 2, 15), (102, 1, 30);
SELECT EmployeeID, ProjectID, WeeklyHours FROM ProjectAssignments ORDER BY EmployeeID, ProjectID;
