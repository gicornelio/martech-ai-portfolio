# 03 · Attribution reconciliation assistant

**Status:** 📐 Design

## Problem
Ad platforms, the mobile measurement partner (AppsFlyer/Adjust), GA4 and the
internal database never report the same number of conversions. Every month,
someone spends hours explaining the gap to finance or leadership, and the
explanation is rarely written down, so it gets rebuilt from scratch next time.

## How it works
1. **Same grain first.** SQL brings each source to one table: date × channel × platform × conversion type, with each source's attribution window and model recorded next to its numbers.
2. **Known-difference rules.** A written rulebook of expected gaps and their usual size: click vs view windows, SKAN delays and thresholds, consent and ad-blocker loss, timezone cutoffs, re-attribution, dedup between web and app.
3. **LLM explains the gap.** It gets the reconciled table plus the rulebook and classifies each gap as *expected* (inside a known rule and range) or *unexplained*, quoting the rule it used.
4. **Output:** a monthly reconciliation note, with expected gaps in one line each and unexplained gaps listed as investigation tickets for a human.

## Outputs
- Reconciliation table (source × channel × week)
- Monthly note for stakeholders: "the numbers differ by X, and here is why"
- Ticket list for unexplained gaps

## How I'd measure it
- Share of the total gap that is explained
- Hours spent on monthly reconciliation, before and after
- Number of unexplained gaps that turn out to be real tracking bugs

## Background
Reconciling web/app, GA4, the MMP and the internal database is part of my
day-to-day work. The rulebook is the part that usually lives only in one
person's head; writing it down is half the value of this project.
