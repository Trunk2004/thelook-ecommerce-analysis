WITH sessions AS (
  SELECT
    session_id,
    ANY_VALUE(traffic_source) AS traffic_source,
    COUNT(DISTINCT traffic_source) AS n_sources,
    MIN(created_at) AS session_start,
    MAX(IF(event_type = 'cart', 1, 0)) AS added_to_cart,
    MAX(IF(event_type = 'purchase', 1, 0)) AS purchased,
    MAX(IF(event_type = 'cancel', 1, 0)) AS cancelled_cart
  FROM `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.events`
  GROUP BY session_id
)
SELECT
  traffic_source,
  COUNT(*) AS sessions,
  SUM(added_to_cart) AS carts,
  SUM(purchased) AS purchases,
  SUM(cancelled_cart) AS cart_cancels,
  SAFE_DIVIDE(SUM(added_to_cart), COUNT(*)) AS session_to_cart,
  SAFE_DIVIDE(SUM(purchased), SUM(added_to_cart)) AS cart_to_purchase,
  SAFE_DIVIDE(SUM(purchased), COUNT(*)) AS session_conversion,
  MAX(n_sources) AS max_sources_per_session   -- check: should be 1
FROM sessions
WHERE session_start < TIMESTAMP('2026-12-01')
GROUP BY traffic_source
ORDER BY sessions DESC