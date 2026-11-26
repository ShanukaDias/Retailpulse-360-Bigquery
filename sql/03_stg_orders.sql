CREATE OR REPLACE TABLE `gen-lang-client-0796201923.retailpulse_stg.stg_order_items` AS
SELECT
  oi.id AS order_item_id,
  oi.order_id,
  oi.user_id,
  oi.product_id,
  p.distribution_center_id,
  TRIM(LOWER(oi.status)) AS item_status,
  oi.created_at AS item_created_at,
  oi.shipped_at,
  oi.delivered_at,
  oi.returned_at,
  ROUND(CAST(oi.sale_price AS FLOAT64), 2) AS sale_price,
  ROUND(CAST(p.cost AS FLOAT64), 2) AS unit_cost,
  ROUND(CAST(oi.sale_price AS FLOAT64) - CAST(p.cost AS FLOAT64), 2) AS gross_profit,
  TIMESTAMP_DIFF(oi.delivered_at, oi.shipped_at, HOUR) AS transit_hours,
  CASE
    WHEN oi.delivered_at IS NOT NULL THEN TIMESTAMP_DIFF(oi.delivered_at, oi.created_at, DAY)
    ELSE NULL
  END AS order_to_delivery_days
FROM `gen-lang-client-0796201923.retailpulse_raw.order_items` AS oi
LEFT JOIN `gen-lang-client-0796201923.retailpulse_raw.products` AS p
  ON oi.product_id = p.id
WHERE oi.order_id IS NOT NULL
  AND oi.user_id IS NOT NULL;