-- EWC 2025 portfolio analysis queries
SET search_path TO ewc2025;

-- Q1. Executive KPI summary
SELECT
    COUNT(*) AS events,
    SUM(analysis_main_event_prize_pool_usd) AS comparable_event_prize_pool_usd,
    SUM(recorded_top_finish_prize_usd) AS recorded_top_finish_prize_usd,
    ROUND(AVG(recorded_top_finish_share_pct), 2) AS average_recorded_share_pct,
    SUM(official_participants) AS official_participant_slots
FROM vw_event_analysis;

-- Q2. Largest event prize pools
SELECT
    game,
    analysis_main_event_prize_pool_usd,
    recorded_top_finish_prize_usd,
    recorded_top_finish_share_pct,
    official_participants
FROM vw_event_analysis
ORDER BY analysis_main_event_prize_pool_usd DESC, game;

-- Q3. Events with the largest gap between calendar span and listed competition days
SELECT
    game,
    start_date,
    end_date,
    calendar_span_days,
    listed_schedule_days,
    non_competition_days_within_span
FROM vw_event_analysis
ORDER BY non_competition_days_within_span DESC, calendar_span_days DESC, game;

-- Q4. Strongest clubs in the verified top-finish records
SELECT
    club,
    events_with_recorded_top_finish,
    championships,
    runner_up_finishes,
    third_place_finishes,
    recorded_top_finish_prize_usd,
    displayed_cc_points,
    independently_confirmed_credited_cc_points
FROM vw_club_top_finish_summary
ORDER BY championships DESC,
         recorded_top_finish_prize_usd DESC,
         displayed_cc_points DESC,
         club;

-- Q5. Team versus individual event comparison
SELECT
    competition_type,
    COUNT(*) AS events,
    SUM(analysis_main_event_prize_pool_usd) AS prize_pool_usd,
    ROUND(AVG(analysis_main_event_prize_pool_usd), 2) AS average_event_pool_usd,
    ROUND(AVG(official_participants), 2) AS average_official_participants,
    ROUND(AVG(recorded_top_finish_share_pct), 2) AS average_recorded_share_pct
FROM vw_event_analysis
GROUP BY competition_type
ORDER BY prize_pool_usd DESC;

-- Q6. Final verified Club Championship top five
SELECT
    rank_label,
    organization,
    total_points,
    rule_derived_prize_money_usd,
    share_of_full_club_prize_pool_pct,
    first_place_count_from_verified_placements,
    winning_requirement_met,
    participation_requirement_status
FROM vw_club_championship_dashboard
ORDER BY total_points DESC, organization;

-- Q7. Clubs present in both top-finish records and the official final top five
SELECT
    ccd.rank_label,
    ccd.organization,
    ccd.total_points AS official_final_points,
    cts.championships AS verified_recorded_championships,
    cts.recorded_top_finish_rows,
    cts.recorded_top_finish_prize_usd,
    cts.displayed_cc_points,
    cts.independently_confirmed_credited_cc_points
FROM vw_club_championship_dashboard AS ccd
JOIN vw_club_top_finish_summary AS cts
    ON cts.season_year = ccd.season_year
   AND cts.club = ccd.organization
ORDER BY ccd.total_points DESC, ccd.organization;

-- Q8. Data-evidence caveat: displayed points are not automatically credited points
SELECT
    credited_cc_points_status,
    COUNT(*) AS placement_rows,
    SUM(displayed_cc_points) AS displayed_points,
    SUM(COALESCE(credited_cc_points_value, 0)) AS independently_confirmed_credited_points
FROM placements
GROUP BY credited_cc_points_status
ORDER BY placement_rows DESC, credited_cc_points_status;
