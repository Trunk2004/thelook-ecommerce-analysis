WITH p AS (
  SELECT
    DATE_TRUNC(DATE(created_at), MONTH) AS month,
    COUNT(DISTINCT session_id) AS purchase_sessions
  FROM `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.events`
  WHERE event_type = 'purchase'
  GROUP BY month
),
o AS (
  SELECT
    DATE_TRUNC(DATE(created_at), MONTH) AS month,
    COUNT(*) AS orders
  FROM `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.orders`
  GROUP BY month
)
SELECT
  p.month,
  p.purchase_sessions,
  o.orders,
  SAFE_DIVIDE(p.purchase_sessions, o.orders) AS purchases_per_order
FROM p
LEFT JOIN o ON p.month = o.month
WHERE p.month < DATE '2026-12-01'
ORDER BY p.month