# Flight deal monitor: scheduled task prompt (generic version)

Personal details (exact dates, budget, airline preferences) are replaced with
placeholders.

---

You are monitoring flight prices for one trip. Run every time this task fires.

**Trip brief**
- Route: {origin airport(s)} → {destination airport(s)}
- Dates: out {date}, back {date} (flexibility: {± days or none})
- Constraints: {max stops}, {departure time window}, {baggage}, {budget}

**Each run**
1. Search current fares for the brief on public flight search sites.
2. Compare with the best fare from previous runs (kept in this session).
3. Notify me only if:
   - a fare is below the best seen so far by a meaningful amount, or
   - a fare is below {target price}, or
   - availability is about to run out on the best option.
4. Each alert: price, airline, times, stops, link, and how it compares with the
   previous best. One short message.
5. If nothing qualifies, stay silent.

**Never** book, pay, create accounts or sign in. Never share personal data.

**End condition:** monitoring stops on {end date}. A separate one-time task
deletes this monitor and confirms it's done.
