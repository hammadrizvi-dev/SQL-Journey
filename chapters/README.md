# SQL Curriculum: Chapters 01–04

Structured 4-chapter SQL track progressing from relational fundamentals and CRUD operations through constraints, joins, recursive CTEs, window analytics, ACID transactions, normalization, and query plan tuning.

## Chapter Map

```mermaid
flowchart LR
    C1["Chapter 01: Foundations, DDL, DML, DQL & Filtering"] --> C2["Chapter 02: Constraints, Aggregates & Built-In Functions"]
    C2 --> C3["Chapter 3: Joins, Set Operations, Subqueries & CTEs"]
    C3 --> C4["Chapter 4: Window Functions, Indexes, ACID & Tuning"]
    C4 --> P["Self-Practice Bank (54 Problems)"]
```

| Chapter | Core Concepts | Runnable SQL | Verified Outputs | Guide |
|---|---|---|---|---|
| **01** | RDBMS architecture, 5 SQL subsets, data types, `CREATE`/`ALTER`/`DROP`, 4 `INSERT` methods, `UPDATE`/`DELETE`, `NULL` math, precedence, `LIKE`, `LIMIT`/`OFFSET` | 3 SQLite + MySQL ref | `outputs/` (3 logs) | [Chapter 01 README](chapter-01-sql-foundations-and-crud/README.md) |
| **02** | `PK`/`FK`, composite keys, `ON UPDATE CASCADE`, `ON DELETE SET NULL`, `COUNT`/`AVG`/`SUM`, `GROUP BY`/`HAVING`, 7-step execution, string/math/date/SARGable bounds, `CASE` pivots, `NULLIF` | 4 SQLite + MySQL ref | `outputs/` (4 logs) | [Chapter 02 README](chapter-02-constraints-aggregates-and-functions/README.md) |
| **03** | `1:1`/`1:M`/`M:N` junction table, `INNER`/`LEFT`/`RIGHT`/`FULL OUTER`/`CROSS`, Fan-Out CTE fix, Anti-Join, Self Joins, Non-Equi joins, `ON` vs `WHERE`, `UNION`/`INTERSECT`/`EXCEPT`, Subqueries, `EXISTS`, CTEs, `WITH RECURSIVE` | 3 SQLite + MySQL ref | `outputs/` (3 logs) | [Chapter 03 README](chapter-03-joins-sets-subqueries-and-ctes/README.md) |
| **04** | `OVER()` vs `GROUP BY`, tie ranking, `LAG`/`LEAD`, `LAST_VALUE` frame clause, cumulative & 3-day moving averages, Views, B-Tree & composite indexes, Triggers, `SAVEPOINT`/`COMMIT`, `ACID`, Isolation Levels, `1NF–BCNF`, `EXPLAIN`, SARGable predicates | 3 SQLite + MySQL ref | `outputs/` (3 logs) | [Chapter 04 README](chapter-04-windows-indexes-transactions-and-tuning/README.md) |

## Practice Bank & Datasets

Ready to write queries from scratch without looking at solutions? Open **[PRACTICE_PROBLEMS.md](PRACTICE_PROBLEMS.md)** for 54 progressive prompts across Chapters 01–04, 6 end-to-end capstone challenges, and verified public datasets.

## Run All Chapters Locally

```bash
python scripts/verify_all.py
```
