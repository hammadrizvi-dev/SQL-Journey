# Module 04 (Batch 3): Capstone Interview Patterns — Quick Revision Notes

Is final batch ke saath `SQL-Journey` ne **100 CI-Verified Queries** ka milestone complete kiya!

## 1. Median Salary Calculation (Q2)
SQLite aur MySQL me built-in `MEDIAN()` nahi hota. Standard interview pattern:
- `ROW_NUMBER() OVER (ORDER BY salary)` aur `COUNT(*) OVER () AS total_rows` nikalo.
- `WHERE rn IN ((total_rows + 1) / 2, (total_rows + 2) / 2)` se odd/even dono counts ke liye exact middle 1 ya 2 rows mil jaati hain — phir unka `AVG(salary)` exact median hota hai!

## 2. Bench Staff & Zero-Hour Preservation (Q6, Q7)
- `LEFT JOIN` ke saath `COALESCE(SUM(ep.hours_worked), 0)` lagana mat bhoolna warna unallocated employees (`Omar Iqbal`, `Hira Shah`) result se gayab ho jaate hain!

## 3. Window Aggregate Over Grand Total (`SUM(...) OVER ()` — Q10, Q13)
- Ek CTE me `GROUP BY` karne ke baad outer query me `SUM(dept_payroll) OVER ()` lagane se bina extra `CROSS JOIN` ke percentage share nikal aata hai.
