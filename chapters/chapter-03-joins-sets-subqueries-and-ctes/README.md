# Chapter 03: Joins, Set Operations, Subqueries & CTEs

Covers relational cardinalities (`1:1`, `1:M`, `M:N`), all 6 SQL join types, Fan-Out aggregation bugs, Anti-Joins, Self Joins, Non-Equi joins, `ON` vs `WHERE` traps in `LEFT JOIN`, Set Operations (`UNION`, `INTERSECT`, `EXCEPT`), Subqueries, `EXISTS`, CTEs, and `WITH RECURSIVE` trees.

![Chapter 03 Visual](../../assets/ch3_joins_map.svg)

## Files

| File | Coverage |
|---|---|
| [01_schema_and_seed.sql](01_schema_and_seed.sql) | Unified schema (`Employees`, `Departments`, `Projects`, `Assignments`, `TaxProfiles`, `SalaryGrades`, `Contractors`) |
| [02_joins_and_traps.sql](02_joins_and_traps.sql) | `INNER`, `LEFT`, `RIGHT`, `FULL OUTER`, `CROSS`, Fan-Out CTE fix, Anti-Join, `USING`, Self Joins, Non-Equi, `ON` vs `WHERE` |
| [03_set_operations_subqueries_ctes.sql](03_set_operations_subqueries_ctes.sql) | `UNION ALL`, `INTERSECT`, `EXCEPT`, Scalar/Derived/Correlated subqueries, `NOT EXISTS`, Chained CTEs, `WITH RECURSIVE` |
| [mysql_reference.sql](mysql_reference.sql) | MySQL `FULL OUTER` `UNION` emulation, portable `INTERSECT`, `> ANY`, `> ALL` |
| [outputs/](outputs/) | Full captured SQLite execution logs |

## Sample Verified Outputs

```text
-- Fan-Out Bug (1,000,000) vs Pre-Aggregated CTE Fix (500,000)
Inflated_Budget_Bug: 1000000
Department 10 (IT) Correct Budget: 500000 | StaffCount: 2

-- Correlated Subquery (Employees above own department average)
EmployeeName  DepartmentID  Salary
------------  ------------  ------
Hammad        10            95000 

-- Recursive OrgChart Hierarchy
EmployeeID  EmployeeName  ManagerID  HierarchyLevel
----------  ------------  ---------  --------------
101         Hammad        NULL       1             
102         Priya         101        2             
103         Rahul         101        2             
104         Aman          102        3
```

## Run

```bash
python scripts/run_sql.py practice.db chapters/chapter-03-joins-sets-subqueries-and-ctes/01_schema_and_seed.sql
```
