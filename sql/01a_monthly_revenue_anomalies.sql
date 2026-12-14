WITH monthly AS (
  SELECT
    DATE_TRUNC(order_date, MONTH) AS month,
    SUM(revenue) AS revenue,
    COUNT(*) AS orders
  FROM `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.order_summary`
  GROUP BY month
),

with_window AS (
  SELECT
    month,
    revenue,
    orders,
    LAG(revenue) OVER (ORDER BY month) AS last_month_revenue,
    AVG(revenue) OVER (
      ORDER BY month
      ROWS BETWEEN 3 PRECEDING AND 1 PRECEDING
    ) AS trailing_avg
  FROM monthly
  WHERE month < DATE_TRUNC(CURRENT_DATE(), MONTH)   
),

with_change AS (                                     
  SELECT
    month,
    revenue,
    orders,
    last_month_revenue,
    trailing_avg,
    SAFE_DIVIDE(revenue - last_month_revenue, last_month_revenue) AS mom_change,
    SAFE_DIVIDE(revenue - trailing_avg, trailing_avg) AS vs_trailing_avg
  FROM with_window
)


SELECT
  *,
  CASE WHEN orders >= 100 AND ABS(vs_trailing_avg) > 0.30
       THEN TRUE ELSE FALSE END AS is_anomaly
FROM with_change
ORDER BY month;
-- SELECT month, revenue, orders, mom_change, vs_trailing_avg
-- FROM with_change
-- WHERE orders >= 100
-- ORDER BY ABS(vs_trailing_avg) DESC
-- LIMIT 10