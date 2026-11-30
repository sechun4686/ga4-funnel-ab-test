-- 05. 세션 기준 + 순서 강제 퍼널 (각 단계의 세션 내 첫 발생 시각 기준)
WITH ev AS (
  SELECT
    user_pseudo_id,
    (SELECT value.int_value FROM UNNEST(event_params) WHERE key = 'ga_session_id') AS session_id,
    event_name,
    event_timestamp
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201201' AND '20201231'
    AND event_name IN ('session_start','view_item','add_to_cart','begin_checkout','purchase')
),
sess AS (
  SELECT
    user_pseudo_id, session_id,
    MIN(IF(event_name = 'session_start',  event_timestamp, NULL)) AS t1,
    MIN(IF(event_name = 'view_item',      event_timestamp, NULL)) AS t2,
    MIN(IF(event_name = 'add_to_cart',    event_timestamp, NULL)) AS t3,
    MIN(IF(event_name = 'begin_checkout', event_timestamp, NULL)) AS t4,
    MIN(IF(event_name = 'purchase',       event_timestamp, NULL)) AS t5
  FROM ev
  WHERE session_id IS NOT NULL
  GROUP BY user_pseudo_id, session_id
),
cnt AS (
  SELECT
    COUNTIF(t1 IS NOT NULL)                                                     AS s1,
    COUNTIF(t1 IS NOT NULL AND t2 >= t1)                                        AS s2,
    COUNTIF(t1 IS NOT NULL AND t2 >= t1 AND t3 >= t2)                           AS s3,
    COUNTIF(t1 IS NOT NULL AND t2 >= t1 AND t3 >= t2 AND t4 >= t3)              AS s4,
    COUNTIF(t1 IS NOT NULL AND t2 >= t1 AND t3 >= t2 AND t4 >= t3 AND t5 >= t4) AS s5
  FROM sess
),
funnel AS (
  SELECT f.step_no, f.step, f.sessions
  FROM cnt,
  UNNEST([
    STRUCT(1 AS step_no, '방문' AS step, s1 AS sessions),
    (2, '상품 조회', s2),
    (3, '장바구니',  s3),
    (4, '결제 시작', s4),
    (5, '구매',      s5)
  ]) AS f
)
SELECT
  step_no, step, sessions,
  ROUND(100 * sessions / FIRST_VALUE(sessions) OVER (ORDER BY step_no), 2) AS pct_of_visit,
  ROUND(100 * sessions / LAG(sessions) OVER (ORDER BY step_no), 1)        AS step_conversion
FROM funnel
ORDER BY step_no;
