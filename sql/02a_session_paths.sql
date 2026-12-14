WITH sessions AS (
  SELECT
    session_id,
    MIN(created_at) AS session_start,
    MAX(IF(event_type = 'home', 1, 0)) AS home,
    MAX(IF(event_type = 'department', 1, 0)) AS department,
    MAX(IF(event_type = 'product', 1, 0)) AS product,
    MAX(IF(event_type = 'cart', 1, 0)) AS cart,
    MAX(IF(event_type = 'purchase', 1, 0)) AS purchase,
    MAX(IF(event_type = 'cancel', 1, 0)) AS cancel
  FROM `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.events`
  GROUP BY session_id
)
SELECT home, department, product, cart, purchase, cancel, COUNT(*) AS sessions
FROM sessions
WHERE session_start < TIMESTAMP('2026-12-01')
GROUP BY home, department, product, cart, purchase, cancel
ORDER BY sessions DESC