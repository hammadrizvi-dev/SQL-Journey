<div align="center">

# SQL Journey

**Relational SQL portfolio in MySQL 8+ and SQLite 3 — covering fundamentals, query tuning, transactions, and 116 CI-verified analytics queries.**

![MySQL](https://img.shields.io/badge/MySQL_8+-1e3a5f?style=flat-square&logo=mysql&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite_3-2563eb?style=flat-square&logo=sqlite&logoColor=white)
![License: MIT](https://img.shields.io/badge/License-MIT-0284c7?style=flat-square)
![SQL CI](https://github.com/hammadrizvi-dev/SQL-Journey/actions/workflows/sql-ci.yml/badge.svg)

</div>

---

![SQL Learning & Engineering Track](assets/repo_roadmap.svg)

## Chapters (`01–04`)

| Chapter | Topics | Guide & Logs |
|---|---|---|
| **01** | Relational model, 5 SQL subsets, data types, `CREATE`/`ALTER`/`DROP`, CRUD, `NULL` logic, filtering, `LIMIT`/`OFFSET` | [Chapter 01](chapters/chapter-01-sql-foundations-and-crud/README.md) |
| **02** | Constraints, `PK`/`FK`, `CASCADE`/`SET NULL`, aggregates, `GROUP BY`/`HAVING`, 7-step pipeline, functions, `CASE` pivots | [Chapter 02](chapters/chapter-02-constraints-aggregates-and-functions/README.md) |
| **03** | Cardinality, 6 Join types, Fan-Out fix, Anti-Join, Self Joins, `ON` vs `WHERE`, Set ops, Subqueries, CTEs, `WITH RECURSIVE` | [Chapter 03](chapters/chapter-03-joins-sets-subqueries-and-ctes/README.md) |
| **04** | Window functions, tie ranking, `LAG`/`LEAD`, frames, Views, B-Tree indexes, Triggers, `SAVEPOINT`/ACID, `1NF–3NF`, `EXPLAIN` | [Chapter 04](chapters/chapter-04-windows-indexes-transactions-and-tuning/README.md) |
| **Practice** | 54 self-check prompts (12 per chapter + 6 capstones) and public sample databases | [Practice Bank](chapters/PRACTICE_PROBLEMS.md) |

## Practice Modules (`01–05` — 116 CI-Verified Queries)

| Module | Coverage | Status |
|---|---|---|
| **[01](01-basics-and-joins/NOTES.md)** | Basics, `GROUP BY`, `HAVING`, Joins, Self-Join, `CASE`, Subqueries (18 queries — SQLite + MySQL) | Verified |
| **[02](02-ctes-and-subqueries/NOTES.md)** | `WITH` CTEs, Revenue, Cohort & Retention analytics (20 queries) | Verified |
| **[03](03-window-functions/NOTES.md)** | Ranking (`ROW_NUMBER`, `RANK`, `DENSE_RANK`, `NTILE`), `LAG`/`LEAD`, Moving Avg, Pareto (20 queries) | Verified |
| **[04](04-interview-sql-50/batch3-capstone/NOTES.md)** | Relational Division, SaaS Retention Pivot, Consecutive Months, Median, Burn Rate (42 queries) | Verified |
| **[05](05-ecommerce-case-study/NOTES.md)** | E-Commerce Case Study: Constraints, Indexes, Views, ACID Transaction, P&L, RFM, Market Basket (16 queries) | Verified |

### Module 05 E-Commerce Schema

```mermaid
%%{init: {'theme': 'base', 'themeVariables': { 'primaryColor': '#eff6ff', 'primaryBorderColor': '#2563eb', 'primaryTextColor': '#0f172a', 'lineColor': '#2563eb', 'secondaryColor': '#dbeafe', 'tertiaryColor': '#f8fbff' }}}%%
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

## Quick Start

Verify all **7 suites (25 SQL files)** in one command using Python (`sqlite3` built in):

```bash
git clone https://github.com/hammadrizvi-dev/SQL-Journey.git
cd SQL-Journey
python scripts/verify_all.py
```

Run a single chapter script with formatted table output:

```bash
python scripts/run_sql.py practice.db chapters/chapter-01-sql-foundations-and-crud/01_schema_and_ddl.sql
```

Quick reference sheets: [SQL_QUICK_REFERENCE.md](SQL_QUICK_REFERENCE.md) · [SQL_FINAL_RECAP.md](SQL_FINAL_RECAP.md)

## Visual PDF Handbooks (`docs/`)

| Document | Scope | File |
|---|---|---|
| **5-Page Core Cheat Sheet** | 4 pages of 80% daily & interview SQL + 1 page lookup radar | [SQL_Core_80_Percent_CheatSheet_5_Pages.pdf](docs/SQL_Core_80_Percent_CheatSheet_5_Pages.pdf) |
| **100-Page Visual Handbook** | Full visual curriculum with SVG flowcharts, diagrams & 54 practice problems | [SQL_Master_Handbook_100_Pages.pdf](docs/SQL_Master_Handbook_100_Pages.pdf) |

---

Maintained by [Hammad Rizvi](https://github.com/hammadrizvi-dev) · [Portfolio](https://hammadrizvi.tech/) · [MIT License](LICENSE)
