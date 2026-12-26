---
title: "LLM API credits: what $5 buys across 18 models, priced per coding session (December 2026)"
pubDatetime: 2026-12-26T02:12:00Z
modDatetime: 2026-12-26T02:12:00Z
description: "Poixe AI tops up from $5 at 8.0 折 list prices. Converted into coding sessions (1M input + 200K output), $5 covers 46 sessions on qwen3-8b, 11.6 on deepseek-flash and 0.8 on claude-opus-5-6. Full table, cache math and monthly burn."
tags: [api-pricing, llm-api, api-credits, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/llm-api-credits-what-5-dollars-buys-2026-cover.png"
---

![Poixe AI 模型价格页，每一行标着 8.0 折与折后单价](../../../assets/images/blog/llm-api-credits-what-5-dollars-buys-2026-cover.png)

*Poixe AI's pricing page, captured 2026-12-26: every row carries an 8.0 折 badge, the list price struck through and the discounted price next to it.*

**LLM API credits** are the one thing every provider agrees on and no provider explains well. Poixe AI has a $5 minimum top-up, a flat 8.0 折 discount and 188 model IDs on its `/v1/models` list — so the obvious question is: what does $5 actually buy?

"Tokens per dollar" is a useless answer, because input and output tokens cost different amounts and a chat turn reads far more than it writes. So here is the same number converted into the unit you actually pay for: **one coding session**.

## How Poixe bills

The rule is written on the pricing docs page: compute the fee at the vendor's official price, apply the platform discount (8.0 折, i.e. ×0.8), then deduct the discounted amount from your balance. Their worked example is $1 of official usage → **$0.80** deducted.

There is no monthly fee and no per-request fee. $5 sits in the balance until calls consume it. So the only variable is the model you point your agent at.

![Poixe 文档的模型价格页，写明先算官方价再乘平台折扣](../../../assets/images/blog/llm-api-credits-what-5-dollars-buys-2026-2.png)

*Poixe's pricing docs page, captured 2026-12-26: compute the official fee, apply the platform discount, deduct the discounted amount — their worked example is $1 → $0.80.*

## What counts as a "coding session"

Pick a unit and stick to it so the table means something. I used **1M input tokens plus 200K output tokens** — roughly a long agent run with a full repo context, a handful of tool calls and a patch at the end. Two variants of the same session:

- **Cold**: all input billed at the input price.
- **Warm**: 90% of input served from prompt cache, the remaining 10% cold. This is what a real Claude Code or Codex session looks like once the system prompt and files are stable.

Session cost = input + 0.2 × output, with input priced at either 1.0× or (0.9 × cache + 0.1 × input). Every price below is the discounted Poixe rate read from its price table on **2026-12-26**, and rounded.

## The table: $5 in coding sessions

| Model ID | In / Out per 1M | Cache read | 1 session (cold) | 1 session (warm) | Sessions for $5 (cold / warm) |
|---|---|---|---|---|---|
| `qwen3-8b` | $0.064 / $0.216 | — | $0.11 | — | 46.6 |
| `qwen3-30b-a3b` | $0.08 / $0.328 | — | $0.15 | — | 34.3 |
| `claude-haiku-5-5` | $0.08 / $0.4 | $0.008 | $0.16 | $0.10 | 31.2 / 52.5 |
| `gpt-oss-120b` | $0.12 / $0.48 | — | $0.22 | — | 23.1 |
| `gpt-5.6-luna` | $0.16 / $0.96 | $0.016 | $0.35 | $0.22 | 14.2 / 22.5 |
| `deepseek-flash` | $0.2388 / $0.9552 | $0.0048 | $0.43 | $0.22 | 11.6 / 22.8 |
| `qwen3-coder-480b-a35b-instruct` | $0.656 / $2.624 | — | $1.18 | — | 4.2 |
| `gemini-3.8-flash` | $0.6 / $3 | $0.06 | $1.20 | $0.71 | 4.2 / 7.0 |
| `claude-haiku-4-5` | $0.8 / $4 | $0.08 | $1.60 | $0.95 | 3.1 / 5.3 |
| `gpt-6.1-terra` | $0.8 / $4 | $0.04 | $1.60 | $0.92 | 3.1 / 5.5 |
| `deepseek-v4-pro` | $1.0746 / $3.2239 | $0.0358 | $1.72 | $0.78 | 2.9 / 6.4 |
| `grok-4.7` | $1.6 / $4.8 | $0.4 | $2.56 | $1.48 | 2.0 / 3.4 |
| `claude-sonnet-5-6` | $1.6 / $8 | $0.08 | $3.20 | $1.83 | 1.6 / 2.7 |
| `gpt-6.2-sol` | $1.6 / $8 | $0.08 | $3.20 | $1.83 | 1.6 / 2.7 |
| `kimi-k3` | $2.352 / $11.768 | $0.232 | $4.71 | $2.80 | 1.1 / 1.8 |
| `gemini-4-neon` | $2.4 / $12 | $0.12 | $4.80 | $2.75 | 1.0 / 1.8 |
| `claude-opus-5-6` | $3.2 / $16 | $0.16 | $6.40 | $3.66 | 0.8 / 1.4 |
| `gemini-4-carbon` | $3.2 / $16 | $0.16 | $6.40 | $3.66 | 0.8 / 1.4 |

Dashes in the cache column mean the model's price row has no separate cache rate, so cached input is billed at the input price.

## The two ends of the table

At the top, `qwen3-8b` at $0.064 in / $0.216 out makes a session cost **11 cents**. $5 buys 46 of them. `claude-haiku-5-5` is close behind at $0.16 cold — and $0.10 warm, which pushes the same $5 to 52 sessions. For an agent that mostly greps files, writes boilerplate and runs tests, that tier is hard to argue with.

At the bottom, `claude-opus-5-6` and `gemini-4-carbon` cost **$6.40 for one cold session**. That is more than Poixe's minimum top-up: you cannot fund a single session on $5 if nothing is cached. With cache warm it drops to $3.66, which is one session, not two.

The middle is where most of the traffic lives. `claude-sonnet-5-6` and `gpt-6.2-sol` both sit at $1.60 / $8, so $5 is 1.6 cold sessions. `deepseek-flash` at $0.2388 / $0.9552 is the cheapest model here that still behaves like a coding agent, and it is 11.6 sessions cold, 22.8 warm.

## Cache read is the cheapest line item on the bill

The cache column is where the money hides. Claude Sonnet 5.6 reads cached input at **$0.08 per 1M** against $1.60 for fresh input — a 95% discount. DeepSeek Flash reads at $0.0048 against $0.2388. GPT-6.1 Terra at $0.04 against $0.80.

In the session model above that moves `deepseek-flash` from 11.6 sessions to 22.8, `gpt-6.1-terra` from 3.1 to 5.5 and `deepseek-v4-pro` from 2.9 to 6.4 — the same $5, twice the work, with no change except a stable prompt prefix and a long-lived session folder.

If your agent rewrites the system prompt every turn, or you start a fresh conversation per request, you are paying the cold column on purpose.

## What $5 looks like over a month

Five warm sessions a day, 30 days — 150 sessions:

| Model | Monthly cost | How long $5 lasts |
|---|---|---|
| `claude-haiku-5-5` | ~$14 | about 10 days |
| `deepseek-flash` | ~$33 | 4–5 days |
| `claude-sonnet-5-6` | ~$275 | under a day |
| `claude-opus-5-6` | ~$550 | a few hours |

The lesson is not "use cheap models". It is that routing is the whole game: the same 150 sessions cost $14 on Haiku 5.5 and $550 on Opus 5.6 — a 39× spread for the same token counts. Sending the boring half of the work to the top of the table pays for the expensive half.

## Before you top up

- **Check the exact model ID.** `claude-sonnet-5-6` is not `claude-sonnet-5`, and the price table has both. `GET https://api.poixe.com/v1/models` lists what is live (188 IDs on 2026-12-26).
- **Provider routing matters.** The same model name can be served by several upstream vendors with different standard pricing; leaving `default` spreads load, naming a provider pins price and response shape.
- **DeepSeek's own list has peak and off-peak rates.** Poixe bills at the official price ×0.8, but the official number for `deepseek-flash` moves with time of day on DeepSeek's side; check the first invoice if you run overnight batch jobs.
- **You may not need credit at all.** About 106 of the 188 IDs sit in the free pool ("57%+ of models free" on Poixe's free-models page), which covers small tests and light chat before any top-up.

The full official-vs-discounted list is in [the December price list](/blog/posts/en/llm-api-price-list-december-2026/); the arithmetic above is mine, from the price table as of 2026-12-26.

## Sources

- Poixe AI pricing docs (billing order, 8.0 折 example): https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe AI top-up docs (online and manual top-up, USD balance): https://docs.poixe.com/en/docs/dashboard/top-up
- Poixe AI live price table (read 2026-12-26): https://poixe.com/pricing
- Poixe AI model list (188 IDs on 2026-12-26): https://api.poixe.com/v1/models
- Poixe AI free models page ("57%+ of models free"): https://poixe.com/products/free
- DeepSeek API pricing (peak/off-peak rates for deepseek-flash): https://api-docs.deepseek.com/quick_start/pricing
