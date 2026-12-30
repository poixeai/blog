---
title: "Does Claude Pro include an API key? What Pro, Max and Ultra actually include (December 2026)"
pubDatetime: 2026-12-30T05:35:00Z
modDatetime: 2026-12-30T05:35:00Z
description: "No. Anthropic's own help center says the $20 Pro plan does not include API usage through the Claude Console. Max comes with $100 a month in API credits, Ultra $200, Team $20 per standard seat (pooled, capped at $500) — and none of it pays for Claude Code. The claim steps, the expiry rules, and what $100 buys on Opus 5.6 at 8.0 折."
tags: [claude, api-key, claude-code, pricing, anthropic]
draft: false
ogImage: "../../../assets/images/blog/claude-pro-api-cover.png"
---

![Claude Help Center article "What is the Pro plan?"](../../../assets/images/blog/claude-pro-api-cover.png)

*Anthropic's "What is the Pro plan?" article, captured 2026-12-30. The note under Key benefits is the sentence people miss: "The Pro plan does not include API usage through the Claude Console."*

**Does Claude Pro include an API key?** No. Claude Pro is $20 a month — $17 a month billed annually — and it buys chat usage, priority access and Claude Code access. It does not buy a single token of API usage. Anthropic's help center says it in one line: "The Pro plan does not include API usage through the Claude Console." If you want both, you set up Console access and pay for API usage separately.

The longer answer: the plan you're on changes what you get, the credits that do exist come with rules, and the one thing people assume the credit covers — Claude Code — is explicitly excluded.

## What each Claude plan includes

| Plan | Monthly price (USD) | Monthly Claude API credit | Claude Code |
|---|---|---|---|
| Free | $0 | none | no |
| Pro | $20 ($17 annual) | none | included, within plan limits |
| Max | $100 | **$100** | included |
| Ultra | $200 | **$200** | included |
| Team | per seat | **$20 per Standard seat / $100 per Premium seat**, pooled, capped at $500 | included |

Max and Ultra are renamed tiers: Max was Max 5x, Ultra was Max 20x ("The Max 20x plan is now called the Ultra plan", per Anthropic's Ultra article). Free, Pro and Enterprise are not eligible for the credit.

API keys live in the **Claude Console** at `platform.claude.com`, a separate product from the claude.ai account. Both can share an email address and operate independently, with API usage billed on the Console side.

![Claude Platform docs: API credits for Max, Ultra, and Team plans](../../../assets/images/blog/claude-pro-api-2.png)

*The Claude Platform doc page for subscriber API credits, captured 2026-12-30: covers the Claude API, Managed Agents, the Agent SDK and Playground; does not cover Claude Code.*

## What the $100 / $200 credit covers

| Product | Paid by the monthly credit |
|---|---|
| Claude API, Managed Agents, Agent SDK, Playground | Yes |
| **Claude Code** | **No** |
| Extra usage in the Claude apps | No |
| Claude on Bedrock, Google Cloud or Microsoft Foundry | No |

How to claim and keep it:

- **Eligibility:** Max, Ultra and Team; new subscribers wait 7 days on the plan.
- **Claim:** claude.ai → Settings > Billing (Organization settings > Billing on Team) → API credits → link a Console organization. You need Admin or Billing on the Console side.
- **One-to-one:** one plan per organization, one organization per plan; relinking needs support.
- **Expiry:** unused credits die at the end of each billing cycle, no rollover. They show under "Promotional credits" on the Console Billing page.
- **Tiers:** a linked organization moves up to at least Start, or Build if the monthly credit is above $200.

### The Claude Code trap

If an organization holds only these promotional credits and you point Claude Code at its API key, it fails with:

```text
Credit balance too low · Add funds: https://platform.claude.com/spending/billing
```

Sign Claude Code in with the plan itself and it draws on plan limits. The credit is for API apps, Managed Agents, the Agent SDK and the Playground. Don't confuse it with **usage credits** — the separate pay-as-you-go balance on paid plans that covers extra usage inside the Claude apps, billed at standard API rates.

## What $100 of credit buys

List prices from the Claude Platform price list; the right-hand column is the same token at Poixe AI's 8.0 折 (official list × 0.8):

| Model | List in / out per 1M | At 8.0 折 | Output tokens for $100 list | At 8.0 折 |
|---|---|---|---|---|
| Opus 5.6 | $4 / $20 | $3.20 / $16 | 5.0M | 6.25M |
| Sonnet 5.6 | $2 / $10 | $1.60 / $8 | 10.0M | 12.5M |
| Haiku 5.5 | $0.10 / $0.50 | $0.08 / $0.40 | 200M | 250M |

Cache reads keep the same 5% ratio: Opus 5.6 $0.20 list / $0.16 at 8.0 折; Sonnet 5.6 $0.10 / $0.08. A 50,000-input, 15,000-output coding session is $0.50 on Opus 5.6 at list — $0.40 at 8.0 折 — so $100 buys 200 of those sessions on list, 250 through a relay.

## Three ways to get a key

1. **Console, prepaid.** No subscription. Create the key at `platform.claude.com` and buy credits at list price.
2. **Plan credit.** Max ($100) or Ultra ($200) per cycle, if you already pay for the plan and accept the 7-day wait, the no-rollover rule and the Claude Code exclusion.
3. **A relay.** Poixe AI speaks Anthropic Messages at `https://api.poixe.com` (no `/v1` suffix) and OpenAI-compatible Chat Completions at `https://api.poixe.com/v1`, bills list × 0.8 with a $5 minimum top-up, and one key reaches the whole catalogue — 188 model IDs in `/v1/models` on 2026-12-30. For Claude Code:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=<your-poixe-token>
```

**Quick answers.** Can I use my Pro login as an API key? No — Console is separate. Does Max's credit cover Claude Code? No. Do credits roll over? No. Do they work on Bedrock or Google Cloud? No, only the Claude API platform. If you're buying API tokens anyway, $20 of Pro buys zero API dollars — the same $20 at 8.0 折 is 2.5M Sonnet 5.6 output tokens.

## Sources

- Claude Help Center, [What is the Pro plan?](https://support.claude.com/en/articles/8325606-what-is-the-pro-plan) (accessed 2026-12-30)
- Claude Help Center, [Why is Claude API usage billed separately from my paid Claude plan?](https://support.claude.com/en/articles/9876003-why-is-claude-api-usage-billed-separately-from-my-paid-claude-plan)
- Claude Help Center, [Can I have a Claude account and a Console account?](https://support.claude.com/en/articles/8987223-can-i-have-a-claude-account-and-a-console-account)
- Claude Help Center, [Monthly API credits for Max, Ultra, and Team plans](https://support.claude.com/en/articles/17154008-monthly-api-credits-for-max-ultra-and-team-plans)
- Claude Help Center, [What is the Ultra plan?](https://support.claude.com/en/articles/17728952-what-is-the-ultra-plan)
- Claude Platform docs, [API credits for Max, Ultra, and Team plans](https://platform.claude.com/docs/en/about-claude/api-credits-for-subscribers)
- Anthropic, [Claude pricing](https://claude.com/pricing)
- Poixe AI, [pricing](https://poixe.com/pricing) and [docs](https://docs.poixe.com/) — 8.0 折, $5 minimum top-up, three protocols; `/v1/models` pulled 2026-12-30 (188 IDs)
