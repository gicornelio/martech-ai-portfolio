# 01 · Traffic quality and bot detection

**Status:** ✅ Built. Running in production at work; this folder is a public rebuild on synthetic data (runnable SQL included).

## Problem
Bot and spam traffic inflates sessions, drags conversion rate down and pollutes
the audiences that ad platforms learn from. It usually lands in Direct,
Referral and Organic, the channels nobody pays for, so it goes unnoticed and
quietly distorts every rate in the report. A typical case: traffic jumps,
conversions don't follow, and the team spends days arguing about whether CVR "really" dropped.

## How it works
1. **A no-interaction gate.** A user is only a candidate if they never do more than land: at most one page view per session and no other event (no scroll, click, engagement or purchase). This doesn't rely on engagement time, which is easy to fake and easy to break.
2. **Plus at least one fingerprint**, each something a human can verify ([`sql/bot_likely_users.sql`](sql/bot_likely_users.sql)):
   - **stale browser:** 6+ major versions behind the version that engaged visitors run most (real browsers auto-update)
   - **foreign domain:** landed on a country domain that isn't the visitor's country
   - **zero-conversion city:** a city with lots of traffic and practically no purchases (typical of data centers)
   - **out-of-market region:** a country outside the acquisition markets
3. **Why both.** A fingerprint alone has too many false positives: people do use old browsers, travel and browse from abroad. Requiring no interaction as well is what keeps real users out of the bot bucket.
4. **Impact views:** traffic and conversion rate by channel with and without bot-likely users ([`sql/traffic_impact.sql`](sql/traffic_impact.sql)), and a weekly trend that shows whether a spike came with conversions ([`sql/weekly_trend.sql`](sql/weekly_trend.sql)).
5. **Agent layer:** a daily job runs the queries and an LLM writes a short note ([`prompts/daily_note_prompt.md`](prompts/daily_note_prompt.md)): status, what changed, which channels are affected, the reporting impact, and a suggested exclusion. A human approves any exclusion before it goes live.

## Try it
```bash
pip install duckdb
duckdb -c ".read 01-bot-detection/sql/bot_likely_users.sql"
duckdb -c ".read 01-bot-detection/sql/traffic_impact.sql"
duckdb -c ".read 01-bot-detection/sql/weekly_trend.sql"
```

## Result on the sample data
The dataset has two kinds of planted bad traffic: 60 bot users that come back every day, and a three-week October surge of one-page Direct visits from a country outside the markets. It also has real visitors from that same country who browse normally.
- **Flags all 60 planted bots and all 7,551 surge visits, and none of the 32,913 real users** ([output](examples/bot_likely_users_output.md)).
- **The 70 real visitors from the out-of-market country are not flagged**, because they interact. That's the gate doing its job.
- During the surge, bot-likely traffic is ~26% of user-days, and topline CVR reads 3.24% when the clean number is 4.38% ([output](examples/weekly_trend_output.md)).
- Direct is hit hardest: 45% of its user-days are bot-likely, and its CVR goes from 2.62% to 4.79% once they're removed ([output](examples/traffic_impact_output.md)).
- The daily note for that week, written by the agent: [`examples/example_daily_note.md`](examples/example_daily_note.md).

## How I measure it
- Share of user-days flagged, by channel and region, week over week (the baseline is what makes a spike visible)
- Gap between topline and clean conversion rate: when it opens up, reporting needs an annotation
- False positives, from a manual review sample of flagged users: any flagged user who later converts or interacts is a miss
