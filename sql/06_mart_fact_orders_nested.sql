CREATE OR REPLACE TABLE `gen-lang-client-0796201923.retailpulse_mart.fact_orders_nested`
PARTITION BY DATE(order_created_at)
CLUSTER BY country, order_status, user_id
OPTIONS(
  require_partition_filter = TRUE
) AS
SELECT
  o.order_id,
  o.user_id,
  COALESCE(u.country, 'Unknown') AS country,
  LOWER(o.status) AS order_status,
  o.created_at AS order_created_at,
  o.num_of_item,
  COUNT(oi.order_item_id) AS line_item_count,
  ROUND(SUM(oi.sale_price), 2) AS order_gross_revenue,
  ROUND(SUM(oi.gross_profit), 2) AS order_gross_profit,
  ROUND(AVG(CAST(oi.order_to_delivery_days AS FLOAT64)), 1) AS avg_delivery_days,
  ARRAY_AGG(
    STRUCT(
      oi.order_item_id,
      oi.product_id,
      oi.distribution_center_id,
      oi.item_status,
      oi.sale_price,
      oi.unit_cost,
      oi.gross_profit,
      oi.order_to_delivery_days
    )
    ORDER BY oi.order_item_id ASC
  ) AS line_items
FROM `gen-lang-client-0796201923.retailpulse_raw.orders` AS o
LEFT JOIN `gen-lang-client-0796201923.retailpulse_raw.users` AS u
  ON o.user_id = u.id
LEFT JOIN `gen-lang-client-0796201923.retailpulse_stg.stg_order_items` AS oi
  ON o.order_id = oi.order_id
WHERE o.order_id IS NOT NULL
  AND o.created_at IS NOT NULL
GROUP BY
  o.order_id,
  o.user_id,
  country,
  order_status,
  o.created_at,
  o.num_of_item;