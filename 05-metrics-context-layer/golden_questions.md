# Golden questions

The test set for the context layer. Each question has a verified answer and the
part of the context it depends on. Every change to the context, the models or
the AI tool is checked against the full set: a question that used to pass and
now fails blocks the change.

**How it's run:** the AI tool gets the three files in `context/` and the
questions, one at a time, with no other help. A person (or a second model with
the expected answers) grades each one as pass / partial / fail. A pass needs the
right answer *and* the right reason.

| # | Question | Expected answer | Depends on |
|---|---|---|---|
| 1 | How many new subscriptions did we get last week? | Count `subscription_start_server` (web + app), excluding reactivations. Not GA4 `purchase`, which is web-only and client-side. | event map, rule 1 |
| 2 | Meta reports more purchases than GA4. Is something broken? | Not necessarily. Meta receives client-side and server-side events (web + app), deduplicated by event_id, and uses its own attribution window; GA4 `purchase` is web-only, client-side and loses users to ad blockers and consent. Investigate only if the gap moves outside its usual range. | event map, rules 3 and 6 |
| 3 | What does `subscribe_web` in GA4 measure? | A click on the checkout CTA (checkout start). It is not a subscription, despite the name. | event map: checkout_start |
| 4 | Do reactivations count in the Google Ads signup conversion? | No. Reactivation has its own conversion action ("Reactivation"); the signup conversion fires only on new-signup checkout pages. | event map: reactivation |
| 5 | Does a signup in the mobile app fire GA4 `purchase`? | No. GA4 `purchase` is client-side web only. App signups reach GA4 as `subscription_server`. | event map |
| 6 | Which TikTok events does a server-side subscription start send? | Subscribe and CompleteRegistration. | event map: subscription_start_server |
| 7 | A visitor had three sessions yesterday. How much traffic is that? | One user-day. | glossary: traffic |
| 8 | Total conversions across Meta, TikTok and Google Ads last month? | Don't add them: each platform claims the same customers. Use the backend count for the total and each platform's number only for that platform. | rule 2, glossary |
| 9 | Does a corporate signup fire the client-side signup conversion? | Yes: it fires on every signup checkout page, corporate included. Filter by plan type if the analysis is consumer-only. | event map: fires_on |
| 10 | What's our refund rate? | Not covered by this context. Say so instead of guessing. | rule 7 |
