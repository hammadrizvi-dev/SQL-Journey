-- Chapter 4: Views, B-Tree / Covering / Composite Indexes, Triggers & Transactions (SAVEPOINT/COMMIT/ROLLBACK)

DROP VIEW IF EXISTS Public_Staff_View;
DROP TABLE IF EXISTS Salary_Audit;
DROP TABLE IF EXISTS Employees_Ledger;
DROP TABLE IF EXISTS Accounts;

CREATE TABLE Employees_Ledger (
    EmployeeID   INT PRIMARY KEY,
    EmployeeName VARCHAR(60) NOT NULL,
    DepartmentID INT NOT NULL,
    Salary       DECIMAL(10, 2) NOT NULL,
    WorkEmail    VARCHAR(120) UNIQUE
);

INSERT INTO Employees_Ledger VALUES
    (101, 'Hammad Rizvi', 10, 95000.00, 'hammad@company.com'),
    (102, 'Priya Sharma', 20, 65000.00, 'priya@company.com'),
    (103, 'Rahul Verma',  10, 80000.00, 'rahul@company.com');

-- 4.7 Standard View hiding the Salary column
CREATE VIEW Public_Staff_View AS
SELECT EmployeeID, EmployeeName, DepartmentID
FROM Employees_Ledger
WHERE DepartmentID = 10;

SELECT EmployeeID, EmployeeName, DepartmentID FROM Public_Staff_View ORDER BY EmployeeID;

-- 4.8 & 4.10 B-Tree & Composite Indexes (DepartmentID left, Salary right)
CREATE INDEX index_employee_name     ON Employees_Ledger(EmployeeName);
CREATE INDEX index_department_salary ON Employees_Ledger(DepartmentID, Salary);

-- Inspect query plan showing index usage
EXPLAIN QUERY PLAN
SELECT EmployeeID, EmployeeName, Salary
FROM Employees_Ledger
WHERE DepartmentID = 10 AND Salary > 70000;

-- Leftmost prefix skipped (Salary alone falls back to SCAN)
EXPLAIN QUERY PLAN
SELECT EmployeeID, EmployeeName, Salary
FROM Employees_Ledger
WHERE Salary > 70000;

-- 4.13 Audit Trigger tracking AFTER UPDATE salary changes
CREATE TABLE Salary_Audit (
    AuditID    INTEGER PRIMARY KEY AUTOINCREMENT,
    EmployeeID INT NOT NULL,
    OldSalary  DECIMAL(10, 2) NOT NULL,
    NewSalary  DECIMAL(10, 2) NOT NULL,
    ChangedAt  DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TRIGGER Log_Salary_Change
AFTER UPDATE ON Employees_Ledger
FOR EACH ROW
WHEN OLD.Salary <> NEW.Salary
BEGIN
    INSERT INTO Salary_Audit (EmployeeID, OldSalary, NewSalary)
    VALUES (OLD.EmployeeID, OLD.Salary, NEW.Salary);
END;

-- Fire trigger by updating Rahul's salary; Department change only should NOT trigger audit
UPDATE Employees_Ledger SET Salary = 85000.00 WHERE EmployeeID = 103;
UPDATE Employees_Ledger SET EmployeeName = 'Priya S.' WHERE EmployeeID = 102;

SELECT EmployeeID, OldSalary, NewSalary FROM Salary_Audit;

-- 4.14 Transaction Control: SAVEPOINT, ROLLBACK TO, and COMMIT
CREATE TABLE Accounts (
    AccountID   INT PRIMARY KEY,
    HolderName  VARCHAR(40) NOT NULL,
    Balance     INT NOT NULL CHECK (Balance >= 0)
);
INSERT INTO Accounts VALUES (1, 'Hammad', 20000), (2, 'Priya', 10000), (3, 'Temp', 5000);

BEGIN TRANSACTION;
UPDATE Accounts SET Balance = Balance - 5000 WHERE AccountID = 1;
SAVEPOINT after_debit;
-- Accidental wrong credit to Account 3 -> revert only back to savepoint!
UPDATE Accounts SET Balance = Balance + 5000 WHERE AccountID = 3;
ROLLBACK TO after_debit;
-- Now credit the intended Account 2 and commit
UPDATE Accounts SET Balance = Balance + 5000 WHERE AccountID = 2;
COMMIT;

SELECT AccountID, HolderName, Balance FROM Accounts ORDER BY AccountID;
