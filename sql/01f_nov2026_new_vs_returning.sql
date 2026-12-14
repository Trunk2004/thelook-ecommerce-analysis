WITH ranked AS (
  SELECT
    order_date,
    ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY order_date, order_id) AS n
  FROM `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.order_summary`
),

labeled AS (
  SELECT
    n,
    IF(order_date >= DATE '2026-11-26', 'surge', 'baseline') AS period
  FROM ranked
  WHERE order_date BETWEEN DATE '2026-11-01' AND DATE '2026-11-30'
)

SELECT
  period,
  COUNTIF(n = 1) AS first_orders,
  COUNTIF(n > 1) AS repeat_orders,
  SAFE_DIVIDE(COUNTIF(n > 1), COUNT(*)) AS repeat_share,
  COUNTIF(n = 1) / ANY_VALUE(IF(period = 'surge', 5, 25)) AS first_orders_per_day,
  COUNTIF(n > 1) / ANY_VALUE(IF(period = 'surge', 5, 25)) AS repeat_orders_per_day
FROM labeled
GROUP BY period