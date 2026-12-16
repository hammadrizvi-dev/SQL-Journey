-- Chapter 2: String, Numeric, Date Functions & SARGable Date Filters

-- 2.13 String Functions I: Case, Trim & Byte vs Character Length
SELECT
    UPPER('Hammad')               AS Upper_Case,
    LOWER('SQL MASTER')           AS Lower_Case,
    TRIM('   SQL   ')             AS Trimmed_Text,
    LENGTH('₹')                   AS Char_Count_Rupee,
    LENGTH(CAST('₹' AS BLOB))     AS Byte_Count_UTF8_Rupee;

-- 2.14 String Functions II: Concatenation, Email Slicing, Padding & Replace
DROP TABLE IF EXISTS Contact_Sample;
CREATE TABLE Contact_Sample (
    EmployeeID   INT PRIMARY KEY,
    EmployeeName VARCHAR(60),
    City         VARCHAR(30),
    WorkEmail    VARCHAR(120)
);
INSERT INTO Contact_Sample VALUES
    (101, 'Hammad Rizvi', 'Delhi',  'hammad@company.com'),
    (102, 'Priya Sharma', NULL,     'priya@techcorp.in');

SELECT
    CASE WHEN City IS NULL THEN EmployeeName ELSE EmployeeName || ' - ' || City END AS Safe_Label,
    SUBSTR(WorkEmail, 1, INSTR(WorkEmail, '@') - 1)                                 AS Email_Username,
    SUBSTR(WorkEmail, INSTR(WorkEmail, '@') + 1)                                    AS Email_Domain,
    PRINTF('%05d', EmployeeID)                                                      AS Padded_ID,
    REPLACE('IT Department', 'IT', 'Tech')                                          AS Clean_Department
FROM Contact_Sample
WHERE WorkEmail LIKE '%@_%';

-- 2.15 & 2.16 Numeric Functions, Rounding & Safe Division
SELECT
    ROUND(85.678, 2)               AS Round_Two_Decimals,
    CAST(1264 + 50 AS INT) / 100 * 100 AS Nearest_Hundred_Approx,
    CEIL(-4.2)                     AS Ceil_Negative,
    FLOOR(-4.2)                    AS Floor_Negative,
    ABS(50000 - 75000)             AS Target_Gap,
    (101 % 2)                      AS Is_Odd_ID,
    POWER(2, 3)                    AS Two_Cubed,
    SQRT(25)                       AS Square_Root_25;

DROP TABLE IF EXISTS SalesSummary;
CREATE TABLE SalesSummary (Region VARCHAR(20), TotalSales INT, OrderCount INT);
INSERT INTO SalesSummary VALUES ('North', 5000, 10), ('East', 1200, 0);

SELECT
    Region,
    TotalSales,
    OrderCount,
    ROUND(TotalSales * 1.0 / NULLIF(OrderCount, 0), 2) AS Safe_Average_Order
FROM SalesSummary;

-- 2.17 & 2.18 Date Extraction, Differences & Intervals
SELECT
    CURRENT_DATE                                    AS Today_Date,
    CURRENT_TIME                                    AS Now_Time,
    STRFTIME('%Y', '2026-12-16')                    AS Hire_Year,
    CAST(JULIANDAY('2026-12-25') - JULIANDAY('2026-12-16') AS INT) AS Days_Until_Christmas,
    DATE('2026-12-16', '+30 days')                  AS Plus_30_Days,
    DATE('2026-12-16', '-6 months')                 AS Six_Months_Ago,
    DATE('2024-02-01', '+1 month', '-1 day')        AS Leap_Feb_Last_Day;

-- 2.19 SARGable Date Boundary Filter
DROP TABLE IF EXISTS Orders_Dates;
CREATE TABLE Orders_Dates (OrderID INT PRIMARY KEY, OrderDate DATE, Amount INT);
INSERT INTO Orders_Dates VALUES
    (1, '2024-12-31', 400),
    (2, '2025-01-01', 900),
    (3, '2025-07-15', 1200),
    (4, '2026-01-01', 600);

SELECT OrderID, OrderDate, Amount
FROM Orders_Dates
WHERE OrderDate >= '2025-01-01' AND OrderDate < '2026-01-01'
ORDER BY OrderID;
