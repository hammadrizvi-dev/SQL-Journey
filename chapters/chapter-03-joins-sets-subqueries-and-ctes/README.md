# Chapter 3: Relational Joins, Set Operations, Subqueries & CTEs

Covers relational cardinalities (`1:1`, `1:M`, `M:N`), all 6 SQL join types, the Fan-Out row-multiplication bug, Anti-Joins, Self Joins, Non-Equi range joins, the `ON` vs `WHERE` `LEFT JOIN` trap, vertical Set Operations (`UNION`, `UNION ALL`, `INTERSECT`, `EXCEPT`), Scalar/Derived/Correlated subqueries, `EXISTS`, CTEs, and `WITH RECURSIVE` trees.

## Files in This Chapter

| File | Topics Covered |
|---|---|
| [01_schema_and_seed.sql](01_schema_and_seed.sql) | Unified schema (`Employees`, `Departments`, `Projects`, `Assignments`, `TaxProfiles`, `SalaryGrades`, `Contractors`) with edge cases |
| [02_joins_and_traps.sql](02_joins_and_traps.sql) | `INNER`, `LEFT`, `RIGHT`, `FULL OUTER`, `CROSS`, Fan-Out CTE fix, Anti-Join, `USING`, Self Joins, 3-table chain, Non-Equi, `ON` vs `WHERE` |
| [03_set_operations_subqueries_ctes.sql](03_set_operations_subqueries_ctes.sql) | `UNION ALL`, `INTERSECT`, `EXCEPT`, Scalar/Derived/Correlated subqueries, `NOT EXISTS`, Chained CTEs, `WITH RECURSIVE` numbers & OrgChart |
| [mysql_reference.sql](mysql_reference.sql) | MySQL `FULL OUTER` emulation (`UNION`), portable `INTERSECT`, `> ANY`, `> ALL`, `cte_max_recursion_depth` |
| [outputs/](outputs/) | Actual terminal outputs from executing every `.sql` file |

---

## Visual Concepts & Diagrams

### 1. Relational Schema & Cardinalities (`1:1`, `1:M`, `M:N`)

```mermaid
erDiagram
    Departments ||--o{ Employees : "1 to M"
    Employees ||--o| TaxProfiles : "1 to 1"
    Employees ||--o{ Assignments : "M to N"
    Projects ||--o{ Assignments : "M to N"
```

---

### 2. Why `WHERE` Filter Breaks a `LEFT JOIN` (`ON` vs `WHERE`)

```mermaid
flowchart TD
    L["Employees LEFT JOIN Departments"] --> W1["Filter in WHERE: WHERE Location = 'Delhi'"]
    L --> W2["Filter in ON: AND Location = 'Delhi'"]
    W1 --> R1["Runs AFTER join -> Drops Priya and Aman (2 rows)"]
    W2 --> R2["Matches only Delhi during join -> Keeps all 4 Employees (Priya & Aman stay NULL)"]
```

---

### 3. Recursive CTE Loop & Organization Chart Tree

```mermaid
flowchart LR
    A["Anchor: ManagerID IS NULL (Hammad, Level 1)"] --> B["Recursive Step: Employees JOIN OrgChart ON ManagerID = EmployeeID"]
    B --> C{"0 new rows?"}
    C -- No --> B
    C -- Yes --> D["Stop & Output Full Hierarchy"]
```

---

## Key Queries & Verified Outputs

### Joins, Fan-Out Fix & `ON` vs `WHERE` (`02_joins_and_traps.sql`)

```text
-- LEFT JOIN (All 4 Employees kept)
EmployeeID  EmployeeName  DepartmentStatus
----------  ------------  ----------------
101         Hammad        IT              
102         Priya         HR              
103         Rahul         IT              
104         Aman          Unassigned      

-- Fan-Out Bug (1,000,000) vs CTE Fix (500,000)
Inflated_Budget_Bug
-------------------
1000000            

DepartmentID  DepartmentName  Budget  StaffCount
------------  --------------  ------  ----------
10            IT              500000  2         
20            HR              300000  1         
30            Marketing       250000  0         

-- WHERE Location = 'Delhi' (Drops Priya & Aman)
EmployeeName  DepartmentName
------------  --------------
Hammad        IT            
Rahul         IT            

-- ON ... AND Location = 'Delhi' (Keeps all 4 Employees)
EmployeeName  DepartmentName
------------  --------------
Hammad        IT            
Priya         NULL          
Rahul         IT            
Aman          NULL
```

### Set Operations, Correlated Subqueries & Recursive OrgChart (`03_set_operations_subqueries_ctes.sql`)

```text
-- INTERSECT (Depts with both Employees and Projects)
DepartmentID
------------
10          
20          

-- EXCEPT / NOT EXISTS (Projects with 0 Employees)
DepartmentID  DepartmentName
------------  --------------
30            Marketing     

-- Correlated Subquery (Earning above own department average)
EmployeeName  DepartmentID  Salary
------------  ------------  ------
Hammad        10            95000 

-- Recursive OrgChart Hierarchy Tree
EmployeeID  EmployeeName  ManagerID  HierarchyLevel
----------  ------------  ---------  --------------
101         Hammad        NULL       1             
102         Priya         101        2             
103         Rahul         101        2             
104         Aman          102        3
```

See full raw logs in [outputs/01_schema_output.txt](outputs/01_schema_output.txt), [outputs/02_joins_and_traps_output.txt](outputs/02_joins_and_traps_output.txt), and [outputs/03_sets_subqueries_ctes_output.txt](outputs/03_sets_subqueries_ctes_output.txt).

---

## How to Run Locally

```bash
python scripts/run_sql.py practice.db chapters/chapter-03-joins-sets-subqueries-and-ctes/01_schema_and_seed.sql
python scripts/run_sql.py practice.db chapters/chapter-03-joins-sets-subqueries-and-ctes/02_joins_and_traps.sql
python scripts/run_sql.py practice.db chapters/chapter-03-joins-sets-subqueries-and-ctes/03_set_operations_subqueries_ctes.sql
```
