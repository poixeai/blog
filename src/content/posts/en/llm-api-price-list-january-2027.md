---
title: "January 2027 LLM API price list: 19 flagship models at 20% off official list"
pubDatetime: 2026-12-30T22:15:00Z
modDatetime: 2026-12-30T22:15:00Z
description: "What GPT-6.3 Astra, Claude Opus 5.6, Gemini 4, Grok 4.7 and DeepSeek V4 cost per 1M tokens on January 1, 2027: official list price vs the 8.0 折 (20% off) price on one Poixe AI key, plus the two Flash models that double at midnight."
tags: [api-pricing, api-gateway, llm-api, comparison]
draft: false
ogImage: "../../../assets/images/blog/llm-api-price-list-january-2027-cover.png"
---

![Poixe AI pricing page with 8.0 折 badges](../../../assets/images/blog/llm-api-price-list-january-2027-cover.png)

*Screenshot: Poixe AI's pricing page, captured 31 December 2026. Every row carries the same 8.0 折 badge.*

This is the January 2027 edition of the price list. Prices were pulled from [poixe.com/pricing](https://poixe.com/pricing) and its price table on **31 December 2026** (UTC 30 December, 22:00), in USD per 1 million tokens. The official column is the vendor's own list price; the second column is that number multiplied by 0.8, which is what the platform deducts from your balance.

| Model | Official in / out | Poixe AI in / out |
|---|---|---|
| gpt-6.3-astra | $8.00 / $40.00 | $6.40 / $32.00 |
| gpt-6.2-sol | $2.00 / $10.00 | $1.60 / $8.00 |
| gpt-6-luna | $0.10 / $0.50 | $0.08 / $0.40 |
| gpt-5.6-terra | $2.00 / $12.00 | $1.60 / $9.60 |
| gpt-5.6-luna | $0.20 / $1.20 | $0.16 / $0.96 |
| gpt-5.4 | $2.50 / $15.00 | $2.00 / $12.00 |
| claude-opus-5-6 | $4.00 / $20.00 | $3.20 / $16.00 |
| claude-sonnet-5-6 | $2.00 / $10.00 | $1.60 / $8.00 |
| claude-haiku-5-5 | $0.10 / $0.50 | $0.08 / $0.40 |
| gemini-4-carbon | $4.00 / $20.00 | $3.20 / $16.00 |
| gemini-4-neon | $3.00 / $15.00 | $2.40 / $12.00 |
| gemini-4-hydrogen | $1.50 / $7.50 | $1.20 / $6.00 |
| gemini-3.8-flash | $0.75 / $3.75 | $0.60 / $3.00 |
| grok-4.7 | $2.00 / $6.00 | $1.60 / $4.80 |
| kimi-k3 | $2.94 / $14.71 | $2.352 / $11.768 |
| kimi-k2.7-code | $0.96 / $3.97 | $0.768 / $3.176 |
| deepseek-v4-pro | $1.3433 / $4.0299 | $1.0746 / $3.2239 |
| deepseek-v4-flash | $0.2985 / $1.1940 | $0.2388 / $0.9552 |
| qwen3-coder-480b-a35b-instruct | $0.82 / $3.28 | $0.656 / $2.624 |

## How the 8 折 price is calculated

- The discount is applied to the vendor's list price, `official × 0.8`, not to some marked-up base. `gpt-6.3-astra` is $8.00 input on the vendor's page and $6.40 here.
- Cache reads follow the same multiplier. `claude-opus-5-6` lists a $0.20 cache-read price, so a hit costs $0.16 per 1M cached tokens.
- DeepSeek and Kimi rows keep four and three decimals because their list prices do; the 0.8 multiplier is applied to the exact figure instead of a rounded one.
- One balance covers all three protocols: OpenAI-compatible Chat Completions at `https://api.poixe.com/v1/chat/completions`, Responses at `https://api.poixe.com/v1/responses`, and Anthropic Messages at `https://api.poixe.com` plus `/v1/messages` (Claude Code uses that one with `ANTHROPIC_BASE_URL`).
- Minimum top-up is $5.

## What changed since the December list

| Item | December 16 | December 31 |
|---|---|---|
| OpenAI flagship | gpt-6-astra $10 / $50 | gpt-6.3-astra $8 / $40 |
| Anthropic flagship | claude-sonnet-5 $3 / $15 | claude-opus-5-6 $4 / $20, claude-sonnet-5-6 $2 / $10 |
| Google flagship | gemini-4-argon $4 / $20 | gemini-4-argon gone, gemini-4-carbon $4 / $20 |
| Grok | grok-3 $3 / $15 | grok-4.7 $2 / $6 |
| Coding tier | — | kimi-k2.7-code $0.96 / $3.97 |

Opus 5.6 and Sonnet 5.6 arrived from Anthropic on 21 December at the same $4 / $2 input prices as their predecessors — the floor did not move, but the old `claude-opus-5` ($5 / $25) looks expensive next to them now. Grok's line is the one that actually got cheaper: grok-4.7 lists $2 input and $6 output, two-thirds and 40% of grok-4's $3 / $15.

## What changes at midnight

![Google Cloud Gemini pricing page with the Gemini 3.8 Flash introductory pricing banner](../../../assets/images/blog/llm-api-price-list-january-2027-2.png)

*Google Cloud's Gemini pricing page, captured 31 December 2026: $0.75 / $3.75 "through December 31, 2026", then $1.5 / $7.5 from 1 January 2027.*

`gemini-3.8-flash` and `gemini-3.6-flash` double on **1 January 2027**: input goes from $0.75 to $1.50, output from $3.75 to $7.50. At 8 折 that is $0.60 / $3.00 today and **$1.20 / $6.00** from tomorrow. Gemini 3.6 Flash is already sitting at the post-increase list price in the price table, so only 3.8 Flash moves at midnight. Three more dates matter in January:

- **12 Jan** — cache writes on Gemini 4 models cost 1.25× the base input rate, with a 5-minute default TTL.
- **14 Jan** — `gpt-4o` and `gpt-4.1` shut down on OpenAI's side.
- **22 Jan** — `claude-opus-4-5` retires.

The full list is in [January 2027 AI API deadlines](/blog/posts/en/january-2027-ai-api-deadlines/).

## Same workload, different bill

One million input tokens plus 200,000 output tokens, billed at the 8 折 prices above:

| Model | Cost of that job |
|---|---|
| gpt-6.3-astra | $12.80 |
| gemini-4-neon | $4.80 |
| claude-sonnet-5-6 | $3.20 |
| gemini-3.8-flash | $1.20 today, $2.40 from Jan 1 |
| deepseek-v4-flash | $0.43 |
| claude-haiku-5-5 | $0.16 |

That gap is the whole argument for routing: the same job on a frontier model costs 80× what the small Flash or Haiku tier charges. If a task does not need the big model, the bill says so loudly.

## Before you budget

- **Model IDs differ per platform.** Here it is `claude-sonnet-5-6` and `kimi-k2.7-code`; OpenRouter writes `anthropic/claude-sonnet-5.6`. Copy IDs from `/v1/models`, not from a blog post.
- **Responses is allowlisted.** `/v1/responses` only accepts part of the catalog, and `provider/<model>` prefixes unlock a few more vendors. Chat Completions is the safe default ([test notes](/blog/posts/en/responses-api-model-allowlist-test/)).
- **Free models exist but are quota-bound.** The platform lists 188 model IDs and its free page advertises roughly 106 callable for free with small daily caps — fine for testing a client, not for production ([free tier breakdown](/blog/posts/en/106-of-186-models-are-free-what-poixe-free-tier-covers/)).
- **This is a snapshot.** Prices move with vendor releases; confirm the exact row on [poixe.com/pricing](https://poixe.com/pricing) before committing a budget.

## Sources

- Poixe AI pricing page and price table `https://backend.poixe.com/api/tool/price_v2`, queried 2026-12-31: https://poixe.com/pricing
- Poixe AI model list (`/v1/models`, 188 IDs on 2026-12-31): https://api.poixe.com/v1/models
- Poixe AI docs (pricing, tokens, top-up): https://docs.poixe.com
- Google Cloud Gemini pricing page (the $0.75 → $1.5 banner and Gemini 4 table), captured 2026-12-31: https://cloud.google.com/gemini-enterprise-agent-platform/generative-ai/pricing
- Google AI Studio pricing (Jan 12, 2027 Gemini 4 cache-write note), captured 2026-12-31: https://aistudio.google.com/docs/pricing
- January 2027 deprecation dates: https://poixeai.github.io/blog/posts/en/january-2027-ai-api-deadlines/
