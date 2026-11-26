CREATE OR REPLACE TABLE `gen-lang-client-0796201923.retailpulse_mart.ml_customer_features` AS
WITH max_ref AS (
  SELECT MAX(order_created_at) AS ref_timestamp
  FROM `gen-lang-client-0796201923.retailpulse_mart.fact_orders_nested`
  WHERE DATE(order_created_at) >= '2000-01-01'
),
order_stats AS (
  SELECT
    user_id,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNTIF(order_status = 'complete') AS completed_orders,
    COUNTIF(order_status = 'returned') AS returned_orders,
    ROUND(SUM(IF(order_status = 'complete', order_gross_revenue, 0)), 2) AS total_spend,
    ROUND(AVG(IF(order_status = 'complete', order_gross_revenue, NULL)), 2) AS avg_order_value,
    MIN(order_created_at) AS first_order_at,
    MAX(order_created_at) AS last_order_at
  FROM `gen-lang-client-0796201923.retailpulse_mart.fact_orders_nested`
  WHERE DATE(order_created_at) >= '2000-01-01'
  GROUP BY user_id
),
session_stats AS (
  SELECT
    user_id,
    COUNT(*) AS total_sessions,
    ROUND(AVG(session_duration_sec), 1) AS avg_session_sec,
    SUM(product_views) AS total_product_views,
    SUM(cart_adds) AS total_cart_adds,
    COUNTIF(abandoned_cart_flag) AS abandoned_carts
  FROM `gen-lang-client-0796201923.retailpulse_stg.stg_clickstream_sessions`
  WHERE user_id IS NOT NULL
  GROUP BY user_id
),
base_features AS (
  SELECT
    c.user_id,
    c.country,
    c.gender,
    c.age,
    c.traffic_source,
    COALESCE(o.total_orders, 0) AS total_orders,
    COALESCE(o.completed_orders, 0) AS completed_orders,
    ROUND(SAFE_DIVIDE(o.returned_orders, o.total_orders), 3) AS return_rate,
    COALESCE(o.total_spend, 0) AS total_spend,
    COALESCE(o.avg_order_value, 0) AS avg_order_value,
    COALESCE(TIMESTAMP_DIFF(m.ref_timestamp, o.last_order_at, DAY), 999) AS recency_days,
    COALESCE(TIMESTAMP_DIFF(o.last_order_at, o.first_order_at, DAY), 0) AS customer_tenure_days,
    COALESCE(s.total_sessions, 0) AS total_sessions,
    COALESCE(s.avg_session_sec, 0) AS avg_session_sec,
    COALESCE(s.total_product_views, 0) AS total_product_views,
    COALESCE(s.abandoned_carts, 0) AS abandoned_carts
  FROM `gen-lang-client-0796201923.retailpulse_mart.dim_customers` AS c
  CROSS JOIN max_ref AS m
  LEFT JOIN order_stats AS o
    ON c.user_id = o.user_id
  LEFT JOIN session_stats AS s
    ON c.user_id = s.user_id
  WHERE o.total_orders > 0
),
with_median AS (
  SELECT
    *,
    PERCENTILE_CONT(recency_days, 0.5) OVER () AS median_recency_days
  FROM base_features
)
SELECT
  user_id,
  country,
  gender,
  age,
  traffic_source,
  total_orders,
  completed_orders,
  return_rate,
  total_spend,
  avg_order_value,
  recency_days,
  customer_tenure_days,
  total_sessions,
  avg_session_sec,
  total_product_views,
  abandoned_carts,
  CASE
    WHEN recency_days > median_recency_days THEN 1
    ELSE 0
  END AS is_churned
FROM with_median;