WITH ranked AS (
  SELECT
    user_id, order_date,
    ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY order_date, order_id) AS n
  FROM `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.order_summary`
),
first_two AS (
  SELECT
    user_id,
    MAX(IF(n = 1, order_date, NULL)) AS first_date,
    MAX(IF(n = 2, order_date, NULL)) AS second_date
  FROM ranked
  WHERE n <= 2
  GROUP BY user_id
)
SELECT
  u.traffic_source,
  COUNT(*) AS customers,
  COUNTIF(DATE_DIFF(f.second_date, f.first_date, DAY) <= 365) AS repeated_within_365d,
  ROUND(SAFE_DIVIDE(
    COUNTIF(DATE_DIFF(f.second_date, f.first_date, DAY) <= 365), COUNT(*)), 4) AS repeat_rate_365d
FROM first_two AS f
JOIN `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.users` AS u
  ON u.id = f.user_id
WHERE f.first_date <= DATE_SUB(DATE '2026-11-30', INTERVAL 365 DAY)  -- 365-day window must have fully elapsed
GROUP BY u.traffic_source
ORDER BY customers DESC