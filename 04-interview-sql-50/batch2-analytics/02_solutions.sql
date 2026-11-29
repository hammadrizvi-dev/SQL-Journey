-- Module 04 (Batch 2): Interview SQL 50 — SaaS Analytics & Edge-Case Traps (15 Verified Solutions)
-- Run on analytics.db (seeded from 02-ctes-and-subqueries/business-analytics/sqlite/01_schema_and_seed.sql)

-- 1. Zero-completed-order signups (NULL-safe NOT EXISTS pattern)
SELECT c.customer_id,
       c.full_name,
       c.city,
       c.acquisition_channel,
       c.signup_date
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id
      AND o.status = 'Completed'
)
ORDER BY c.signup_date;

-- 2. Monthly revenue realization breakdown (Completed vs Refunded vs Pending)
SELECT strftime('%Y-%m', order_date) AS order_month,
       SUM(CASE WHEN status = 'Completed' THEN amount ELSE 0 END) AS completed_rev,
       SUM(CASE WHEN status = 'Refunded'  THEN amount ELSE 0 END) AS refunded_amt,
       SUM(CASE WHEN status = 'Pending'   THEN amount ELSE 0 END) AS pending_amt,
       ROUND(
           100.0 * SUM(CASE WHEN status = 'Completed' THEN amount ELSE 0 END) / SUM(amount),
           2
       ) AS realization_pct
FROM orders
GROUP BY order_month
ORDER BY order_month;

-- 3. Cohort retention pivot table (Month 0 to Month 3 active paying users)
WITH cohort_activity AS (
    SELECT DISTINCT
           c.customer_id,
           strftime('%Y-%m', c.signup_date) AS cohort_month,
           ((CAST(strftime('%Y', o.order_date) AS INTEGER) - CAST(strftime('%Y', c.signup_date) AS INTEGER)) * 12
            + (CAST(strftime('%m', o.order_date) AS INTEGER) - CAST(strftime('%m', c.signup_date) AS INTEGER))) AS m_off
    FROM customers c
    JOIN orders o ON o.customer_id = c.customer_id
    WHERE o.status = 'Completed'
)
SELECT cohort_month,
       COUNT(DISTINCT CASE WHEN m_off = 0 THEN customer_id END) AS m0_users,
       COUNT(DISTINCT CASE WHEN m_off = 1 THEN customer_id END) AS m1_users,
       COUNT(DISTINCT CASE WHEN m_off = 2 THEN customer_id END) AS m2_users,
       COUNT(DISTINCT CASE WHEN m_off = 3 THEN customer_id END) AS m3_users
FROM cohort_activity
GROUP BY cohort_month
ORDER BY cohort_month;

-- 4. Customers with consecutive active months (month_index - prev_month_index = 1)
WITH active_months AS (
    SELECT DISTINCT
           customer_id,
           (CAST(strftime('%Y', order_date) AS INTEGER) * 12
            + CAST(strftime('%m', order_date) AS INTEGER)) AS month_idx,
           strftime('%Y-%m', order_date) AS order_month
    FROM orders
    WHERE status = 'Completed'
),
with_prev AS (
    SELECT customer_id,
           order_month,
           month_idx,
           LAG(month_idx) OVER (PARTITION BY customer_id ORDER BY month_idx) AS prev_idx
    FROM active_months
)
SELECT DISTINCT c.customer_id,
       c.full_name,
       wp.order_month AS consecutive_month
FROM with_prev wp
JOIN customers c ON c.customer_id = wp.customer_id
WHERE wp.month_idx - wp.prev_idx = 1
ORDER BY c.customer_id, wp.order_month;

-- 5. Top spending customer per city
WITH city_spend AS (
    SELECT c.city,
           c.customer_id,
           c.full_name,
           SUM(o.amount) AS ltv,
           DENSE_RANK() OVER (PARTITION BY c.city ORDER BY SUM(o.amount) DESC) AS city_rank
    FROM customers c
    JOIN orders o ON o.customer_id = c.customer_id
    WHERE o.status = 'Completed'
    GROUP BY c.city, c.customer_id, c.full_name
)
SELECT city, full_name, ltv
FROM city_spend
WHERE city_rank = 1
ORDER BY ltv DESC, city;

-- 6. Plan share of completed orders vs share of completed revenue
WITH plan_totals AS (
    SELECT p.plan_name,
           COUNT(o.order_id) AS completed_orders,
           SUM(o.amount) AS plan_revenue
    FROM plans p
    JOIN orders o ON o.plan_id = p.plan_id
    WHERE o.status = 'Completed'
    GROUP BY p.plan_id, p.plan_name
)
SELECT plan_name,
       completed_orders,
       ROUND(100.0 * completed_orders / SUM(completed_orders) OVER (), 2) AS order_share_pct,
       plan_revenue,
       ROUND(100.0 * plan_revenue / SUM(plan_revenue) OVER (), 2) AS revenue_share_pct
FROM plan_totals
ORDER BY plan_revenue DESC;

-- 7. Days from signup to first completed purchase per customer
WITH first_purchase AS (
    SELECT c.customer_id,
           c.full_name,
           c.signup_date,
           MIN(o.order_date) AS first_order_date
    FROM customers c
    JOIN orders o ON o.customer_id = c.customer_id
    WHERE o.status = 'Completed'
    GROUP BY c.customer_id, c.full_name, c.signup_date
)
SELECT customer_id,
       full_name,
       signup_date,
       first_order_date,
       CAST(julianday(first_order_date) - julianday(signup_date) AS INTEGER) AS days_to_convert
