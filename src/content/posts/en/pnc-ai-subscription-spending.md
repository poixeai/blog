---
title: "PNC: paid AI subscriptions reach 6% of US households, Claude users spend $45 a month vs $22 on ChatGPT"
pubDatetime: 2026-12-21T16:10:00Z
modDatetime: 2026-12-21T16:10:00Z
description: "PNC Economics Research December 2026 consumer data: AI subscription spending up 175% year over year, about 6% of households paying, ChatGPT 57% of dollars and Claude 23% at $45 a month per subscriber. Plus what $45 a month buys at API prices on Poixe AI (8.0 折)."
tags: [ai-subscriptions, pricing, claude, chatgpt, industry]
draft: false
ogImage: "../../../assets/images/blog/pnc-ai-subscription-spending-cover.png"
---

![PNC Economics Research chart: share of households with paid AI subscriptions by vendor, ending November 2026 at ChatGPT 4.4%, Gemini 1.1%, Claude 0.9%, Grok 0.2%](../../../assets/images/blog/pnc-ai-subscription-spending-cover.png)

*PNC Economics Research, Consumer Health Check December 2026, Figure 11: share of PNC households paying each AI vendor (not a national estimate).*

Americans are paying for chatbots with card transactions now, and PNC Economics Research can see the line item. In its **December 2026 Consumer Health Check** ("From shopping carts to chatbots"), the bank reports AI subscription spending **up 175% year over year in November**, with roughly **6% of tracked households paying for at least one AI subscription** — a share PNC says is doubling roughly every 11 months.

The report (by Brian LeBlanc, head of Economic Analysis) is based on debit and credit card transactions from a fixed cohort of PNC deposit customers since January 2019. It is not a national survey, but it is one of the first clean looks at what ordinary households actually pay for AI every month.

## The numbers from the report

| Metric (November 2026) | Value |
|---|---|
| AI subscription spend, YoY | +175% |
| Households with at least one paid AI subscription | ~6% |
| Doubling time | ~11 months |
| Average monthly spend per paying household | $29 (was $25 a year earlier) |
| Annualized per paying household | $348 (was $300) |
| Share of paying households: ChatGPT / Gemini / Claude | 72% / 18% / 15% |
| Share of total AI subscription dollars: ChatGPT / Claude / Gemini / other | 57% / 23% / 13% / 2.5% |
| Average monthly spend per subscriber | Claude $45, ChatGPT $22 |

Household shares add up to more than 100% because families stack subscriptions. PNC also publishes the raw shares of all tracked households: ChatGPT 4.4%, Gemini 1.1%, Claude 0.9%, Grok 0.2%.

![PNC Economics Research chart: share of households with paid AI subscriptions, rising from 0.4% in 2023 to 1.3% in 2025, 2.6% in 2026 and 6.1% in November 2026](../../../assets/images/blog/pnc-ai-subscription-spending-2.png)

*Figure 9 from the same report: share of PNC households with a paid AI subscription, November 2026 at 6.1%.*

The $45 versus $22 gap is the interesting part. PNC reads it as a larger share of Claude subscribers paying above the standard $20-a-month tier — in other words, heavy users on pricey coding and agent plans — while ChatGPT's much larger base clusters around its standard tier. Seen in dollars, ChatGPT takes 57% of spend and Claude takes 23% with a fifth of the households.

## What the data misses

PNC flags its own blind spots: subscriptions billed through the Apple App Store, Google Play, mobile carriers or non-PNC cards do not show up cleanly, so both the 6% level and the dollar totals are likely understated. The bank says the growth rates and vendor trajectories are more reliable than the raw levels. The vendor split is also a card-spend split ($22 for ChatGPT versus $45 for Claude), not a usage measurement.

## What $45 a month buys on an API instead

A subscription is a flat fee for a seat; an API key is a meter. Using Poixe AI's price feed on **2026-12-21** (level 2000 = 0.8, i.e. 8.0 折 on list), here is how far the same $45 stretches at a 90% input / 10% output mix — roughly the shape of coding and chat traffic:

| Model | List in / out per 1M | Poixe in / out (8.0 折) | Cost per 1M mixed tokens | Mixed tokens for $45 | Mixed tokens for $22 |
|---|---|---|---|---|---|
| `claude-opus-5-5` | $4 / $20 | $3.20 / $16.00 | $4.48 | 10.0M | 4.9M |
| `claude-sonnet-5-5` | $2 / $10 | $1.60 / $8.00 | $2.24 | 20.1M | 9.8M |
| `claude-haiku-5-5` (≤100K prompt) | $0.10 / $0.50 | $0.08 / $0.40 | $0.112 | 401M | 196M |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 | $8.96 | 5.0M | 2.5M |
| `gpt-6-luna` | $0.10 / $0.50 | $0.08 / $0.40 | $0.112 | 401M | 196M |
| `gemini-4-neon` | $3 / $15 | $2.40 / $12.00 | $3.36 | 13.4M | 6.5M |
| `deepseek-flash` | $0.30 / $1.19 | $0.24 / $0.95 | $0.31 | 145M | 71M |

So the average Claude subscriber's $45 a month is 10 million mixed tokens on Opus 5.5, 20 million on Sonnet 5.5, or about 400 million on Haiku 5.5. Whether that is generous or thin depends entirely on the workload: a long agentic coding week eats tokens by the millions, while a few chats a day barely touches the meter.

## When a subscription still makes sense

- **Daily heavy use in the vendor's own apps.** Claude and ChatGPT subscriptions bundle the desktop apps, mobile, projects, memory and generous limits. Anthropic's API has no free tier and a $5 minimum purchase.
- **Predictability.** $20 a month never surprises anyone; an agent loop left running can.
- **One seat, one person.** PNC's stack of 105% across the top three vendors shows families are already paying for two.

Pay-as-you-go wins when usage is sporadic, when you want models from several vendors behind one key — Poixe carries 186 model IDs, about 106 of them free, with a $5 minimum top-up and one key across Chat Completions, Responses and Anthropic Messages (`https://api.poixe.com/v1`, or `https://api.poixe.com` for Anthropic Messages) — and when you need cost caps. If your AI bill is a $45 line on a card statement, the API route is at least worth a month of measurement against the same workload.

## Sources

- PNC Economics Research, Consumer Health Check December 2026, "From shopping carts to chatbots": https://www.pnc.com/en/about-pnc/media/economic-reports/consumer-health-check/consumer-health-check-2026-december.html
- Anthropic Claude pricing (API has no free tier, $5 minimum): https://platform.claude.com/docs/en/about-claude/pricing
- Poixe AI pricing and discount: https://poixe.com/pricing
- Poixe docs, model list and protocols: https://docs.poixe.com/cn
- Poixe price feed snapshot, 2026-12-21 (`price_config` × `level_config` 0.8)
