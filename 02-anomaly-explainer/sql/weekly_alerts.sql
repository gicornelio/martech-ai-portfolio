-- Step 1 of the anomaly explainer: detect drops by region x channel.
-- Rules: traffic down 30% or more, or conversions down 15% or more, against
-- the average of the previous 4 weeks (a single prior week is noisy and
-- causes false alarms). Minimum volumes keep tiny segments from paging anyone.
-- Run from the repo root:
--   duckdb -c ".read 02-anomaly-explainer/sql/weekly_alerts.sql"

WITH sessions AS (
    SELECT * FROM read_csv_auto('sample-data/web_sessions.csv.gz')
),
weekly AS (
    SELECT
        DATE_TRUNC('week', event_date)  AS week_start,
        region,
        channel_group,
        COUNT(*)                        AS sessions,
        SUM(conversions)                AS conversions
    FROM sessions
    GROUP BY ALL
),
with_baseline AS (
    SELECT
        *,
        AVG(sessions)    OVER w AS sessions_baseline,
        AVG(conversions) OVER w AS conversions_baseline
    FROM weekly
    WINDOW w AS (PARTITION BY region, channel_group ORDER BY week_start
                 ROWS BETWEEN 4 PRECEDING AND 1 PRECEDING)
)
SELECT
    week_start, region, channel_group,
    ROUND(sessions_baseline)                                                   AS sessions_baseline,
    sessions,
    ROUND(100.0 * (sessions - sessions_baseline) / sessions_baseline, 1)       AS sessions_vs_baseline_pct,
    ROUND(conversions_baseline)                                                AS conversions_baseline,
    conversions,
    ROUND(100.0 * (conversions - conversions_baseline) / conversions_baseline, 1) AS conversions_vs_baseline_pct,
    CONCAT_WS(' + ',
        CASE WHEN sessions_baseline >= 200 AND sessions <= sessions_baseline * 0.70 THEN 'traffic drop' END,
        CASE WHEN conversions_baseline >= 30 AND conversions <= conversions_baseline * 0.85 THEN 'conversion drop' END
    ) AS alert_type
FROM with_baseline
WHERE week_start = (SELECT MAX(week_start) FROM weekly)
  AND (
        (sessions_baseline >= 200 AND sessions <= sessions_baseline * 0.70)
     OR (conversions_baseline >= 30 AND conversions <= conversions_baseline * 0.85)
  )
ORDER BY region, channel_group;
