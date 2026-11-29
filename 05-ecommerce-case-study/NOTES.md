# Module 05: End-to-End E-Commerce Sales Case Study — Notes (Hinglish)

Is final module me humne ek complete **E-Commerce Sales & Operations Analytics** database build kiya hai, jisme sirf `SELECT` queries nahi balki real production database concepts (**Constraints, Indexes, Views, Transactions**) bhi implement kiye hain.

---

## 1. Production Schema & Constraints (`01_schema_and_seed.sql`)
- **`PRIMARY KEY` & `FOREIGN KEY`:** `PRAGMA foreign_keys = ON;` lagane se orphan records (bina valid customer ya product ke order) database level par block ho jaate hain.
- **`CHECK` Constraints:** `discount_pct BETWEEN 0 AND 50`, `rating BETWEEN 1 AND 5`, `stock_qty >= 0`, aur `status IN ('Delivered', 'Shipped', 'Cancelled', 'Returned')` data corruption ko entry time par hi rok dete hain.
- **`UNIQUE` & Composite `UNIQUE`:** `email` aur `sku` globally unique hain, aur `UNIQUE(product_id, customer_id)` ensure karta hai ki ek customer ek product par duplicate review spam na kare.

---

## 2. Performance Indexes (`CREATE INDEX`)
- `idx_ecom_orders_cust_date(customer_id, order_date)` customer-wise order history aur cohort joins ko fast banata hai (full table scan ki jagah index seek).
- **Trade-off yaad rakho:** Indexes `SELECT` / `JOIN` / `WHERE` ko fast karte hain, par har `INSERT` / `UPDATE` par index maintain karne ka thoda write overhead aata hai — isliye sirf high-cardinality filter/join columns par hi indexes lagao.

---

## 3. Reusable Views (`CREATE VIEW`)
- **`vw_valid_order_revenue`:** Cancelled aur Returned orders ko filter karke har valid order ki net discounted revenue aur COGS ek jagah calculate karta hai. Baar-baar har query me `WHERE status IN ('Delivered', 'Shipped')` aur discount formula likhne ki zarurat nahi padti.
- **`vw_product_margin`:** List price vs cost price ka clean margin catalog deta hai, jise Q15 me realized post-discount margin se compare kiya gaya hai (**discount erosion** dekhne ke liye).

---

## 4. ACID Transactions (`BEGIN TRANSACTION ... COMMIT`)
- Seed script ke end me order `124` place karte waqt:
  1. Order header insert hua (`ecom_orders`),
  2. Line item insert hua (`ecom_order_items`),
  3. Product inventory decrement hui (`stock_qty = stock_qty - 1`).
- Agar beech me koi bhi error aaye (jaise `stock_qty < 0` check fail ho), to **`ROLLBACK`** poori transaction ko revert kar deta hai — partial/broken state kabhi save nahi hoti.

---

## 5. 16 Case Study Insights Summary
- **Executive P&L & Revenue (Q1–Q4):** Net revenue (discount ke baad) aur COGS se category-wise **Gross Margin %** nikalna, plus `LAG()` MoM growth aur 3-month rolling moving average.
- **Customer Value & Retention (Q6–Q8, Q16):** VIP/Plus/Free tier spend, **RFM Segmentation** (`julianday()` recency + frequency + monetary), Repeat vs One-Time revenue share, aur Signup Cohort retention matrix.
- **Basket & Ops Red Flags (Q9–Q13):** `a.product_id < b.product_id` se Market Basket co-purchase pairs, Discount vs Full-Price return rate comparison, aur `NOT EXISTS` se dormant customers + unsold inventory audit.
