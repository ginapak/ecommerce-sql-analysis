-- ============================================================
-- 02 — Monthly Cohort Retention
-- Techniques: DATE_TRUNC, self-join, CASE/WHEN pivot
-- ============================================================

-- Step 1: find each customer's acquisition cohort (first order month)
WITH cohorts AS (
  SELECT
    customer_id,
    DATE_TRUNC('month', MIN(order_date))  AS cohort_month
  FROM  orders
  WHERE status = 'completed'
  GROUP BY customer_id
),

-- Step 2: count active customers per cohort per activity month
activity AS (
  SELECT
    c.cohort_month,
    DATE_TRUNC('month', o.order_date)     AS activity_month,
    COUNT(DISTINCT o.customer_id)         AS active_customers,
    -- how many months after acquisition did this activity occur?
    DATEDIFF(
      DATE_TRUNC('month', o.order_date),
      c.cohort_month
    ) / 30                                AS period
  FROM cohorts c
  JOIN orders o
    ON  o.customer_id = c.customer_id
    AND o.status      = 'completed'
  GROUP BY c.cohort_month, activity_month
),

-- Step 3: capture cohort size (period = 0 is the acquisition month)
cohort_sizes AS (
  SELECT cohort_month, active_customers AS cohort_size
  FROM   activity
  WHERE  period = 0
)

-- Step 4: pivot into a retention grid (M0 through M3)
-- Extend by adding more CASE WHEN period = N columns as needed
SELECT
  a.cohort_month,
  cs.cohort_size,
  ROUND(MAX(CASE WHEN a.period = 0
    THEN a.active_customers / NULLIF(cs.cohort_size, 0) * 100 END), 1) AS m0_pct,
  ROUND(MAX(CASE WHEN a.period = 1
    THEN a.active_customers / NULLIF(cs.cohort_size, 0) * 100 END), 1) AS m1_pct,
  ROUND(MAX(CASE WHEN a.period = 2
    THEN a.active_customers / NULLIF(cs.cohort_size, 0) * 100 END), 1) AS m2_pct,
  ROUND(MAX(CASE WHEN a.period = 3
    THEN a.active_customers / NULLIF(cs.cohort_size, 0) * 100 END), 1) AS m3_pct
FROM  activity a
JOIN  cohort_sizes cs ON cs.cohort_month = a.cohort_month
GROUP BY a.cohort_month, cs.cohort_size
ORDER BY a.cohort_month;