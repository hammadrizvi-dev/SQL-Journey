# Module 04 (Batch 2): SaaS Analytics & Interview Traps — Quick Revision Notes

Is batch me **15 production-style SaaS analytics aur interview trap queries** hain:

## 1. 3 Sabse Common SQL Traps (Interview Favorites)
1. **`NOT IN` vs `NOT EXISTS` (`NULL` Trap — Q1):**
   - Agar subquery me ek bhi `NULL` aa gaya, to `WHERE customer_id NOT IN (SELECT ...)` **0 rows** return karega!
   - Hamesha **`NOT EXISTS`** use karo — `NULL`-safe aur faster hota hai.
2. **Integer Division Trap (`1.0 *` Fix — Q2, Q6, Q15):**
   - SQLite aur kuch SQL engines me `6000 / 10000` result `0` deta hai.
   - Hamesha **`100.0 * numerator / denominator`** likho.
3. **`CASE WHEN` Horizontal Cohort Pivot (Q3):**
   - `COUNT(DISTINCT CASE WHEN m_off = 1 THEN customer_id END)` se vertical cohort rows ko clean horizontal retention matrix (M0, M1, M2, M3) me convert kar sakte ho.

## 2. Consecutive Months Pattern (`month_idx - LAG(month_idx) = 1` — Q4)
- Date strings `'2026-02'` aur `'2026-01'` par subtraction nahi chalega.
- Year×12 + Month (`month_idx`) banakar `LAG(month_idx)` se subtract karo → `= 1` matlab lagatar agle mahine active!

## 3. Plan Expansion MRR (`amount > LAG(amount)` — Q11)
- Sirf total revenue dekhna kaafi nahi hota — `LAG(amount)` se pata chalta hai ki existing customers ne kitna **expansion revenue** generate kiya!
