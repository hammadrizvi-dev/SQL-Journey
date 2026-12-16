-- Chapter 2: Conditional Logic (CASE WHEN, Pivot Aggregation) & NULL Handling

-- 2.20 Searched CASE WHEN for Pay Bands
SELECT
    EmployeeName,
    Salary,
    CASE
        WHEN Salary >= 90000 THEN 'High Band'
        WHEN Salary >= 60000 THEN 'Mid Band'
        WHEN Salary IS NULL  THEN 'Missing'
        ELSE 'Entry Band'
    END AS Pay_Tier
FROM Staff_Analytics
ORDER BY EmployeeID;

-- Simple CASE syntax
SELECT
    EmployeeName,
    Department,
    CASE Department
        WHEN 'Engineering' THEN 'Tech Team'
        WHEN 'HR'          THEN 'People Ops'
        ELSE 'Unassigned'
    END AS Team_Label
FROM Staff_Analytics
ORDER BY EmployeeID;

-- 2.21 Single-Pass Pivot Aggregation (Zero extra joins needed)
SELECT
    COUNT(*)                                                          AS Total_Staff,
    SUM(CASE WHEN Department = 'Engineering' THEN 1 ELSE 0 END)       AS Engineering_Count,
    SUM(CASE WHEN Department = 'HR'          THEN 1 ELSE 0 END)       AS HR_Count,
    SUM(CASE WHEN Department = 'Engineering' THEN Salary ELSE 0 END)  AS Engineering_Payroll
FROM Staff_Analytics;

-- 2.22 NULL Handling: COALESCE, IFNULL & NULLIF
DROP TABLE IF EXISTS Contact_Fallback;
CREATE TABLE Contact_Fallback (
    EmployeeName VARCHAR(50),
    Phone        VARCHAR(20),
    AltPhone     VARCHAR(20),
    WorkEmail    VARCHAR(80),
    City         VARCHAR(30),
    Bonus        DECIMAL(8, 2)
);
INSERT INTO Contact_Fallback VALUES
    ('Hammad', '9999000011', NULL,         'hammad@co.com', 'Delhi', 10000),
    ('Priya',  NULL,         '8888111122', 'priya@co.com',  '   ',   NULL),
    ('Aman',   NULL,         NULL,         'aman@co.com',   'Pune',  NULL);

SELECT
    EmployeeName,
    COALESCE(Phone, AltPhone, WorkEmail, 'No Contact') AS Best_Contact,
    IFNULL(Bonus, 0)                                   AS Safe_Bonus,
    NULLIF(TRIM(City), '')                             AS Clean_City
FROM Contact_Fallback;
