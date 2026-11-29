-- Module 05: End-to-End E-Commerce Sales Case Study — Schema, Constraints, Indexes, Views & Seed Data
-- Engine: SQLite 3.25+ (with standard ACID Transaction, CHECK/UNIQUE/FK Constraints, Views & Indexes)

PRAGMA foreign_keys = ON;

DROP VIEW IF EXISTS vw_product_margin;
DROP VIEW IF EXISTS vw_valid_order_revenue;
DROP TABLE IF EXISTS ecom_reviews;
DROP TABLE IF EXISTS ecom_order_items;
DROP TABLE IF EXISTS ecom_orders;
DROP TABLE IF EXISTS ecom_products;
DROP TABLE IF EXISTS ecom_customers;

-- 1. Customers table with UNIQUE email and CHECK tier constraint
CREATE TABLE ecom_customers (
    customer_id INTEGER PRIMARY KEY,
    full_name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    city TEXT NOT NULL,
    tier TEXT NOT NULL CHECK (tier IN ('Free', 'Plus', 'VIP')),
    signup_date TEXT NOT NULL
);

-- 2. Products catalog with cost/price/stock safety constraints
CREATE TABLE ecom_products (
    product_id INTEGER PRIMARY KEY,
    sku TEXT NOT NULL UNIQUE,
    product_name TEXT NOT NULL,
    category TEXT NOT NULL,
    unit_price REAL NOT NULL CHECK (unit_price > 0),
    cost_price REAL NOT NULL CHECK (cost_price >= 0),
    stock_qty INTEGER NOT NULL CHECK (stock_qty >= 0)
);

-- 3. Orders header table
CREATE TABLE ecom_orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    order_date TEXT NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('Delivered', 'Shipped', 'Cancelled', 'Returned')),
    discount_pct REAL NOT NULL DEFAULT 0 CHECK (discount_pct >= 0 AND discount_pct <= 50),
    shipping_fee REAL NOT NULL DEFAULT 0 CHECK (shipping_fee >= 0),
    FOREIGN KEY (customer_id) REFERENCES ecom_customers(customer_id)
);

-- 4. Order line items
CREATE TABLE ecom_order_items (
    order_item_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_sell_price REAL NOT NULL CHECK (unit_sell_price > 0),
    FOREIGN KEY (order_id) REFERENCES ecom_orders(order_id),
    FOREIGN KEY (product_id) REFERENCES ecom_products(product_id)
);

-- 5. Product reviews (one review per customer per product)
CREATE TABLE ecom_reviews (
    review_id INTEGER PRIMARY KEY,
    product_id INTEGER NOT NULL,
    customer_id INTEGER NOT NULL,
    rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
    review_date TEXT NOT NULL,
    FOREIGN KEY (product_id) REFERENCES ecom_products(product_id),
    FOREIGN KEY (customer_id) REFERENCES ecom_customers(customer_id),
    UNIQUE (product_id, customer_id)
);

-- Performance Indexes for common filter/join columns
CREATE INDEX idx_ecom_orders_cust_date ON ecom_orders(customer_id, order_date);
CREATE INDEX idx_ecom_orders_status ON ecom_orders(status);
CREATE INDEX idx_ecom_items_order_prod ON ecom_order_items(order_id, product_id);
CREATE INDEX idx_ecom_products_category ON ecom_products(category);

-- Reusable Analytical Views
CREATE VIEW vw_valid_order_revenue AS
SELECT o.order_id,
       o.customer_id,
       o.order_date,
       o.status,
       o.discount_pct,
       o.shipping_fee,
       ROUND(SUM(oi.quantity * oi.unit_sell_price), 2) AS gross_items_total,
       ROUND(SUM(oi.quantity * oi.unit_sell_price) * (1.0 - o.discount_pct / 100.0), 2) AS net_items_revenue,
       ROUND(SUM(oi.quantity * p.cost_price), 2) AS total_cogs
FROM ecom_orders o
JOIN ecom_order_items oi ON oi.order_id = o.order_id
JOIN ecom_products p ON p.product_id = oi.product_id
WHERE o.status IN ('Delivered', 'Shipped')
GROUP BY o.order_id, o.customer_id, o.order_date, o.status, o.discount_pct, o.shipping_fee;

CREATE VIEW vw_product_margin AS
SELECT p.product_id,
       p.sku,
       p.product_name,
       p.category,
       p.unit_price,
       p.cost_price,
       ROUND(p.unit_price - p.cost_price, 2) AS unit_profit,
       ROUND(100.0 * (p.unit_price - p.cost_price) / p.unit_price, 2) AS list_margin_pct
