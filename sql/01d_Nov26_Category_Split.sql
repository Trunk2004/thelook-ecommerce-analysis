-- Q1d: Which categories drove the Nov 26-30 surge?
-- Compares average daily revenue per category: Nov 1-25 (baseline) vs Nov 26-30 (surge).
WITH items AS (
  SELECT
    DATE(o.created_at) AS order_date,
    p.category,
    oi.sale_price
  FROM `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.order_items` AS oi
  JOIN `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.orders` AS o
    ON o.order_id = oi.order_id
  JOIN `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.products` AS p
    ON p.id = oi.product_id
  WHERE oi.status NOT IN ('Cancelled', 'Returned')
    AND DATE(o.created_at) BETWEEN '2026-11-01' AND '2026-11-30'
),

labeled AS (
  SELECT
    category,
    sale_price,
    IF(order_date >= '2026-11-26', 'surge', 'baseline') AS period
  FROM items
)

SELECT
  category,
  SUM(IF(period = 'baseline', sale_price, 0)) / 25 AS baseline_per_day,
  SUM(IF(period = 'surge', sale_price, 0)) / 5 AS surge_per_day,
  SAFE_DIVIDE(
    SUM(IF(period = 'surge', sale_price, 0)) / 5,
    SUM(IF(period = 'baseline', sale_price, 0)) / 25
  ) AS surge_multiple
FROM labeled
GROUP BY category
ORDER BY surge_multiple DESC