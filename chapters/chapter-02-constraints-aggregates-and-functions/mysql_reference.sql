-- Chapter 2: MySQL 8+ Specific Syntax Reference

-- 2.1 AUTO_INCREMENT in MySQL
CREATE TABLE IF NOT EXISTS StaffRules_MySQL (
    EmployeeID   INT PRIMARY KEY AUTO_INCREMENT,
    EmployeeName VARCHAR(60) NOT NULL,
    WorkEmail    VARCHAR(120) UNIQUE,
    Age          INT CHECK (Age >= 18),
    City         VARCHAR(30) DEFAULT 'Delhi'
);

-- 2.5 Altering and Dropping Named Constraints in MySQL 8.0.16+
ALTER TABLE StaffRules_MySQL ADD CONSTRAINT chk_age_limit CHECK (Age <= 100);
ALTER TABLE StaffRules_MySQL MODIFY EmployeeName VARCHAR(80) NOT NULL;
ALTER TABLE StaffRules_MySQL DROP CHECK chk_age_limit;

-- 2.7 Ordered GROUP_CONCAT in MySQL
SELECT GROUP_CONCAT(EmployeeName ORDER BY EmployeeName SEPARATOR ', ') AS Sorted_Names
FROM StaffRules_MySQL;

-- 2.9 Grand Total Row using WITH ROLLUP
-- SELECT COALESCE(Department, 'ALL DEPARTMENTS') AS Department_Label, SUM(Salary) AS Total_Pay
-- FROM Staff_Analytics GROUP BY Department WITH ROLLUP;

-- 2.13–2.18 MySQL String, Numeric & Date Functions
SELECT
    LENGTH('₹')                                     AS Bytes_UTF8,       -- 3
    CHAR_LENGTH('₹')                                AS Characters_Count, -- 1
    CONCAT_WS(' - ', 'Hammad', NULL, 'Delhi')       AS Safe_Label,       -- 'Hammad - Delhi'
    LPAD(101, 5, '0')                               AS Padded_ID,        -- '00101'
    ROUND(1264, -2)                                 AS Round_Hundreds,   -- 1300
    TRUNCATE(85.678, 1)                             AS Truncated_Val,    -- 85.6
    MONTHNAME('2026-12-16')                         AS Month_Name,       -- 'December'
    DAYNAME('2026-12-16')                           AS Day_Name,         -- 'Wednesday'
    QUARTER('2026-12-16')                           AS Quarter_Num,      -- 4
    DATEDIFF('2026-12-25', '2026-12-16')            AS Days_Diff,        -- 9
    TIMESTAMPDIFF(YEAR, '2000-05-10', CURRENT_DATE) AS Exact_Age,
    DATE_ADD('2026-12-16', INTERVAL 30 DAY)         AS Plus_30_Days,
    DATE_SUB(CURRENT_DATE, INTERVAL 6 MONTH)        AS Six_Months_Ago,
    LAST_DAY('2024-02-10')                          AS Leap_Feb_End,     -- '2024-02-29'
    DATE_FORMAT('2026-12-16', '%d %b, %Y (%W)')     AS Pretty_Date,
    STR_TO_DATE('16/12/2026', '%d/%m/%Y')           AS Parsed_Date;
