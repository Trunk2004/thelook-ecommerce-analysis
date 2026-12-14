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
)
SELECT
  COUNT(*) AS customers,
  COUNTIF(second_date IS NOT NULL) AS repeat_customers,
  SAFE_DIVIDE(COUNTIF(second_date IS NOT NULL), COUNT(*)) AS repeat_share,
  APPROX_QUANTILES(DATE_DIFF(second_date, first_date, DAY), 4) AS days_to_second_order_quartiles
FROM firsts