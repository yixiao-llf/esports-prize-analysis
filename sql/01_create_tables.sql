-- EWC 2025 PostgreSQL schema
-- Run this entire file in pgAdmin Query Tool while connected to esports_analysis.

BEGIN;

DROP SCHEMA IF EXISTS ewc2025 CASCADE;
CREATE SCHEMA ewc2025;
SET search_path TO ewc2025;

CREATE TABLE tournaments (
    event_id TEXT PRIMARY KEY,
    game_title_standardized TEXT NOT NULL,
    event_name_standardized TEXT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    calendar_span_days INTEGER NOT NULL CHECK (calendar_span_days > 0),
    listed_schedule_days INTEGER NOT NULL CHECK (listed_schedule_days > 0),
    schedule_segments TEXT NOT NULL,
    competition_type TEXT NOT NULL CHECK (competition_type IN ('Team', 'Individual')),
    participant_unit TEXT NOT NULL CHECK (participant_unit IN ('Club', 'Player')),
    official_participants INTEGER NOT NULL CHECK (official_participants > 0),
    ewc_listed_prize_pool_usd BIGINT NOT NULL CHECK (ewc_listed_prize_pool_usd > 0),
    analysis_main_event_prize_pool_usd BIGINT NOT NULL CHECK (analysis_main_event_prize_pool_usd > 0),
    champion_official_name TEXT NOT NULL,
    runner_up_official_name TEXT NOT NULL,
    third_place_official_name TEXT NOT NULL,
    competition_page_url TEXT NOT NULL,
    verification_status TEXT NOT NULL,
    source_conflict_flag TEXT NOT NULL CHECK (source_conflict_flag IN ('Yes', 'No')),
    source_resolution_note TEXT NOT NULL,
    prize_pool_scope_note TEXT NOT NULL,
    date_source_url TEXT NOT NULL,
    season_year INTEGER NOT NULL CHECK (season_year = 2025),
    season_lock_status TEXT NOT NULL,
    CHECK (end_date >= start_date),
    CHECK (analysis_main_event_prize_pool_usd <= ewc_listed_prize_pool_usd)
);

CREATE TABLE placements (
    event_id TEXT NOT NULL REFERENCES tournaments(event_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    placement_rank INTEGER NOT NULL CHECK (placement_rank > 0),
    placement_label TEXT NOT NULL,
    competitor_official_name TEXT NOT NULL,
    competitor_normalized_name TEXT NOT NULL,
    competitor_type TEXT NOT NULL CHECK (competitor_type IN ('Team', 'Player')),
    represented_club_official_name TEXT NOT NULL,
    represented_club_normalized_name TEXT NOT NULL,
    club_affiliation_status TEXT NOT NULL,
    club_affiliation_source_url TEXT NOT NULL,
    country TEXT,
    prize_money_usd BIGINT NOT NULL CHECK (prize_money_usd >= 0),
    displayed_cc_points INTEGER NOT NULL CHECK (displayed_cc_points >= 0),
    same_event_club_multiple_podiums_flag TEXT NOT NULL
        CHECK (same_event_club_multiple_podiums_flag IN ('Yes', 'No')),
    cc_points_interpretation TEXT NOT NULL,
    source_url TEXT NOT NULL,
    verification_status TEXT NOT NULL,
    notes TEXT NOT NULL,
    cc_roster_eligibility_status TEXT NOT NULL,
    credited_cc_points_status TEXT NOT NULL,
    credited_cc_points_value INTEGER CHECK (credited_cc_points_value >= 0),
    credit_rule_source_url TEXT NOT NULL,
    season_year INTEGER NOT NULL CHECK (season_year = 2025),
    credit_evidence_scope TEXT NOT NULL,
    credited_cc_points_source_url TEXT,
    credit_evidence_note TEXT NOT NULL,
    event_specific_rule_source_url TEXT,
    PRIMARY KEY (event_id, placement_rank, competitor_official_name)
);

CREATE TABLE club_standings (
    rank_label TEXT NOT NULL,
    organization TEXT NOT NULL,
    total_points INTEGER NOT NULL CHECK (total_points >= 0),
    rule_derived_prize_money_usd BIGINT NOT NULL CHECK (rule_derived_prize_money_usd >= 0),
    prize_calculation_method TEXT NOT NULL,
    prize_ranks_covered TEXT NOT NULL,
    coverage_scope TEXT NOT NULL,
    is_complete_standings_table TEXT NOT NULL CHECK (is_complete_standings_table IN ('Yes', 'No')),
    standings_source_url TEXT NOT NULL,
    prize_rules_source_url TEXT NOT NULL,
    notes TEXT NOT NULL,
    verification_status TEXT NOT NULL,
    prize_value_type TEXT NOT NULL,
    season_year INTEGER NOT NULL CHECK (season_year = 2025),
    season_lock_status TEXT NOT NULL,
    first_place_count_from_verified_placements INTEGER NOT NULL CHECK (first_place_count_from_verified_placements >= 0),
    winning_requirement_met TEXT NOT NULL CHECK (winning_requirement_met IN ('Yes', 'No')),
    winning_requirement_basis TEXT NOT NULL,
    participation_requirement_status TEXT NOT NULL,
    participation_requirement_basis TEXT NOT NULL,
    eligibility_rules_source_url TEXT NOT NULL,
    PRIMARY KEY (season_year, organization)
);

CREATE TABLE club_prize_distribution (
    rank INTEGER NOT NULL CHECK (rank BETWEEN 1 AND 24),
    standard_prize_usd BIGINT NOT NULL CHECK (standard_prize_usd > 0),
    source_url TEXT NOT NULL,
    notes TEXT NOT NULL,
    verification_status TEXT NOT NULL,
    season_year INTEGER NOT NULL CHECK (season_year = 2025),
    evidence_format TEXT NOT NULL,
    extraction_method TEXT NOT NULL,
    season_lock_status TEXT NOT NULL,
    PRIMARY KEY (season_year, rank)
);

CREATE INDEX idx_tournaments_game
    ON tournaments (game_title_standardized);

CREATE INDEX idx_placements_event
    ON placements (event_id);

CREATE INDEX idx_placements_club
    ON placements (represented_club_normalized_name);

CREATE INDEX idx_placements_competitor
    ON placements (competitor_normalized_name);

CREATE INDEX idx_placements_rank
    ON placements (placement_rank);

CREATE INDEX idx_club_standings_points
    ON club_standings (total_points DESC);

CREATE VIEW vw_podium_results AS
SELECT
    t.season_year,
    t.event_id,
    t.game_title_standardized AS game,
    t.competition_type,
    p.placement_rank,
    p.placement_label,
    p.competitor_normalized_name AS competitor,
    p.represented_club_normalized_name AS represented_club,
    p.prize_money_usd,
    p.displayed_cc_points,
    p.credited_cc_points_value
FROM tournaments AS t
JOIN placements AS p
    ON p.event_id = t.event_id
   AND p.season_year = t.season_year;

CREATE VIEW vw_event_prize_summary AS
SELECT
    t.event_id,
    t.game_title_standardized AS game,
    t.analysis_main_event_prize_pool_usd,
    SUM(p.prize_money_usd) AS podium_prize_money_usd,
    ROUND(
        100.0 * SUM(p.prize_money_usd)
        / NULLIF(t.analysis_main_event_prize_pool_usd, 0),
        2
    ) AS podium_share_pct
FROM tournaments AS t
JOIN placements AS p
    ON p.event_id = t.event_id
   AND p.season_year = t.season_year
GROUP BY
    t.event_id,
    t.game_title_standardized,
    t.analysis_main_event_prize_pool_usd;

COMMIT;
