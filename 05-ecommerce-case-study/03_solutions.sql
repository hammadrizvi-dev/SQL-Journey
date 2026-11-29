-- Module 05: End-to-End E-Commerce Sales Case Study — 16 Verified Solutions
-- Run on ecommerce.db (seeded from 05-ecommerce-case-study/01_schema_and_seed.sql)

-- 1. Executive KPI Snapshot
WITH order_net AS (
    SELECT o.order_id,
           o.status,
           SUM(oi.quantity * oi.unit_sell_price) AS gross_val,
           SUM(oi.quantity * oi.unit_sell_price) * (1.0 - o.discount_pct / 100.0) AS net_val
    FROM ecom_orders o
    JOIN ecom_order_items oi ON oi.order_id = o.order_id
    GROUP BY o.order_id, o.status, o.discount_pct
)
SELECT COUNT(*) AS total_orders,
       SUM(CASE WHEN status IN ('Delivered', 'Shipped') THEN 1 ELSE 0 END) AS valid_orders,
       ROUND(SUM(CASE WHEN status IN ('Delivered', 'Shipped') THEN gross_val ELSE 0 END), 2) AS gmv_valid,
       ROUND(SUM(CASE WHEN status IN ('Delivered', 'Shipped') THEN net_val ELSE 0 END), 2) AS net_revenue_valid,
       ROUND(AVG(CASE WHEN status IN ('Delivered', 'Shipped') THEN net_val END), 2) AS avg_order_value,
       ROUND(100.0 * SUM(CASE WHEN status IN ('Cancelled', 'Returned') THEN 1 ELSE 0 END) / COUNT(*), 2) AS fail_rate_pct
FROM order_net;

-- 2. Monthly Net Revenue, MoM Growth % & Running Total
WITH monthly_rev AS (
    SELECT strftime('%Y-%m', order_date) AS order_month,
           COUNT(*) AS valid_orders,
           ROUND(SUM(net_items_revenue), 2) AS monthly_net_rev
    FROM vw_valid_order_revenue
    GROUP BY order_month
),
with_lag AS (
    SELECT order_month,
           valid_orders,
           monthly_net_rev,
           LAG(monthly_net_rev) OVER (ORDER BY order_month) AS prev_month_rev,
           ROUND(SUM(monthly_net_rev) OVER (
               ORDER BY order_month
               ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
           ), 2) AS cumulative_revenue
    FROM monthly_rev
)
SELECT order_month,
       valid_orders,
       monthly_net_rev,
       prev_month_rev,
       ROUND(100.0 * (monthly_net_rev - prev_month_rev) / prev_month_rev, 2) AS mom_growth_pct,
       cumulative_revenue
FROM with_lag
ORDER BY order_month;

-- 3. 3-Month Rolling Moving Average of Monthly Net Revenue
WITH monthly_rev AS (
    SELECT strftime('%Y-%m', order_date) AS order_month,
           ROUND(SUM(net_items_revenue), 2) AS monthly_net_rev
    FROM vw_valid_order_revenue
    GROUP BY order_month
)
SELECT order_month,
       monthly_net_rev,
       ROUND(AVG(monthly_net_rev) OVER (
           ORDER BY order_month
           ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
       ), 2) AS moving_avg_3m
FROM monthly_rev
ORDER BY order_month;

-- 4. Category P&L Breakdown (Net Revenue, COGS, Gross Profit, Margin %)
SELECT p.category,
       SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.quantity * oi.unit_sell_price * (1.0 - o.discount_pct / 100.0)), 2) AS net_revenue,
       ROUND(SUM(oi.quantity * p.cost_price), 2) AS total_cogs,
       ROUND(
           SUM(oi.quantity * oi.unit_sell_price * (1.0 - o.discount_pct / 100.0))
           - SUM(oi.quantity * p.cost_price),
           2
       ) AS gross_profit,
       ROUND(
           100.0 * (
               SUM(oi.quantity * oi.unit_sell_price * (1.0 - o.discount_pct / 100.0))
               - SUM(oi.quantity * p.cost_price)
           ) / SUM(oi.quantity * oi.unit_sell_price * (1.0 - o.discount_pct / 100.0)),
           2
       ) AS gross_margin_pct
