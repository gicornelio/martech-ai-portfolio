# Rules of use

Given to every AI tool and analyst together with `event_map.yml` and
`metrics_glossary.yml`. Short on purpose: each rule exists because someone got
it wrong once.

1. **Pick the source by the question.**
   - How many new customers? Backend (`subscription_start_server`).
   - Which channel brought them, and at what rate? Web analytics model (traffic, conversions, CVR).
   - Is a campaign optimizing well? The ad platform's own numbers, compared only with itself over time.
2. **Never add up platform-reported conversions.** Each platform counts the same customer.
3. **Client-side is web only; server-side is web + app.** Don't compare one with the other without saying so.
4. **Reactivations are not acquisition.** Keep them out of new-customer counts, CAC and CVR.
5. **Names lie.** Check the event map before trusting an event name: in GA4, `subscribe_web` is a checkout start and `purchase` includes free trials.
6. **Expect gaps, explain them.** Client vs server, consent, ad blockers, attribution windows and app vs web all make sources differ. A gap inside these reasons is expected; a gap outside them is a ticket.
7. **When the context doesn't cover the question, say so.** Don't guess a definition.
