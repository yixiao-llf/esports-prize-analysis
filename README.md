# Esports World Cup 2025 Prize Analysis

An end-to-end data analytics project using **PostgreSQL, SQL, and Power BI** to analyze Esports World Cup 2025 event prize pools, recorded top-finish payouts, official entries, club performance, and Club Championship results.

## Project Overview

This project consolidates verified event, placement, prize, and club championship data into a structured PostgreSQL database and presents the results through a three-page Power BI dashboard.

The analysis covers:

- 25 Esports World Cup 2025 events
- $38.0M in comparable main-event prize pools
- $21.3M in recorded top-finish prize payouts
- 504 official entries
- Club Championship rankings and prize distribution
- Differences between displayed Club Championship points and independently confirmed credited points

## Tools Used

- **PostgreSQL** — database design, data storage, validation, and analysis
- **SQL** — table creation, data-quality checks, views, and portfolio queries
- **Power BI** — data modeling, DAX measures, interactive dashboards, and PDF export
- **Excel / CSV** — source-data review and preprocessing

## Dashboard Pages

### 1. Overview

![Overview Dashboard](images/overview.png)

Highlights:

- Total events
- Total event prize pool
- Recorded top-finish prize
- Total official entries
- Average event recorded share
- Top 10 event prize pools
- Club Championship top five
- Team vs. individual event mix
- Final Club Championship standings

### 2. Club Analysis

![Club Analysis Dashboard](images/club_analysis.png)

Highlights:

- Top 10 clubs by recorded top-finish prize
- Club finish distribution
- Displayed vs. independently confirmed Club Championship points
- Strict ranking logic to prevent Top N ties from returning more than 10 clubs

### 3. Event Analysis

![Event Analysis Dashboard](images/event_analysis.png)

Highlights:

- Main prize pool vs. recorded top-finish prize
- Top 10 events by recorded top-finish share
- Official entries vs. prize pool
- Calendar span vs. listed competition days
- Interactive Team / Individual event filtering

## Key Findings

- Team events account for 19 of 25 events and approximately 83.7% of the comparable prize pool.
- The average event-level recorded top-finish share is 57.07%.
- Team Falcons finished first in the Club Championship with 5,200 points.
- Team Liquid recorded the most championships in the verified top-finish dataset.
- Dota 2, Honor of Kings, Mobile Legends: Bang Bang, and PUBG MOBILE each had a $3.0M main-event prize pool.
- Displayed Club Championship points should not automatically be interpreted as credited final points without supporting evidence.

## Data Model

The PostgreSQL schema contains four core tables:

- `tournaments`
- `placements`
- `club_standings`
- `club_prize_distribution`

Three analytical views support the Power BI model:

- `vw_event_analysis`
- `vw_club_top_finish_summary`
- `vw_club_championship_dashboard`

## Data Validation

The project includes a comprehensive SQL validation suite covering:

- Row counts
- Primary-key uniqueness
- Referential integrity
- Invalid or missing dates
- Calendar-span consistency
- Prize-pool totals
- Duplicate placement records
- Club Championship prize allocation
- View row counts
- Verification-status checks

All 21 validation checks passed before dashboard development.

## Repository Structure

```text
esports-prize-analysis/
├── README.md
├── dashboard/
│   ├── Esports_World_Cup_2025_Analytics_Dashboard.pbix
│   └── Esports_World_Cup_2025_Analytics_Dashboard.pdf
├── data/
│   ├── raw/
│   └── cleaned/
├── images/
│   ├── overview.png
│   ├── club_analysis.png
│   └── event_analysis.png
└── sql/
```

## Data Notes and Limitations

- Recorded top-finish prize figures reflect verified or available placement records and may not represent the full prize distribution.
- Official entries use the source's native unit: clubs for team events and players for individual events.
- Confirmed credited Club Championship points include only independently verifiable records.
- Blank confirmed-point values do not necessarily mean that no points were earned.
- For FC Pro World Championship, the analysis uses the $1.0M main-event pool; the $1.5M listed total includes additional components.
- The Power BI file uses a local PostgreSQL connection. Cached report data can be viewed, but refreshing requires access to the original database or an updated data source.

## Dashboard Files

- [Power BI Dashboard](dashboard/Esports_World_Cup_2025_Analytics_Dashboard.pbix)
- [Dashboard PDF](dashboard/Esports_World_Cup_2025_Analytics_Dashboard.pdf)

## Author

**Lulang Fan**  
Applied Mathematics & Statistics and Economics  
Stony Brook University