FROM ecom_orders o
JOIN ecom_order_items oi ON oi.order_id = o.order_id
JOIN ecom_products p ON p.product_id = oi.product_id
WHERE o.status IN ('Delivered', 'Shipped')
GROUP BY p.category
ORDER BY gross_profit DESC;

-- 5. Top-2 Best-Selling Products per Category by Net Revenue
WITH prod_sales AS (
    SELECT p.category,
           p.product_name,
           SUM(oi.quantity) AS units_sold,
           ROUND(SUM(oi.quantity * oi.unit_sell_price * (1.0 - o.discount_pct / 100.0)), 2) AS net_revenue
    FROM ecom_orders o
    JOIN ecom_order_items oi ON oi.order_id = o.order_id
    JOIN ecom_products p ON p.product_id = oi.product_id
    WHERE o.status IN ('Delivered', 'Shipped')
    GROUP BY p.category, p.product_id, p.product_name
),
ranked AS (
    SELECT category,
           product_name,
           units_sold,
           net_revenue,
           DENSE_RANK() OVER (PARTITION BY category ORDER BY net_revenue DESC) AS cat_rank
    FROM prod_sales
)
SELECT category,
       cat_rank,
       product_name,
       units_sold,
       net_revenue
FROM ranked
WHERE cat_rank <= 2
ORDER BY category, cat_rank;

-- 6. Customer Tier Performance (Free vs Plus vs VIP)
WITH cust_spend AS (
    SELECT c.customer_id,
           c.tier,
           COUNT(v.order_id) AS valid_orders,
           COALESCE(SUM(v.net_items_revenue), 0) AS net_spend
    FROM ecom_customers c
    LEFT JOIN vw_valid_order_revenue v ON v.customer_id = c.customer_id
    GROUP BY c.customer_id, c.tier
)
SELECT tier,
       COUNT(*) AS total_customers,
       SUM(CASE WHEN valid_orders > 0 THEN 1 ELSE 0 END) AS active_buyers,
       SUM(valid_orders) AS total_valid_orders,
       ROUND(SUM(net_spend), 2) AS tier_net_revenue,
       ROUND(AVG(CASE WHEN valid_orders > 0 THEN net_spend END), 2) AS avg_spend_per_active_buyer
FROM cust_spend
GROUP BY tier
ORDER BY tier_net_revenue DESC;

-- 7. RFM-Style Customer Profile (Reference Date: '2026-05-31')
WITH rfm_base AS (
    SELECT c.customer_id,
           c.full_name,
           c.tier,
           CAST(julianday('2026-05-31') - julianday(MAX(v.order_date)) AS INTEGER) AS recency_days,
           COUNT(v.order_id) AS frequency,
           ROUND(COALESCE(SUM(v.net_items_revenue), 0), 2) AS monetary_net
    FROM ecom_customers c
    LEFT JOIN vw_valid_order_revenue v ON v.customer_id = c.customer_id
    GROUP BY c.customer_id, c.full_name, c.tier
)
SELECT customer_id,
       full_name,
       tier,
       recency_days,
       frequency,
       monetary_net,
       CASE
           WHEN frequency = 0 THEN 'Dormant / Unconverted'
           WHEN frequency >= 3 AND monetary_net >= 12000 THEN 'Champion'
           WHEN frequency >= 2 THEN 'Loyal Repeat'
           ELSE 'New / Single Buyer'
       END AS rfm_segment
FROM rfm_base
ORDER BY monetary_net DESC, frequency DESC;

-- 8. Repeat vs One-Time Buyer Revenue Share
WITH buyer_stats AS (
    SELECT customer_id,
           COUNT(*) AS order_cnt,
           SUM(net_items_revenue) AS cust_rev
    FROM vw_valid_order_revenue
    GROUP BY customer_id
),
grouped AS (
    SELECT CASE
               WHEN order_cnt >= 2 THEN 'Repeat Buyer (2+ Orders)'
               ELSE 'One-Time Buyer (1 Order)'
           END AS buyer_type,
           COUNT(*) AS customer_count,
           ROUND(SUM(cust_rev), 2) AS segment_revenue
    FROM buyer_stats
    GROUP BY buyer_type
)
SELECT buyer_type,
       customer_count,
       segment_revenue,
       ROUND(100.0 * segment_revenue / SUM(segment_revenue) OVER (), 2) AS revenue_share_pct
FROM grouped
ORDER BY segment_revenue DESC;

