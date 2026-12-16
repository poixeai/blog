---
title: "December 2026 API price list: 15 flagship models at 20% off official list"
pubDatetime: 2026-12-16T13:55:53Z
modDatetime: 2026-12-16T13:55:53Z
description: "What GPT-6, Claude Sonnet 5.5, Gemini 4 and DeepSeek V4 cost per 1M tokens right now: official list price vs Poixe AI's 8.0 折 (20% off) on one key."
tags: [pricing, api-gateway, free-models]
draft: false
ogImage: "../../../assets/images/blog/llm-price-list-cover.png"
---

![Poixe AI pricing page with 8.0 折 badges](../../../assets/images/blog/llm-price-list-cover.png)

*Screenshot: Poixe AI pricing page, captured 2026-12-16 (ChatGPT tab).*

Here is a snapshot of what the flagship models cost per 1 million tokens, taken directly from the Poixe AI pricing page on **December 16, 2026**. Every listed model carries the same **8.0 折** badge — that is 80% of the official USD list price, i.e. 20% off — in USD per 1M tokens:

| Model | Official in / out | Poixe AI in / out |
|---|---|---|
| gpt-6-astra | $10.00 / $50.00 | $8.00 / $40.00 |
| gpt-6-sol | $2.00 / $10.00 | $1.60 / $8.00 |
| gpt-6-luna | $0.10 / $0.50 | $0.08 / $0.40 |
| gpt-5.5 | $5.00 / $30.00 | $4.00 / $24.00 |
| gpt-5.4-nano | $0.20 / $1.25 | $0.16 / $1.00 |
| claude-sonnet-5-5 | $2.00 / $10.00 | $1.60 / $8.00 |
| claude-sonnet-5 | $3.00 / $15.00 | $2.40 / $12.00 |
| claude-sonnet-4-6 | $3.00 / $15.00 | $2.40 / $12.00 |
| gemini-4-argon | $4.00 / $20.00 | $3.20 / $16.00 |
| gemini-4-neon | $3.00 / $15.00 | $2.40 / $12.00 |
| gemini-3.7-flash | $0.75 / $3.75 | $0.60 / $3.00 |
| grok-3 | $3.00 / $15.00 | $2.40 / $12.00 |
| grok-3-fast | $5.00 / $25.00 | $4.00 / $20.00 |
| deepseek-v4-pro | $1.3433 / $4.0299 | $1.0746 / $3.2239 |
| deepseek-v4-flash | $0.4478 / $1.3433 | $0.3582 / $1.0746 |

## How to read it

- **No multiplier games.** The discount is applied to the official list price: `official × 0.8`. That is why `gpt-6-astra` shows $10.00 → $8.00 input and $50.00 → $40.00 output.
- **All prices are USD per 1M tokens**, input / output, the same unit vendors publish.
- **One key, three protocols.** The same balance works for OpenAI-compatible Chat Completions, Anthropic Messages (Claude Code) and OpenAI Responses (Codex CLI).
- **DeepSeek rows carry four decimals** because the official list prices carry four decimals; the 0.8 multiplier is applied to the exact figure.

## The cheaper lane: 106 free models

On top of the paid list, the platform publishes **186 models** and says **106 of them can be called for free** (over 57%). Free chat models take a `:free` suffix and have small daily quotas (5–20 requests/day for the big-cup group, 50–1,000 for the small-cup group, plus CLI2API free resources for Claude Code and Codex CLI). Use them to validate a client before you top up.

## What it takes to start

| Item | Detail |
|---|---|
| Minimum top-up | $5 |
| Payment | Alipay, credit card, cryptocurrency |
| Free tier | ~106 models with daily quotas |
| Platform rate | 8.0 折 on every listed model |
| Model list | 186 models at `api.poixe.com/v1/models` |

## Check before you budget

Prices change with vendor releases — this table is a snapshot, not a contract. Before committing a budget, open [poixe.com/pricing](https://poixe.com/pricing) and confirm the row for the exact model ID you plan to call (the discount column is right there next to the price). Model IDs matter too: `claude-sonnet-5-5` is not `claude-sonnet-5`.

![Poixe AI pricing table rows showing official price and platform price](../../../assets/images/blog/llm-price-list-rows.png)

*Screenshot: Poixe AI pricing page, table rows (2026-12-16).*

## Sources

- Poixe AI pricing page (snapshot 2026-12-16): https://poixe.com/pricing
- Poixe AI free models and quotas: https://poixe.com/products/free
- Poixe AI model list (`/v1/models`, 186 models): https://api.poixe.com/v1/models
- Poixe AI docs: https://docs.poixe.com
