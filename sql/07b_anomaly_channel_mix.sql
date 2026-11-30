-- 07b. 이상치 날짜(1/5~6)와 평소(1/7~1/18)의 유입 채널 구성 비교
SELECT
  IF(event_date IN ('20210105', '20210106'), '이상치(1/5~6)', '평소(1/7~1/18)') AS period,
  traffic_source.medium AS channel,
  COUNT(DISTINCT user_pseudo_id) AS users
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE _TABLE_SUFFIX BETWEEN '20210105' AND '20210118'
GROUP BY period, channel
ORDER BY period, users DESC;
