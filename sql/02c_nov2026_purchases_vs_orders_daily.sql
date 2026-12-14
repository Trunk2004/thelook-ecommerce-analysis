WITH p AS (
  SELECT DATE(created_at) AS day, COUNT(DISTINCT session_id) AS purchase_sessions
  FROM `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.events`
  WHERE event_type = 'purchase'
    AND DATE(created_at) BETWEEN '2026-11-15' AND '2026-11-30'
  GROUP BY day
),
o AS (
  SELECT DATE(created_at) AS day, COUNT(*) AS orders
  FROM `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.orders`
  WHERE DATE(created_at) BETWEEN '2026-11-15' AND '2026-11-30'
  GROUP BY day
)
SELECT p.day, p.purchase_sessions, o.orders,
       SAFE_DIVIDE(p.purchase_sessions, o.orders) AS purchases_per_order
FROM p
LEFT JOIN o ON p.day = o.day
ORDER BY p.day