FROM ecom_products p;

-- Seed Customers (12 customers across Jan-Apr 2026 cohorts)
INSERT INTO ecom_customers (customer_id, full_name, email, city, tier, signup_date) VALUES
    (1,  'Aarav Mehta',    'aarav@example.in',   'Bengaluru', 'VIP',  '2026-01-04'),
    (2,  'Zoya Khan',      'zoya@example.in',    'Delhi',     'VIP',  '2026-01-08'),
    (3,  'Kabir Sharma',   'kabir@example.in',   'Mumbai',    'Plus', '2026-01-15'),
    (4,  'Ananya Verma',   'ananya@example.in',  'Pune',      'Free', '2026-01-21'),
    (5,  'Rohan Nair',     'rohan@example.in',   'Kochi',     'Plus', '2026-02-02'),
    (6,  'Meera Iyer',     'meera@example.in',   'Chennai',   'VIP',  '2026-02-11'),
    (7,  'Vikram Joshi',   'vikram@example.in',  'Jaipur',    'Free', '2026-02-19'),
    (8,  'Sana Siddiqui',  'sana@example.in',    'Lucknow',   'Plus', '2026-03-03'),
    (9,  'Dev Patel',      'dev@example.in',     'Ahmedabad', 'Free', '2026-03-14'),
    (10, 'Nisha Gupta',    'nisha@example.in',   'Noida',     'Plus', '2026-03-22'),
    (11, 'Arjun Malhotra', 'arjun@example.in',   'Gurugram',  'VIP',  '2026-04-05'),
    (12, 'Tara Bose',      'tara@example.in',    'Kolkata',   'Free', '2026-04-18');

-- Seed Products (10 products across 3 categories; product 10 intentionally unsold)
INSERT INTO ecom_products (product_id, sku, product_name, category, unit_price, cost_price, stock_qty) VALUES
    (1,  'EL-101', 'Mechanical Keyboard K2',   'Electronics', 4500.0, 2700.0, 40),
    (2,  'EL-102', 'Wireless Ergonomic Mouse', 'Electronics', 2200.0, 1200.0, 65),
    (3,  'EL-103', 'USB-C 7-in-1 Hub',         'Electronics', 1800.0,  950.0, 50),
    (4,  'EL-104', 'Noise-Cancel Earbuds',     'Electronics', 3500.0, 2100.0, 30),
    (5,  'AC-201', 'Aluminum Laptop Stand',    'Accessories', 1600.0,  750.0, 80),
    (6,  'AC-202', 'Desk Mat XL Wool',         'Accessories',  900.0,  350.0, 95),
    (7,  'AC-203', 'Braided USB-C Cable 2m',   'Accessories',  500.0,  180.0, 150),
    (8,  'HO-301', 'LED Monitor Light Bar',    'Home Office', 2800.0, 1500.0, 35),
    (9,  'HO-302', 'Lumbar Support Cushion',   'Home Office', 1400.0,  650.0, 45),
    (10, 'HO-303', 'Acoustic Desk Divider',    'Home Office', 3200.0, 1900.0, 20);

-- Seed Orders (Jan-May 2026; customers 9 & 12 have no delivered orders)
INSERT INTO ecom_orders (order_id, customer_id, order_date, status, discount_pct, shipping_fee) VALUES
    (101, 1,  '2026-01-06', 'Delivered', 10,  0),
    (102, 2,  '2026-01-10', 'Delivered',  0,  0),
    (103, 3,  '2026-01-18', 'Delivered',  5, 99),
    (104, 4,  '2026-01-24', 'Returned',  15, 99),
    (105, 1,  '2026-02-05', 'Delivered',  0,  0),
    (106, 2,  '2026-02-12', 'Delivered', 10,  0),
    (107, 5,  '2026-02-07', 'Delivered',  0, 99),
    (108, 6,  '2026-02-14', 'Delivered',  5,  0),
    (109, 7,  '2026-02-22', 'Cancelled', 20, 99),
    (110, 1,  '2026-03-04', 'Delivered',  0,  0),
    (111, 5,  '2026-03-09', 'Delivered', 10, 99),
    (112, 6,  '2026-03-15', 'Delivered',  0,  0),
    (113, 8,  '2026-03-11', 'Delivered', 10, 99),
    (114, 9,  '2026-03-19', 'Cancelled', 15, 99),
    (115, 2,  '2026-04-03', 'Delivered',  0,  0),
    (116, 10, '2026-04-08', 'Delivered', 10, 99),
    (117, 11, '2026-04-12', 'Delivered',  5,  0),
    (118, 4,  '2026-04-20', 'Delivered',  0, 99),
    (119, 3,  '2026-04-24', 'Returned',  20, 99),
    (120, 1,  '2026-05-03', 'Delivered',  0,  0),
    (121, 5,  '2026-05-08', 'Delivered',  5, 99),
    (122, 8,  '2026-05-14', 'Delivered',  0, 99),
    (123, 11, '2026-05-19', 'Shipped',    0,  0);

