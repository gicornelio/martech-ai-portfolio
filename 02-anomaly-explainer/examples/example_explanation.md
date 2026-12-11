# Example explanation

Produced by Claude from `prompts/explainer_prompt.md`, with
[`weekly_alerts_output.md`](weekly_alerts_output.md) and
[`drilldown_output.md`](drilldown_output.md) as input and an empty change log.
The synthetic data has two planted problems (a Safari conversion tracking
break and a LATAM Paid Social traffic drop). The agent was not told about them.

```json
{
  "findings": [
    {
      "alerts_covered": ["NA / Organic Search", "NA / Paid Search", "LATAM / Organic Search", "LATAM / Paid Search"],
      "likely_cause": "tracking",
      "confidence": "high",
      "evidence": [
        "Safari conversions -66.5% (125 -> 42) while Safari sessions -2.2%",
        "Safari conversion rate 4.83% -> 1.65%; Edge flat (4.66% -> 4.68%)",
        "Conversion drops appear in every channel except Referral while sessions are flat, which points away from media"
      ],
      "what_it_is_not": "A site-wide conversion problem would hit all browsers. Edge is flat and Chrome (-14%) is within normal variation for its volume.",
      "next_checks": [
        "Check the conversion tag in Safari / WebKit (tag manager preview, consent mode, ITP-related cookie changes)",
        "Compare platform-reported conversions (backend or payment data) for Safari users vs analytics; if backend is flat, it's tracking only",
        "Look for a release or tag change in the last 7-10 days"
      ],
      "suggested_owner": "tracking"
    },
    {
      "alerts_covered": ["LATAM / Paid Social"],
      "likely_cause": "media",
      "confidence": "medium",
      "evidence": [
        "LATAM Paid Social sessions -44.1% (557 -> 311)",
        "Paid Social conversion rate held overall (2.98% -> 3.03%), so the traffic that did arrive converted normally",
        "Other LATAM channels kept their traffic (Organic -3%, Paid Search 0%)"
      ],
      "what_it_is_not": "Not tracking: a tracking issue would drop conversions with sessions intact. Here sessions dropped.",
      "next_checks": [
        "Check spend and impressions for LATAM social campaigns in the ad platform",
        "Look for paused campaigns, budget caps, or rejected ads",
        "Confirm UTMs on any new LATAM social campaigns (mis-tagged traffic would show up in another channel)"
      ],
      "suggested_owner": "media buyer"
    },
    {
      "alerts_covered": [],
      "likely_cause": "noise",
      "confidence": "medium",
      "evidence": ["Chrome conversions -14.3% (233 -> 200) with stable sessions; below the 15% threshold and inside normal weekly variation at this volume"],
      "what_it_is_not": "Not part of the Safari issue unless it continues next week.",
      "next_checks": ["Re-check next week; no action now"],
      "suggested_owner": "none"
    }
  ],
  "summary": "Most conversion alerts come from one cause: Safari conversions fell ~66% while Safari traffic held, which looks like a tracking break. Tracking owner should check the Safari tag and compare with backend data.\nSeparately, LATAM Paid Social traffic fell ~44% with normal conversion rate: check spend and campaign status.\nChrome's small dip looks like noise."
}
```

**What a human still decides:** whether to annotate the reporting period, pause
bidding on the affected conversion, and who fixes the tag. The agent only
explains and routes.
