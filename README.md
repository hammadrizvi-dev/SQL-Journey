<div align="center">

# 🗄️ SQL Journey (MySQL & SQLite)

**Structured SQL practice, interview problem-solving, and business analytics queries — verified automatically with GitHub Actions.**

![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=flat-square&logo=mysql&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-003B57?style=flat-square&logo=sqlite&logoColor=white)
![SQL CI](https://github.com/hammadrizvi-dev/SQL-Journey/actions/workflows/sql-ci.yml/badge.svg)

</div>

---

## 📂 Structure

```text
SQL-Journey/
├── .github/workflows/sql-ci.yml   # Automated SQL verification (116 queries) on every push
├── 01-basics-and-joins/
│   ├── sqlite/                    # 18 queries (01_schema, 02_questions, 03_solutions)
│   ├── mysql/                     # MySQL 8+ compatible schema & solutions
│   └── NOTES.md                   # Quick revision notes
├── 02-ctes-and-subqueries/
│   ├── sqlite/                    # 10 CTE & Subquery problems on HR/Projects schema
│   ├── business-analytics/        # 10 Revenue, Cohort & Retention analytics queries + schema
│   └── NOTES.md                   # Quick revision notes
├── 03-window-functions/
│   ├── sqlite/                    # 10 Ranking, NTILE & Partition window function problems
│   ├── part2-timeseries/          # 10 LAG, LEAD, Running Totals, Moving Averages & Pareto queries
│   └── NOTES.md                   # Quick revision notes (ROW_NUMBER vs RANK vs DENSE_RANK)
├── 04-interview-sql-50/
│   ├── sqlite/                    # Batch 1: 12 Interview patterns (Relational Division, Multi-CTE, Non-Equi Join)
│   ├── batch2-analytics/          # Batch 2: 15 SaaS Analytics & Interview Traps (Cohort Pivot, Consecutive Months)
│   └── batch3-capstone/           # Batch 3: 15 Capstone Queries (Median, Burn Rate, Salary Spread, Audit)
├── 05-ecommerce-case-study/
│   ├── 01_schema_and_seed.sql     # E-Commerce schema, constraints, indexes, views & ACID transaction demo
│   ├── 02_questions.sql           # 16 end-to-end E-Commerce business & ops questions
│   ├── 03_solutions.sql           # 16 verified SQLite solutions (P&L, RFM, Market Basket, Pareto, Cohorts)
│   └── NOTES.md                   # Hinglish notes (Constraints, Indexes, Views, Transactions)
├── SQL_FINAL_RECAP.md             # Master Hinglish recap across all 5 modules & 8 interview traps
└── README.md
```

## 📈 Roadmap (116 / 116 Verified Queries Complete ✅)

| Module | Topics | Status |
|---|---|---|
| **01** | Basics, Aggregates, `GROUP BY`, `HAVING`, `JOIN`s, Self-Join, `CASE`, Subqueries (18 queries) | ✅ Done |
| **02** | CTEs (`WITH`), Subqueries & Business Analytics — Revenue, Cohort, Retention (20 queries) | ✅ Done |
| **03 (Part 1)** | Window Functions — `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `NTILE`, `PARTITION BY` (10 queries) | ✅ Done |
| **03 (Part 2)** | Time-Series Window Functions — `LAG`, `LEAD`, Running Totals, 3M Moving Avg, Pareto (10 queries) | ✅ Done |
| **04 (Batch 1)** | Interview SQL Patterns — Relational Division, `PERCENT_RANK`, Non-Equi Joins, Multi-CTE (12 queries) | ✅ Done |
| **04 (Batch 2)** | SaaS Analytics & Traps — Cohort Retention Pivot, Consecutive Months, `NOT EXISTS` (15 queries) | ✅ Done |
| **04 (Batch 3)** | Capstone Interview Patterns — Median Salary, Burn Rate, Workload Tiers, Audit (15 queries) | ✅ Done |
| **05** | End-to-End E-Commerce Case Study — P&L, RFM, Market Basket, Views, Indexes, Transactions (16 queries) | ✅ Done |

## ⚙️ Run Locally (Zero Setup with SQLite)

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

<div align="center"><sub>Maintained by <a href="https://github.com/hammadrizvi-dev">Hammad Rizvi</a> • <a href="https://www.linkedin.com/in/hammadrizvi-dev">LinkedIn</a> • <a href="https://hammadrizvi.tech">Portfolio</a></sub></div>
