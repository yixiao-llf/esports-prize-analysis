-- EWC 2025 comprehensive post-import validation
-- Expected result: all 21 checks return PASS.
SET search_path TO ewc2025;

WITH metrics AS (
    SELECT 1 AS check_no, 'tournaments row count' AS check_name,
           (SELECT COUNT(*) FROM tournaments)::numeric AS actual,
           25::numeric AS expected

    UNION ALL
    SELECT 2, 'placements row count',
           (SELECT COUNT(*) FROM placements)::numeric, 76::numeric

    UNION ALL
    SELECT 3, 'club_standings row count',
           (SELECT COUNT(*) FROM club_standings)::numeric, 5::numeric

    UNION ALL
    SELECT 4, 'club_prize_distribution row count',
           (SELECT COUNT(*) FROM club_prize_distribution)::numeric, 24::numeric

    UNION ALL
    SELECT 5, 'listed event prize-pool total',
           (SELECT SUM(ewc_listed_prize_pool_usd) FROM tournaments)::numeric,
           38500000::numeric

    UNION ALL
    SELECT 6, 'analysis event prize-pool total',
           (SELECT SUM(analysis_main_event_prize_pool_usd) FROM tournaments)::numeric,
           38000000::numeric

    UNION ALL
    SELECT 7, 'club prize-distribution total',
           (SELECT SUM(standard_prize_usd) FROM club_prize_distribution)::numeric,
           27000000::numeric

    UNION ALL
    SELECT 8, 'top-five standings prize total',
           (SELECT SUM(rule_derived_prize_money_usd) FROM club_standings)::numeric,
           18500000::numeric

    UNION ALL
    SELECT 9, 'rows not marked Verified',
           ((SELECT COUNT(*) FROM tournaments WHERE verification_status <> 'Verified')
          + (SELECT COUNT(*) FROM placements WHERE verification_status <> 'Verified')
          + (SELECT COUNT(*) FROM club_standings WHERE verification_status <> 'Verified')
          + (SELECT COUNT(*) FROM club_prize_distribution WHERE verification_status <> 'Verified'))::numeric,
           0::numeric

    UNION ALL
    SELECT 10, 'remaining swapped notes/status rows',
           ((SELECT COUNT(*) FROM club_standings WHERE notes = 'Verified')
          + (SELECT COUNT(*) FROM club_prize_distribution WHERE notes = 'Verified'))::numeric,
           0::numeric

    UNION ALL
    SELECT 11, 'orphan placements',
           (SELECT COUNT(*)
              FROM placements AS p
              LEFT JOIN tournaments AS t
                ON t.event_id = p.event_id
               AND t.season_year = p.season_year
             WHERE t.event_id IS NULL)::numeric,
           0::numeric

    UNION ALL
    SELECT 12, 'tournaments without placement records',
           (SELECT COUNT(*)
              FROM tournaments AS t
              LEFT JOIN placements AS p
                ON p.event_id = t.event_id
               AND p.season_year = t.season_year
             WHERE p.event_id IS NULL)::numeric,
           0::numeric

    UNION ALL
    SELECT 13, 'duplicate placement keys',
           (SELECT COUNT(*)
              FROM (SELECT event_id, placement_rank, competitor_official_name
                      FROM placements
                     GROUP BY event_id, placement_rank, competitor_official_name
                    HAVING COUNT(*) > 1) AS duplicate_rows)::numeric,
           0::numeric

    UNION ALL
    SELECT 14, 'invalid tournament dates',
           (SELECT COUNT(*)
              FROM tournaments
             WHERE start_date IS NULL
                OR end_date IS NULL
                OR start_date > end_date)::numeric,
           0::numeric

    UNION ALL
    SELECT 15, 'calendar-span mismatches',
           (SELECT COUNT(*)
              FROM tournaments
             WHERE calendar_span_days <> (end_date - start_date) + 1)::numeric,
           0::numeric

    UNION ALL
    SELECT 16, 'recorded finish prizes above event pool',
           (SELECT COUNT(*)
              FROM (SELECT t.event_id
                      FROM tournaments AS t
                      JOIN placements AS p
                        ON p.event_id = t.event_id
                       AND p.season_year = t.season_year
                     GROUP BY t.event_id, t.analysis_main_event_prize_pool_usd
                    HAVING SUM(p.prize_money_usd) > t.analysis_main_event_prize_pool_usd)
                   AS excessive_prizes)::numeric,
           0::numeric

    UNION ALL
    SELECT 17, 'missing club-prize ranks 1-24',
           (SELECT COUNT(*)
              FROM generate_series(1, 24) AS expected_rank(rank)
              LEFT JOIN club_prize_distribution AS c
                ON c.rank = expected_rank.rank
               AND c.season_year = 2025
             WHERE c.rank IS NULL)::numeric,
           0::numeric

    UNION ALL
    SELECT 18, 'incorrect placement count by event',
           (SELECT COUNT(*)
              FROM (SELECT t.event_id, COUNT(p.event_id) AS placement_count
                      FROM tournaments AS t
                      LEFT JOIN placements AS p
                        ON p.event_id = t.event_id
                       AND p.season_year = t.season_year
                     GROUP BY t.event_id
                    HAVING (t.event_id = 'EWC25_TFT' AND COUNT(p.event_id) <> 4)
                        OR (t.event_id <> 'EWC25_TFT' AND COUNT(p.event_id) <> 3))
                   AS incorrect_counts)::numeric,
           0::numeric

    UNION ALL
    SELECT 19, 'club-standings prize mismatches',
           (SELECT COUNT(*)
              FROM (SELECT cs.organization,
                           cs.rule_derived_prize_money_usd,
                           CASE cs.rank_label
                             WHEN '1' THEN (SELECT standard_prize_usd
                                              FROM club_prize_distribution
                                             WHERE season_year = 2025 AND rank = 1)
                             WHEN '2' THEN (SELECT standard_prize_usd
                                              FROM club_prize_distribution
                                             WHERE season_year = 2025 AND rank = 2)
                             WHEN '3' THEN (SELECT standard_prize_usd
                                              FROM club_prize_distribution
                                             WHERE season_year = 2025 AND rank = 3)
                             WHEN '4 (tie)' THEN (SELECT SUM(standard_prize_usd) / 2
                                                    FROM club_prize_distribution
                                                   WHERE season_year = 2025 AND rank IN (4, 5))
                           END AS expected_prize
                      FROM club_standings AS cs) AS prize_check
             WHERE expected_prize IS NULL
                OR rule_derived_prize_money_usd <> expected_prize)::numeric,
           0::numeric

    UNION ALL
    SELECT 20, 'vw_podium_results row count',
           (SELECT COUNT(*) FROM vw_podium_results)::numeric, 76::numeric

    UNION ALL
    SELECT 21, 'vw_event_prize_summary row count',
           (SELECT COUNT(*) FROM vw_event_prize_summary)::numeric, 25::numeric
)
SELECT check_no,
       check_name,
       actual,
       expected,
       CASE WHEN actual = expected THEN 'PASS' ELSE 'FAIL' END AS status
FROM metrics
ORDER BY check_no;
