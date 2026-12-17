---
title: "DeepSeek API price vs Claude (December 2026): peak, off-peak and cache rates compared"
pubDatetime: 2026-12-17T15:10:00Z
modDatetime: 2026-12-17T15:10:00Z
description: "DeepSeek API price list with peak and off-peak rates, next to Claude's flat per-token prices — plus what a 10M-token coding day actually costs on each and where the 8.0 折 gateway rate fits."
tags: [deepseek, claude-api, pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/deepseek-vs-claude-api-price-cover.png"
---

![DeepSeek API Docs Models & Pricing page with deepseek-flash and deepseek-v4-pro columns](../../../assets/images/blog/deepseek-vs-claude-api-price-cover.png)

*DeepSeek API Docs, Models & Pricing, captured 2026-12-17. Prices are USD per 1M tokens.*

"DeepSeek is the cheap option, Claude is the expensive one" is only half true in December 2026. DeepSeek publishes **two** prices per model depending on the hour of the day, and Claude's cheapest current model undercuts DeepSeek's flagship on output tokens. Below is the DeepSeek API price list next to Claude's, both read off the vendors' own pages on **December 17, 2026**, then the arithmetic for a realistic coding-agent day.

## DeepSeek API price: two rates, peak and off-peak

DeepSeek lists two models at the moment: `deepseek-flash` (currently served by DeepSeek-V4.1-Flash-1214) and `deepseek-v4-pro`. Each has a peak price and an off-peak price that is exactly half.

| Per 1M tokens | deepseek-flash off-peak | deepseek-flash peak | deepseek-v4-pro off-peak | deepseek-v4-pro peak |
|---|---|---|---|---|
| Input, cache hit | $0.003 | $0.006 | $0.022 | $0.044 |
| Input, cache miss | $0.15 | $0.30 | $0.66 | $1.32 |
| Output | $0.60 | $1.20 | $1.98 | $3.96 |

Three details from the same page matter more than the headline numbers:

- **Peak hours are 01:00–04:00 and 06:00–10:00 UTC, Monday to Friday** (09:00–12:00 and 14:00–18:00 Beijing time). Everything else — including weekends and Chinese public holidays — is off-peak.
- **The model name is `deepseek-flash`.** The older `deepseek-v4-flash` name is still accepted and billed at the same Flash price. Both models take 1M tokens of context and up to 384K tokens of output; vision works on `deepseek-flash` only.
- **Concurrency limits differ a lot:** 2,500 for `deepseek-flash`, 500 for `deepseek-v4-pro`.

## Claude API price: one flat rate, cache tiers on top

Anthropic's current Claude line has no time-of-day pricing. What changes the bill is caching and prompt length.

| Per 1M tokens | Input | Cache hit | Output |
|---|---|---|---|
| Claude Fable 5.2 | $8.00 | $0.20 | $40.00 |
| Claude Opus 5.5 | $4.00 | $0.20 | $20.00 |
| Claude Sonnet 5.5 | $2.00 | $0.10 | $10.00 |
| Claude Haiku 5.5 (prompt ≤100K) | $0.10 | $0.01 | $0.50 |

Cache reads cost 0.025× the input price on Fable 5.2 and 0.05× on Opus 5.5 and Sonnet 5.5. Haiku 5.5 is tiered: a single request whose prompt passes 100K input tokens is billed at $0.50 input / $2.50 output across the whole request. The Batch API takes 50% off both directions.

## DeepSeek API price vs Claude, output tokens only

Output tokens dominate agent bills, so here is that column alone, cheapest to most expensive per 1M output tokens:

| Model | Tier | Output / 1M |
|---|---|---|
| Claude Haiku 5.5 | flat | $0.50 |
| deepseek-flash | off-peak | $0.60 |
| deepseek-flash | peak | $1.20 |
| deepseek-v4-pro | off-peak | $1.98 |
| deepseek-v4-pro | peak | $3.96 |
| Claude Sonnet 5.5 | flat | $10.00 |
| Claude Opus 5.5 | flat | $20.00 |
| Claude Fable 5.2 | flat | $40.00 |

Two surprises in that ordering. Claude Haiku 5.5 at $0.50 is cheaper on output than `deepseek-flash` even off-peak, and far cheaper than its $1.20 peak rate. Meanwhile `deepseek-v4-pro` at peak ($3.96) is only about 2.5× cheaper than Sonnet 5.5, not an order of magnitude. DeepSeek's real advantage is against Sonnet, Opus and Fable — not against Claude's smallest model.

## What a coding day costs on each

A Claude Code-style workload: **10M input tokens per day, 8M of them cache hits and 2M fresh, plus 0.5M output tokens.** Multiply each row of the tables above (8 × cache-hit price + 2 × cache-miss price + 0.5 × output price):

| Model | Daily cost (USD) |
|---|---|
| Claude Haiku 5.5 | $0.53 |
| deepseek-flash, off-peak | $0.62 |
| deepseek-flash, peak | $1.25 |
| deepseek-v4-pro, off-peak | $2.49 |
| deepseek-v4-pro, peak | $4.97 |
| Claude Sonnet 5.5 | $9.80 |
| Claude Opus 5.5 | $19.60 |
| Claude Fable 5.2 | $37.60 |

The peak/off-peak split is worth roughly $0.63 a day at this volume for `deepseek-flash` — a rounding error for one developer, real money for a batch pipeline running thousands of these jobs.

## Where the 8.0 折 gateway price fits

Poixe AI lists models from both vendors under one key and bills every listed model at **8.0 折** — official list price × 0.8. At that rate the same models land at:

| Model | Official in / out | Poixe AI in / out |
|---|---|---|
| Claude Fable 5.2 | $8.00 / $40.00 | $6.40 / $32.00 |
| Claude Opus 5.5 | $4.00 / $20.00 | $3.20 / $16.00 |
| Claude Sonnet 5.5 | $2.00 / $10.00 | $1.60 / $8.00 |
| Claude Haiku 5.5 | $0.10 / $0.50 | $0.08 / $0.40 |
| deepseek-flash | $0.30 / $1.20 (peak) | ~$0.24 / $0.96 |
| deepseek-v4-pro | $1.32 / $3.96 (peak) | 8.0 折 badge on the pricing page |

Notes before you budget:

- **The gateway shows one price per DeepSeek model, not a peak/off-peak pair.** Its DeepSeek rows are based on the peak list; you do not get a second discount at night.
- **Gateway rows can lag vendor changes.** DeepSeek updated V4.1-Flash and its price list in mid-December, so check the exact row on [poixe.com/pricing](https://poixe.com/pricing) before committing.
- The same balance covers Chat Completions, Responses and Anthropic Messages. Claude Code points `ANTHROPIC_BASE_URL` at `https://api.poixe.com` (no `/v1`); OpenAI-format clients use `https://api.poixe.com/v1`. Minimum top-up is **$5**, requests time out at 120 seconds, and 106 of 186 models are free to test with daily quotas.

## Which one to pick

- **Bulk classification, extraction, summarisation on a budget:** Claude Haiku 5.5 or `deepseek-flash` off-peak; both sit around half a dollar a day at the workload above.
- **Long-horizon coding agents:** Sonnet 5.5 or Opus 5.5 — the gap per day ($8–$16) is smaller than the cost of a failed task.
- **1M-token contexts:** DeepSeek's 1M window and 384K output at $0.30–$1.32 input.
- **Night-shift batch jobs:** if you call DeepSeek directly, schedule them outside 01:00–04:00 and 06:00–10:00 UTC (weekdays) and the whole run bills at half price.

## Sources

- DeepSeek API Docs, Models & Pricing: https://api-docs.deepseek.com/quick_start/pricing (checked 2026-12-17)
- Anthropic Claude pricing: https://platform.claude.com/docs/en/about-claude/pricing (checked 2026-12-17)
- Poixe AI pricing page: https://poixe.com/pricing
- Poixe AI billing docs: https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe AI model list: https://api.poixe.com/v1/models
- Poixe AI free models and quotas: https://poixe.com/products/free
