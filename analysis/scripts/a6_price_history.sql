-- A6 데이터 추출 ② PC 새 상품 가격 이력 (mariadb-re에서, 읽기 전용)
-- price_history는 "가격이 바뀐 때"만 쌓여 있다(ITAD 이력 + 수집 중 변동). 콘솔(다나와)은 이력이 없어 PC만 쓴다.
-- sudo mariadb gamenuri -B --default-character-set=utf8mb4 < ~/a6_price_history.sql > ~/a6_price_history.tsv
SELECT p.game_id, p.store, p.discount_pct, p.price_krw, p.regular_krw, p.collected_at
FROM price_history p
JOIN games g USING (game_id)
WHERE p.platform = 'PC'
  AND p.item_condition = 'new'
  AND p.variant_name IS NULL                -- 본편 가격만 (에디션 제외)
  AND g.parent_game_id IS NULL
  AND g.game_type IN (0, 8, 9, 10)
ORDER BY p.game_id, p.collected_at;
