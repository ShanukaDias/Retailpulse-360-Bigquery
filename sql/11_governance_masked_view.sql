CREATE OR REPLACE VIEW `gen-lang-client-0796201923.retailpulse_mart.vw_customers_bi_safe` AS
SELECT
  user_id,
  CONCAT(SUBSTR(first_name, 1, 1), '***') AS first_name_masked,
  CONCAT(SUBSTR(last_name, 1, 1), '***') AS last_name_masked,
  TO_HEX(SHA256(LOWER(TRIM(email)))) AS email_hash,
  age,
  gender,
  country,
  state,
  city,
  traffic_source,
  customer_since_at
FROM `gen-lang-client-0796201923.retailpulse_mart.dim_customers`;