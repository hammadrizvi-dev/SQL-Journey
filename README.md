<div align="center">

# SQL Journey (MySQL & SQLite)

**End-to-end relational SQL engineering portfolio: structured 4-Chapter curriculum, 54 practice problems, 116 CI-verified interview & analytics queries, and an E-Commerce production case study.**

![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=flat-square&logo=mysql&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-003B57?style=flat-square&logo=sqlite&logoColor=white)
![License: MIT](https://img.shields.io/badge/License-MIT-green.svg?style=flat-square)
![SQL CI](https://github.com/hammadrizvi-dev/SQL-Journey/actions/workflows/sql-ci.yml/badge.svg)

</div>

---

## What This Repository Demonstrates

- **Relational Schema Design (`1NF` to `BCNF`):** Primary/Foreign keys, composite keys, junction tables (`M:N`), `ON DELETE` / `ON UPDATE` referential integrity, and normalization to eliminate data anomalies.
- **Analytical & Recursive SQL:** Multi-stage CTE pipelines, `WITH RECURSIVE` hierarchy trees, `ROW_NUMBER`/`RANK`/`DENSE_RANK`, `LAG`/`LEAD`, custom window frames, and single-pass `CASE WHEN` pivots.
- **Production Reliability & Performance:** `START TRANSACTION` / `SAVEPOINT` / `ROLLBACK` ACID workflows, audit triggers, views, composite B-Tree index design (leftmost prefix), `EXPLAIN QUERY PLAN` / `EXPLAIN`, and SARGable query rewrites.
- **Automated Verification:** Cross-platform Python `sqlite3` verification suite (`scripts/verify_all.py`) covering **7 suites (25 SQL files)** plus GitHub Actions CI verifying **116 practice & case-study queries** on every push.

---

## Track 1: 4-Chapter Curriculum ([chapters/](chapters/README.md))

```mermaid
flowchart LR
    C1["Chapter 01: Foundations, DDL, DML, DQL & Filtering"] --> C2["Chapter 02: Constraints, Aggregates & Built-In Functions"]
    C2 --> C3["Chapter 03: Joins, Set Operations, Subqueries & CTEs"]
    C3 --> C4["Chapter 04: Window Functions, Indexes, ACID & Tuning"]
    C4 --> P["54 Self-Check Problems & 116 Verified Solutions"]
```

| Chapter | Topics & Visual Guides | Runnable SQL & Logs |
|---|---|---|
| **[Chapter 01](chapters/chapter-01-sql-foundations-and-crud/README.md)** | RDBMS architecture, 5 SQL subsets (`DDL/DML/DQL/TCL/DCL`), data types, `CREATE`/`ALTER`/`DROP`, 4 `INSERT` methods, `UPDATE`/`DELETE`, `NULL` math, precedence, `LIKE`, `LIMIT`/`OFFSET` | 3 SQLite + MySQL ref + `outputs/` |
| **[Chapter 02](chapters/chapter-02-constraints-aggregates-and-functions/README.md)** | `PK`/`FK`, composite keys, `ON UPDATE CASCADE`, `ON DELETE SET NULL`, `COUNT`/`AVG`/`SUM`, `GROUP BY`/`HAVING`, 7-step execution, string/math/date/SARGable bounds, `CASE` pivots, `NULLIF` | 4 SQLite + MySQL ref + `outputs/` |
| **[Chapter 03](chapters/chapter-03-joins-sets-subqueries-and-ctes/README.md)** | `1:1`/`1:M`/`M:N`, `INNER`/`LEFT`/`RIGHT`/`FULL OUTER`/`CROSS`, Fan-Out CTE fix, Anti-Join, Self Joins, Non-Equi joins, `ON` vs `WHERE`, `UNION`/`INTERSECT`/`EXCEPT`, Subqueries, `EXISTS`, CTEs, `WITH RECURSIVE` | 3 SQLite + MySQL ref + `outputs/` |
| **[Chapter 04](chapters/chapter-04-windows-indexes-transactions-and-tuning/README.md)** | `OVER()` vs `GROUP BY`, tie ranking, `LAG`/`LEAD`, `LAST_VALUE` frame fix, cumulative & moving averages, Views, B-Tree & composite indexes, Triggers, `SAVEPOINT`/`COMMIT`, `ACID`, Isolation Levels, `1NF–3NF`, `EXPLAIN`, SARGable tuning | 3 SQLite + MySQL ref + `outputs/` |
| **[Practice Bank](chapters/PRACTICE_PROBLEMS.md)** | 54 progressive self-check problems (12 per chapter + 6 end-to-end capstones) and public datasets (`Sakila`, `Classicmodels`, `Chinook`, `dvdrental`) | `CompanyDB` starter DDL |

---

## Track 2: 116 Verified Interview & Case-Study Queries

| Module | Topics | Status |
|---|---|---|
| **[01 — Basics & Joins](01-basics-and-joins/NOTES.md)** | Aggregates, `GROUP BY`, `HAVING`, Joins, Self-Join, `CASE`, Subqueries (18 queries, SQLite + MySQL) | Verified |
| **[02 — CTEs & Analytics](02-ctes-and-subqueries/NOTES.md)** | `WITH` CTEs, Multi-stage Revenue, Cohort & Retention analytics (20 queries) | Verified |
| **[03 — Window Functions](03-window-functions/NOTES.md)** | Ranking (`ROW_NUMBER`/`RANK`/`DENSE_RANK`/`NTILE`) + `LAG`/`LEAD`/Running Totals/Pareto (20 queries) | Verified |
| **[04 — Interview SQL 50](04-interview-sql-50/batch3-capstone/NOTES.md)** | Relational Division, `PERCENT_RANK`, SaaS Cohort Pivot, Consecutive Months, Median, Burn Rate (42 queries) | Verified |
| **[05 — E-Commerce Case Study](05-ecommerce-case-study/NOTES.md)** | End-to-End Constraints, Indexes, Views, ACID Transaction, P&L, RFM & Market Basket (16 queries) | Verified |

### Module 05 E-Commerce Schema (ER Diagram)

```mermaid
erDiagram
    ecom_customers ||--o{ ecom_orders : places
    ecom_orders ||--|{ ecom_order_items : contains
    ecom_products ||--o{ ecom_order_items : ordered_in
    ecom_customers ||--o{ ecom_reviews : writes
    ecom_products ||--o{ ecom_reviews : receives

    ecom_customers {
        int customer_id PK
        text full_name
        text email UK
        text city
        text tier
    }
    ecom_orders {
        int order_id PK
        int customer_id FK
        text order_date
        text status
        real discount_pct
    }
    ecom_order_items {
        int order_item_id PK
        int order_id FK
        int product_id FK
        int quantity
        real unit_sell_price
    }
    ecom_products {
        int product_id PK
        text sku UK
        text product_name
        text category
        real unit_price
    }
    ecom_reviews {
        int review_id PK
        int product_id FK
        int customer_id FK
        int rating
    }
```

---

## Dialect Support (`SQLite 3` vs `MySQL 8+`)

| Feature | SQLite 3 (Zero-Setup Local + CI) | MySQL 8+ (`mysql_reference.sql` & Module 01) |
|---|---|---|
| Identity Keys | `INTEGER PRIMARY KEY AUTOINCREMENT` | `INT PRIMARY KEY AUTO_INCREMENT` |
| Concatenation & Nulls | `||` and `IFNULL` / `COALESCE` | `CONCAT` / `CONCAT_WS` and `<=>` |
| Date Intervals | `DATE(col, '+30 days')`, `JULIANDAY()` | `DATE_ADD()`, `DATEDIFF()`, `TIMESTAMPDIFF()` |
| Full Outer Join | Native `FULL OUTER JOIN` (3.39+) | `LEFT JOIN UNION RIGHT JOIN` |
| Programmability | Triggers (`WHEN ... BEGIN ... END`) | Stored Procedures (`DELIMITER`), UDFs, `GRANT`/`REVOKE` |

---

## Repository Structure

```text
SQL-Journey/
├── .github/workflows/sql-ci.yml      # GitHub Actions CI (verifies Modules 01–05 on every push)
├── scripts/
│   ├── run_sql.py                    # Single-file SQLite runner with formatted table output
│   └── verify_all.py                 # One-command verifier for all 7 suites (25 SQL files)
├── chapters/
│   ├── README.md                     # Curriculum hub
│   ├── PRACTICE_PROBLEMS.md          # 54 self-practice problems + public dataset links
│   ├── chapter-01-sql-foundations-and-crud/
│   ├── chapter-02-constraints-aggregates-and-functions/
│   ├── chapter-03-joins-sets-subqueries-and-ctes/
│   └── chapter-04-windows-indexes-transactions-and-tuning/
├── 01-basics-and-joins/
├── 02-ctes-and-subqueries/
├── 03-window-functions/
├── 04-interview-sql-50/
├── 05-ecommerce-case-study/
├── SQL_FINAL_RECAP.md
├── SQL_QUICK_REFERENCE.md
├── LICENSE
└── README.md
```

---

## Run & Verify Locally

Verify **all Chapters (01–04) and Practice Modules (01–05)** in one command using Python (`sqlite3` built in):

```bash
git clone https://github.com/hammadrizvi-dev/SQL-Journey.git
cd SQL-Journey
python scripts/verify_all.py
```

Run an individual Chapter file and inspect table outputs:

```bash
python scripts/run_sql.py practice.db chapters/chapter-01-sql-foundations-and-crud/01_schema_and_ddl.sql
```

Or run the MySQL Module 01 scripts on MySQL 8+:

```bash
mysql -u root -p < 01-basics-and-joins/mysql/01_schema_and_seed.sql
mysql -u root -p < 01-basics-and-joins/mysql/02_solutions.sql
```

---

Maintained by [Hammad Rizvi](https://github.com/hammadrizvi-dev) | [Portfolio](https://hammadrizvi.tech/) | [Hammadrizvi346@gmail.com](mailto:Hammadrizvi346@gmail.com)
