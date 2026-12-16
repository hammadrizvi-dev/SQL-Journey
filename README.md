<div align="center">

# SQL Journey (MySQL and SQLite)

**Complete 4-Chapter SQL Curriculum + 116 CI-Verified Interview & Analytics Queries.**

![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=flat-square&logo=mysql&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-003B57?style=flat-square&logo=sqlite&logoColor=white)
![SQL CI](https://github.com/hammadrizvi-dev/SQL-Journey/actions/workflows/sql-ci.yml/badge.svg)

</div>

---

## Learning Path (Chapters 01–04)

```mermaid
flowchart LR
    C1["Chapter 1: Foundations, DDL, DML, DQL & Filtering"] --> C2["Chapter 2: Constraints, Aggregates & Built-In Functions"]
    C2 --> C3["Chapter 3: Joins, Set Operations, Subqueries & CTEs"]
    C3 --> C4["Chapter 4: Window Functions, Indexes, ACID & Tuning"]
    C4 --> M5["Modules 01–05: 116 Interview & E-Commerce Case Study Queries"]
```

| Chapter | Focus Areas | Files & Outputs |
|---|---|---|
| **[Chapter 01](chapters/chapter-01-sql-foundations-and-crud/README.md)** | RDBMS basics, 5 SQL subsets, Data types, `CREATE`/`ALTER`/`DROP`, 4 `INSERT` forms, `UPDATE`/`DELETE`, `WHERE`, `()` precedence, `LIKE`, `LIMIT`/`OFFSET` | [SQL & Outputs](chapters/chapter-01-sql-foundations-and-crud/) |
| **[Chapter 02](chapters/chapter-02-constraints-aggregates-and-functions/README.md)** | `PK`/`FK`, `ON UPDATE CASCADE`, `ON DELETE SET NULL`, `COUNT`/`AVG`/`SUM`, `GROUP BY`/`HAVING`, 7-step execution, String/Math/Date/SARGable, `CASE` pivots, `NULLIF` | [SQL & Outputs](chapters/chapter-02-constraints-aggregates-and-functions/) |
| **[Chapter 03](chapters/chapter-03-joins-sets-subqueries-and-ctes/README.md)** | `1:1`/`1:M`/`M:N`, `INNER`/`LEFT`/`RIGHT`/`FULL OUTER`/`CROSS`, Fan-Out fix, Anti-Join, Self Joins, Non-Equi, `ON` vs `WHERE`, `UNION`/`INTERSECT`/`EXCEPT`, Subqueries, CTEs, `WITH RECURSIVE` | [SQL & Outputs](chapters/chapter-03-joins-sets-subqueries-and-ctes/) |
| **[Chapter 04](chapters/chapter-04-windows-indexes-transactions-and-tuning/README.md)** | `OVER()`, Ranking ties, `LAG`/`LEAD`, `LAST_VALUE` frame fix, Running totals & moving averages, Views, B-Tree & composite indexes, Triggers, `SAVEPOINT`/`COMMIT`, ACID, `1NF–3NF`, `EXPLAIN`, SARGable tuning | [SQL & Outputs](chapters/chapter-04-windows-indexes-transactions-and-tuning/) |

---

## Repository Structure

```text
SQL-Journey/
├── .github/workflows/sql-ci.yml                  # Automated SQL verification (116 queries in Modules 01–05) on every push
├── scripts/run_sql.py                            # Zero-setup cross-platform SQLite runner & output formatter
├── chapters/
│   ├── chapter-01-sql-foundations-and-crud/      # Chapter 1 SQL scripts, MySQL reference, outputs & README
│   ├── chapter-02-constraints-aggregates-and-functions/  # Chapter 2 SQL scripts, MySQL reference, outputs & README
│   ├── chapter-03-joins-sets-subqueries-and-ctes/        # Chapter 3 SQL scripts, MySQL reference, outputs & README
│   └── chapter-04-windows-indexes-transactions-and-tuning/ # Chapter 4 SQL scripts, MySQL reference, outputs & README
├── 01-basics-and-joins/                          # Practice Module 01 (SQLite + MySQL, 18 queries)
├── 02-ctes-and-subqueries/                       # Practice Module 02 (HR + Business Analytics, 20 queries)
├── 03-window-functions/                          # Practice Module 03 (Ranking + Time-Series, 20 queries)
├── 04-interview-sql-50/                          # Practice Module 04 (Batches 1–3, 42 queries)
├── 05-ecommerce-case-study/                      # Practice Module 05 (16 end-to-end E-Commerce queries)
├── SQL_FINAL_RECAP.md                            # Recap across practice modules and 8 interview traps
├── SQL_QUICK_REFERENCE.md                        # DDL, DML, constraints, execution order and window cheat sheet
└── README.md
```

## Module 05 E-Commerce Schema (ER Diagram)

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

## Practice Modules (116 Verified Queries)

| Module | Topics | Status |
|---|---|---|
| **01** | Basics, Aggregates, `GROUP BY`, `HAVING`, `JOIN`s, Self-Join, `CASE`, Subqueries (18 queries) | Verified |
| **02** | CTEs (`WITH`), Subqueries and Business Analytics: Revenue, Cohort, Retention (20 queries) | Verified |
| **03 (Part 1)** | Window Functions: `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `NTILE`, `PARTITION BY` (10 queries) | Verified |
| **03 (Part 2)** | Time-Series Window Functions: `LAG`, `LEAD`, Running Totals, 3M Moving Avg, Pareto (10 queries) | Verified |
| **04 (Batch 1)** | Interview SQL Patterns: Relational Division, `PERCENT_RANK`, Non-Equi Joins, Multi-CTE (12 queries) | Verified |
| **04 (Batch 2)** | SaaS Analytics and Traps: Cohort Retention Pivot, Consecutive Months, `NOT EXISTS` (15 queries) | Verified |
| **04 (Batch 3)** | Capstone Interview Patterns: Median Salary, Burn Rate, Workload Tiers, Audit (15 queries) | Verified |
| **05** | End-to-End E-Commerce Case Study: P&L, RFM, Market Basket, Views, Indexes, Transactions (16 queries) | Verified |

## Run Locally (Zero Setup)

Run any Chapter script with Python (`sqlite3` built in):

```bash
git clone https://github.com/hammadrizvi-dev/SQL-Journey.git
cd SQL-Journey
python scripts/run_sql.py practice.db chapters/chapter-01-sql-foundations-and-crud/01_schema_and_ddl.sql
```

Or run the Practice Modules with SQLite / MySQL:

```bash
sqlite3 practice.db < 01-basics-and-joins/sqlite/01_schema_and_seed.sql
sqlite3 -header -column practice.db < 04-interview-sql-50/batch3-capstone/02_solutions.sql
```

```bash
mysql -u root -p < 01-basics-and-joins/mysql/01_schema_and_seed.sql
mysql -u root -p < 01-basics-and-joins/mysql/02_solutions.sql
```

---

Maintained by [Hammad Rizvi](https://github.com/hammadrizvi-dev) | [Portfolio](https://hammadrizvi.tech/) | [Hammadrizvi346@gmail.com](mailto:Hammadrizvi346@gmail.com)
