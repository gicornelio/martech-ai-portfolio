# 02 · Performance anomaly explainer

**Status:** 🧪 Prototype. The SQL runs on the synthetic dataset, and the explanation step was run with Claude on its output.

## Problem
Alerts tell you *that* something moved, not *why*. Every alert turns into
someone opening four dashboards to figure out whether it's a tracking break, a
media change, a site issue or noise. Tracking breaks are the expensive ones:
bidding algorithms keep optimizing on broken signals until someone notices.

## How it works
1. **Detect** ([`sql/weekly_alerts.sql`](sql/weekly_alerts.sql)): region × channel, last week vs the
   average of the previous 4 weeks. Fires on traffic −30% or conversions −15%,
   with minimum volumes.
2. **Collect evidence** ([`sql/drilldown.sql`](sql/drilldown.sql)): the same week broken down by
   browser, device, region and channel. This is what separates the causes:
   a tracking break drops conversions while sessions hold, concentrated in
   one browser or platform; a media change drops sessions while conversion rate holds.
3. **Explain** ([`prompts/explainer_prompt.md`](prompts/explainer_prompt.md)): an LLM reads both outputs plus
   a change log and returns structured findings: likely cause, confidence,
   evidence, the alternative it ruled out, next checks, and who should own it.
4. **Human decides.** The agent posts to Slack. It never pauses campaigns or edits tags.

## Try it
```bash
pip install duckdb
duckdb -c ".read 02-anomaly-explainer/sql/weekly_alerts.sql"
duckdb -c ".read 02-anomaly-explainer/sql/drilldown.sql"
```
Then paste the prompt and both outputs into an LLM, or read the result in
[`examples/example_explanation.md`](examples/example_explanation.md).

## Result on the sample data
The last week of the dataset has two planted problems. The agent was not told about them and found both:
- **Safari conversions −66%** with Safari traffic flat → classified as *tracking*, high confidence.
- **LATAM Paid Social traffic −44%** with stable conversion rate → classified as *media*.
- It also called a −14% Chrome dip *noise* instead of raising a third alarm.

## Design choices
- **4-week baseline, not last week.** A single prior week is noisy; the first version of this query raised false alarms on a lucky week.
- **Structured output.** JSON makes the result easy to post, log and evaluate over time.
- **"What it is not."** Forcing the model to name the alternative it ruled out makes weak reasoning easy to spot.

## How I'd measure it in production
- Time from alert to known cause
- % of explanations a human marks correct (weekly review)
- Tracking breaks caught before they affect a full bidding cycle
