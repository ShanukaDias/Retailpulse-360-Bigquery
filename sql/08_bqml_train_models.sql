CREATE OR REPLACE MODEL `gen-lang-client-0796201923.retailpulse_mart.bqml_churn_classifier`
OPTIONS(
  model_type = 'LOGISTIC_REG',
  input_label_cols = ['is_churned'],
  auto_class_weights = TRUE
) AS
SELECT
  is_churned,
  country,
  gender,
  age,
  traffic_source,
  total_orders,
  return_rate,
  avg_order_value,
  customer_tenure_days,
  total_sessions,
  avg_session_sec,
  total_product_views,
  abandoned_carts
FROM `gen-lang-client-0796201923.retailpulse_mart.ml_customer_features`;

CREATE OR REPLACE MODEL `gen-lang-client-0796201923.retailpulse_mart.bqml_clv_regressor`
OPTIONS(
  model_type = 'LINEAR_REG',
  input_label_cols = ['total_spend']
) AS
SELECT
  total_spend,
  country,
  gender,
  age,
  traffic_source,
  total_orders,
  avg_order_value,
  customer_tenure_days,
  total_sessions,
  total_product_views
FROM `gen-lang-client-0796201923.retailpulse_mart.ml_customer_features`;