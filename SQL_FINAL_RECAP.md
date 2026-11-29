# 🏁 SQL-Journey Final Recap — 116 CI-Verified Queries (Modules 01 → 05)

`SQL-Journey` ab **100% finalized** hai — **5 complete modules** aur **116 verified queries**, jinhe har push par GitHub Actions (`sqlite3 -bail`) automatically test karta hai.

---

## 📊 Complete Module Breakdown

| Module | Focus Area | Queries | Key Concepts Mastered |
|---|---|---:|---|
| **[01 — Basics & Joins](01-basics-and-joins/NOTES.md)** | Dual-Dialect (SQLite + MySQL) | 18 | `INNER`/`LEFT` Joins, Self-Join, `GROUP BY` + `HAVING`, `CASE WHEN`, Correlated Subqueries |
| **[02 — CTEs & Business Analytics](02-ctes-and-subqueries/NOTES.md)** | HR + SaaS Revenue & Cohorts | 20 | `WITH` CTEs, Multi-stage pipelines, Cohort Month Offset, Retention & Refund Realization |
| **[03 — Window Functions](03-window-functions/NOTES.md)** | Ranking & Time-Series | 20 | `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `NTILE`, `LAG`/`LEAD`, Running Totals, 3M Moving Avg, Pareto 80/20 |
| **[04 — Interview SQL 50 (Batches 1–3)](04-interview-sql-50/batch3-capstone/NOTES.md)** | Hard Interview Patterns | 42 | Relational Division, `PERCENT_RANK`, `CUME_DIST`, Non-Equi Self-Joins, Median Salary, Consecutive Months, Burn Rate |
| **[05 — E-Commerce Case Study](05-ecommerce-case-study/NOTES.md)** | End-to-End Production Case Study | 16 | Constraints (`CHECK`/`FK`/`UNIQUE`), Indexes, Views, ACID Transactions, RFM, Market Basket, Category P&L |
| **Total** | **All 5 Modules (CI-Verified)** | **116** | **Zero-Error SQLite + MySQL 8+ Ready** |

---

## 🧠 Top 8 Interview Rules & Traps (Quick Revision Before Interviews)

1. **`WHERE` vs `HAVING`:** `WHERE` rows ko grouping se pehle filter karta hai; `HAVING` `GROUP BY` ke baad aggregate conditions filter karta hai.
2. **`LEFT JOIN` Trap:** Right table par `WHERE r.col = ...` lagane se `LEFT JOIN` silently `INNER JOIN` ban jaata hai — filter ko `ON` clause me rakho ya `COALESCE(..., 0)` use karo.
3. **`NOT IN` vs `NOT EXISTS`:** Agar subquery me ek bhi `NULL` aa gaya to `NOT IN` empty result deta hai. Hamesha `NOT EXISTS` use karo!
4. **Integer Division Trap:** SQLite me `5 / 2 = 2` hota hai! Percentage ya ratio ke liye hamesha `1.0 * a / b` ya `100.0 * a / b` likho.
5. **Window Function `LAST_VALUE()` Frame Trap:** Default frame `RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW` hota hai — pure partition ka last value chahiye to `ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING` likho.
6. **Fan-Out Join Bug:** Do 1-to-many tables ko ek saath join karke `SUM()` karne se numbers multiply ho jaate hain. Pehle har table ko alag CTE me aggregate karo, phir join karo.
7. **Median Without `MEDIAN()`:** `ROW_NUMBER()` + `COUNT(*) OVER ()` nikal kar `WHERE rn IN ((total + 1) / 2, (total + 2) / 2)` par `AVG()` le lo — odd/even dono par exact chalta hai.
8. **Symmetric Pairs Deduplication:** Self-join me `(A, B)` aur `(B, A)` dono na aayein iske liye `a.id < b.id` lagao (Market Basket & Pairwise Comparisons).

---

## ⚙️ Run All 116 Queries Locally in 3 Seconds

```bash
sqlite3 -bail test.db < 01-basics-and-joins/sqlite/01_schema_and_seed.sql
sqlite3 -bail test.db < 01-basics-and-joins/sqlite/03_solutions.sql > /dev/null
sqlite3 -bail test.db < 02-ctes-and-subqueries/sqlite/02_solutions.sql > /dev/null
sqlite3 -bail test.db < 03-window-functions/sqlite/02_solutions.sql > /dev/null
sqlite3 -bail test.db < 04-interview-sql-50/sqlite/02_solutions.sql > /dev/null
sqlite3 -bail test.db < 04-interview-sql-50/batch3-capstone/02_solutions.sql > /dev/null

sqlite3 -bail analytics.db < 02-ctes-and-subqueries/business-analytics/sqlite/01_schema_and_seed.sql
sqlite3 -bail analytics.db < 02-ctes-and-subqueries/business-analytics/sqlite/03_solutions.sql > /dev/null
sqlite3 -bail analytics.db < 03-window-functions/part2-timeseries/02_solutions.sql > /dev/null
sqlite3 -bail analytics.db < 04-interview-sql-50/batch2-analytics/02_solutions.sql > /dev/null

sqlite3 -bail ecommerce.db < 05-ecommerce-case-study/01_schema_and_seed.sql
sqlite3 -bail ecommerce.db < 05-ecommerce-case-study/03_solutions.sql > /dev/null
```
