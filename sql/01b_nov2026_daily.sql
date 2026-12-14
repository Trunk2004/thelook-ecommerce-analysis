SELECT
  order_date AS day,
  COUNT(*) AS orders,
  SUM(revenue) AS revenue,
  SAFE_DIVIDE(SUM(revenue), COUNT(*)) AS avg_order_value
FROM `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.order_summary`
WHERE order_date BETWEEN '2026-10-01' AND '2026-11-30'
GROUP BY day
ORDER BY day