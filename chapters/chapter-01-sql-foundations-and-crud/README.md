# Chapter 1: SQL Foundations, DDL, DML, DQL & Filtering

Covers relational database architecture, SQL command sub-languages, data types, table creation/modification, data manipulation, NULL logic, filtering operators, and sorting/pagination.

## Files in This Chapter

| File | Topics Covered |
|---|---|
| [01_schema_and_ddl.sql](01_schema_and_ddl.sql) | SQL subsets (`DDL`, `DML`, `DQL`), `NULL` vs `0` vs `''`, floating-point precision, `CREATE TABLE`, cloning, `ALTER TABLE` |
| [02_dml_and_dql_basics.sql](02_dml_and_dql_basics.sql) | All 4 `INSERT` methods, `UPDATE`, `DELETE`, `SELECT` projection, `DISTINCT`, expressions, `COALESCE` |
| [03_filtering_and_sorting.sql](03_filtering_and_sorting.sql) | Three-valued logic, `()` precedence, `IN`, `NOT IN` NULL trap, `BETWEEN`, `LIKE` + `ESCAPE`, `IS NULL`, `ORDER BY`, `LIMIT`/`OFFSET` |
| [mysql_reference.sql](mysql_reference.sql) | MySQL-only commands (`SHOW DATABASES`, `DESCRIBE`, `CREATE TABLE ... LIKE`, `MODIFY`/`AFTER`/`CHANGE`, `TRUNCATE`, `<=>`) |
| [outputs/](outputs/) | Actual terminal outputs captured from running every `.sql` file |

---

## Visual Concepts & Diagrams

### 1. RDBMS Architecture (`Database -> Tables -> Rows & Columns`)

```mermaid
flowchart LR
    DB["Database: CompanyDB"] --> T1["Table: Employees (Degree = 8 columns)"]
    DB --> T2["Table: Departments"]
    T1 --> R1["Row 101: Hammad Rizvi | Dept 10 | Salary 95000"]
    T1 --> R2["Row 102: Priya Sharma | Dept 20 | Salary 65000"]
    T1 --> R3["Row 103: Rahul Verma  | Dept 10 | Salary 80000"]
    T1 --> R4["Row 104: Aman Khan    | Dept NULL | Salary 50000"]
```

- **Schema:** Structural blueprint (tables, column names, types, keys).
- **Degree:** Number of columns in a table (`Employees` has 8 columns).
- **Cardinality:** Number of rows in a table.
- **`NULL` vs `0` vs `''`:** `NULL` means missing/unknown; `0` is a valid number; `''` is a valid empty string. Any arithmetic with `NULL` (`Salary + NULL`) produces `NULL`.

---

### 2. The 5 SQL Command Sub-Languages

```mermaid
flowchart TD
    SQL["SQL Command Subsets"] --> DDL["DDL (Structure): CREATE, ALTER, DROP, TRUNCATE"]
    SQL --> DML["DML (Data Writes): INSERT, UPDATE, DELETE"]
    SQL --> DQL["DQL (Queries): SELECT"]
    SQL --> TCL["TCL (Transactions): START TRANSACTION, COMMIT, ROLLBACK, SAVEPOINT"]
    SQL --> DCL["DCL (Permissions): GRANT, REVOKE"]
```

---

### 3. `DELETE` vs `TRUNCATE` vs `DROP`

| Feature | `DELETE FROM table WHERE ...` | `TRUNCATE TABLE table` | `DROP TABLE table` |
|---|---|---|---|
| Category | DML | DDL | DDL |
| Filter with `WHERE` | Yes | No (removes all rows) | No |
| Table structure kept | Yes | Yes | No (table removed) |
| Rollback inside transaction | Yes | Engine-dependent (auto-commits in MySQL) | Auto-commits in MySQL |
| Resets `AUTO_INCREMENT` | No | Yes | Table gone |

---

### 4. `WHERE` Operator Precedence & Query Pipeline

`NOT` binds first, then `AND`, then `OR`. Always wrap `OR` conditions inside parentheses `(...)`.

