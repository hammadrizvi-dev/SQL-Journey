<div align="center">

# SQL Journey (MySQL and SQLite)

**Structured SQL practice, interview problem solving, and business analytics queries verified automatically with GitHub Actions.**

![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=flat-square&logo=mysql&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-003B57?style=flat-square&logo=sqlite&logoColor=white)
![SQL CI](https://github.com/hammadrizvi-dev/SQL-Journey/actions/workflows/sql-ci.yml/badge.svg)

</div>

---

## Structure

```text
SQL-Journey/
├── .github/workflows/sql-ci.yml   # Automated SQL verification (116 queries) on every push
├── 01-basics-and-joins/
│   ├── sqlite/                    # 18 queries (01_schema, 02_questions, 03_solutions)
│   ├── mysql/                     # MySQL 8+ compatible schema and solutions
│   └── NOTES.md                   # Quick revision notes
├── 02-ctes-and-subqueries/
│   ├── sqlite/                    # 10 CTE and Subquery problems on HR/Projects schema
│   ├── business-analytics/        # 10 Revenue, Cohort and Retention analytics queries + schema
│   └── NOTES.md                   # Quick revision notes
├── 03-window-functions/
│   ├── sqlite/                    # 10 Ranking, NTILE and Partition window function problems
│   ├── part2-timeseries/          # 10 LAG, LEAD, Running Totals, Moving Averages and Pareto queries
│   └── NOTES.md                   # Quick revision notes (ROW_NUMBER vs RANK vs DENSE_RANK)
├── 04-interview-sql-50/
│   ├── sqlite/                    # Batch 1: 12 Interview patterns (Relational Division, Multi-CTE, Non-Equi Join)
│   ├── batch2-analytics/          # Batch 2: 15 SaaS Analytics and Interview Traps (Cohort Pivot, Consecutive Months)
│   └── batch3-capstone/           # Batch 3: 15 Capstone Queries (Median, Burn Rate, Salary Spread, Audit)
├── 05-ecommerce-case-study/
│   ├── 01_schema_and_seed.sql     # E-Commerce schema, constraints, indexes, views and ACID transaction demo
│   ├── 02_questions.sql           # 16 end-to-end E-Commerce business and ops questions
│   ├── 03_solutions.sql           # 16 verified SQLite solutions (P&L, RFM, Market Basket, Pareto, Cohorts)
│   └── NOTES.md                   # Revision notes (Constraints, Indexes, Views, Transactions)
├── SQL_FINAL_RECAP.md             # Master recap across all 5 modules and 8 interview traps
├── SQL_QUICK_REFERENCE.md         # DDL, DML, constraints, execution order and window cheat sheet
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

## Roadmap (116 / 116 Verified Queries Complete)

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

## Run Locally (Zero Setup with SQLite)

```bash
git clone https://github.com/hammadrizvi-dev/SQL-Journey.git
cd SQL-Journey
sqlite3 practice.db < 01-basics-and-joins/sqlite/01_schema_and_seed.sql
sqlite3 -header -column practice.db < 04-interview-sql-50/batch3-capstone/02_solutions.sql
```

For **MySQL 8+**:
```bash
mysql -u root -p < 01-basics-and-joins/mysql/01_schema_and_seed.sql
mysql -u root -p < 01-basics-and-joins/mysql/02_solutions.sql
```

---

Maintained by [Hammad Rizvi](https://github.com/hammadrizvi-dev) | [Portfolio](https://hammadrizvi.tech/) | [Hammadrizvi346@gmail.com](mailto:Hammadrizvi346@gmail.com)
