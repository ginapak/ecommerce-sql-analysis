-- ============================================================
-- E-Commerce SQL Portfolio — Schema
-- Compatible with MySQL 8+ and PostgreSQL 14+
-- ============================================================

-- Drop tables in reverse dependency order (safe re-run)
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS customers;

-- ------------------------------------------------------------
-- customers
-- ------------------------------------------------------------
CREATE TABLE customers (
    customer_id   INT           PRIMARY KEY AUTO_INCREMENT,  -- PostgreSQL: SERIAL PRIMARY KEY
    name          VARCHAR(120)  NOT NULL,
    email         VARCHAR(255)  NOT NULL UNIQUE,
    signup_date   DATE          NOT NULL,
    region        VARCHAR(60)
);

-- ------------------------------------------------------------
-- categories  (supports one level of parent/child nesting)
-- ------------------------------------------------------------
CREATE TABLE categories (
    category_id   INT           PRIMARY KEY AUTO_INCREMENT,
    name          VARCHAR(100)  NOT NULL,
    parent_id     INT           DEFAULT NULL,               -- NULL = top-level category
    FOREIGN KEY (parent_id) REFERENCES categories (category_id)
);

-- ------------------------------------------------------------
-- products
-- ------------------------------------------------------------
CREATE TABLE products (
    product_id    INT             PRIMARY KEY AUTO_INCREMENT,
    name          VARCHAR(200)    NOT NULL,
    category_id   INT             NOT NULL,
    cost          DECIMAL(10, 2)  NOT NULL DEFAULT 0.00,    -- unit cost (COGS)
    FOREIGN KEY (category_id) REFERENCES categories (category_id)
);

-- ------------------------------------------------------------
-- orders
-- ------------------------------------------------------------
CREATE TABLE orders (
    order_id       INT          PRIMARY KEY AUTO_INCREMENT,
    customer_id    INT          NOT NULL,
    order_date     DATE         NOT NULL,
    status         VARCHAR(30)  NOT NULL DEFAULT 'pending', -- pending | completed | refunded | cancelled
    discount_code  VARCHAR(50)  DEFAULT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers (customer_id)
);

-- ------------------------------------------------------------
-- order_items  (line items that make up each order)
-- ------------------------------------------------------------
CREATE TABLE order_items (
    item_id      INT             PRIMARY KEY AUTO_INCREMENT,
    order_id     INT             NOT NULL,
    product_id   INT             NOT NULL,
    quantity     INT             NOT NULL DEFAULT 1,
    unit_price   DECIMAL(10, 2)  NOT NULL,                  -- price at time of purchase
    FOREIGN KEY (order_id)   REFERENCES orders   (order_id),
    FOREIGN KEY (product_id) REFERENCES products (product_id)
);

-- ============================================================
-- Indexes (recommended for query performance)
-- ============================================================
CREATE INDEX idx_orders_customer     ON orders      (customer_id);
CREATE INDEX idx_orders_date         ON orders      (order_date);
CREATE INDEX idx_orders_status       ON orders      (status);
CREATE INDEX idx_order_items_order   ON order_items (order_id);
CREATE INDEX idx_order_items_product ON order_items (product_id);
CREATE INDEX idx_products_category   ON products    (category_id);

-- ============================================================
-- Sample seed data
-- ============================================================

INSERT INTO customers (name, email, signup_date, region) VALUES
    ('Sara Kim',     'sara.kim@example.com',    '2023-11-03', 'West'),
    ('James Obiwan',    'james.obiwan@example.com',   '2023-12-17', 'East'),
    ('Maria Lopez',  'maria.lopez@example.com',     '2024-01-09', 'South'),
    ('Tom Brown',    'tom.brown@example.com',   '2024-02-22', 'West'),
    ('Priya Rao',    'priya.rao@example.com',   '2024-03-05', 'East');

INSERT INTO categories (name, parent_id) VALUES
    ('Electronics', NULL),          -- 1
    ('Apparel',     NULL),          -- 2
    ('Audio',       1),             -- 3  child of Electronics
    ('Wearables',   1);             -- 4  child of Electronics

INSERT INTO products (name, category_id, cost) VALUES
    ('Wireless Buds Pro',  3,  42.00),   -- 1
    ('Smart Watch S3',     4,  95.00),   -- 2
    ('USB-C Hub 7-port',   1,  18.50),   -- 3
    ('Merino Crew Neck',   2,  22.00),   -- 4
    ('Cargo Pants',      2,  19.00);   -- 5

INSERT INTO orders (customer_id, order_date, status, discount_code) VALUES
    (1, '2024-01-15', 'completed', NULL),
    (1, '2024-02-20', 'completed', 'SAVE10'),
    (2, '2024-06-28', 'completed', NULL),
    (3, '2024-03-10', 'completed', NULL),
    (4, '2024-04-02', 'completed', NULL),
    (1, '2024-02-18', 'completed', NULL);

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
    (1, 1, 2,  89.99),
    (1, 3, 1,  34.99),
    (2, 2, 1, 199.99),
    (3, 4, 3,  64.99),
    (3, 5, 2,  44.99),
    (4, 1, 1,  89.99),
    (5, 3, 2,  34.99),
    (6, 2, 1, 199.99),
    (6, 4, 1,  64.99);