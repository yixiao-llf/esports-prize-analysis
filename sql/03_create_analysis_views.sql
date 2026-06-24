-- EWC 2025 analysis layer for SQL portfolio work and Power BI
-- Run only after 02_validation_queries.sql returns 21 PASS results.
SET search_path TO ewc2025;

CREATE OR REPLACE VIEW vw_event_analysis AS
SELECT
    t.season_year,
    t.event_id,
    t.game_title_standardized AS game,
    t.event_name_standardized AS event_name,
    t.start_date,
    t.end_date,
    t.calendar_span_days,
    t.listed_schedule_days,
    t.calendar_span_days - t.listed_schedule_days AS non_competition_days_within_span,
    t.competition_type,
    t.participant_unit,
    t.official_participants,
    t.ewc_listed_prize_pool_usd,
    t.analysis_main_event_prize_pool_usd,
    COUNT(p.event_id) AS recorded_top_finish_rows,
    COALESCE(SUM(p.prize_money_usd), 0)::bigint AS recorded_top_finish_prize_usd,
    ROUND(
        100.0 * COALESCE(SUM(p.prize_money_usd), 0)
        / NULLIF(t.analysis_main_event_prize_pool_usd, 0),
        2
    ) AS recorded_top_finish_share_pct,
    t.champion_official_name,
    t.runner_up_official_name,
    t.third_place_official_name,
    t.source_conflict_flag,
    t.verification_status
FROM tournaments AS t
LEFT JOIN placements AS p
    ON p.event_id = t.event_id
   AND p.season_year = t.season_year
GROUP BY
    t.season_year,
    t.event_id,
    t.game_title_standardized,
    t.event_name_standardized,
    t.start_date,
    t.end_date,
    t.calendar_span_days,
    t.listed_schedule_days,
    t.competition_type,
    t.participant_unit,
    t.official_participants,
    t.ewc_listed_prize_pool_usd,
    t.analysis_main_event_prize_pool_usd,
    t.champion_official_name,
    t.runner_up_official_name,
    t.third_place_official_name,
    t.source_conflict_flag,
    t.verification_status;

CREATE OR REPLACE VIEW vw_club_top_finish_summary AS
SELECT
    p.season_year,
    p.represented_club_normalized_name AS club,
    COUNT(*) AS recorded_top_finish_rows,
    COUNT(DISTINCT p.event_id) AS events_with_recorded_top_finish,
    COUNT(*) FILTER (WHERE p.placement_rank = 1) AS championships,
    COUNT(*) FILTER (WHERE p.placement_rank = 2) AS runner_up_finishes,
    COUNT(*) FILTER (WHERE p.placement_rank = 3) AS third_place_finishes,
    COUNT(*) FILTER (WHERE p.placement_rank > 3) AS other_recorded_top_finishes,
    SUM(p.prize_money_usd)::bigint AS recorded_top_finish_prize_usd,
    SUM(p.displayed_cc_points)::bigint AS displayed_cc_points,
    SUM(COALESCE(p.credited_cc_points_value, 0))::bigint
        AS independently_confirmed_credited_cc_points,
    COUNT(*) FILTER (WHERE p.credited_cc_points_value IS NOT NULL)
        AS rows_with_independently_confirmed_credit
FROM placements AS p
GROUP BY p.season_year, p.represented_club_normalized_name;

CREATE OR REPLACE VIEW vw_club_championship_dashboard AS
SELECT
    cs.season_year,
    cs.rank_label,
    cs.organization,
    cs.total_points,
    cs.rule_derived_prize_money_usd,
    ROUND(
        100.0 * cs.rule_derived_prize_money_usd
        / NULLIF((SELECT SUM(cpd.standard_prize_usd)
                    FROM club_prize_distribution AS cpd
                   WHERE cpd.season_year = cs.season_year), 0),
        2
    ) AS share_of_full_club_prize_pool_pct,
    cs.first_place_count_from_verified_placements,
    cs.winning_requirement_met,
    cs.participation_requirement_status,
    cs.prize_calculation_method,
    cs.verification_status
FROM club_standings AS cs;

-- View-level smoke tests. Expected counts: 25, 49, and 5.
SELECT 'vw_event_analysis' AS view_name, COUNT(*) AS row_count
FROM vw_event_analysis
UNION ALL
SELECT 'vw_club_top_finish_summary', COUNT(*)
FROM vw_club_top_finish_summary
UNION ALL
SELECT 'vw_club_championship_dashboard', COUNT(*)
FROM vw_club_championship_dashboard;
