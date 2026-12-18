---
title: "Codex CLI API key vs ChatGPT subscription: what Plus, Pro and pay-as-you-go actually cost (2026)"
pubDatetime: 2026-12-18T03:10:00Z
modDatetime: 2026-12-18T03:10:00Z
description: "Codex CLI takes a ChatGPT login or an API key. Compare Free, Go, Plus, Pro ($100–$500) and per-token pricing through a relay, with real per-task numbers."
tags: [codex, codex-cli, pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/codex-api-key-vs-subscription-cover.png"
---

![OpenAI's Codex pricing page: Free $0, Go $8, Plus $20, Pro from $100](../../../assets/images/blog/codex-api-key-vs-subscription-cover.png)

*OpenAI's Codex pricing page, checked 2026-12-18. API-key sessions are billed separately at API prices. Source: learn.chatgpt.com.*

Codex CLI has two doors. One is a ChatGPT login that draws on your plan's usage allowance; the other is an API key that bills every token separately. OpenAI's own docs are blunt about the split: "API-key sessions use separate API pricing, not your ChatGPT allowance." The question is which door is cheaper for the way you actually code.

## The plans, in one table

| Plan | Price | What Codex gets |
|---|---|---|
| Free | $0 | GPT-6 Luna, Standard speed, desktop app (subject to rollout) |
| Go | $8/mo | Same as Free |
| Plus | $20/mo | Codex on web, CLI, IDE and iOS; cloud code review; GPT-6.3 Astra, GPT-6.2 Sol, GPT-6 Luna; credits to extend |
| Pro | $100 / $200 / $500 per month | Everything in Plus, no five-hour limit, Ultrafast on eligible tiers, plus $100 / $200 / $500 in monthly API credits |
| Business | $20 per user/mo (annual, $25 monthly) | Codex across apps, dedicated workspace, $20–$100 API credits per seat |
| API key | Pay per token | CLI, SDK or IDE only, no cloud features; model list follows the key |

The Plus allowance is measured in local messages per five-hour window: 17–180 for GPT-6.2 Sol, 18–150 for GPT-6.3 Astra, 35–285 for GPT-6.1 Terra, 350–3,000 for GPT-6 Luna. Pro plans have no five-hour limit, and weekly limits can still apply. Fast mode burns the allowance 2x–2.5x faster (GPT-6.2 Sol and Astra 2x), Ultrafast 6x–8x.

## What the subscription's credits mean

When the included allowance runs out, paid plans can spend ChatGPT credits. Codex credit rates are quoted per million tokens:

![OpenAI docs: API credits for ChatGPT subscribers, Pro tiers and monthly credit amounts](../../../assets/images/blog/codex-api-key-vs-subscription-2.png)

*OpenAI also hands Pro and Business subscribers monthly API credits — a separate benefit from Codex's included allowance. Source: developers.openai.com.*

| Model | Input | Cached input | Output |
|---|---|---|---|
| GPT-6.3 Astra | 200 credits | 10 | 1,000 |
| GPT-6.2 Sol | 50 | 2.5 | 250 |
| GPT-6.1 Terra | 25 | 1.25 | 125 |
| GPT-6 Luna | 2.5 | 0.25 | 12.5 |

OpenAI notes that "a typical Codex task with GPT-6.2 Sol may use 2–15 credits." There is no separate cache-write charge on this credit billing, and OpenAI lists USD usage-based rates for the same models at $8 / $40 per million for Astra and $2 / $10 for Sol, matching API list price.

Pro's bundled API credits are separate from all of this. Pro $100, $200 and $500 tiers get $100, $200 and $500 of OpenAI API credits per month, with Business seats getting $20 (Standard) or $100 (Premium). You have to be an owner of both the subscription and the API organization, use the same email, and have a plan that is at least seven days old. The first grant is prorated, unused credits expire at the end of the billing cycle, and Business credits pool at $500 per workspace per month. They are OpenAI API credits: they cannot be moved to another vendor.

## What pay-as-you-go costs on a relay

On Poixe AI, every listed model is billed at 8.0 折 — 80% of the official token price — with a $5 minimum top-up and 185 models behind one key (checked 2026-12-18). The Codex family and the GPT-6 models cost (USD per million tokens):

| Model | Official in / cached / out | Poixe in / cached / out |
|---|---|---|
| gpt-5.3-codex | $1.75 / $0.175 / $14 | $1.40 / $0.14 / $11.20 |
| gpt-5.2-codex | $1.75 / $0.175 / $14 | $1.40 / $0.14 / $11.20 |
| gpt-5.1-codex-max | $1.25 / $0.125 / $10 | $1.00 / $0.10 / $8.00 |
| gpt-5.1-codex-mini | $0.25 / $0.025 / $2 | $0.20 / $0.02 / $1.60 |
| gpt-6.3-astra | $8 / $0.40 / $40 | $6.40 / $0.32 / $32.00 |
| gpt-6.2-sol | $2 / $0.10 / $10 | $1.60 / $0.08 / $8.00 |
| gpt-6.1-terra | $1 / $0.05 / $5 | $0.80 / $0.04 / $4.00 |
| gpt-6-luna | $0.10 / $0.01 / $0.50 | $0.08 / $0.008 / $0.40 |

Codex sends the whole conversation every turn, so cache hits dominate the bill. Modeling a focused task at 60,000 input tokens (90% cached) and 3,000 output, and a long agent session at 400,000 input (90% cached) and 20,000 output:

| Model | Focused task (official) | Focused task (Poixe) | Long session (official) | Long session (Poixe) |
|---|---|---|---|---|
| gpt-5.3-codex | $0.06 | $0.05 | $0.41 | $0.33 |
| gpt-6.2-sol | $0.05 | $0.04 | $0.32 | $0.25 |
| gpt-6.3-astra | $0.19 | $0.15 | $1.26 | $1.01 |

At $0.05 a task, $20 buys about 400 focused tasks with gpt-5.3-codex, or 61 long sessions. A month of 100 focused tasks lands under $5 — below even the Plus plan — while a heavy week of long sessions blows past $20 quickly.

## So which door?

Pay-as-you-go on a relay wins when you want no monthly fee, model choice per task (a cheap model for edits, a frontier one for hard bugs), and one key shared with other tools. The subscription wins when you want cloud code review, iOS and web access, and a bill you can predict — and if you would spend $100 on API tokens anyway, the Pro 100 tier hands that same $100 back as API credits.

Before you spend anything, Poixe's CLI2API Codex bucket is free for testing: 20 requests per minute, 1,000 per day, 10 million tokens per day. One caution: the main API endpoint sits behind Cloudflare with a 120-second timeout and returns an HTML page rather than JSON when it fires, so use streaming for long sessions.

## Sources

- Codex pricing, plan allowances, credits and speed multipliers: https://learn.chatgpt.com/docs/pricing
- ChatGPT plans and pricing: https://chatgpt.com/pricing/
- API credits for ChatGPT subscribers: https://developers.openai.com/api/docs/guides/chatgpt-api-credits
- Codex CLI auth and config: https://developers.openai.com/codex/ and our [Codex CLI API key setup](/blog/posts/en/codex-cli-api-key-setup/)
- Poixe AI pricing (8.0 折) and base URL: https://docs.poixe.com and https://poixe.com/pricing
- Poixe AI model list: https://api.poixe.com/v1/models (185 models, 2026-12-18)
- Poixe AI pricing snapshot: https://backend.poixe.com/api/tool/price_v2 (2026-12-18)
