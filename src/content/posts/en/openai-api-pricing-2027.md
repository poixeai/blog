---
title: "OpenAI API pricing in 2027: every current GPT model on one page, the 14 January deadlines, and 20% off on one key"
pubDatetime: 2026-12-29T09:30:00Z
modDatetime: 2026-12-29T09:30:00Z
description: "OpenAI's API price list read on 29 December 2026: GPT-6.3 Astra at $8/$40 per 1M tokens, GPT-6.2 Sol at $2/$10, GPT-6 Luna at $0.10/$0.50, gpt-4o and gpt-4.1 shutting down on 14 January 2027, and the same 20 GPT models after Poixe AI's 8.0 折 (20% off) with a 1,000-request cost column."
tags: [openai, api-pricing, gpt, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/openai-api-pricing-2027-cover.png"
---

![Poixe AI's model pricing page, ChatGPT tab: every row carries an 8.0 折 badge and shows the list price crossed out next to the discounted one](../../../assets/images/blog/openai-api-pricing-2027-cover.png)

*Poixe AI's model pricing page, ChatGPT tab, on 29 December 2026: list price crossed out, 8.0 折 price next to it. Image: poixe.com/pricing.*

Ask two developers what GPT-6.3 Astra costs and you get two answers. OpenAI's pricing page says **$8.00 input / $40.00 output per million tokens**; a relay says **$6.40 / $32.00**. Both are right, because the relay applies a flat 8.0 折 (20% off) on top of the list price and prints the original number next to it. This page puts the whole current GPT line on one table — list price, cached input, the 8 折 price, and what 1,000 ordinary requests cost — so you can stop converting in your head.

![OpenAI's official pricing page, Flagship models tab: gpt-6.3-astra $8.00 / $40.00, gpt-6.2-sol $2.00 / $10.00, gpt-6.1-terra $1.00 / $5.00, gpt-6-luna $0.10 / $0.50 per 1M tokens](../../../assets/images/blog/openai-api-pricing-2027-2.png)

*OpenAI's own pricing page on 29 December 2026, Standard / Short rates. Image: developers.openai.com.*

## Every current GPT model, list price vs 8.0 折

All figures are US dollars per million tokens, Standard tier, short context (up to 272,000 input tokens). The last column prices 1,000 requests at 1,200 input and 300 output tokens each — the same convention OpenAI price trackers use.

| Model | OpenAI in | Cached in | OpenAI out | Poixe in (8 折) | Poixe out (8 折) | 1k req on Poixe |
|---|---:|---:|---:|---:|---:|---:|
| gpt-6.3-astra | $8.00 | $0.40 | $40.00 | $6.40 | $32.00 | $17.28 |
| gpt-6.2-astra | $8.00 | $0.40 | $40.00 | $6.40 | $32.00 | $17.28 |
| gpt-6-astra | $10.00 | $1.00 | $50.00 | $8.00 | $40.00 | $21.60 |
| gpt-6.2-sol | $2.00 | $0.10 | $10.00 | $1.60 | $8.00 | $4.32 |
| gpt-6.1-sol | $2.00 | $0.10 | $10.00 | $1.60 | $8.00 | $4.32 |
| gpt-6-sol | $2.00 | $0.20 | $10.00 | $1.60 | $8.00 | $4.32 |
| gpt-6.1-terra | $1.00 | $0.05 | $5.00 | $0.80 | $4.00 | $2.16 |
| gpt-6-luna | $0.10 | $0.01 | $0.50 | $0.08 | $0.40 | $0.22 |
| gpt-5.6-sol | $5.00 | $0.50 | $30.00 | $4.00 | $24.00 | $12.00 |
| gpt-5.6-terra | $2.00 | $0.20 | $12.00 | $1.60 | $9.60 | $4.80 |
| gpt-5.6-luna | $0.20 | $0.02 | $1.20 | $0.16 | $0.96 | $0.48 |
| gpt-5.5 | $5.00 | $0.50 | $30.00 | $4.00 | $24.00 | $12.00 |
| gpt-5.4 | $2.50 | $0.25 | $15.00 | $2.00 | $12.00 | $6.00 |
| gpt-5.4-mini | $0.75 | $0.075 | $4.50 | $0.60 | $3.60 | $1.80 |
| gpt-5.4-pro | $30.00 | — | $180.00 | $24.00 | $144.00 | $72.00 |
| gpt-5.2 | $1.75 | $0.175 | $14.00 | $1.40 | $11.20 | $5.04 |
| gpt-4o | $2.50 | $1.25 | $10.00 | $2.00 | $8.00 | $4.80 |
| gpt-4o-mini | $0.15 | $0.075 | $0.60 | $0.12 | $0.48 | $0.29 |
| gpt-4.1 | $2.00 | $0.50 | $8.00 | $1.60 | $6.40 | $3.84 |
| gpt-oss-120b | $0.15 | — | $0.60 | $0.12 | $0.48 | $0.29 |
| gpt-oss-20b | $0.10 | — | $0.50 | $0.08 | $0.40 | $0.22 |

## How the 8 折 price is produced

Poixe bills in three steps per its documentation: compute the official vendor cost from vendor token prices, apply the platform discount, then debit the discounted amount. The price feed (`backend.poixe.com/api/tool/price_v2`) still stores the vendor list price and a **0.8** multiplier in every row's `level_config` (`{"2000":0.8}`); the old tiered "level" system was retired on 8 December 2026, so every row now carries the same 8.0 折 badge. Cached input is discounted by the same 0.8. The docs add that a top-up locks the discount you had when you paid.

On 29 December 2026 the API base lists **188 model IDs**, of which **75 are GPT family** (`gpt-*` plus `o1`, `o3`, `o4` snapshots); the site counts 57%+ of its catalogue as free (roughly 106 models). You top up from **$5**, and the same key speaks Chat Completions and Responses at `https://api.poixe.com/v1`, and Anthropic Messages at `https://api.poixe.com` without `/v1`.

## Cheapest GPT for coding

If you only look at output price, three tiers matter: **gpt-6-luna** at $0.08/$0.40 (8 折), **gpt-6.1-terra** at $0.80/$4.00, and **gpt-6.2-sol** at $1.60/$8.00. On the 1,000-request assumption above that is $0.22, $2.16 and $4.32 — a 20× spread for the same 1,500 tokens. The flagship **gpt-6.3-astra** costs $17.28 for the same batch, which is why most agent teams route: luna for summarising and file reads, terra or sol for edits, astra only when a task fails twice.

## Four things that change the bill

- **Long context doubles it.** Above 272,000 input tokens, OpenAI's Long rates apply to every token in the request: gpt-6.3-astra goes to $16/$60. The table above is Short only.
- **Batch is half price, with a hole.** Batch gpt-6.3-astra is $4/$20, but OpenAI's footnote says the 6.3 and 6.2 Astra/Sol models support Batch only and no Flex tier. Eligible background requests also get 30% off for a 2-hour completion window and 40% off for 8 hours.
- **Fast and Ultrafast multiply.** Fast is 2× ($16/$80 on 6.3 Astra). Ultrafast is 3× for gpt-6.2-astra and 6.2-sol, and that promotional rate ends **28 February 2027** — from 1 March those two move to 6× Standard.
- **Surcharges stack quietly.** Regional processing adds 10% for models released on or after 5 March 2026, FedRAMP adds 10%, and Private Inference (alpha) adds 40%. Self-serve fine-tuning closed to new jobs on 15 December 2026.

## What actually disappears next

OpenAI's deprecation table has real dates: text-to-speech models (`tts-1`, `gpt-4o-mini-tts`) shut down **6 January 2027**; **gpt-4o, gpt-4o-mini, gpt-4.1 and gpt-4.1-mini shut down on 14 January 2027** with `gpt-6-luna` as the recommended replacement; audio and realtime models follow on 20 January; image-2 on 10 February; whisper and transcribe models on 26 February; and gpt-5.3-codex, gpt-5.4-nano and gpt-5.1 on 1 April.

One trap: relay model lists lag. Poixe's `/v1/models` still returns `gpt-4o`, `gpt-4.1`, `gpt-5` and `gpt-5.3-codex` on 29 December, weeks after OpenAI shut some of them down and weeks before others go. A model being listed is not a promise that its upstream stays up; budget on the current generation.

## Sources

- OpenAI API pricing (Standard / Fast / Ultrafast / Batch tables, Long rates, surcharges), retrieved 2026-12-29: https://developers.openai.com/api/docs/pricing
- OpenAI API deprecations (shutdown dates, replacement map), retrieved 2026-12-29: https://developers.openai.com/api/docs/deprecations
- Poixe AI price feed and model list, retrieved 2026-12-29: `https://backend.poixe.com/api/tool/price_v2`, `https://api.poixe.com/v1/models` (188 IDs)
- Poixe AI pricing page (8.0 折 badges, $5 minimum top-up): https://poixe.com/pricing
- Earlier GPT-5 shutdown and relay listing notes: /blog/posts/en/gpt-5-api-shutdown/
