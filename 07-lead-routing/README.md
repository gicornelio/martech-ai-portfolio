# 07 · Inbound lead research and priority routing

**Status:** 📐 Design

## Problem
B2B inbound forms bring a mix of strong leads, students, competitors and spam.
Sales either wastes time on bad leads or reacts slowly to good ones, and ad
platforms get optimized on form fills instead of qualified pipeline.

## How it works
1. **Trigger.** A new form submission lands in the CRM.
2. **Research.** An agent enriches the lead from public sources (company website, size, industry, location) and from what the person wrote in the form.
3. **Score with written rules.** The ideal customer profile and disqualifiers are written as explicit rules. The LLM applies them and must quote the rule behind each decision. Output: priority (high / normal / low / spam), reasons, and a two-line brief for the rep.
4. **Route.** High priority goes to a rep immediately; normal follows the usual queue; spam is held for review, never deleted.
5. **Close the loop.** Qualified stages (MQL → SQL → opportunity) are sent back to ad platforms as offline conversions, so campaigns learn from pipeline quality and not just volume.

## Outputs
- Enriched CRM record + priority + reasons
- Rep brief
- Offline conversion feed by stage

## How I'd measure it
- Speed to first contact for high-priority leads
- Agreement rate between agent priority and rep judgment (weekly sample)
- Cost per SQL / opportunity in campaigns optimized on the feedback

## Background
I've built the "close the loop" part before: CRM stages sent through the
warehouse and a CDP to Google Ads and Meta as offline conversions. The agent
adds the front half: research and routing at the moment the lead arrives.
