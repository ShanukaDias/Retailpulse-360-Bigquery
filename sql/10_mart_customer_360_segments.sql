CREATE OR REPLACE TABLE `gen-lang-client-0796201923.retailpulse_mart.customer_360_segments` AS
WITH churn_preds AS (
  SELECT
    user_id,
    ROUND(prob.prob, 4) AS churn_probability
  FROM ML.PREDICT(
    MODEL `gen-lang-client-0796201923.retailpulse_mart.bqml_churn_classifier`,
    TABLE `gen-lang-client-0796201923.retailpulse_mart.ml_customer_features`
  ),
  UNNEST(predicted_is_churned_probs) AS prob
  WHERE prob.label = 1
),
clv_preds AS (
  SELECT
    user_id,
    ROUND(GREATEST(predicted_total_spend, 0), 2) AS predicted_clv
  FROM ML.PREDICT(
    MODEL `gen-lang-client-0796201923.retailpulse_mart.bqml_clv_regressor`,
    TABLE `gen-lang-client-0796201923.retailpulse_mart.ml_customer_features`
  )
)
SELECT
  f.user_id,
  f.country,
  f.traffic_source,
  f.total_orders,
  f.total_spend AS actual_spend,
  f.recency_days,
  f.abandoned_carts,
  c.churn_probability,
  v.predicted_clv,
  CASE
    WHEN c.churn_probability >= 0.70 AND v.predicted_clv >= 150 THEN '1. High-Value At-Risk (Urgent Win-Back)'
    WHEN c.churn_probability < 0.40 AND v.predicted_clv >= 150 THEN '2. VIP Loyal Champions'
    WHEN c.churn_probability >= 0.70 THEN '3. Low-Value Churn Risk'
    ELSE '4. Steady Growth Buyers'
  END AS customer_segment
FROM `gen-lang-client-0796201923.retailpulse_mart.ml_customer_features` AS f
JOIN churn_preds AS c ON f.user_id = c.user_id
JOIN clv_preds AS v ON f.user_id = v.user_id;