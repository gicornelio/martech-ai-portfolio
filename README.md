# Martech AI Portfolio

**LLM and agent workflows for marketing measurement, tracking and attribution.**
By [Giovanna Cornelio](https://github.com/gicornelio) · Marketing Technology Manager · Brazil (remote)

I work on the data layer that marketing decisions run on: tracking (GA4, GTM,
Segment, AppsFlyer, Meta CAPI, offline conversions), warehouse models
(Snowflake, BigQuery, dbt) and the reporting on top. This repo shows how I
apply LLMs and agents to the problems I deal with every day: bad traffic,
unexplained KPI swings, numbers that don't match across tools, and tracking
that drifts from its spec.

> All data in this repo is synthetic. No employer or client data, table names or metrics are used.

## Projects

| # | Project | Status | What it shows |
|---|---|---|---|
| 01 | [Traffic quality and bot detection](01-bot-detection/) | ✅ Built | No-interaction gate + fingerprints; impact on channel conversion rates |
| 02 | [Performance anomaly explainer](02-anomaly-explainer/) | 🧪 Prototype | Alerting SQL + LLM that separates tracking breaks from media changes |
| 03 | [Attribution reconciliation assistant](03-attribution-reconciliation/) | 📐 Design | Ad platforms vs MMP vs GA4 vs database, with a written rulebook |
| 04 | [Tracking spec and QA copilot](04-tracking-qa-copilot/) | ✅ Built | GTM release QA: version diff, test-session review, release note with approval |
| 05 | [Metrics context layer for AI analytics](05-metrics-context-layer/) | ✅ Built | Event map across platforms, glossary, rules and golden questions |
| 06 | [Martech radar](06-martech-radar/) | ✅ Built | Bi-weekly digest of platform changes that affect the stack |
| 07 | [Inbound lead research and routing](07-lead-routing/) | 📐 Design | Lead enrichment, rule-based priority, offline conversions by stage |
| 08 | [Flight deal monitor](08-flight-deal-monitor/) | ✅ Built | Scheduled agent with a clear goal, alert rules and a built-in end date |

✅ **Built**: running for real (work projects are shown as rebuilds on synthetic data or as write-ups; their code stays internal) · 🧪 **Prototype**: works end to end on sample data · 📐 **Design**: spec and approach, not built yet

## How I build agents

1. **Context first.** Most of the quality comes from what the model knows: metric definitions, taxonomy, the rules of the business. I write that down before writing prompts.
2. **Structured outputs.** Agents return JSON or a fixed template, so results can be logged, reviewed and compared over time.
3. **Human in the loop.** Agents explain, draft and route. They don't change tags, pause campaigns or send messages. A person approves anything with consequences.
4. **Tested, not trusted.** Each agent has a small set of known cases (planted anomalies, golden questions) it must get right before and after every change.
5. **Privacy by design.** Minimum data, no personal data in prompts unless needed, and consent rules (LGPD/GDPR) respected end to end.

## Run the code

```bash
pip install duckdb
duckdb -c ".read 01-bot-detection/sql/bot_likely_users.sql"
duckdb -c ".read 01-bot-detection/sql/weekly_trend.sql"
duckdb -c ".read 02-anomaly-explainer/sql/weekly_alerts.sql"
duckdb -c ".read 02-anomaly-explainer/sql/drilldown.sql"
```
Run from the repo root. The SQL is written for DuckDB and ports to Snowflake or BigQuery by replacing `read_csv_auto(...)` with a table.

## Tools
SQL · Snowflake · BigQuery · dbt · Hex · GA4 · Google Tag Manager · Segment · AppsFlyer · Meta Conversions API · Google Ads offline conversions · Claude · Claude Code
