# Chapter 01: Foundations, DDL, DML, DQL & Filtering

Covers relational schemas, SQL command sub-languages, exact vs floating-point types, table creation/cloning/alteration, CRUD writes, `NULL` arithmetic, operator precedence, pattern matching, and pagination.

![Chapter 01 Visual](../../assets/ch1_sublanguages_pipeline.svg)

## Files

| File | Coverage |
|---|---|
| [01_schema_and_ddl.sql](01_schema_and_ddl.sql) | Sub-languages (`DDL`, `DML`, `DQL`), `NULL` vs `0` vs `''`, float precision, `CREATE`, cloning, `ALTER TABLE` |
| [02_dml_and_dql_basics.sql](02_dml_and_dql_basics.sql) | 4 `INSERT` methods, `UPDATE`, `DELETE`, projection, `DISTINCT`, expressions, `COALESCE` |
| [03_filtering_and_sorting.sql](03_filtering_and_sorting.sql) | Three-valued logic, `()` precedence, `IN`, `NOT IN` NULL trap, `BETWEEN`, `LIKE`/`ESCAPE`, `ORDER BY`, `LIMIT`/`OFFSET` |
| [mysql_reference.sql](mysql_reference.sql) | MySQL-specific syntax (`SHOW DATABASES`, `DESCRIBE`, `CREATE TABLE ... LIKE`, `MODIFY`/`AFTER`, `TRUNCATE`, `<=>`) |
| [outputs/](outputs/) | Full captured SQLite execution logs |

## Sample Verified Outputs

```text
-- 0.1 + 0.2 = 0.3 returns 0 (False) in binary floating point -> use DECIMAL for money
Expected_Decimal  Float_Sum_Expanded      Float_Equals_0_Point_3
----------------  ----------------------  ----------------------
0.30              0.30000000000000000000  0                     

-- Precedence: DepartmentID = 10 AND (City = 'Noida' OR City = 'Delhi')
EmployeeName  DepartmentID  City 
------------  ------------  -----
Hammad Rizvi  10            Noida

-- 2nd Highest Distinct Salary (LIMIT 1 OFFSET 1)
Salary
------
80000
```

## Run

```bash
python scripts/run_sql.py practice.db chapters/chapter-01-sql-foundations-and-crud/01_schema_and_ddl.sql
```
