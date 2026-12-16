# Chapter 04: Window Functions, Indexes, ACID & Tuning

Covers Window Functions (`OVER()`, `PARTITION BY`, tie ranking, `LAG`/`LEAD`, `LAST_VALUE` frames, running totals & moving averages), Views, B-Tree & composite indexes, audit Triggers, `SAVEPOINT`/`COMMIT`/`ROLLBACK`, ACID & Isolation Levels, Normalization (`1NF–BCNF`), `EXPLAIN`, and SARGable predicates.

![Chapter 04 Visual](../../assets/ch4_windows_btree.svg)

## Files

| File | Coverage |
|---|---|
| [01_window_functions_and_frames.sql](01_window_functions_and_frames.sql) | `OVER()` vs `GROUP BY`, `ROW_NUMBER`/`RANK`/`DENSE_RANK`/`NTILE`, `LAG`/`LEAD`, `LAST_VALUE` frame fix, moving averages |
| [02_views_indexes_triggers_transactions.sql](02_views_indexes_triggers_transactions.sql) | Views, B-Tree & composite index `EXPLAIN QUERY PLAN`, `AFTER UPDATE` trigger, `BEGIN` / `SAVEPOINT` / `ROLLBACK TO` / `COMMIT` |
| [03_normalization_explain_and_patterns.sql](03_normalization_explain_and_patterns.sql) | `3NF` tables, SARGable vs Non-SARGable `EXPLAIN QUERY PLAN`, email deduplication CTE, login gap days, payroll % share |
| [mysql_reference.sql](mysql_reference.sql) | MySQL `DELIMITER` Stored Procedures (`IN`/`OUT`), UDFs (`DETERMINISTIC`), Isolation Levels, `GRANT`/`REVOKE` |
| [outputs/](outputs/) | Full captured SQLite execution logs |

## Sample Verified Outputs

```text
-- Composite Index Plan (DepartmentID, Salary)
WHERE DepartmentID = 10 AND Salary > 70000 -> SEARCH Employees_Ledger USING INDEX index_department_salary
WHERE Salary > 70000                       -> SCAN Employees_Ledger

-- Trigger Audit Log + Transaction SAVEPOINT + ROLLBACK TO
Salary_Audit: EmployeeID 103 | OldSalary 80000 -> NewSalary 85000
Accounts after COMMIT: (1, Hammad, 15000), (2, Priya, 15000), (3, Temp, 5000)

-- Department Share % of Total Payroll
DepartmentID  Department_Payroll  Payroll_Percentage
------------  ------------------  ------------------
10            160000              61.54             
20            100000              38.46
```

## Run

```bash
python scripts/run_sql.py practice.db chapters/chapter-04-windows-indexes-transactions-and-tuning/01_window_functions_and_frames.sql
```
