# Example daily note

Written by Claude from [`prompts/daily_note_prompt.md`](../prompts/daily_note_prompt.md)
with the three example outputs in this folder as input. This one covers the
October spike in the synthetic data; the agent was not told what was planted.

---

**Traffic quality · week of Oct 5 · 🔴 spike**

Bot-likely traffic is **26% of user-days** this week, against a 4.5% baseline from late October and November.

**What changed:** a new wave of one-page Direct visits from **Vietnam**, a country outside our markets, landing on the home page with no interaction and no purchases. Most of them also come from cities that never convert. Users from the same country who browse normally are *not* flagged.

**Where it lands:** Direct (45% of its user-days are bot-likely over the period) and Referral (23%). Direct CVR is 2.62% on all traffic vs **4.79% clean**.

**Reporting impact:** this week's topline CVR reads **3.24%; clean it is 4.38%**. Report the clean number, or annotate the spike.

**Suggested exclusion (for approval):** reporting filter on *country outside markets AND no interaction*. A firewall rule needs a check with engineering first.

---

**Same agent, week of Nov 23:** bot share is back to baseline (4.7%), but CVR fell on clean traffic too (4.97% → 3.60%). That is not bots, so the note points to the anomaly explainer, which traces it to a Safari tracking break.
