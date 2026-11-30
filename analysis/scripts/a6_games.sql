-- A6 데이터 추출 ① 게임 정보 (mariadb-re에서, 읽기 전용)
-- 출시일·플랫폼별 출시일·정가·인기(리뷰 수)·장르. 첫 할인까지 기간은 ②(가격 이력)와 합쳐 노트북에서 계산한다.
-- sudo mariadb gamenuri -B --default-character-set=utf8mb4 < ~/a6_games.sql > ~/a6_games.tsv
SELECT g.game_id, g.name, g.name_ko, g.release_date, g.game_type, g.is_online,
       g.aggregated_rating, s.review_count_ko, s.review_count_all,
       -- 정가: Steam 정가가 있으면 그 값, 없으면 PC 스토어 중 가장 높은 정가
       COALESCE(
         (SELECT MAX(pc.regular_krw) FROM prices_current pc
           WHERE pc.game_id = g.game_id AND pc.platform = 'PC' AND pc.item_condition = 'new'
             AND pc.variant_name IS NULL AND pc.store = 'steam'),
         (SELECT MAX(pc.regular_krw) FROM prices_current pc
           WHERE pc.game_id = g.game_id AND pc.platform = 'PC' AND pc.item_condition = 'new'
             AND pc.variant_name IS NULL)
       ) AS pc_regular_krw,
       (SELECT MIN(gp.release_date) FROM game_platforms gp
         WHERE gp.game_id = g.game_id AND gp.platform = 'PC') AS pc_release_date,
       (SELECT MIN(gp.release_date) FROM game_platforms gp
         WHERE gp.game_id = g.game_id AND gp.platform <> 'PC') AS console_release_date,
       (SELECT GROUP_CONCAT(gp.platform ORDER BY gp.platform SEPARATOR '|')
          FROM game_platforms gp WHERE gp.game_id = g.game_id) AS platforms,
       (SELECT GROUP_CONCAT(ge.name ORDER BY ge.name SEPARATOR '|')
          FROM game_genres gg JOIN genres ge USING (genre_id) WHERE gg.game_id = g.game_id) AS genres
FROM games g
LEFT JOIN game_review_stats s USING (game_id)
WHERE g.parent_game_id IS NULL
  AND g.game_type IN (0, 8, 9, 10)
ORDER BY g.game_id;
