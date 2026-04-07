-- ============================================================
-- 04 — Daily Revenue with Running Total & Rolling Average
-- Techniques: SUM OVER (UNBOUNDED PRECEDING),
--             AVG OVER (ROWS BETWEEN 6 PRECEDING AND CURRENT ROW),
--             LAG() for day-over-day delta
-- ============================================================

WITH daily_revenue AS (
  SELECT
    DATE(o.order_date)               AS day,
    SUM(oi.quantity * oi.unit_price) AS daily_rev,
    COUNT(DISTINCT o.order_id)       AS order_count
  FROM orders o
  JOIN order_items oi ON oi.order_id = o.order_id
  WHERE o.status = 'completed'
  GROUP BY DATE(o.order_date)
)

SELECT
  day,
  order_count,
  daily_rev,

  -- cumulative revenue from the very first day to current row
  SUM(daily_rev) OVER (
    ORDER BY day
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
  )                                        AS running_total,

  -- 7-day rolling average (today + the 6 days before it)
  -- window shrinks naturally at the start of the series
  ROUND(AVG(daily_rev) OVER (
    ORDER BY day
    ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
  ), 2)                                    AS rolling_7d_avg,

  -- day-over-day change (NULL on the first row — no prior day)
  daily_rev - LAG(daily_rev) OVER (
    ORDER BY day
  )                                        AS dod_change

FROM  daily_revenue
ORDER BY day;