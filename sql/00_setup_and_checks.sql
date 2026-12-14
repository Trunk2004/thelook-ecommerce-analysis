-- CREATE OR REPLACE VIEW `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.order_summary` AS
-- SELECT
--   o.order_id,
--   o.user_id,
--   DATE(o.created_at) AS order_date,
--   SUM(oi.sale_price) AS revenue,
--   COUNT(*) AS items
-- FROM `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.orders` AS o
-- JOIN `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.order_items` AS oi
--   ON oi.order_id = o.order_id
-- WHERE oi.status NOT IN ('Cancelled', 'Returned')
-- GROUP BY o.order_id, o.user_id, DATE(o.created_at);
-- SELECT COUNT(*) AS orders_with_multiple_item_dates
-- FROM (
--   SELECT order_id
--   FROM `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.order_items`
--   GROUP BY order_id
--   HAVING COUNT(DISTINCT DATE(created_at)) > 1
-- )
-- SELECT
--   COUNT(*) AS total_orders,
--   COUNTIF(n_dates > 1) AS multi_date_orders,
--   SAFE_DIVIDE(COUNTIF(n_dates > 1), COUNT(*)) AS share
-- FROM (
--   SELECT order_id, COUNT(DISTINCT DATE(created_at)) AS n_dates
--   FROM `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.order_items`
--   GROUP BY order_id
-- )
-- SELECT
--   order_id,
--   COUNT(*) AS items,
--   MIN(created_at) AS first_item,
--   MAX(created_at) AS last_item,
--   TIMESTAMP_DIFF(MAX(created_at), MIN(created_at), DAY) AS days_apart
-- FROM `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.order_items`
-- GROUP BY order_id
-- HAVING COUNT(DISTINCT DATE(created_at)) > 1
-- LIMIT 10
SELECT
  SUM(orders) AS daily_sum,
  (SELECT COUNT(*) FROM `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.order_summary`
   WHERE order_date BETWEEN '2026-10-01' AND '2026-10-31') AS monthly_count
FROM (
  SELECT order_date, COUNT(*) AS orders
  FROM `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.order_summary`
  WHERE order_date BETWEEN '2026-10-01' AND '2026-10-31'
  GROUP BY order_date
)