```mermaid
flowchart LR
    A["FROM Table"] --> B["WHERE Filter"]
    B --> C["SELECT Expressions / Aliases"]
    C --> D["DISTINCT"]
    D --> E["ORDER BY Sort"]
    E --> F["LIMIT / OFFSET Pagination"]
```

---

## Key Queries & Verified Outputs

### Floating-Point Precision vs Decimal & NULL Checks (`01_schema_and_ddl.sql`)

```text
-- 1.4 NULL vs 0 vs Empty String check
Null_Is_Missing  Zero_Is_Not_Null  Empty_String_Is_Not_Null  Safe_Addition  Null_Propagates
---------------  ----------------  ------------------------  -------------  ---------------
1                0                 0                         5              NULL           

Expected_Decimal  Float_Sum_Expanded      Float_Equals_0_Point_3
----------------  ----------------------  ----------------------
0.30              0.30000000000000000000  0                     
```

Notice `Float_Equals_0_Point_3` evaluates to `0` (`FALSE`) because binary floating point cannot represent `0.1 + 0.2` identically to `0.3`. Always store money in `DECIMAL(p, s)`.

### DML, `DISTINCT`, Aliases & NULL Arithmetic (`02_dml_and_dql_basics.sql`)

```sql
SELECT
    EmployeeName                 AS Employee_Name,
    Salary                       AS Monthly_Pay,
    Salary * 12                  AS "Annual Salary",
    Salary + Bonus               AS Raw_Total_With_Null,
    Salary + COALESCE(Bonus, 0)  AS Safe_Total_Compensation
FROM Staff_Practice
ORDER BY EmployeeID;
```

**Verified Output:**

```text
Employee_Name  Monthly_Pay  Annual Salary  Raw_Total_With_Null  Safe_Total_Compensation
-------------  -----------  -------------  -------------------  -----------------------
Hammad Rizvi   104500       1254000        NULL                 104500                 
Priya Sharma   65000        780000         NULL                 65000                  
Rahul Verma    80000        960000         85000                85000                  
Aman Khan      50000        600000         NULL                 50000                  
```

### Bracket Precedence Bug vs Fix & `NOT IN` NULL Trap (`03_filtering_and_sorting.sql`)

```sql
-- Without brackets: Aman Khan (Dept NULL, Delhi) slips in!
SELECT EmployeeName, DepartmentID, City
FROM Staff_Practice
WHERE DepartmentID = 10 AND City = 'Noida' OR City = 'Delhi';

-- With brackets: strictly Dept 10 in Noida OR Delhi
SELECT EmployeeName, DepartmentID, City
FROM Staff_Practice
WHERE DepartmentID = 10 AND (City = 'Noida' OR City = 'Delhi');
```

**Verified Output:**

```text
-- Without brackets
EmployeeName  DepartmentID  City 
------------  ------------  -----
Hammad Rizvi  10            Noida
Aman Khan     NULL          Delhi

-- With brackets
EmployeeName  DepartmentID  City 
------------  ------------  -----
Hammad Rizvi  10            Noida

-- NOT IN (10, NULL) silently returns 0 rows
EmployeeName
------------
(0 rows)

-- 2nd Highest Distinct Salary (LIMIT 1 OFFSET 1)
Salary
------
80000
```

See full raw logs in [outputs/01_schema_and_ddl_output.txt](outputs/01_schema_and_ddl_output.txt), [outputs/02_dml_and_dql_output.txt](outputs/02_dml_and_dql_output.txt), and [outputs/03_filtering_and_sorting_output.txt](outputs/03_filtering_and_sorting_output.txt).

---

## How to Run Locally

```bash
python scripts/run_sql.py practice.db chapters/chapter-01-sql-foundations-and-crud/01_schema_and_ddl.sql
python scripts/run_sql.py practice.db chapters/chapter-01-sql-foundations-and-crud/02_dml_and_dql_basics.sql
python scripts/run_sql.py practice.db chapters/chapter-01-sql-foundations-and-crud/03_filtering_and_sorting.sql
```
