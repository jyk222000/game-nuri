-- A6·A7 공통 데이터 추출: 게임별 개발사·배급사 (mariadb-re에서, 읽기 전용)
-- 한 게임에 회사가 여러 개일 수 있어 (게임, 회사, 역할) 한 줄씩 나온다.
-- sudo mariadb gamenuri -B --default-character-set=utf8mb4 < ~/a6_a7_companies.sql > ~/a6_a7_companies.tsv
SELECT gc.game_id, gc.role, c.company_id, c.name AS company
FROM game_companies gc
JOIN companies c USING (company_id)
JOIN games g USING (game_id)
WHERE g.parent_game_id IS NULL
  AND g.game_type IN (0, 8, 9, 10)          -- 본편·리메이크·리마스터·확장 본편 (게임 선정 기준 H1과 같음)
ORDER BY gc.game_id, gc.role, c.name;
