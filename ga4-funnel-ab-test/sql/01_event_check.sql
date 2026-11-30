-- 01. 이벤트 종류와 발생 건수 확인 (2020.12)
SELECT event_name, COUNT(*) AS cnt
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE _TABLE_SUFFIX BETWEEN '20201201' AND '20201231'
GROUP BY event_name
ORDER BY cnt DESC;
