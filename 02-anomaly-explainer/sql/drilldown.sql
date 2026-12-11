-- Step 2: the evidence pack the agent reads. Last week vs the average of the
-- previous 4 weeks, broken down by the dimensions that usually separate a
-- tracking problem from a media problem:
--   * tracking break -> conversions fall while sessions hold, concentrated in
--     one browser / device / platform, across all channels
--   * media change   -> sessions fall with a stable conversion rate,
--     concentrated in one channel / region
-- Run from the repo root:
--   duckdb -c ".read 02-anomaly-explainer/sql/drilldown.sql"

WITH sessions AS (
    SELECT * FROM read_csv_auto('sample-data/web_sessions.csv.gz')
),
last_week AS (
    SELECT MAX(DATE_TRUNC('week', event_date)) AS wk FROM sessions
),
tagged AS (
    SELECT s.*,
        CASE WHEN DATE_TRUNC('week', s.event_date) = lw.wk THEN 'this_week' ELSE 'baseline' END AS period
    FROM sessions s, last_week lw
    WHERE DATE_TRUNC('week', s.event_date) >= lw.wk - INTERVAL 28 DAY
),
by_dim AS (
    SELECT 'browser' AS dimension, browser AS value, period, COUNT(*) AS sessions, SUM(conversions) AS conversions FROM tagged GROUP BY ALL
    UNION ALL
    SELECT 'device_category', device_category, period, COUNT(*), SUM(conversions) FROM tagged GROUP BY ALL
    UNION ALL
    SELECT 'region', region, period, COUNT(*), SUM(conversions) FROM tagged GROUP BY ALL
    UNION ALL
    SELECT 'channel_group', channel_group, period, COUNT(*), SUM(conversions) FROM tagged GROUP BY ALL
),
pivoted AS (
    SELECT
        dimension, value,
        SUM(sessions)    FILTER (WHERE period = 'baseline') / 4.0 AS sessions_baseline,
        SUM(sessions)    FILTER (WHERE period = 'this_week')      AS sessions_now,
        SUM(conversions) FILTER (WHERE period = 'baseline') / 4.0 AS conv_baseline,
        SUM(conversions) FILTER (WHERE period = 'this_week')      AS conv_now
    FROM by_dim
    GROUP BY dimension, value
)
SELECT
    dimension, value,
    ROUND(sessions_baseline) AS sessions_baseline, sessions_now,
    ROUND(100.0 * (sessions_now - sessions_baseline) / sessions_baseline, 1) AS sessions_pct,
    ROUND(conv_baseline) AS conv_baseline, conv_now,
    ROUND(100.0 * (conv_now - conv_baseline) / NULLIF(conv_baseline, 0), 1)  AS conv_pct,
    ROUND(100.0 * conv_baseline / sessions_baseline, 2)                      AS cvr_baseline_pct,
    ROUND(100.0 * conv_now / sessions_now, 2)                                AS cvr_now_pct
FROM pivoted
ORDER BY dimension, value;
