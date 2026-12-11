# 08 · Flight deal monitor

**Status:** ✅ Built. Ran for real in November 2026 for a São Paulo → Buenos Aires trip, then shut itself down on schedule.

## Problem
Fares move several times a day, and the good ones don't last. Checking by hand
is tedious, and generic price alerts are noisy: they fire on any change, for
routes and dates you don't care about.

## How it works
1. **Clear brief.** One route (São Paulo → Buenos Aires), fixed dates and the
   constraints that matter (airports, schedule, budget). Written once, in plain
   language, so the agent knows what "a good deal" means for this trip.
2. **Scheduled checks.** A scheduled agent searches fares on a recurring basis
   and compares them with what it has already seen.
3. **Alert only when it matters.** It notifies me only when a fare fits the
   brief and is meaningfully better than before. No alert means nothing worth acting on.
4. **Human decides and buys.** The agent never books, pays or signs in. It
   finds, compares and tells me; the decision and the purchase are mine.
5. **Built-in end date.** A second, one-time scheduled task fired after the
   monitoring window closed, deleted the monitor and told me it was done. No
   forgotten jobs running (and spending) forever.

## Files
- [`monitor_prompt.md`](monitor_prompt.md): a generic version of the monitor's instructions

## Why it's in a marketing portfolio
The pattern is the same one I use for marketing monitoring (projects 01, 02 and 06):
- a written definition of what "worth alerting" means, instead of alerting on every change
- comparison against a baseline, not a single data point
- a person in charge of every action with consequences
- a lifecycle: every scheduled job has an owner and an end condition
