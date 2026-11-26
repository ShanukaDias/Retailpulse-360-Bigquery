CREATE OR REPLACE TABLE `gen-lang-client-0796201923.retailpulse_stg.stg_clickstream_sessions` AS
WITH ordered_events AS (
  SELECT
    COALESCE(CAST(e.user_id AS STRING), e.session_id) AS visitor_key,
    e.user_id,
    e.session_id,
    e.created_at AS event_time,
    e.event_type,
    e.uri,
    e.traffic_source,
    u.country,
    LAG(e.created_at) OVER (
      PARTITION BY COALESCE(CAST(e.user_id AS STRING), e.session_id)
      ORDER BY e.created_at ASC
    ) AS prev_event_time
  FROM `gen-lang-client-0796201923.retailpulse_raw.events` AS e
  LEFT JOIN `gen-lang-client-0796201923.retailpulse_raw.users` AS u
    ON e.user_id = u.id
  WHERE e.created_at IS NOT NULL
),
session_flags AS (
  SELECT
    *,
    CASE
      WHEN prev_event_time IS NULL THEN 1
      WHEN TIMESTAMP_DIFF(event_time, prev_event_time, MINUTE) > 30 THEN 1
      ELSE 0
    END AS is_new_session
  FROM ordered_events
),
session_ids AS (
  SELECT
    *,
    SUM(is_new_session) OVER (
      PARTITION BY visitor_key
      ORDER BY event_time ASC
      ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS session_seq
  FROM session_flags
)
SELECT
  CONCAT(visitor_key, '-', CAST(session_seq AS STRING)) AS analytics_session_id,
  visitor_key,
  user_id,
  ANY_VALUE(country) AS country,
  ANY_VALUE(traffic_source) AS traffic_source,
  MIN(event_time) AS session_start_at,
  MAX(event_time) AS session_end_at,
  TIMESTAMP_DIFF(MAX(event_time), MIN(event_time), SECOND) AS session_duration_sec,
  COUNT(*) AS total_events,
  COUNTIF(event_type = 'product') AS product_views,
  COUNTIF(event_type = 'cart') AS cart_adds,
  COUNTIF(event_type = 'purchase') AS purchases,
  LOGICAL_OR(event_type = 'cart') AND NOT LOGICAL_OR(event_type = 'purchase') AS abandoned_cart_flag
FROM session_ids
GROUP BY 1, 2, 3;