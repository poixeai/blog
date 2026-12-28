---
title: "Claude Code Team plan pricing: $25 standard vs $125 premium seat, limits, and when Max is cheaper (2027)"
pubDatetime: 2026-12-28T04:12:00Z
modDatetime: 2026-12-28T04:12:00Z
description: "Claude Code is included with every Claude Team seat. What a $25 Standard seat and a $125 Premium seat actually buy, the 1.25x and 6.25x multipliers behind them, the 2–150 seat rule, and when a $5 API key beats all of it."
tags: [claude-code, claude, pricing, teams, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-team-plan-pricing-cover.png"
---

![Claude pricing page, Team & Enterprise tab: Standard seat $20/seat/month billed annually ($25 monthly), Premium seat $100 ($125 monthly), Enterprise $20/seat/month plus usage at API rates](../../../assets/images/blog/claude-code-team-plan-pricing-cover.png)

*claude.com/pricing, Team & Enterprise tab, captured 2026-12-28. Prices exclude tax and vary by region.*

"Claude Code team plan" is not a product you buy on its own. Claude Code comes attached to every Claude Team seat — and a Team seat comes in two sizes, $25 or $125 a month, with a per-session allowance that Anthropic describes only as a multiple of Pro. That leaves three real questions: what the multipliers mean, which seat a working developer needs, and when a pay-as-you-go API key is simply cheaper. Here are the numbers, taken from Anthropic's pricing page and help center on 2026-12-28.

## Every plan that includes Claude Code

| Plan | Monthly | Annual (per month) | Per-session usage | Monthly API credits |
|---|---|---|---|---|
| Pro | $20 | $17 | 1x (baseline) | — |
| Max | $100 | not offered | 5x Pro | $100 |
| Ultra | $200 | not offered | 10x Pro weekly, no 5-hour limit if verified | $200 |
| Team — Standard seat | $25 | $20 | 1.25x Pro | pooled, up to $500/org |
| Team — Premium seat | $125 | $100 | 6.25x Pro | pooled, up to $500/org |
| Enterprise | — | $20/seat + usage at API rates | not published | — |

Team is sold to organizations of 2 to 150 people, with a two-member minimum, and you can mix Standard and Premium seats in the same org. Max and Ultra are monthly only. Enterprise adds role-based access, SCIM, audit logs, a compliance API and HIPAA, but bills seats annually with a 20-seat minimum *plus* all usage at API rates.

## Why the multipliers are 1.25x and 6.25x

Anthropic's help center is the only place that publishes the multipliers: a **Standard seat includes 1.25x the Pro plan's per-session usage allowance**, and a **Premium seat includes 6.25x**, each with a weekly limit that applies across all models. The pricing page rounds this to "5x more usage than standard seats" — which is just 6.25 divided by 1.25.

Three limits matter more than the multiplier:

- **Limits belong to the member, not the team.** One person hitting a cap does not slow anyone else down, and unused allowance cannot be transferred.
- **Some Team orgs also carry shared daily or weekly caps** for the whole organization. If your team hits the shared cap, everyone waits for the reset even with personal allowance left.
- **Weekly resets happen at a fixed time** assigned to your account, not five hours after your first message. You see the next reset in Settings → Usage.

![Claude Help Center: Standard seats include 1.25x the Pro plan's per-session usage allowance, Premium seats 6.25x](../../../assets/images/blog/claude-code-team-plan-pricing-2.png)

*Claude Help Center, "What is the Team plan?", captured 2026-12-28.*

## The part nobody advertises: price per unit of usage

Divide the price by the multiple, and every plan lands on the same unit cost. Anthropic is not selling volume discounts; it is selling entry price.

| Plan | Monthly price ÷ multiple | Annual price ÷ multiple |
|---|---|---|
| Pro | $20.00 per 1x | $17.00 per 1x |
| Max | $20.00 per 1x | — |
| Ultra | $20.00 per 1x | — |
| Team Standard | $20.00 per 1x | **$16.00 per 1x** |
| Team Premium | $20.00 per 1x | **$16.00 per 1x** |

So a $125 Premium seat is not a worse deal than a $100 Max plan per unit of usage — it is the same $20 per 1x, wrapped in admin features. What Team actually sells is central billing, SSO, domain verification, usage analytics, organization-wide skills deployment and connectors for Google Drive, Gmail, Calendar, GitHub, Microsoft 365 and Slack. Anthropic also states no model training on Team content by default, and pooled Claude Platform API credits of up to $500 a month per organization.

Watch that last item. Those monthly API credits are for the Claude Platform, not a Claude Code budget — they do not top up usage credits, which are a separate prepaid balance an owner turns on at standard API rates with a spend cap.

## Five-developer math

- 5 Standard seats, monthly: **$125** → 6.25x Pro's per-session allowance, split as 1.25x each.
- 5 Standard seats, annual: **$100/month** → same allowance for 20% less.
- 4 Standard + 1 Premium, monthly: **$225** → 8.75x in total, with one member at 6.25x.
- 5 Max plans, monthly: **$500** → 25x, one per person, plus $500 in monthly API credits.

The totals look impressive and mean very little, because a heavy user cannot borrow a light user's allowance. If one person on a Team plan is hitting limits weekly, the fix is a Premium seat (or a 5x Max seat) for that person — not more Standard seats.

Cost per 1x also stops being the only question once a single person needs more than 6.25x Pro. That is Max's ceiling and Ultra's weekly 10x is the next step up, at $200.

## The holiday window ends January 3

From December 21, 2026 at 11am PT to **January 3, 2027 at 4pm PT**, usage counts half toward the five-hour and weekly limits on Pro, Max, Ultra, Team and seat-based Enterprise. Your organization must have been created before December 21 at 10am PT. It does not cover the API or usage credits, and on Team seats it halves Fable usage only on Premium seats. After January 3, the same workload eats twice the quota it does today.

## When a seat is the wrong buy

Two situations argue for an API key instead:

**Solo or occasional use.** Team starts at two seats, so the cheapest Team entry is $50 a month for 2.5x Pro. A single developer who codes in bursts is better served by Max ($100, 5x) or by paying per token.

**Spiky workloads.** Claude Code on a relay is billed per token, not per five-hour window. On Poixe AI, Claude Opus 5.6 is $3.20 in / $16.00 out per million tokens (list is $4 / $20, billed at 8.0 折), Sonnet 5.6 is $1.60 / $8.00, Haiku 5.5 is $0.08 / $0.40, and cache reads carry the same 20% cut. Top-ups start at $5, and the Anthropic Messages base URL is `https://api.poixe.com` — no `/v1`. The model list held 188 IDs on 2026-12-28.

In our own Claude Code measurements this month, an active day on the API averaged about $13 — so a $100 Max seat pays for itself in roughly eight active days, provided the 5x Pro allowance actually covers your sessions. The sensible pattern for a small team is a Team seat per person for the predictable daily work, plus one relay key as overflow so nobody stops mid-task waiting for a reset.

## Six things that bite

1. **Prices differ by region.** We captured this page twice: on 2026-12-24 it showed Pro at $22, Max at $110 and Ultra at $220; on 2026-12-28, $20 / $100 / $200. Check the currency and tax on your own billing page before budgeting.
2. **Monthly API credits are not Claude Code credits.** They are for the Claude Platform.
3. **Fable is usage-credit-only on Standard seats.** On Premium seats it gets 50% of the weekly limit.
4. **150 seats is the ceiling.** Above that you move to Enterprise, which has a 20-seat annual minimum plus usage at API rates.
5. **Only annual Team pricing reaches $16 per 1x**, and annual means paying up front.
6. **Team's extras thin out fast.** Role-based access, SCIM, audit logs and custom retention controls are Enterprise features on Anthropic's own comparison table.

## Sources

- Claude pricing page: https://claude.com/pricing (captured 2026-12-28)
- Claude Help Center, "What is the Team plan?": https://support.claude.com/en/articles/9266767-what-is-the-claude-team-plan
- Claude Help Center, "Holiday 2026 usage promotion": https://support.claude.com/en/articles/19096155-holiday-2026-usage-promotion
- Claude Help Center, usage and length limits: https://support.claude.com/en/articles/11647753-how-do-usage-and-length-limits-work
- Poixe AI model list and price table: https://api.poixe.com/v1/models · https://backend.poixe.com/api/tool/price_v2 (2026-12-28)
- Poixe AI Claude Code setup: https://docs.poixe.com