-- 9. Market Basket Co-Purchase Affinity (Most Frequently Bought Product Pairs)
WITH valid_items AS (
    SELECT DISTINCT oi.order_id,
           oi.product_id,
           p.product_name
    FROM ecom_order_items oi
    JOIN ecom_orders o ON o.order_id = oi.order_id
    JOIN ecom_products p ON p.product_id = oi.product_id
    WHERE o.status IN ('Delivered', 'Shipped')
)
SELECT a.product_name AS product_a,
       b.product_name AS product_b,
       COUNT(*) AS times_bought_together
FROM valid_items a
JOIN valid_items b
  ON a.order_id = b.order_id
 AND a.product_id < b.product_id
GROUP BY a.product_id, a.product_name, b.product_id, b.product_name
HAVING COUNT(*) >= 2
ORDER BY times_bought_together DESC, product_a;

-- 10. Discount Impact Analysis (Full Price vs Discounted)
WITH order_metrics AS (
    SELECT o.order_id,
           o.status,
           CASE WHEN o.discount_pct = 0 THEN 'Full Price (0%)' ELSE 'Discounted (>0%)' END AS pricing_bucket,
           SUM(oi.quantity * oi.unit_sell_price) * (1.0 - o.discount_pct / 100.0) AS net_val
    FROM ecom_orders o
    JOIN ecom_order_items oi ON oi.order_id = o.order_id
    GROUP BY o.order_id, o.status, o.discount_pct
)
SELECT pricing_bucket,
       COUNT(*) AS total_orders,
       SUM(CASE WHEN status IN ('Delivered', 'Shipped') THEN 1 ELSE 0 END) AS valid_orders,
       ROUND(AVG(CASE WHEN status IN ('Delivered', 'Shipped') THEN net_val END), 2) AS valid_aov,
       ROUND(100.0 * SUM(CASE WHEN status IN ('Cancelled', 'Returned') THEN 1 ELSE 0 END) / COUNT(*), 2) AS cancel_return_pct
FROM order_metrics
GROUP BY pricing_bucket
ORDER BY valid_aov DESC;

-- 11. Operational Red Flags: Products with Highest Return/Cancellation Rate
SELECT p.product_id,
       p.product_name,
       p.category,
       COUNT(*) AS order_appearances,
       SUM(CASE WHEN o.status IN ('Cancelled', 'Returned') THEN 1 ELSE 0 END) AS failed_appearances,
       ROUND(
           100.0 * SUM(CASE WHEN o.status IN ('Cancelled', 'Returned') THEN 1 ELSE 0 END) / COUNT(*),
           2
       ) AS fail_rate_pct
FROM ecom_products p
JOIN ecom_order_items oi ON oi.product_id = p.product_id
JOIN ecom_orders o ON o.order_id = oi.order_id
GROUP BY p.product_id, p.product_name, p.category
HAVING COUNT(*) >= 2
   AND SUM(CASE WHEN o.status IN ('Cancelled', 'Returned') THEN 1 ELSE 0 END) > 0
ORDER BY fail_rate_pct DESC, failed_appearances DESC;

-- 12. Dormant Customers & Unsold Products Audit (NOT EXISTS)
SELECT 'Customer (No Valid Order)' AS entity_type,
       c.customer_id AS entity_id,
       c.full_name AS entity_name,
       c.city || ' (' || c.tier || ')' AS detail
FROM ecom_customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM ecom_orders o
    WHERE o.customer_id = c.customer_id
      AND o.status IN ('Delivered', 'Shipped')
)
UNION ALL
SELECT 'Product (Zero Valid Sales)' AS entity_type,
       p.product_id AS entity_id,
       p.product_name AS entity_name,
       p.category || ' (Stock: ' || p.stock_qty || ')' AS detail
FROM ecom_products p
WHERE NOT EXISTS (
    SELECT 1
    FROM ecom_order_items oi
    JOIN ecom_orders o ON o.order_id = oi.order_id
    WHERE oi.product_id = p.product_id
      AND o.status IN ('Delivered', 'Shipped')
)
ORDER BY entity_type, entity_id;

