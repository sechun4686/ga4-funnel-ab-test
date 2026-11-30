-- 06b. 상품별 조회 → 장바구니 → 구매 (이벤트 간 일관된 상품명 기준)
WITH it AS (
  SELECT user_pseudo_id, event_name, i.item_name
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`,
       UNNEST(items) AS i
  WHERE _TABLE_SUFFIX BETWEEN '20201201' AND '20201231'
    AND event_name IN ('view_item', 'add_to_cart', 'purchase')
),
agg AS (
  SELECT
    item_name,
    COUNT(DISTINCT IF(event_name = 'view_item',   user_pseudo_id, NULL)) AS viewers,
    COUNT(DISTINCT IF(event_name = 'add_to_cart', user_pseudo_id, NULL)) AS carters,
    COUNT(DISTINCT IF(event_name = 'purchase',    user_pseudo_id, NULL)) AS buyers
  FROM it
  GROUP BY item_name
)
SELECT
  item_name, viewers, carters, buyers,
  ROUND(100 * SAFE_DIVIDE(carters, viewers), 1) AS view_to_cart,
  ROUND(100 * SAFE_DIVIDE(buyers, carters), 1)  AS cart_to_buy
FROM agg
WHERE viewers >= 300
ORDER BY viewers DESC
LIMIT 30;
