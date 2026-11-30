-- 07. 일별 이벤트 수 이상치 탐지 (직전 7일 평균 대비 z-score, |z| >= 3)
WITH daily AS (
  SELECT
    PARSE_DATE('%Y%m%d', event_date) AS dt,
    COUNT(*)                         AS events,
    COUNT(DISTINCT user_pseudo_id)   AS users,
    COUNTIF(event_name = 'purchase') AS purchases
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  GROUP BY dt
),
stats AS (
  SELECT *,
    AVG(events)    OVER w AS avg_7d,
    STDDEV(events) OVER w AS sd_7d
  FROM daily
  WINDOW w AS (ORDER BY dt ROWS BETWEEN 7 PRECEDING AND 1 PRECEDING)
)
SELECT
  dt, events, users, purchases,
  ROUND(avg_7d) AS avg_7d,
  ROUND(SAFE_DIVIDE(events - avg_7d, sd_7d), 2) AS z_score,
  ABS(SAFE_DIVIDE(events - avg_7d, sd_7d)) >= 3 AS is_anomaly
FROM stats
ORDER BY dt;