-- Seed Order Items
INSERT INTO ecom_order_items (order_item_id, order_id, product_id, quantity, unit_sell_price) VALUES
    (1,  101, 1, 1, 4500.0),
    (2,  101, 2, 1, 2200.0),
    (3,  101, 6, 1,  900.0),
    (4,  102, 4, 1, 3500.0),
    (5,  102, 5, 1, 1600.0),
    (6,  103, 3, 1, 1800.0),
    (7,  103, 7, 2,  500.0),
    (8,  104, 4, 1, 3500.0),
    (9,  105, 8, 1, 2800.0),
    (10, 105, 6, 1,  900.0),
    (11, 106, 1, 1, 4500.0),
    (12, 106, 5, 1, 1600.0),
    (13, 107, 2, 1, 2200.0),
    (14, 107, 6, 1,  900.0),
    (15, 108, 8, 1, 2800.0),
    (16, 108, 9, 1, 1400.0),
    (17, 109, 4, 1, 3500.0),
    (18, 110, 1, 1, 4500.0),
    (19, 110, 3, 1, 1800.0),
    (20, 111, 5, 1, 1600.0),
    (21, 111, 7, 2,  500.0),
    (22, 112, 2, 1, 2200.0),
    (23, 112, 6, 1,  900.0),
    (24, 113, 8, 1, 2800.0),
    (25, 113, 7, 1,  500.0),
    (26, 114, 9, 1, 1400.0),
    (27, 115, 1, 1, 4500.0),
    (28, 115, 2, 1, 2200.0),
    (29, 116, 3, 1, 1800.0),
    (30, 116, 5, 1, 1600.0),
    (31, 117, 8, 1, 2800.0),
    (32, 117, 1, 1, 4500.0),
    (33, 118, 6, 2,  900.0),
    (34, 118, 7, 1,  500.0),
    (35, 119, 4, 1, 3500.0),
    (36, 120, 2, 1, 2200.0),
    (37, 120, 5, 1, 1600.0),
    (38, 121, 9, 2, 1400.0),
    (39, 122, 3, 1, 1800.0),
    (40, 122, 6, 1,  900.0),
    (41, 123, 8, 1, 2800.0),
    (42, 123, 2, 1, 2200.0);

-- Seed Product Reviews
INSERT INTO ecom_reviews (review_id, product_id, customer_id, rating, review_date) VALUES
    (1, 1, 1, 5, '2026-01-12'),
    (2, 1, 2, 5, '2026-02-18'),
    (3, 1, 11, 4, '2026-04-19'),
    (4, 2, 1, 4, '2026-01-12'),
    (5, 2, 5, 5, '2026-02-12'),
    (6, 2, 6, 4, '2026-03-20'),
    (7, 3, 3, 4, '2026-01-25'),
    (8, 3, 10, 5, '2026-04-14'),
    (9, 4, 2, 3, '2026-01-16'),
    (10, 4, 4, 2, '2026-01-27'),
    (11, 5, 2, 5, '2026-01-16'),
    (12, 5, 5, 4, '2026-03-14'),
    (13, 6, 1, 5, '2026-02-10'),
    (14, 6, 4, 5, '2026-04-25'),
    (15, 8, 1, 5, '2026-02-11'),
    (16, 8, 6, 5, '2026-02-20'),
    (17, 9, 6, 4, '2026-02-21');

-- Atomic Transaction Demo: placing order 124 and decrementing stock safely
BEGIN TRANSACTION;
INSERT INTO ecom_orders (order_id, customer_id, order_date, status, discount_pct, shipping_fee)
VALUES (124, 6, '2026-05-22', 'Delivered', 5, 0);

INSERT INTO ecom_order_items (order_item_id, order_id, product_id, quantity, unit_sell_price)
VALUES (43, 124, 1, 1, 4500.0);

UPDATE ecom_products
SET stock_qty = stock_qty - 1
WHERE product_id = 1;
COMMIT;
