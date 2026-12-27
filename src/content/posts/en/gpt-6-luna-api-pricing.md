---
title: "GPT-6 Luna API pricing: $0.10/$0.50 per 1M tokens, 1.05M context, and $0.08/$0.40 on Poixe (2026)"
pubDatetime: 2026-12-27T14:40:00Z
modDatetime: 2026-12-27T14:40:00Z
description: "GPT-6 Luna is OpenAI's cheapest GPT-6 tier: $0.10 input / $0.50 output per million tokens, $0.01 cached input, 1,050,000-token context, 128K max output. Official rate table, the 272K cliff, what Fast and Flex do to the bill, and the 8.0 折 prices on Poixe AI."
tags: [openai, gpt-6-luna, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/gpt-6-luna-api-pricing-cover.png"
---

![OpenAI GPT-6 Luna model page showing $0.1/$0.5 pricing, 1,050,000 context window and 128,000 max output tokens](../../../assets/images/blog/gpt-6-luna-api-pricing-cover.png)

*Screenshot: the GPT-6 Luna model page on OpenAI's API docs, captured 2026-12-27.*

GPT-6 Luna is the bottom rung of OpenAI's GPT-6 ladder and the one that gets used for volume: classification, extraction, triage, small agents. Standard pricing is **$0.10 per million input tokens, $0.01 cached input, $0.125 cache write and $0.50 per million output tokens** — half of what GPT-5.6 Luna cost for input and less than half (58%) for output.

Here is the whole rate card as published on **December 27, 2026**, the multipliers that quietly double it, and what the same calls cost on Poixe AI at 8.0 折.

## GPT-6 Luna pricing: official rates per 1M tokens

| Item | Standard | Prompt >272K tokens | Batch / Flex (50%) | Fast (2x) |
|---|---|---|---|---|
| Input | $0.10 | $0.20 | $0.05 | $0.20 |
| Cached input | $0.01 | $0.02 | $0.005 | $0.02 |
| Cache write, 30m retention | $0.125 | $0.25 | $0.0625 | $0.25 |
| Cache write, 12h retention | $0.25 | $0.50 | $0.125 | $0.50 |
| Output | $0.50 | $0.75 | $0.25 | $1.00 |

Where Luna sits against its siblings (official standard, short context):

| Model | Input | Cached input | Output | Long-context input | Long-context output |
|---|---|---|---|---|---|
| `gpt-6.3-astra` | $8.00 | $0.40 | $40.00 | $16.00 | $60.00 |
| `gpt-6.2-sol` | $2.00 | $0.10 | $10.00 | $4.00 | $15.00 |
| `gpt-6.1-terra` | $1.00 | $0.05 | $5.00 | $2.00 | $7.50 |
| **`gpt-6-luna`** | **$0.10** | **$0.01** | **$0.50** | **$0.20** | **$0.75** |
| `gpt-5.6-luna` (previous) | $0.20 | $0.02 | $1.20 | $0.40 | $1.80 |

Two extras on the pricing page: GPT-6 Luna is eligible for **discounted background completion windows** (30% below Standard for the 2-hour window, 40% below for the 8-hour window, public beta on the Responses API), and a **`gpt-6-luna-healthcare`** configuration is listed at the same $0.10 / $0.50 short-context rates. Regional processing adds 10% where available.

## What GPT-6 Luna costs on Poixe AI (8.0 折)

Poixe AI bills the vendor's token prices at the platform discount, currently **8.0 折** (official × 0.8), on one key that covered **188 model IDs** when checked on 2026-12-27:

| Row | Official in / out | Poixe AI in / out | Poixe cached input | Poixe 12h cache write |
|---|---|---|---|---|
| `gpt-6-luna` | $0.10 / $0.50 | **$0.08 / $0.40** | $0.008 | $0.20 |
| `gpt-6-luna` (>272K prompt) | $0.20 / $0.75 | $0.16 / $0.60 | $0.016 | $0.40 |
| `gpt-6.1-terra` | $1.00 / $5.00 | $0.80 / $4.00 | $0.04 | $2.00 |
| `gpt-6.2-sol` | $2.00 / $10.00 | $1.60 / $8.00 | $0.08 | $4.00 |
| `gpt-6.3-astra` | $8.00 / $40.00 | $6.40 / $32.00 | $0.32 | $16.00 |

Worked examples at short-context rates:

- **100K input + 10K output**: official $0.01 + $0.005 = **$0.015**; on Poixe **$0.012**.
- **1M input + 200K output**: official $0.10 + $0.10 = **$0.20**; on Poixe **$0.16** — a tenth of GPT-6.1 Terra ($1.60) and a fortieth of GPT-6.3 Astra ($12.80).
- **A $5 top-up** buys about **62.5M input tokens or 12.5M output tokens** at Poixe's Luna rate ($5 minimum top-up).

Base URL is `https://api.poixe.com/v1` for OpenAI-compatible calls; Anthropic Messages is `https://api.poixe.com` (no `/v1`). Requests time out at 120 seconds.

![OpenAI API pricing page, Flagship models table with the gpt-6-luna row](../../../assets/images/blog/gpt-6-luna-api-pricing-2.png)

*OpenAI's pricing page, Standard / Short filter, captured 2026-12-27. The prompt-caching columns are where Luna's 1.25x cache write hides.*

## The numbers that do not fit in the price row

- **1,050,000-token context, 922,000 max input, 128,000 max output**, knowledge cutoff **May 18, 2026**. Same window as Terra, so long-document work is not what you give up by going cheap.
- **The 272K cliff is the real price.** A prompt over 272,000 input tokens is billed at 2x input and cache rates and 1.5x output for the *entire* request. A 300K prompt costs $0.06 of input, not $0.03.
- **Chat Completions supports function calling only with `reasoning_effort` set to `none`.** If your code sends tools through `/v1/chat/completions` with reasoning on, move to the Responses API — that is where web search, file search, code interpreter, hosted shell, `apply_patch`, skills, computer use and MCP live.
- **Endpoints**: Chat Completions, Responses and Batch are supported. Realtime, Live, fine-tuning, embeddings, image generation, speech, transcription, moderation and legacy completions are not.
- **`reasoning.effort`** takes `none`, `low`, `medium` (default), `high`, `xhigh`, `max`; reasoning tokens bill as output.
- **Input is text and image; output is text.** No audio, no video.
- **Free tier is not supported** for `gpt-6-luna` on OpenAI's own rate-limit table (Build starts at 5,000 RPM / 2M TPM). A relay with its own quota has no such gate — the trade-off is that you are trusting its headroom, not OpenAI's.
- **Only one snapshot exists** (`gpt-6-luna`), so there is no dated version to pin.

## Two ways Luna gets more expensive than it looks

1. **Fast mode is 2x.** `gpt-6-luna` in Fast costs $0.20 input / $1.00 output — which is exactly what GPT-5.6 Luna cost at standard speed. If you turned on Fast to fix latency, you paid back the entire generation-over-generation saving.
2. **Cache writes cost 1.25x input, and the 12-hour write costs double the 30-minute write.** Prompt caching only pays if the cached prefix is reused. A 100K-token system prompt written once at 30m ($0.0125) and read ten times ($0.001 each) is cheap; the same prompt written fresh per request, or cached for 12 hours you never use, is not.

Pricing moves with each release, so treat this as a **December 27, 2026** snapshot. Check the row on [poixe.com/pricing](https://poixe.com/pricing) before you commit a budget. OpenAI's model page positions Luna only as "our most efficient model for focused, high-volume tasks" and publishes no benchmark scores for it, so judge it on your own evals rather than a leaderboard number.

## Sources

- GPT-6 Luna model page (pricing, context, endpoints, features, rate limits): https://developers.openai.com/api/docs/models/gpt-6-luna
- OpenAI API pricing (Standard, Long, Batch/Flex, Fast, background windows): https://developers.openai.com/api/docs/pricing
- Poixe AI pricing page: https://poixe.com/pricing
- Poixe AI billing docs: https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe AI model list: https://api.poixe.com/v1/models (188 IDs, checked 2026-12-27)
