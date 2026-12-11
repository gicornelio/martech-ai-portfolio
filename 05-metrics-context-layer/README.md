# 05 · Marketing metrics context layer for AI analytics

**Status:** ✅ Built. Running in production at work; this folder shows the structure with a generic example company (no employer names, events or numbers).

## Problem
"Ask your data" tools and AI analysts give confident wrong answers when they
don't know the business definitions. In marketing the worst traps are events:
the same moment, a new subscription, has a different name in every tool, fires
client-side on the web and server-side for web and app, and some event names
say the opposite of what they measure. A model that reads `subscribe_web`
will count checkout clicks as subscriptions. The bottleneck isn't the model; it's the context.

## How it works
1. **Event map** ([`context/event_map.yml`](context/event_map.yml)). Each business event once, with what it means, where it fires (which pages and flows, web or app, client or server), its name in GA4, Meta, TikTok, Google Ads and the affiliate network, and its caveats: which version is deduplicated with which, what it does *not* include, which names are misleading.
2. **Metrics glossary** ([`context/metrics_glossary.yml`](context/metrics_glossary.yml)). Traffic, conversions, CVR, new subscriptions and platform-reported conversions: definition, grain, source of truth and what to watch out for.
3. **Rules of use** ([`context/rules.md`](context/rules.md)). Which source answers which question, never adding up platform numbers, reactivations are not acquisition, and "say so when the context doesn't cover it".
4. **Golden questions** ([`golden_questions.md`](golden_questions.md)). Ten real questions with verified answers, including the traps above. Every change to the context, the models or the AI tool is tested against them, the same way code is tested.

## Outputs
- Context files in the repo, versioned and reviewed like code
- A golden-question test set and its pass rate over time
- A short "how to ask" guide for marketing stakeholders

## How I measure it
- Golden-question pass rate, before and after every change (it should never drop)
- Share of stakeholder questions answered self-serve, without a ticket
- "Why doesn't this match?" tickets: fewer, and the ones left are real gaps

## Background
I've built warehouse models for web analytics, defined channel and session
rules with stakeholders, and maintained the event inventory across platforms.
This project is the step that makes that work usable by AI tools: the same
definitions, written so a model can't misread them.
