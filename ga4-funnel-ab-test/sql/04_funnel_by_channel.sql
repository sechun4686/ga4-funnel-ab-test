-- 04. 유입 채널별 구매 퍼널
WITH steps AS (
  SELECT * FROM UNNEST([
    STRUCT(1 AS step_no, 'session_start' AS event_name, '방문' AS step),
    (2, 'view_item',      '상품 조회'),
    (3, 'add_to_cart',    '장바구니'),
    (4, 'begin_checkout', '결제 시작'),
    (5, 'purchase',       '구매')
  ])
),
ev AS (
  SELECT DISTINCT user_pseudo_id, event_name, traffic_source.medium AS seg
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201201' AND '20201231'
),
cnt AS (
  SELECT ev.seg AS channel, s.step_no, s.step, COUNT(DISTINCT ev.user_pseudo_id) AS users
  FROM steps s
  JOIN ev ON s.event_name = ev.event_name
  GROUP BY ev.seg, s.step_no, s.step
)
SELECT
  channel, step_no, step, users,
  ROUND(100 * users / FIRST_VALUE(users) OVER (PARTITION BY channel ORDER BY step_no), 1) AS pct_of_visit,
  ROUND(100 * users / LAG(users) OVER (PARTITION BY channel ORDER BY step_no), 1)        AS step_conversion
FROM cnt
WHERE channel IN ('referral', '(none)', 'organic', 'cpc')
ORDER BY channel, step_no;
