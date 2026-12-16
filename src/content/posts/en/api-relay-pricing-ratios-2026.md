---
title: "Reading API relay prices in 2026: what 0.1x, 1x and '80% of list' really mean"
pubDatetime: 2026-12-16T15:00:00Z
modDatetime: 2026-12-16T15:00:00Z
description: "OpenPrice's public dataset puts a number on the relay market: 3,977 online stations, with median Claude pricing at 0.6x and GPT at 0.26x. Here is how to read those multiples without getting fooled."
tags: [pricing, api-gateway, industry]
draft: false
ogImage: "../../../assets/images/blog/api-relay-pricing-cover-en.png"
---

![Cover image: what 0.1x really costs — median relay multiples by model family](../../../assets/images/blog/api-relay-pricing-cover-en.png)

API relay ("中转站") pricing is usually quoted as a multiple: 0.1x, 0.5x, 1x. The numbers are easy to misread, and the gap between the cheapest listing and a normal one is enormous. This post breaks down what the multiples mean using OpenPrice's public dataset (snapshot: 2026-12-16 13:06 UTC), then explains where an official-list-discount platform like Poixe AI sits.

## What the snapshot shows

OpenPrice tracks publicly listed relay sites by scraping their pricing endpoints hourly. At the time of writing it counted **3,977 online sites** (3,595 with enough data to be considered stable), with these per-model-family numbers:

| Family | Sites tracked | Ranked sites | Lowest | Median |
|---|---|---|---|---|
| Claude | 2,619 | 1,966 | 0.1x | **0.6x** |
| GPT | 2,835 | 2,143 | 0.1x | **0.26x** |
| Gemini | 2,126 | 1,594 | 0.1x | **0.8x** |
| Grok | 1,752 | 1,303 | 0.1x | **0.3x** |
| DeepSeek | 2,234 | 1,668 | 0.05x | **0.5x** |
| GLM | 1,876 | 1,399 | 0.05x | **0.5x** |
| Kimi | 1,755 | 1,297 | 0.05x | **0.55x** |
| Qwen | 1,197 | 879 | 0.05x | **0.66x** |

*(Source: OpenPrice `open-data/relay.json`, updated 2026-12-16T13:06Z, CC BY-NC 4.0.)*

![Chart: median relay multiple by model family (Claude 0.6x, GPT 0.26x, Gemini 0.8x, Grok 0.3x, DeepSeek 0.5x, GLM 0.5x, Kimi 0.55x, Qwen 0.66x) with lowest listings marked](../../../assets/images/blog/api-relay-multiples-en.png)

## What "倍率" actually measures

OpenPrice defines the unit clearly: **the RMB you pay per 1 USD of official usage value**, computed as *recharge rate × group rate*. So:

- `1x` ≈ ¥1 per $1 of official usage — "face value".
- `0.6x` = ¥0.6 per $1 of official usage.
- `0.1x` = ¥0.1 per $1 of official usage.

Notice this is not the same as "X% of official USD list price": it mixes CNY pricing with USD list prices. Two sites quoting "0.6x" can still be charging different effective amounts if one sells credits at a different recharge rate — which is why OpenPrice multiplies recharge and group rates.

## How to read the table without fooling yourself

**The lowest is an outlier, not the market.** Claude and GPT both show a 0.1x floor while medians are 0.6x and 0.26x. The floor is usually a promotional tier, a single restricted group, or a site with thin model coverage/availability. The median is the more realistic "market price".

**Families behave differently.** GPT's median (0.26x) is less than half Claude's (0.6x), and Gemini's is the highest (0.8x). Supply channels differ a lot by family — pool/Codex-style channels make GPT cheaper, while Claude and Gemini inventory costs more. A site that is cheap on GPT is not automatically cheap on Claude.

**Check coverage and availability, not just the ratio.** OpenPrice ranks ~75% of the sites it tracks (1,966 of 2,619 for Claude). A station can post a very low ratio for a small set of models while being unstable or lacking the protocol your tool needs (Anthropic Messages for Claude Code, OpenAI Responses for Codex CLI).

**Test before you commit to a large top-up.** A $5 top-up plus a smoke test costs less than losing a $100 balance to a station that disappears.

## Where official-discount platforms sit

Not every platform plays the multiple game. Poixe AI prices every listed model at **8.0 折 — 20% off the official USD list price** — instead of quoted "multipliers":

| Model (example) | Official input / output per 1M | Poixe AI |
|---|---|---|
| gpt-6-astra | $10 / $50 | $8 / $40 |
| gpt-6-sol | $2 / $10 | $1.60 / $8 |
| gpt-6-luna | $0.10 / $0.50 | $0.08 / $0.40 |

That is a deliberate position: the same official protocols (OpenAI-compatible, Anthropic Messages, OpenAI Responses), 186 models on one key, a free tier of ~100 models for testing, $5 minimum top-up via Alipay, credit card or crypto. If your priority is the absolute lowest multiple on a specific family, compare carefully; if your priority is predictable official-list pricing across models and protocols, an 8.0 折 discount is simple to verify — multiply the official price by 0.8 and you know what you pay.

## A quick checklist before topping up anywhere

1. Confirm the unit: is the "x" RMB per $1 of official usage, or a discount off USD list?
2. Compute recharge rate × group rate yourself; don't trust the banner number.
3. Check the model list and availability for the exact model you need.
4. Confirm the endpoint speaks your protocol (Messages for Claude Code, Responses for Codex).
5. Start with the minimum top-up and a real smoke test.

## Sources

- OpenPrice public dataset (CC BY-NC 4.0, attribution: OpenPrice, openprice.club): https://openprice.club/open-data/relay.json
- OpenPrice homepage: https://openprice.club/
- Poixe AI pricing: https://poixe.com/pricing
- Poixe AI free models: https://poixe.com/products/free
- Poixe AI model list: https://api.poixe.com/v1/models
