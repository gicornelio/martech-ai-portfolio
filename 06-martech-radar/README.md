# 06 · Martech radar

**Status:** ✅ Built. Runs every two weeks for my team at work; this folder holds the public version of the prompt and source list.

## Problem
Platform changes break tracking and measurement quietly: an API version
sunsets, a consent requirement changes, an attribution default moves, an
offline-conversion integration loses support. By the time someone notices,
weeks of data are affected. Keeping up means reading a dozen changelogs that
nobody has time for.

## How it works
1. **Fixed source list** ([`sources.md`](sources.md)): official release notes and changelogs only. No blogs, no rumors.
2. **Scheduled run every two weeks.** An agent reads what changed since the last run.
3. **Filter by our stack.** The prompt carries a short description of the stack and what we depend on, so the agent drops anything irrelevant.
4. **Classify each item:** *action required* (with deadline), *watch*, or *FYI*, with impact and a suggested owner.
5. **Post a digest** to Slack or email using a fixed template. Humans decide what becomes a ticket.

## Files
- [`prompt.md`](prompt.md): the agent's instructions and output template
- [`sources.md`](sources.md): the sources it reads
- [`examples/radar-2026-12-09.md`](examples/radar-2026-12-09.md): a real digest (Oct 9 – Dec 9, 2026). Items it couldn't confirm on an official page are marked "verify" instead of being stated as fact.

## How I measure it
- Action-required items caught before their deadline (e.g. the Dec 2026 run flagged a Meta Graph API version removal and the Google tag / GTM unification, both with 2027 deadlines)
- Items the team marks irrelevant (should trend down as the stack description improves)
- Gaps in coverage: tools in the stack with no source yet (the Dec run listed two)
