-- ============================================================
-- 01 — Customer Lifetime Value & Segmentation
-- Techniques: CTE chaining, LEFT JOIN, COALESCE, CASE/WHEN
-- ============================================================

-- Step 1: aggregate spend per customer (completed orders only)
WITH customer_spend AS (
  SELECT
    o.customer_id,
    COUNT(DISTINCT o.order_id)         AS total_orders,
    SUM(oi.quantity * oi.unit_price)   AS lifetime_value,
    MIN(o.order_date)                  AS first_order,
    MAX(o.order_date)                  AS last_order,
    AVG(oi.quantity * oi.unit_price)   AS avg_order_value
  FROM orders o
  JOIN order_items oi ON oi.order_id = o.order_id
  WHERE o.status = 'completed'
  GROUP BY o.customer_id
),

-- Step 2: join to customer profiles and classify into value tiers
segmented AS (
  SELECT
    c.customer_id,
    c.name,
    c.region,
    c.signup_date,
    COALESCE(cs.lifetime_value, 0)  AS ltv,
    COALESCE(cs.total_orders, 0)    AS orders,
    COALESCE(cs.avg_order_value, 0) AS aov,
    CASE
      WHEN cs.lifetime_value >= 5000  THEN 'Champion'
      WHEN cs.lifetime_value >= 1000  THEN 'Loyal'
      WHEN cs.lifetime_value >  0     THEN 'Occasional'
      ELSE                                 'Inactive'
    END                             AS segment,
    -- NULL for customers who have never ordered
    DATEDIFF(NOW(), cs.last_order)  AS days_since_purchase
  FROM customers c
  -- LEFT JOIN preserves customers with zero orders
  LEFT JOIN customer_spend cs ON cs.customer_id = c.customer_id
)

SELECT *
FROM   segmented
ORDER BY ltv DESC;