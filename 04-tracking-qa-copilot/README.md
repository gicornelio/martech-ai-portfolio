# 04 · Tracking spec and QA copilot

**Status:** ✅ Built. Running in production at work as a Claude Code plugin. The code stays internal; this page describes how it works, and I'm happy to demo it live.

## Problem
Tracking requests arrive as a sentence in a ticket ("track sign-ups on the new
page"). Turning that into a spec and then QA-ing a new Google Tag Manager
version across GA4, the CDP, ad platforms and the MMP is slow, manual and easy
to get wrong. Small mistakes, like a purchase tag that now fires on every page
or an order ID that starts carrying a user ID, ship to production and corrupt
bidding for weeks.

## How it works
1. **Spec first.** Every change starts from a tracking spec in a fixed format: page or flow, event, trigger, required parameters, expected tag.
2. **Version diff.** A script compares the live and new container exports and rates every change. Custom HTML, a tag with no trigger, a conversion tag that now fires on all pages, a removed trigger other tags depend on: all flagged as high risk. Deterministic code, not the model, does the diff.
3. **Session review.** A second script reads the Tag Assistant test session and checks that it tested the new version, that changed tags fired (or stayed paused) and that nothing errored or double-fired.
4. **Old vs new conversion logic.** For every changed conversion tag the model states in plain words what the old version sent and what the new one sends (trigger, order ID, value, user ID, account) and flags anything that would hurt deduplication or attribution.
5. **Optional checks:** live firing in a browser, and GA4/dataLayer events against the spec.
6. **Verdict and release note.** Approve, approve with follow-ups, or do not approve. Then a short Slack announcement, **posted only after a person says yes**. The plugin never publishes in GTM.

## Example
What the version-diff step returns on two small sample containers: [`examples/version_diff_output.md`](examples/version_diff_output.md).

## Outputs
- Risk-rated diff and a "test these" list
- Session checklist: Pass / Fail / Not tested, with evidence
- Verdict, risks to decide on, and the release announcement draft

## How I measure it
- Releases that go out with a completed QA (target: all of them)
- Tracking defects caught in QA vs found in production afterwards
- Time from "version saved" to "approved"

## Why the human stays in the loop
The cost of a wrong tag is high and invisible: platforms optimize on whatever
you send them. The copilot does the reading and checking; the decision to
publish, and the message that announces it, stay with a person.
