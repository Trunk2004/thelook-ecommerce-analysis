-- WITH daily AS (
--   SELECT order_date, COUNT(*) AS orders, SUM(revenue) AS revenue
--   FROM `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.order_summary`
--   GROUP BY order_date
-- )
-- SELECT
--   d26.order_date AS date_2026,
--   d26.orders AS orders_2026,
--   d25.orders AS orders_2025,
--   d26.revenue AS revenue_2026,
--   d25.revenue AS revenue_2025
-- FROM daily AS d26
-- LEFT JOIN daily AS d25
--   ON d25.order_date = DATE_SUB(d26.order_date, INTERVAL 1 YEAR)
-- WHERE d26.order_date BETWEEN '2026-11-15' AND DATE_SUB(CURRENT_DATE(), INTERVAL 1 DAY)
-- ORDER BY d26.order_date
SELECT DATE(created_at) AS day, COUNT(*) AS all_orders
FROM `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.orders`
WHERE DATE(created_at) BETWEEN '2025-11-15' AND '2025-12-01'
   OR DATE(created_at) BETWEEN '2026-11-15' AND '2026-12-01'
GROUP BY day
ORDER BY day