SELECT
  u.traffic_source,
  COUNTIF(os.order_date < '2026-11-26') / 25 AS baseline_orders_per_day,
  COUNTIF(os.order_date >= '2026-11-26') / 5 AS surge_orders_per_day,
  SAFE_DIVIDE(COUNTIF(os.order_date >= '2026-11-26') / 5,
              COUNTIF(os.order_date < '2026-11-26') / 25) AS surge_multiple
FROM `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.order_summary` AS os
JOIN `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.users` AS u
  ON u.id = os.user_id
WHERE os.order_date BETWEEN '2026-11-01' AND '2026-11-30'
GROUP BY u.traffic_source
ORDER BY surge_multiple DESC