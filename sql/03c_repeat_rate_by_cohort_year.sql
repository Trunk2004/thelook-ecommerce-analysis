WITH ranked AS (
  SELECT
    user_id,
    order_date,
    ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY order_date, order_id) AS n
  FROM `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.order_summary`
),

firsts AS (
  SELECT
    a.user_id,
    a.order_date AS first_date,
    b.order_date AS second_date
  FROM ranked AS a
  LEFT JOIN ranked AS b
    ON a.user_id = b.user_id AND b.n = 2
  WHERE a.n = 1
),

flags AS (
  SELECT
    EXTRACT(YEAR FROM first_date) AS cohort_year,
    DATE_DIFF(second_date, first_date, DAY) AS days_to_second,
    DATE_DIFF(DATE '2026-11-30', first_date, DAY) AS days_observable
  FROM firsts
)

SELECT
  cohort_year,
  COUNT(*) AS customers,
  SAFE_DIVIDE(COUNTIF(days_observable >= 30  AND days_to_second <= 30),
              COUNTIF(days_observable >= 30))  AS repeat_30d,
  SAFE_DIVIDE(COUNTIF(days_observable >= 90  AND days_to_second <= 90),
              COUNTIF(days_observable >= 90))  AS repeat_90d,
  SAFE_DIVIDE(COUNTIF(days_observable >= 180 AND days_to_second <= 180),
              COUNTIF(days_observable >= 180)) AS repeat_180d,
  SAFE_DIVIDE(COUNTIF(days_observable >= 365 AND days_to_second <= 365),
              COUNTIF(days_observable >= 365)) AS repeat_365d
FROM flags
GROUP BY cohort_year
ORDER BY cohort_year