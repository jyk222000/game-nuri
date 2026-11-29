-- A7 데이터 추출: 게임별 클리어 시간 + PC 새 상품 최저가·정가 + 장르 (mariadb-re에서, 읽기 전용)
-- 가성비 = "지금 가장 싸게 살 수 있는 값" 기준이라, PC 스토어 중 현재 판매가가 가장 낮은 한 줄을 쓴다.
-- 정가는 A6과 같은 규칙(Steam 정가 → 없으면 PC 스토어 중 가장 높은 정가).
-- sudo mariadb gamenuri -B --default-character-set=utf8mb4 < ~/a7_games.sql > ~/a7_games.tsv
WITH pc AS (
  SELECT game_id, store, price_krw, regular_krw, discount_pct,
         ROW_NUMBER() OVER (PARTITION BY game_id ORDER BY price_krw, store) AS rn
  FROM prices_current
  WHERE platform = 'PC' AND item_condition = 'new' AND variant_name IS NULL
    AND store <> 'danawa'                  -- 다나와(콘솔) 행이 PC로 들어온 경우가 있어 뺀다 (11/27 확인)
)
SELECT g.game_id, g.name, g.name_ko, g.release_date, g.is_online,
       t.hastily_sec, t.normally_sec, t.completely_sec, t.ttb_count,
       pc.store AS min_store, pc.price_krw AS min_price_krw, pc.discount_pct AS min_discount_pct,
       COALESCE(
         (SELECT MAX(p2.regular_krw) FROM prices_current p2
           WHERE p2.game_id = g.game_id AND p2.platform = 'PC' AND p2.item_condition = 'new'
             AND p2.variant_name IS NULL AND p2.store = 'steam'),
         (SELECT MAX(p2.regular_krw) FROM prices_current p2
           WHERE p2.game_id = g.game_id AND p2.platform = 'PC' AND p2.item_condition = 'new'
             AND p2.variant_name IS NULL)
       ) AS pc_regular_krw,
       s.review_count_ko,
       (SELECT GROUP_CONCAT(ge.name ORDER BY ge.name SEPARATOR '|')
          FROM game_genres gg JOIN genres ge USING (genre_id) WHERE gg.game_id = g.game_id) AS genres
FROM games g
JOIN game_time_to_beat t ON t.game_id = g.game_id
JOIN pc ON pc.game_id = g.game_id AND pc.rn = 1
LEFT JOIN game_review_stats s ON s.game_id = g.game_id
WHERE g.parent_game_id IS NULL
  AND g.game_type IN (0, 8, 9, 10)
ORDER BY g.game_id;
