# Sample data

`web_sessions.csv.gz`: about 87,000 synthetic web sessions over 8 weeks
(2026-10-05 to 2026-11-29), one row per session, in a GA4-like shape.

**Everything is invented.** No employer or client data, table names or
metrics are used anywhere in this repo.

| Column | Description |
|---|---|
| event_date | session date |
| user_pseudo_id, session_id | random IDs |
| region, country, city, language | NA, LATAM, EMEA, plus out-of-market traffic |
| browser, browser_version, device_category | |
| channel_group | Organic Search, Paid Search, Paid Social, Direct, Email, Referral |
| landing_page | |
| engaged_seconds, pageviews | |
| conversions | 0 or 1 |
| hostname | `example.com` or a country domain (`example.de`, `example.com.br`…) |
| interaction_events | events beyond session_start / page_view (scroll, click, engagement, purchase) |

**Planted problems** (so the projects have something real to find):
1. **60 returning bots:** stale Chrome build, data-center cities (some outside the acquisition markets), about half on a country domain that isn't theirs, one page and no interaction.
2. **An out-of-market surge:** Oct 5–25, about 360 one-page Direct visits a day from a country outside the markets, with no interaction and no purchases. A few real visitors from the same country browse and buy normally, so a good filter must leave them alone.
3. **A media drop:** LATAM Paid Social traffic falls ~45% in the last week.
4. **A tracking break:** Safari conversions fall ~65% in the last week while Safari traffic stays flat.

Regenerate with `python3 sample-data/generate_sample_data.py` (fixed seeds, same output every time).
