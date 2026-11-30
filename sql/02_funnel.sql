-- 02. 전체 구매 퍼널: 단계별 사용자 수와 전환율 (사용자 기준 단순 퍼널)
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
  SELECT DISTINCT user_pseudo_id, event_name
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201201' AND '20201231'
),
cnt AS (
  SELECT s.step_no, s.step, COUNT(ev.user_pseudo_id) AS users
  FROM steps s
  LEFT JOIN ev ON s.event_name = ev.event_name
  GROUP BY s.step_no, s.step
)
SELECT
  step_no, step, users,
  ROUND(100 * users / FIRST_VALUE(users) OVER (ORDER BY step_no), 1) AS pct_of_visit,
  ROUND(100 * users / LAG(users) OVER (ORDER BY step_no), 1)        AS step_conversion
FROM cnt
ORDER BY step_no;
