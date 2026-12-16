# Chapter 02: Constraints, Grouping & Built-In Functions

Covers table constraints (`NOT NULL`, `UNIQUE`, `CHECK`, `DEFAULT`, `PK`/`FK`), referential actions (`CASCADE`, `SET NULL`), aggregate functions with `NULL`, `GROUP BY`, `HAVING`, the 7-step execution order, string/numeric/date helpers, SARGable date ranges, and `CASE WHEN` pivots.

![Chapter 02 Visual](../../assets/ch2_execution_order.svg)

## Files

| File | Coverage |
|---|---|
| [01_constraints_and_keys.sql](01_constraints_and_keys.sql) | Column constraints, `PK`/`FK`, composite keys, named constraints, `ON UPDATE CASCADE`, `ON DELETE SET NULL` |
| [02_aggregates_groupby_having.sql](02_aggregates_groupby_having.sql) | `COUNT(*)` vs `COUNT(col)` vs `COUNT(DISTINCT)`, `AVG` vs `COALESCE`, `GROUP BY`, rollup totals, `HAVING` vs `WHERE` |
| [03_string_numeric_and_dates.sql](03_string_numeric_and_dates.sql) | Case/trim/byte length, email slicing, rounding/`CEIL`/`FLOOR`, `NULLIF` division safety, dates & SARGable bounds |
| [04_case_pivot_and_nulls.sql](04_case_pivot_and_nulls.sql) | Searched & simple `CASE WHEN`, single-pass `SUM(CASE ...)` pivot, `COALESCE`, `IFNULL`, `NULLIF` |
| [mysql_reference.sql](mysql_reference.sql) | MySQL `AUTO_INCREMENT`, `DROP CHECK`, `WITH ROLLUP`, `CHAR_LENGTH`, `DATEDIFF`, `DATE_ADD`, `DATE_FORMAT` |
| [outputs/](outputs/) | Full captured SQLite execution logs |

## Sample Verified Outputs

```text
-- After ON UPDATE CASCADE (10 -> 100) and ON DELETE SET NULL (delete 30)
EmployeeID  EmployeeName  DepartmentID
----------  ------------  ------------
101         Hammad Rizvi  100         
102         Priya Sharma  20          
103         Rahul Verma   NULL        

-- AVG skips NULL vs treating NULL as 0
Total_Bonus  Average_Among_Recipients  Average_Across_All_Staff
-----------  ------------------------  ------------------------
21000        7000.0                    3500.0                  

-- Single-pass pivot without self-joins
Total_Staff  Engineering_Count  HR_Count  Engineering_Payroll
-----------  -----------------  --------  -------------------
6            3                  2         265000             
```

## Run

```bash
python scripts/run_sql.py practice.db chapters/chapter-02-constraints-aggregates-and-functions/01_constraints_and_keys.sql
```
