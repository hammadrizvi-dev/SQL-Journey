# Chapter 2: Constraints, Aggregates, Grouping & Built-In Functions

Covers table integrity rules (`NOT NULL`, `UNIQUE`, `CHECK`, `DEFAULT`, `PRIMARY KEY`, `FOREIGN KEY`), referential actions, aggregate math with `NULL`, `GROUP BY`, `HAVING`, the 7-step query execution pipeline, string/numeric/date functions, `CASE WHEN` pivots, and `NULL` helpers.

## Files in This Chapter

| File | Topics Covered |
|---|---|
| [01_constraints_and_keys.sql](01_constraints_and_keys.sql) | Column rules, `PK`/`FK`, composite keys, named constraints, `ON UPDATE CASCADE` & `ON DELETE SET NULL` |
| [02_aggregates_groupby_having.sql](02_aggregates_groupby_having.sql) | `COUNT(*)` vs `COUNT(col)` vs `COUNT(DISTINCT)`, `AVG` vs `COALESCE`, `GROUP BY`, multi-column groups, rollup total, `HAVING` |
| [03_string_numeric_and_dates.sql](03_string_numeric_and_dates.sql) | Case/Trim/Bytes vs Chars, Email slicing, Padding, Rounding/`CEIL`/`FLOOR`, `NULLIF` safe division, Dates & SARGable bounds |
| [04_case_pivot_and_nulls.sql](04_case_pivot_and_nulls.sql) | Searched & Simple `CASE WHEN`, single-pass pivot aggregation, `COALESCE`, `IFNULL`, `NULLIF` |
| [mysql_reference.sql](mysql_reference.sql) | MySQL-specific `AUTO_INCREMENT`, `DROP CHECK`, `WITH ROLLUP`, `CHAR_LENGTH`, `DATEDIFF`, `DATE_ADD`, `DATE_FORMAT`, `STR_TO_DATE` |
| [outputs/](outputs/) | Actual terminal outputs from running every `.sql` file |

---

## Visual Concepts & Diagrams

### 1. Referential Integrity (`ON UPDATE CASCADE` & `ON DELETE SET NULL`)

```mermaid
flowchart LR
    Parent["Departments_Parent (Dept 10, 20, 30)"] -->|"ON UPDATE CASCADE (10 -> 100)"| Child1["Hammad DepartmentID updates to 100"]
    Parent -->|"ON DELETE SET NULL (Delete Dept 30)"| Child2["Rahul DepartmentID becomes NULL"]
```

---

### 2. SQL Writing Order vs Internal 7-Step Execution Order

```mermaid
flowchart LR
    S1["1. FROM / JOIN"] --> S2["2. WHERE (Row Filter)"]
    S2 --> S3["3. GROUP BY (Buckets)"]
    S3 --> S4["4. HAVING (Bucket Filter)"]
    S4 --> S5["5. SELECT (Aliases & Math)"]
    S5 --> S6["6. ORDER BY"]
    S6 --> S7["7. LIMIT / OFFSET"]
```

- Because `WHERE` runs at **Step 2** and `SELECT` runs at **Step 5**, `SELECT` aliases work in `ORDER BY` (Step 6) but fail in `WHERE`.
- `WHERE` filters individual rows before grouping; `HAVING` filters grouped buckets after `GROUP BY`.

---

### 3. `COUNT(*)` vs `COUNT(col)` vs `AVG(Bonus)` with `NULL`

```mermaid
flowchart TD
    Rows["6 Staff Rows (3 with Bonus, 3 NULL)"] --> C1["COUNT(*) = 6 (Counts all rows)"]
    Rows --> C2["COUNT(Department) = 5 (Skips Aman NULL)"]
    Rows --> C3["AVG(Bonus) = 21000 / 3 = 7000.0 (Ignores NULL)"]
    Rows --> C4["AVG(COALESCE(Bonus, 0)) = 21000 / 6 = 3500.0"]
```

---

## Key Queries & Verified Outputs

### Referential Actions in Action (`01_constraints_and_keys.sql`)

```sql
UPDATE Departments_Parent SET DepartmentID = 100 WHERE DepartmentID = 10;
DELETE FROM Departments_Parent WHERE DepartmentID = 30;
SELECT EmployeeID, EmployeeName, DepartmentID FROM Employees_Constrained ORDER BY EmployeeID;
```

**Verified Output:**

```text
EmployeeID  EmployeeName  DepartmentID
----------  ------------  ------------
101         Hammad Rizvi  100         
102         Priya Sharma  20          
103         Rahul Verma   NULL        
```

### Aggregates, Rollup Total & `HAVING` (`02_aggregates_groupby_having.sql`)

```text
Total_Rows  Assigned_Staff  Unique_Departments
----------  --------------  ------------------
6           5               2                 

Total_Bonus  Average_Among_Recipients  Average_Across_All_Staff  First_Hire_Date  Top_Salary
-----------  ------------------------  ------------------------  ---------------  ----------
21000        7000.0                    3500.0                    2023-04-10       95000     

Department_Label  Total_Pay
----------------  ---------
Unassigned        50000    
Engineering       265000   
HR                135000   
ALL DEPARTMENTS   450000   

Department   Staff_Count  Average_Salary
-----------  -----------  --------------
Engineering  3            88333.33
```

### String, Rounding, Safe Division & SARGable Dates (`03_string_numeric_and_dates.sql`)

```text
Char_Count_Rupee  Byte_Count_UTF8_Rupee
----------------  ---------------------
1                 3                    

Safe_Label            Email_Username  Email_Domain  Padded_ID
--------------------  --------------  ------------  ---------
Hammad Rizvi - Delhi  hammad          company.com   00101    
Priya Sharma          priya           techcorp.in   00102    

Region  TotalSales  OrderCount  Safe_Average_Order
------  ----------  ----------  ------------------
North   5000        10          500.0             
East    1200        0           NULL              

OrderID  OrderDate   Amount
-------  ----------  ------
2        2025-01-01  900   
3        2025-07-15  1200
```

### Single-Pass Pivot & `NULLIF` Cleanup (`04_case_pivot_and_nulls.sql`)

```text
Total_Staff  Engineering_Count  HR_Count  Engineering_Payroll
-----------  -----------------  --------  -------------------
6            3                  2         265000             

EmployeeName  Best_Contact  Safe_Bonus  Clean_City
------------  ------------  ----------  ----------
Hammad        9999000011    10000       Delhi     
Priya         8888111122    0           NULL      
Aman          aman@co.com   0           Pune
```

See complete captured logs inside [outputs/](outputs/).

---

## How to Run Locally

```bash
python scripts/run_sql.py practice.db chapters/chapter-02-constraints-aggregates-and-functions/01_constraints_and_keys.sql
python scripts/run_sql.py practice.db chapters/chapter-02-constraints-aggregates-and-functions/02_aggregates_groupby_having.sql
python scripts/run_sql.py practice.db chapters/chapter-02-constraints-aggregates-and-functions/03_string_numeric_and_dates.sql
python scripts/run_sql.py practice.db chapters/chapter-02-constraints-aggregates-and-functions/04_case_pivot_and_nulls.sql
```