-- 13. Product Rating vs Sales Volume Audit
WITH prod_sales AS (
    SELECT oi.product_id,
           SUM(oi.quantity) AS units_sold,
           ROUND(SUM(oi.quantity * oi.unit_sell_price * (1.0 - o.discount_pct / 100.0)), 2) AS net_revenue
    FROM ecom_order_items oi
    JOIN ecom_orders o ON o.order_id = oi.order_id
    WHERE o.status IN ('Delivered', 'Shipped')
    GROUP BY oi.product_id
),
prod_ratings AS (
    SELECT product_id,
           COUNT(*) AS review_count,
           ROUND(AVG(rating), 2) AS avg_rating
    FROM ecom_reviews
    GROUP BY product_id
)
SELECT p.product_name,
       p.category,
       COALESCE(ps.units_sold, 0) AS units_sold,
       COALESCE(ps.net_revenue, 0.0) AS net_revenue,
       COALESCE(pr.review_count, 0) AS review_count,
       pr.avg_rating
FROM ecom_products p
LEFT JOIN prod_sales ps ON ps.product_id = p.product_id
LEFT JOIN prod_ratings pr ON pr.product_id = p.product_id
ORDER BY net_revenue DESC, avg_rating DESC;

-- 14. City-Level Revenue Concentration & Pareto Cumulative Share (%)
WITH city_rev AS (
    SELECT c.city,
           COUNT(v.order_id) AS valid_orders,
           ROUND(SUM(v.net_items_revenue), 2) AS net_revenue
    FROM ecom_customers c
    JOIN vw_valid_order_revenue v ON v.customer_id = c.customer_id
    GROUP BY c.city
)
SELECT city,
       valid_orders,
       net_revenue,
       ROUND(100.0 * net_revenue / SUM(net_revenue) OVER (), 2) AS rev_share_pct,
       ROUND(100.0 * SUM(net_revenue) OVER (
           ORDER BY net_revenue DESC, city
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) / SUM(net_revenue) OVER (), 2) AS cumulative_share_pct
FROM city_rev
ORDER BY net_revenue DESC, city;

-- 15. View & Margin Verification: List Margin vs Realized Discount-Adjusted Margin
WITH realized AS (
    SELECT oi.product_id,
           SUM(oi.quantity) AS units_sold,
           ROUND(SUM(oi.quantity * oi.unit_sell_price * (1.0 - o.discount_pct / 100.0)), 2) AS realized_rev,
           ROUND(SUM(oi.quantity * p.cost_price), 2) AS realized_cogs
    FROM ecom_order_items oi
    JOIN ecom_orders o ON o.order_id = oi.order_id
    JOIN ecom_products p ON p.product_id = oi.product_id
    WHERE o.status IN ('Delivered', 'Shipped')
    GROUP BY oi.product_id
)
SELECT m.sku,
       m.product_name,
       m.list_margin_pct,
       r.units_sold,
       r.realized_rev,
       ROUND(100.0 * (r.realized_rev - r.realized_cogs) / r.realized_rev, 2) AS realized_margin_pct,
       ROUND(
           100.0 * (r.realized_rev - r.realized_cogs) / r.realized_rev - m.list_margin_pct,
           2
       ) AS discount_erosion_pct
FROM vw_product_margin m
JOIN realized r ON r.product_id = m.product_id
ORDER BY realized_rev DESC;

-- 16. Customer Cohort Retention Matrix (Month 0 to Month 3+)
WITH cohort_activity AS (
    SELECT DISTINCT
           c.customer_id,
           strftime('%Y-%m', c.signup_date) AS cohort_month,
           ((CAST(strftime('%Y', v.order_date) AS INTEGER) - CAST(strftime('%Y', c.signup_date) AS INTEGER)) * 12
            + (CAST(strftime('%m', v.order_date) AS INTEGER) - CAST(strftime('%m', c.signup_date) AS INTEGER))) AS month_offset
    FROM ecom_customers c
    JOIN vw_valid_order_revenue v ON v.customer_id = c.customer_id
)
SELECT cohort_month,
       COUNT(DISTINCT CASE WHEN month_offset = 0 THEN customer_id END) AS m0_buyers,
       COUNT(DISTINCT CASE WHEN month_offset = 1 THEN customer_id END) AS m1_buyers,
       COUNT(DISTINCT CASE WHEN month_offset = 2 THEN customer_id END) AS m2_buyers,
       COUNT(DISTINCT CASE WHEN month_offset >= 3 THEN customer_id END) AS m3_plus_buyers
FROM cohort_activity
GROUP BY cohort_month
ORDER BY cohort_month;
