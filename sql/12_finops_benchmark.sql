-- Query 1: Partitioned & Clustered Fact Table
SELECT
  country,
  order_status,
  COUNT(*) AS order_count,
  ROUND(SUM(order_gross_revenue), 2) AS total_revenue
FROM `gen-lang-client-0796201923.retailpulse_mart.fact_orders_nested`
WHERE DATE(order_created_at) BETWEEN '2023-01-01' AND '2023-12-31'
  AND country = 'United States'
  AND order_status = 'complete'
GROUP BY 1, 2;

-- Query 2: Unpartitioned Raw Tables
SELECT
  COALESCE(u.country, 'Unknown') AS country,
  LOWER(o.status) AS order_status,
  COUNT(*) AS order_count
FROM `gen-lang-client-0796201923.retailpulse_raw.orders` AS o
LEFT JOIN `gen-lang-client-0796201923.retailpulse_raw.users` AS u
  ON o.user_id = u.id
WHERE DATE(o.created_at) BETWEEN '2023-01-01' AND '2023-12-31'
  AND u.country = 'United States'
  AND LOWER(o.status) = 'complete'
GROUP BY 1, 2;

-- Query 3: Audit Bytes Billed & Slot Utilization via INFORMATION_SCHEMA
SELECT
  creation_time,
  ROUND(total_bytes_billed / (1024 * 1024), 2) AS mb_billed,
  total_slot_ms,
  SUBSTR(REGEXP_REPLACE(query, r'\s+', ' '), 1, 110) AS query_summary
FROM `region-us`.INFORMATION_SCHEMA.JOBS_BY_USER
WHERE job_type = 'QUERY'
  AND statement_type = 'SELECT'
  AND creation_time >= TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 15 MINUTE)
ORDER BY creation_time DESC
LIMIT 5;