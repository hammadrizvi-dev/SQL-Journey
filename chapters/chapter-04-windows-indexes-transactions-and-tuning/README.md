# Chapter 4: Window Functions, Indexes, Triggers, Transactions, Normalization & Tuning

Covers analytical Window Functions (`OVER()`, `PARTITION BY`, ranking, `LAG`/`LEAD`, frames, running totals), Standard vs Materialized Views, B-Tree / Clustered / Composite indexes, Stored Procedures & UDFs, Triggers, Transactions (`SAVEPOINT`/`COMMIT`/`ROLLBACK`), ACID & Isolation Levels, Least-Privilege `GRANT`/`REVOKE`, Normalization (`1NF` to `BCNF`), `OLTP` vs `OLAP`, `EXPLAIN` & `SARGable` tuning, and interview patterns.

## Files in This Chapter

| File | Topics Covered |
|---|---|
| [01_window_functions_and_frames.sql](01_window_functions_and_frames.sql) | `OVER()` vs `GROUP BY`, `ROW_NUMBER`/`RANK`/`DENSE_RANK`/`NTILE`, `LAG`/`LEAD`, `LAST_VALUE` frame fix, Running Total & 3-Day Moving Average |
| [02_views_indexes_triggers_transactions.sql](02_views_indexes_triggers_transactions.sql) | Views, B-Tree & Composite index `EXPLAIN QUERY PLAN`, `AFTER UPDATE` audit trigger, `BEGIN` / `SAVEPOINT` / `ROLLBACK TO` / `COMMIT` |
| [03_normalization_explain_and_patterns.sql](03_normalization_explain_and_patterns.sql) | `3NF` schema demo, SARGable vs Non-SARGable `EXPLAIN QUERY PLAN`, Email deduplication CTE, Login gap days, Payroll share % |
| [mysql_reference.sql](mysql_reference.sql) | MySQL `DELIMITER //` Stored Procedures (`IN`/`OUT`), User-Defined Functions (`DETERMINISTIC`), Isolation Levels, `GRANT`/`REVOKE`, `EXPLAIN FORMAT=TRADITIONAL` |
| [outputs/](outputs/) | Actual terminal outputs captured from running every `.sql` file |

---

## Visual Concepts & Diagrams

### 1. B-Tree Index & Leftmost Prefix Rule (`DepartmentID, Salary`)

```mermaid
flowchart TD
    Q1["WHERE DepartmentID = 10 AND Salary > 70000"] -->|"Uses index_department_salary"| S1["SEARCH USING INDEX (Fast B-Tree Seek)"]
    Q2["WHERE Salary > 70000 (Alone)"] -->|"Skips Leftmost DepartmentID"| S2["SCAN Employees_Ledger (Full Table Scan)"]
```

---

### 2. Trigger Lifecycle & `OLD` / `NEW` Pseudo-Rows

```mermaid
flowchart LR
    W["INSERT / UPDATE / DELETE"] --> B["BEFORE Trigger (Validate/Clean NEW)"]
    B --> S["Row Saved to Table"]
    S --> A["AFTER Trigger (Insert into Salary_Audit)"]
```

- `INSERT`: `NEW` only | `DELETE`: `OLD` only | `UPDATE`: Both `OLD` and `NEW`

---

### 3. Transaction Control State Machine (`SAVEPOINT`, `COMMIT`, `ROLLBACK`)

```mermaid
flowchart LR
    Start["BEGIN TRANSACTION"] --> Debit["Debit Account 1 (-5000)"]
    Debit --> SP["SAVEPOINT after_debit"]
    SP --> Credit["Credit Account 2 (+5000)"]
    Credit -->|"Success"| Cmt["COMMIT (Permanent + Release Locks)"]
    Credit -->|"Wrong Step"| Rb["ROLLBACK TO after_debit"]
```

---

### 4. Normalization Pipeline (`1NF -> 2NF -> 3NF`)

```mermaid
flowchart LR
    U["Unnormalized Flat Table"] -->|"Split multi-valued cells"| N1["1NF: Atomic Values"]
    N1 -->|"Remove partial key dependency"| N2["2NF: Whole Composite Key"]
    N2 -->|"Remove transitive dependency"| N3["3NF: Nothing But the Key"]
```

---

## Key Queries & Verified Outputs

### Ranking Ties, `LAST_VALUE` Frame Fix & Moving Average (`01_window_functions_and_frames.sql`)

```text
EmployeeName  Salary  RowNum  RankWithGap  DenseRankNoGap  HalfBucket
------------  ------  ------  -----------  --------------  ----------
Hammad        95000   1       1            1               1         
Rahul         80000   2       2            2               1         
Sneha         80000   3       2            2               2         
Priya         65000   4       4            3               2         

EmployeeName  Salary  Highest_Earner  Default_Frame_Bug  Lowest_Earner_Fixed
------------  ------  --------------  -----------------  -------------------
Hammad        95000   Hammad          Hammad             Aman               
Priya         80000   Hammad          Priya              Aman               
Aman          50000   Hammad          Aman               Aman               

OrderDate   DailySales  Running_Total  Moving_Average_3_Days
----------  ----------  -------------  ---------------------
2026-12-01  100         100            100.0                
2026-12-02  200         300            150.0                
2026-12-03  300         600            200.0                
2026-12-04  400         1000           300.0
```

### Composite Index Plan, Audit Trigger & `SAVEPOINT` (`02_views_indexes_triggers_transactions.sql`)

```text
-- WHERE DepartmentID = 10 AND Salary > 70000
detail
-----------------------------------------------------------------------------------------
SEARCH Employees_Ledger USING INDEX index_department_salary (DepartmentID=? AND Salary>?)

-- WHERE Salary > 70000 (Leftmost prefix skipped)
detail
---------------------
SCAN Employees_Ledger

-- Trigger Audit Log (logged salary change on 103, skipped name change on 102)
EmployeeID  OldSalary  NewSalary
----------  ---------  ---------
103         80000      85000    

-- After SAVEPOINT + ROLLBACK TO + COMMIT
AccountID  HolderName  Balance
---------  ----------  -------
1          Hammad      15000  
2          Priya       15000  
3          Temp        5000
```

### SARGable Date Seek & Interview Patterns (`03_normalization_explain_and_patterns.sql`)

```text
-- Non-SARGable (STRFTIME wraps column)
SCAN Orders_Tune

-- SARGable (JoinDate >= '2025-01-01' AND JoinDate < '2026-01-01')
SEARCH Orders_Tune USING INDEX index_orders_join_date (JoinDate>? AND JoinDate<?)

-- Payroll Share %
DepartmentID  Department_Payroll  Payroll_Percentage
------------  ------------------  ------------------
10            160000              61.54             
20            100000              38.46
```

See full raw logs in [outputs/01_windows_output.txt](outputs/01_windows_output.txt), [outputs/02_views_indexes_triggers_output.txt](outputs/02_views_indexes_triggers_output.txt), and [outputs/03_normalization_explain_patterns_output.txt](outputs/03_normalization_explain_patterns_output.txt).

---

## How to Run Locally

```bash
python scripts/run_sql.py practice.db chapters/chapter-04-windows-indexes-transactions-and-tuning/01_window_functions_and_frames.sql
python scripts/run_sql.py practice.db chapters/chapter-04-windows-indexes-transactions-and-tuning/02_views_indexes_triggers_transactions.sql
python scripts/run_sql.py practice.db chapters/chapter-04-windows-indexes-transactions-and-tuning/03_normalization_explain_and_patterns.sql
```
