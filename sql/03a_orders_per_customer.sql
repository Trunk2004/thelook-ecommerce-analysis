WITH user_orders AS (
  SELECT user_id, COUNT(*) AS orders
  FROM `project-a5a6d529-4ad0-45f3-83a.ecommerce_analysis.order_summary`
  GROUP BY user_id
)
SELECT orders, COUNT(*) AS customers
FROM user_orders
GROUP BY orders
ORDER BY orders