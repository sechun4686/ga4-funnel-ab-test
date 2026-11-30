-- 06. 카테고리별 전환 (※ 이벤트마다 카테고리 표기 형식이 달라 퍼널이 연결되지 않음 → 06b 참고)
WITH it AS (
  SELECT user_pseudo_id, event_name, i.item_category AS category
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`,
       UNNEST(items) AS i
  WHERE _TABLE_SUFFIX BETWEEN '20201201' AND '20201231'
    AND event_name IN ('view_item', 'add_to_cart', 'purchase')
),
agg AS (
  SELECT
    category,
    COUNT(DISTINCT IF(event_name = 'view_item',   user_pseudo_id, NULL)) AS viewers,
    COUNT(DISTINCT IF(event_name = 'add_to_cart', user_pseudo_id, NULL)) AS carters,
    COUNT(DISTINCT IF(event_name = 'purchase',    user_pseudo_id, NULL)) AS buyers
  FROM it
  GROUP BY category
)
SELECT
  category, viewers, carters, buyers,
  ROUND(100 * SAFE_DIVIDE(carters, viewers), 1) AS view_to_cart,
  ROUND(100 * SAFE_DIVIDE(buyers, carters), 1)  AS cart_to_buy
FROM agg
WHERE viewers >= 500
  AND category NOT IN ('(not set)', '')
ORDER BY view_to_cart;
