---
title: "AI API prices in December 2026: new models cost 78% more, and where the cheap ones still hide"
pubDatetime: 2026-12-26T03:15:00Z
modDatetime: 2026-12-26T03:15:00Z
description: "AI Pulse's price index, updated 26 December 2026, puts the median output price of newly listed models at $2.67 per million tokens, up 78% in 90 days. Monthly medians, lab medians, the $0.01 vs $0.15 DeepSeek gap, and Poixe's 0.8× table."
tags: [llm-api, pricing, api-gateway, deepseek]
draft: false
ogImage: "../../../assets/images/blog/ai-api-price-index-cover.png"
---

![AI Pulse AI API price index page, captured 26 December 2026](../../../assets/images/blog/ai-api-price-index-cover.png)

*AI Pulse's AI API price index, captured 26 December 2026. Source: aipulsetoday.com.*

Cheap tokens were supposed to be the trend of 2026. The latest edition of AI Pulse's AI API price index, updated on 26 December 2026, says the opposite for new models: the median output price of models listed in the last 90 days is **$2.67 per million tokens**, up 78% from $1.50 for models listed in the 90 days before. Median input rose from $0.36 to $0.60.

The index is not a vendor's marketing page. It measures public list prices on OpenRouter every day, 460 models from 68 providers as of 26 December, and publishes the raw numbers as a CSV under CC BY 4.0. That makes it the cleanest public answer to "what does an API cost right now", and it is also a good reminder that list prices move for reasons that have little to do with your workload.

## What the index says this month

| Metric (26 Dec 2026) | Value |
|---|---|
| Models tracked | 460, from 68 providers |
| Median output, models listed in last 90 days | $2.67 / 1M tokens |
| Same metric, previous 90 days | $1.50 (+78%) |
| Median input, last 90 days | $0.60, against $0.36 before |
| Models accepting 1M+ context | 42% |
| Cheapest 1M-context model | DeepSeek V4.1 Flash 1214, $0.02 in / $0.10 out |
| Priciest output rate | o1-pro, $600.00 / 1M |

That last row and the one above it span a 6,000× range inside the same index. "The price of AI" is not one number.

## New models, by month

| Month | New models | Median input | Median output |
|---|---|---|---|
| December 2026 | 26 | $0.45 | $1.80 |
| November 2026 | 41 | $0.50 | $2.50 |
| October 2026 | 30 | $0.65 | $2.85 |
| September 2026 | 47 | $0.825 | $3.96 |
| August 2026 | 33 | $0.15 | $0.647 |
| July 2026 | 25 | $0.70 | $3.75 |

Read this table before quoting the 78%. Month by month, the median output of newly listed models has *fallen* since September, from $3.96 to $1.80. The +78% figure compares two 90-day windows, and the earlier window ended before the September cohort landed. It is a real signal about which models shipped recently, not a forecast that everything gets 78% more expensive.

## By lab, the median hides the actual price

| Lab | Models | Median output | Cheapest output | Priciest output |
|---|---|---|---|---|
| Anthropic | 21 | $25.00 | Claude Haiku 5.5 $0.50 | Claude Fable 5 $50.00 |
| OpenAI | 40 | $11.00 | GPT-6 Luna Pro $0.50 | GPT-6.2 Cyber $200.00 |
| MoonshotAI | 12 | $10.00 | Kimi K3.2 Flash $1.20 | Kimi K3.1 Pro (TEE) $20.00 |
| Google | 32 | $7.50 | Gemma 4 26B A4B (TEE) $0.117 | Gemini Pro Latest $20.00 |
| Qwen | 29 | $1.56 | Qwen3.5-9B $0.125 | Qwen3.8 Max Prime $12.00 |
| DeepSeek | 14 | $0.474 | DeepSeek V4.1 Flash 1214 $0.10 | DeepSeek V4 Pro 0813 $3.96 |

Anthropic's median ($25) is 2.3× OpenAI's ($11) and 52× DeepSeek's ($0.474). If your agent spends most of its tokens on routine edits, the lab median is the wrong number to budget against; the cheapest line in each row is.

## The $0.01 that is not an official price cut

The index's change log for 23 December lists a 93% cut: DeepSeek Flash Latest input $0.15 → $0.01, output $0.60 → $0.12. Other trackers recorded the same move on OpenRouter listings the same day, and DeepSeek V4.1 Flash 1214 went from $0.15/$0.60 to the same $0.01/$0.12 band.

DeepSeek's own price sheet says something else:

![DeepSeek official Models & Pricing page, 26 December 2026](../../../assets/images/blog/ai-api-price-index-2.png)

*DeepSeek's official Models & Pricing page, captured 26 December 2026. `deepseek-flash` is $0.15 input (cache miss) and $0.60 output off-peak; $0.30 and $1.20 on-peak.*

So $0.01 is a marketplace listing on OpenRouter, not a change to DeepSeek's own API. The same week shows the reverse case: GPT-5.6 Sol's OpenRouter listing moved +10% to $5.50 in / $33 out, while OpenAI's list price is still $5/$30 and Poixe still carries that model at $5/$30 before discount. When a tracker shows a price change, the first question is *whose* sheet changed.

## What an 0.8× gateway does to those numbers

Poixe AI lists **188 model IDs** on 26 December 2026 (checked against `/v1/models`; the count changes most days) and charges official list price × 0.8 on the models we spot-checked, per the `level_config` field in poixe.com's public price JSON. Input, output and cache rates in the same row all carry the same multiplier.

| Model | Official / 1M (in / out) | Poixe after 0.8× |
|---|---|---|
| claude-opus-5-6 | $4.00 / $20.00 | $3.20 / $16.00 |
| claude-sonnet-5-6 | $2.00 / $10.00 | $1.60 / $8.00 |
| gpt-5.6-sol | $5.00 / $30.00 | $4.00 / $24.00 |
| gemini-helium | $1.50 / $7.50 | $1.20 / $6.00 |

Base URL is `https://api.poixe.com/v1` for OpenAI-compatible calls and `https://api.poixe.com` (no `/v1`) for Anthropic Messages; top-ups start at $5.

## Three checks before you pick a model

1. **Which sheet you are billed on.** Official API, marketplace listing, or gateway discount. DeepSeek Flash is $0.01 on one and $0.15 off-peak on the other.
2. **The cached input rate.** Claude Sonnet 5.6 reads cache at $0.10 against $2.00 fresh input. A long agent loop is mostly cache reads; the discount there matters more than the headline output price.
3. **Time-of-day pricing.** DeepSeek halves its rates off-peak (01:00–04:00 and 06:00–10:00 UTC weekdays are peak). A batch job that can wait pays half.

The 78% headline is worth knowing, but it describes the newest listings, not the bill a coding agent actually runs up. The index's own CSV is the fastest way to check the model you were about to pick.

## Sources

- [AI Pulse, AI API Price Index (updated 26 December 2026)](https://aipulsetoday.com/research/ai-api-price-index)
- [DeepSeek API Docs, Models & Pricing](https://api-docs.deepseek.com/quick_start/pricing)
- [Poixe AI models endpoint](https://api.poixe.com/v1/models)
- [Poixe AI pricing](https://poixe.com/pricing)
- [Poixe AI docs](https://docs.poixe.com/)
