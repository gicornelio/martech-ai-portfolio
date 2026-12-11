-- How much bot-likely users distort each channel: traffic and conversion rate
-- with and without them. Run from the repo root:
--   duckdb -c ".read 01-bot-detection/sql/traffic_impact.sql"
-- Bot-likely = a user with NO INTERACTION who shows AT LEAST ONE automation fingerprint.
--   No interaction: never more than one page view per session and no event besides
--   session_start / page_view (no scroll, click, engagement, purchase). Does not rely
--   on engagement time.
--   Fingerprints (each one something a person can verify):
--     1. stale browser: 6+ major versions behind the version that engaged sessions
--        (2+ page views) run most. Real browsers auto-update.
--     2. foreign domain: landed on a country domain that isn't the visitor's country.
--     3. zero-conversion city: 500+ user-days and under 1 purchase per 10,000
--        (set the volume threshold to your traffic size).
--     4. out-of-market region: country outside the acquisition markets.
--   A fingerprint alone never flags a user who interacts: people do use old
--   browsers and travel. The no-interaction gate is what keeps false positives low.
-- Traffic unit: user-days (one user counted once per day), like the reporting it protects.
WITH sessions AS (
    SELECT * FROM read_csv_auto('sample-data/web_sessions.csv.gz')
),
acquisition_markets AS (
    SELECT * FROM (VALUES ('United States'), ('Canada'), ('Brazil'), ('Mexico'),
                          ('United Kingdom'), ('Germany')) AS t(country)
),
-- a country domain is only legitimate for visitors from that country
country_domains AS (
    SELECT * FROM (VALUES ('example.ca', 'Canada'), ('example.com.br', 'Brazil'),
                          ('example.com.mx', 'Mexico'), ('example.co.uk', 'United Kingdom'),
                          ('example.de', 'Germany')) AS t(hostname, domain_country)
),
current_versions AS (
    SELECT browser, MODE(browser_version) AS current_version
    FROM sessions
    WHERE pageviews >= 2
    GROUP BY browser
),
city_stats AS (
    SELECT
        country, city,
        COUNT(DISTINCT (event_date, user_pseudo_id))                               AS user_days,
        COUNT(DISTINCT CASE WHEN conversions > 0 THEN (event_date, user_pseudo_id) END) AS purchaser_days
    FROM sessions
    GROUP BY country, city
),
users AS (
    SELECT
        user_pseudo_id,
        ARG_MIN(country, event_date)          AS country,
        ARG_MIN(city, event_date)             AS city,
        ARG_MIN(browser, event_date)          AS browser,
        ARG_MIN(browser_version, event_date)  AS browser_version,
        ARG_MIN(hostname, event_date)         AS hostname,
        COUNT(DISTINCT event_date)            AS user_days,
        SUM(conversions)                      AS conversions,
        MAX(pageviews) <= 1 AND SUM(interaction_events) = 0 AS no_interaction
    FROM sessions
    GROUP BY user_pseudo_id
),
scored AS (
    SELECT
        u.*,
        COALESCE(u.browser_version <= cv.current_version - 6, FALSE)          AS stale_browser,
        (u.hostname <> 'example.com'
         AND COALESCE(cd.domain_country <> u.country, TRUE))                  AS foreign_domain,
        COALESCE(cs.user_days >= 500
                 AND cs.purchaser_days * 1.0 / cs.user_days < 0.0001, FALSE) AS zero_conversion_city,
        (am.country IS NULL)                                                  AS out_of_market
    FROM users u
    LEFT JOIN current_versions cv USING (browser)
    LEFT JOIN country_domains cd USING (hostname)
    LEFT JOIN city_stats cs USING (country, city)
    LEFT JOIN acquisition_markets am USING (country)
),
flagged AS (
    SELECT
        *,
        stale_browser::INT + foreign_domain::INT + zero_conversion_city::INT + out_of_market::INT AS fingerprints,
        no_interaction AND (stale_browser OR foreign_domain OR zero_conversion_city OR out_of_market) AS bot_likely,
        CASE
            WHEN NOT no_interaction THEN 'Interacted (not flagged)'
            WHEN stale_browser::INT + foreign_domain::INT + zero_conversion_city::INT + out_of_market::INT >= 2
                THEN 'Flagged: 2+ fingerprints'
            WHEN stale_browser        THEN 'Flagged: stale browser'
            WHEN foreign_domain       THEN 'Flagged: foreign country domain'
            WHEN zero_conversion_city THEN 'Flagged: zero-conversion city'
            WHEN out_of_market        THEN 'Flagged: out-of-market region'
            ELSE 'No interaction, no fingerprint (not flagged)'
        END AS bot_signal
    FROM scored
),
user_days AS (
    SELECT
        s.event_date, s.user_pseudo_id,
        ARG_MIN(s.channel_group, s.session_id) AS channel_group,   -- first session of the day
        MAX(s.conversions)                     AS converted,
        ANY_VALUE(f.bot_likely)                AS bot_likely
    FROM sessions s
    JOIN flagged f USING (user_pseudo_id)
    GROUP BY s.event_date, s.user_pseudo_id
)
SELECT
    channel_group,
    COUNT(*)                                              AS user_days_all,
    COUNT(*) FILTER (WHERE NOT bot_likely)                AS user_days_clean,
    ROUND(100.0 * COUNT(*) FILTER (WHERE bot_likely) / COUNT(*), 1) AS pct_bot_likely,
    ROUND(100.0 * SUM(converted) / COUNT(*), 2)           AS cvr_all_pct,
    ROUND(100.0 * SUM(converted) FILTER (WHERE NOT bot_likely)
          / COUNT(*) FILTER (WHERE NOT bot_likely), 2)    AS cvr_clean_pct
FROM user_days
GROUP BY channel_group
ORDER BY pct_bot_likely DESC, channel_group;
