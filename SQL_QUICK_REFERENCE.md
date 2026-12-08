# SQL Quick Reference (DDL, DML, Joins, CTEs, Window Functions)

Compact reference sheet compiled from SQL fundamentals practice alongside relational DBMS labs.

## 1. DDL & Table Constraints

| Statement / Constraint | Purpose | Example |
|---|---|---|
| `CREATE TABLE` | Define columns, types, and table rules | `CREATE TABLE users (id INTEGER PRIMARY KEY, email TEXT UNIQUE NOT NULL)` |
| `PRIMARY KEY` | Unique non-null row identifier | `order_id INTEGER PRIMARY KEY` |
| `FOREIGN KEY` | Referential integrity between parent and child tables | `FOREIGN KEY (customer_id) REFERENCES ecom_customers(customer_id)` |
| `CHECK` | Enforces domain bounds before insert/update | `CHECK (rating BETWEEN 1 AND 5)` |
| `DEFAULT` | Fallback value when omitted on `INSERT` | `discount_pct REAL NOT NULL DEFAULT 0` |
| `CREATE INDEX` | Speeds up frequent filter and join predicates | `CREATE INDEX idx_orders_cust ON ecom_orders(customer_id, order_date);` |

## 2. Query Execution Order

```text
FROM / JOIN  -->  WHERE  -->  GROUP BY  -->  HAVING  -->  SELECT  -->  DISTINCT  -->  ORDER BY  -->  LIMIT
```

Key difference: `WHERE` filters raw rows before grouping; `HAVING` filters aggregated groups after `GROUP BY`.

## 3. Essential Joins & Aggregations

- `INNER JOIN`: returns rows matching in both tables.
- `LEFT JOIN`: keeps every row from the left table and fills unmatched right columns with `NULL` (ideal for finding inactive users or zero-order items with `WHERE right.id IS NULL`).
- Core aggregates: `COUNT(*)`, `SUM()`, `AVG()`, `MIN()`, `MAX()` (using `COALESCE(val, 0)` to guard nullable math).

## 4. CTEs & Window Functions

- **CTE (`WITH`)**: Breaks multi-step reporting queries into readable named blocks without polluting schema objects.
- **Ranking**: `ROW_NUMBER()` gives strictly unique integers (`1, 2, 3, 4`); `RANK()` leaves gaps after ties (`1, 2, 2, 4`); `DENSE_RANK()` keeps ranks contiguous (`1, 2, 2, 3`).
- **Offsets & Running Totals**: `LAG()` / `LEAD()` compare adjacent rows; `SUM(x) OVER (PARTITION BY grp ORDER BY dt)` computes running cumulative sums without collapsing rows.
