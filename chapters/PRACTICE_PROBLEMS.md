# SQL Practice Bank (54 Self-Check Problems & Public Datasets)

A progressive problem bank covering Chapters 01–04 (no solution queries included here—write and verify every query locally against SQLite or MySQL).

---

## Public Sample Databases

| Dataset / Platform | Engine | Contents | Link |
|---|---|---|---|
| **Sakila DB** | MySQL | DVD rental schema (16 tables, views, procedures, triggers) | [dev.mysql.com/doc/sakila/en](https://dev.mysql.com/doc/sakila/en/) |
| **MySQL Samples** | MySQL | Official Sakila, World, and Employees archives | [dev.mysql.com/doc/index-other.html](https://dev.mysql.com/doc/index-other.html) |
| **Classicmodels** | MySQL | B2B car retailer (customers, orders, payments, products) | [mysqltutorial.org/mysql-sample-database](https://www.mysqltutorial.org/getting-started-with-mysql/mysql-sample-database/) |
| **Chinook DB** | SQLite / Postgres / MySQL | Digital music store (artists, albums, tracks, invoices) | [github.com/lerocha/chinook-database](https://github.com/lerocha/chinook-database) |
| **dvdrental** | PostgreSQL | PostgreSQL port of Sakila | [postgresqltutorial.com/postgresql-sample-database](https://www.postgresqltutorial.com/postgresql-getting-started/postgresql-sample-database/) |
| **SQLBolt** | Interactive Browser | Interactive `SELECT`, `JOIN`, and aggregation lessons | [sqlbolt.com](https://sqlbolt.com/) |
| **LeetCode Top SQL 50** | MySQL / Postgres | 50 curated SQL interview questions | [leetcode.com/studyplan/top-sql-50](https://leetcode.com/studyplan/top-sql-50/) |

---

## Starter Schema (`CompanyDB`)

Run this setup before solving the Chapter 01–04 prompts below:

```sql
CREATE TABLE Departments (
    DepartmentID   INT PRIMARY KEY,
    DepartmentName VARCHAR(30) UNIQUE NOT NULL,
    Location       VARCHAR(30)
);

CREATE TABLE Employees (
    EmployeeID   INT PRIMARY KEY,
    EmployeeName VARCHAR(60) NOT NULL,
    DepartmentID INT,
    ManagerID    INT,
    City         VARCHAR(30),
    Salary       DECIMAL(10, 2),
    Bonus        DECIMAL(8, 2),
    JoinDate     DATE,
    FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
);

CREATE TABLE Orders (
    OrderID    INT PRIMARY KEY,
    EmployeeID INT,
    Amount     DECIMAL(10, 2),
    OrderDate  DATE
);

INSERT INTO Departments VALUES
    (10, 'Engineering', 'Delhi'),
    (20, 'People Ops',  'Mumbai'),
    (30, 'Growth',      'Pune');

INSERT INTO Employees VALUES
    (101, 'Hammad', 10,   NULL, 'Delhi',  95000, 10000, '2023-04-10'),
    (102, 'Priya',  20,   101,  'Mumbai', 65000, 5000,  '2024-08-15'),
    (103, 'Rahul',  10,   101,  'Pune',   80000, NULL,  '2025-01-20'),
    (104, 'Aman',   NULL, 102,  'Delhi',  50000, NULL,  '2026-02-01'),
    (105, 'Sneha',  20,   102,  'Jaipur', 72000, 4000,  '2025-11-05');

INSERT INTO Orders VALUES
    (1, 101, 12000, '2026-01-10'),
    (2, 101, 18000, '2026-02-14'),
    (3, 103, 9500,  '2026-02-20');
```

---

## Chapter 01 Prompts (Foundations, DDL, DML & Filtering)

1. Inspect the active database schema, list tables, and check the column definitions of `Employees`.
2. Alter `Employees` to add `WorkEmail VARCHAR(120)` and `IsActive BOOLEAN DEFAULT 1`.
3. Create an empty staging copy `Employees_Staging` and a populated backup copy `Employees_Backup`.
4. Insert a new employee (`EmployeeID = 106`) with an explicit `NULL` bonus, plus 2 new rows into `Orders` in a single multi-row `INSERT`.
5. Inside an explicit transaction, increase `DepartmentID = 20` salaries by 5%, verify with `SELECT`, and `ROLLBACK`.
6. List all unique `(DepartmentID, City)` pairs without duplicates.
7. Display `EmployeeName`, `Salary`, and calculated `Annual_Salary` using a clean alias.
8. Fetch employees in `DepartmentID = 10` who are located in either `'Delhi'` or `'Pune'` using parentheses properly.
9. Find employees earning between `60000` and `90000` (inclusive) whose `Bonus` is `NULL`.
10. Find employees whose name has `'a'` as the 2nd letter or is exactly 4 characters long.
11. Sort employees by `DepartmentID` ascending and `Salary` descending within each department.
12. Fetch the **2nd highest distinct salary** using `ORDER BY`, `LIMIT`, and `OFFSET`.

## Chapter 02 Prompts (Constraints, Grouping & Functions)

1. Create a `Projects` table with `ProjectID` as `PRIMARY KEY`, `ProjectName` as `NOT NULL UNIQUE`, and `CHECK (Budget > 0)`.
2. Create a child table `ProjectTasks` referencing `Projects(ProjectID)` with `ON DELETE CASCADE`; delete a parent row and confirm child rows cascade cleanly.
3. Compare `COUNT(*)`, `COUNT(Bonus)`, `SUM(Bonus)`, `AVG(Bonus)`, and `AVG(COALESCE(Bonus, 0))` in one query.
4. For each assigned `DepartmentID` (excluding `NULL`), compute headcount, total payroll, and max salary.
5. List cities where average employee salary exceeds `65000` and at least 1 employee has an assigned department.
6. Generate department payroll subtotals plus a grand total row (`WITH ROLLUP` in MySQL or `UNION ALL` in SQLite).
7. Build uppercase city names and formatted `EmployeeName | City | DepartmentID` display strings.
8. Extract username and domain separately from `WorkEmail` using string search and slicing functions.
9. Compute rounded monthly salary (`Salary / 12`) and safe bonus percentage (`Bonus * 100.0 / NULLIF(Salary, 0)`).
10. Filter employees hired in `2025` using a SARGable date boundary (`>=` and `<`) instead of wrapping `JoinDate` in a function.
11. Assign pay tiers (`'Senior'` >= 85000, `'Mid'` 60000–84999, `'Entry'` < 60000) using `CASE WHEN`.
12. Without `GROUP BY`, compute Delhi headcount, Mumbai headcount, and missing-bonus count in one single-pass pivot `SELECT`.

## Chapter 03 Prompts (Joins, Set Operations, Subqueries & CTEs)

1. List names, department names, and locations only for employees with a matching department (`INNER JOIN`).
2. List all employees and show `'Unassigned'` when `DepartmentID` is `NULL` (`LEFT JOIN` + `COALESCE`).
3. Find departments that currently have zero employees using an Anti-Join (`LEFT JOIN ... WHERE Employees.EmployeeID IS NULL`).
4. Reconcile all employees and all departments in one result (`FULL OUTER JOIN` or `LEFT JOIN UNION RIGHT JOIN`).
5. Display every employee alongside their manager's name (showing `'Top Head'` when `ManagerID` is `NULL`), and check if anyone out-earns their manager.
6. Generate unique same-department teammate pairs without self-pairs or reversed duplicates (`First.EmployeeID < Second.EmployeeID`).
7. List all employees and display `DepartmentName` only for `'Delhi'` departments without dropping Mumbai/Pune/`NULL` employees.
8. Find `EmployeeID` values with zero orders using `EXCEPT` (or `LEFT JOIN ... IS NULL`).
9. Find employees earning above the company average using a scalar subquery, and compare `NOT IN` vs `NOT EXISTS` with `NULL` values.
10. Write a correlated subquery returning employees earning above their own department's average salary.
11. Use two chained CTEs (`DepartmentAverages`, `CompanyOverallAverage`) to return departments exceeding the company average.
12. Use `WITH RECURSIVE` to build the full reporting tree starting from `Hammad` (`HierarchyLevel = 1`).

## Chapter 04 Prompts (Window Functions, Indexes, ACID & Tuning)

1. Show each employee alongside both their department average and company average salary using window `OVER()` without `GROUP BY`.
2. Run `ROW_NUMBER()`, `RANK()`, and `DENSE_RANK()` together, and filter the top 2 earners per department via a CTE.
3. On `Orders`, display each order's `Amount`, previous order's amount (`LAG`), and order-to-order difference.
4. Compute cumulative running spend and a 2-row moving average (`ROWS BETWEEN 1 PRECEDING AND CURRENT ROW`) on `Orders`.
5. Compare `LAST_VALUE(EmployeeName)` with the default frame vs `ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING`.
6. Create a `Public_Staff_View` hiding `Salary` and `Bonus`, then query it with a `WHERE` filter.
7. Run `EXPLAIN` / `EXPLAIN QUERY PLAN` on `WHERE DepartmentID = 10 AND Salary > 70000` before and after creating a composite index on `(DepartmentID, Salary)`.
8. Write a MySQL Stored Procedure `GetEmployeesByCity(IN city_name VARCHAR(30))` and invoke it with `CALL`.
9. Write a MySQL Scalar Function `CalculateAnnualSalary(input_salary DECIMAL(10,2))` and call it inside a `SELECT`.
10. Create `Salary_Audit` and an `AFTER UPDATE` trigger that logs salary changes only when `OLD.Salary <> NEW.Salary`.
11. Demonstrate `SAVEPOINT mid_check`, undo a second update with `ROLLBACK TO mid_check`, and `COMMIT` the first update.
12. Rewrite a slow `YEAR(OrderDate) = 2025` predicate into a SARGable date range and verify index search in `EXPLAIN`.

## End-to-End Capstone Challenges (6 Problems)

1. **Top Spenders per Country (`Chinook`):** Return the top 3 highest-spending customers per country who placed at least 2 invoices in the last 12 months (`CTE` + `INNER JOIN` + `DENSE_RANK`).
2. **Month-over-Month Growth (`Classicmodels`):** Compute monthly revenue per product line and MoM % growth using `LAG()` and `NULLIF()`.
3. **Never-Rented Inventory (`Sakila`):** Identify films with zero rental history using an Anti-Join / `NOT EXISTS`, grouped by film category.
4. **3NF Schema Normalization:** Normalize `InvoiceSheet(InvoiceID, CustomerName, CustomerPhone, Product1, Quantity1, Product2, Quantity2)` into `1NF`, `2NF`, and `3NF` tables with keys.
5. **Safe Deduplication:** Detect duplicate customer emails and delete duplicates while keeping the lowest `CustomerID` inside an explicit transaction.
6. **Plan Inspection & Optimization:** Locate a full table scan (`ALL` / `SCAN`) with `EXPLAIN`, then eliminate it using a composite index and SARGable rewrite.
