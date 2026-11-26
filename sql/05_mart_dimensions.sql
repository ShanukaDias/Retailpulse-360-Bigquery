CREATE OR REPLACE TABLE `gen-lang-client-0796201923.retailpulse_mart.dim_customers` AS
SELECT
  u.id AS user_id,
  u.first_name,
  u.last_name,
  u.email,
  u.age,
  u.gender,
  u.country,
  u.state,
  u.city,
  u.traffic_source,
  u.created_at AS customer_since_at,
  ST_GEOGPOINT(u.longitude, u.latitude) AS customer_location
FROM `gen-lang-client-0796201923.retailpulse_raw.users` AS u
WHERE u.id IS NOT NULL;

CREATE OR REPLACE TABLE `gen-lang-client-0796201923.retailpulse_mart.dim_products` AS
SELECT
  p.id AS product_id,
  p.sku,
  p.name AS product_name,
  p.category,
  p.brand,
  p.department,
  ROUND(CAST(p.cost AS FLOAT64), 2) AS unit_cost,
  ROUND(CAST(p.retail_price AS FLOAT64), 2) AS retail_price,
  ROUND(CAST(p.retail_price AS FLOAT64) - CAST(p.cost AS FLOAT64), 2) AS list_margin,
  dc.id AS distribution_center_id,
  dc.name AS distribution_center_name,
  ST_GEOGPOINT(dc.longitude, dc.latitude) AS dc_location
FROM `gen-lang-client-0796201923.retailpulse_raw.products` AS p
LEFT JOIN `gen-lang-client-0796201923.retailpulse_raw.distribution_centers` AS dc
  ON p.distribution_center_id = dc.id
WHERE p.id IS NOT NULL;