FROM first_purchase
ORDER BY days_to_convert ASC, customer_id;

-- 8. Rolling 2-order moving average spend per customer
SELECT c.customer_id,
       c.full_name,
       o.order_date,
       o.amount,
       ROUND(
           AVG(o.amount) OVER (
               PARTITION BY o.customer_id
               ORDER BY o.order_date ASC, o.order_id ASC
               ROWS BETWEEN 1 PRECEDING AND CURRENT ROW
           ),
           2
       ) AS rolling_2_order_avg
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.status = 'Completed'
ORDER BY c.customer_id, o.order_date, o.order_id;

-- 9. High-value repeat buyers (>= 3 completed orders AND avg order >= 2500)
SELECT c.customer_id,
       c.full_name,
       COUNT(o.order_id) AS completed_orders,
       ROUND(AVG(o.amount), 2) AS avg_order_amount,
       SUM(o.amount) AS total_spend
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
WHERE o.status = 'Completed'
GROUP BY c.customer_id, c.full_name
HAVING COUNT(o.order_id) >= 3
   AND AVG(o.amount) >= 2500
ORDER BY total_spend DESC;

-- 10. Refund rate % by acquisition channel
SELECT c.acquisition_channel,
       COUNT(o.order_id) AS total_orders,
       SUM(CASE WHEN o.status = 'Refunded' THEN 1 ELSE 0 END) AS refunded_orders,
       ROUND(
           100.0 * SUM(CASE WHEN o.status = 'Refunded' THEN 1 ELSE 0 END) / COUNT(o.order_id),
           2
       ) AS refund_rate_pct
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.acquisition_channel
ORDER BY refund_rate_pct DESC, total_orders DESC;

-- 11. Monthly expansion revenue from plan upgrades
WITH ordered_plans AS (
    SELECT o.customer_id,
           strftime('%Y-%m', o.order_date) AS order_month,
           o.amount,
           LAG(o.amount) OVER (
               PARTITION BY o.customer_id
               ORDER BY o.order_date ASC, o.order_id ASC
           ) AS prev_amount
    FROM orders o
    WHERE o.status = 'Completed'
)
SELECT order_month,
       SUM(CASE WHEN prev_amount IS NOT NULL AND amount > prev_amount THEN amount - prev_amount ELSE 0 END) AS expansion_mrr,
       COUNT(CASE WHEN prev_amount IS NOT NULL AND amount > prev_amount THEN 1 END) AS upgrade_count
FROM ordered_plans
GROUP BY order_month
ORDER BY order_month;

-- 12. Monthly revenue vs overall average month benchmark
WITH monthly_rev AS (
    SELECT strftime('%Y-%m', order_date) AS order_month,
           SUM(amount) AS monthly_revenue
    FROM orders
    WHERE status = 'Completed'
    GROUP BY order_month
)
SELECT order_month,
       monthly_revenue,
       ROUND(AVG(monthly_revenue) OVER (), 2) AS overall_avg_monthly_rev,
       ROUND(monthly_revenue - AVG(monthly_revenue) OVER (), 2) AS variance_from_avg
FROM monthly_rev
ORDER BY order_month;

-- 13. Second highest lifetime spend per acquisition channel
WITH channel_ltv AS (
    SELECT c.acquisition_channel,
           c.customer_id,
           c.full_name,
           SUM(o.amount) AS ltv,
           DENSE_RANK() OVER (
               PARTITION BY c.acquisition_channel
               ORDER BY SUM(o.amount) DESC
           ) AS channel_rank
    FROM customers c
    JOIN orders o ON o.customer_id = c.customer_id
    WHERE o.status = 'Completed'
    GROUP BY c.acquisition_channel, c.customer_id, c.full_name
)
SELECT acquisition_channel, full_name, ltv
FROM channel_ltv
WHERE channel_rank = 2
ORDER BY ltv DESC;

-- 14. Inactive days since last completed order (as of 2026-05-31)
WITH last_active AS (
    SELECT c.customer_id,
           c.full_name,
           c.city,
           MAX(o.order_date) AS last_order_date
    FROM customers c
    JOIN orders o ON o.customer_id = c.customer_id
    WHERE o.status = 'Completed'
    GROUP BY c.customer_id, c.full_name, c.city
)
SELECT customer_id,
       full_name,
       city,
       last_order_date,
       CAST(julianday('2026-05-31') - julianday(last_order_date) AS INTEGER) AS days_since_last_order
FROM last_active
ORDER BY days_since_last_order DESC, customer_id;

-- 15. Executive Acquisition Channel Scorecard (Multi-CTE)
WITH signups AS (
    SELECT acquisition_channel,
           COUNT(*) AS total_signups
    FROM customers
    GROUP BY acquisition_channel
),
channel_rev AS (
    SELECT c.acquisition_channel,
           COUNT(DISTINCT o.customer_id) AS paying_buyers,
           COALESCE(SUM(o.amount), 0) AS total_revenue
    FROM customers c
    LEFT JOIN orders o ON o.customer_id = c.customer_id AND o.status = 'Completed'
    GROUP BY c.acquisition_channel
)
SELECT s.acquisition_channel,
       s.total_signups,
       cr.paying_buyers,
       cr.total_revenue,
       ROUND(1.0 * cr.total_revenue / s.total_signups, 2) AS revenue_per_signup
FROM signups s
JOIN channel_rev cr ON cr.acquisition_channel = s.acquisition_channel
ORDER BY cr.total_revenue DESC;
