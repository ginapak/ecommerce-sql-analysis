-- ============================================================
-- 03 — Top Products by Category with Margin
-- Techniques: DENSE_RANK() OVER PARTITION BY, 5-table JOIN,
--             gross margin calc, NULLIF division guard
-- ============================================================

WITH product_stats AS (
  SELECT
    p.product_id,
    p.name                                          AS product_name,
    cat.name                                        AS category,
    SUM(oi.quantity * oi.unit_price)                AS revenue,
    SUM(oi.quantity * p.cost)                       AS cogs,
    SUM(oi.quantity)                                AS units_sold,
    SUM(oi.quantity * (oi.unit_price - p.cost))     AS gross_profit,
    -- NULLIF prevents divide-by-zero if revenue is somehow 0
    ROUND(
      SUM(oi.quantity * (oi.unit_price - p.cost))
      / NULLIF(SUM(oi.quantity * oi.unit_price), 0)
      * 100,
    1)                                              AS margin_pct
  FROM order_items oi
  JOIN orders     o   ON o.order_id    = oi.order_id
  JOIN products   p   ON p.product_id  = oi.product_id
  JOIN categories cat ON cat.category_id = p.category_id
  WHERE o.status = 'completed'
    AND o.order_date >= DATE_SUB(NOW(), INTERVAL 12 MONTH)
  GROUP BY p.product_id, p.name, cat.name
),

ranked AS (
  SELECT
    *,
    -- DENSE_RANK restarts at 1 for each category
    -- ties receive the same rank (no gaps like ROW_NUMBER)
    DENSE_RANK() OVER (
      PARTITION BY category
      ORDER BY     revenue DESC
    ) AS rank_in_category
  FROM product_stats
)

SELECT
  category,
  rank_in_category,
  product_name,
  revenue,
  cogs,
  gross_profit,
  margin_pct,
  units_sold
FROM  ranked
WHERE rank_in_category <= 3          -- change to show more/fewer per category
ORDER BY category, rank_in_category;