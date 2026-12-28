---
title: "Chinese LLM API prices in 2026: DeepSeek, Kimi, Qwen and Doubao after the 8.0 折 discount"
pubDatetime: 2026-12-28T22:15:00Z
modDatetime: 2026-12-28T22:15:00Z
description: "Every DeepSeek, Kimi, Qwen and Doubao model on one gateway, priced per 1M tokens after the 0.8 platform discount: a 2026-12-29 snapshot, a worked task cost, and where cache pricing changes the ranking."
tags: [pricing, deepseek, qwen, doubao]
draft: false
ogImage: "../../../assets/images/blog/chinese-llm-api-prices-cover.png"
---

![Poixe AI pricing page filtered to DeepSeek: deepseek-flash, deepseek-v4-flash and deepseek-v4-pro with the 8.0 折 discount applied](../../../assets/images/blog/chinese-llm-api-prices-cover.png)

*The pricing page filtered to DeepSeek, captured 2026-12-28. Struck-through numbers are vendor list price, green numbers are what you pay on the platform.*

Chinese models are where the per-token math actually gets interesting: DeepSeek still sits in the quarters-of-a-dollar range, Kimi has a code-tuned line, Qwen has one of the broadest price ladders in the market, and Doubao's cheap tier is almost free. All four families are available behind a single OpenAI-compatible endpoint, which makes a straight table possible for the first time.

Below is the full price list as of **December 29, 2026** (snapshot pulled from Poixe AI's public price feed `backend.poixe.com/api/tool/price_v2` and its pricing page), with the platform's uniform **8.0 折** — pay 80%, i.e. 20% off — already applied. Every number is USD per 1M tokens.

## How the discount works

Poixe bills in three steps, per its documentation: compute the official vendor cost from official token prices, apply the platform discount, then debit the discounted amount. The example on the docs page is a model at $1/1M tokens with an 8 折 discount: a 1M-token request costs $1 officially and $0.8 is debited.

![Poixe AI documentation page explaining the three billing steps and the 8 折 example](../../../assets/images/blog/chinese-llm-api-prices-2.png)

*The docs page spells out the order: official cost, platform discount, balance. Captured 2026-12-28.*

Two side notes. The old "level" system (higher level, bigger discount) was retired on December 8, 2026; every row now carries the same 8.0 折 badge. And the docs say a top-up locks the discount you had when you paid, so the price you top up at is the price you keep until the next top-up.

The catalog at `/v1/models` returned **188 model IDs** on December 29, 2026, including three DeepSeek IDs, five Kimi IDs, 22 Qwen IDs and 12 Doubao IDs.

## Price per 1M tokens, 8 折 applied

| Model ID | Input | Cache hit | Output |
| :--- | ---: | ---: | ---: |
| deepseek-flash | $0.2388 | $0.0048 | $0.9552 |
| deepseek-v4-pro | $1.0746 | $0.0358 | $3.2239 |
| kimi-k2.5 | $0.4720 | $0.0800 | $2.4720 |
| kimi-k2.6 | $0.7680 | $0.1280 | $3.1760 |
| kimi-k2.7-code | $0.7680 | $0.1520 | $3.1760 |
| kimi-k2.7-code-highspeed | $1.5280 | $0.3040 | $6.3520 |
| kimi-k3 | $2.3520 | $0.2320 | $11.7680 |
| qwen3-coder-480b-a35b-instruct | $0.6560 | — | $2.6240 |
| qwen3-235b-a22b | $0.2160 | — | $0.8800 |
| qwen-max | $0.2640 | — | $1.0560 |
| qwen-plus | $0.0880 | — | $0.2160 |
| qwen3-30b-a3b | $0.0800 | — | $0.3280 |
| qwen-long | $0.0544 | — | $0.2160 |
| qwen-turbo | $0.0320 | — | $0.0640 |
| doubao-seed-1-6-250615 | $0.0880 | — | $0.8800 |
| doubao-seed-1-6-thinking-250615 | $0.0880 | — | $0.8800 |
| doubao-seed-1-6-flash-250615 | $0.0160 | — | $0.1600 |
| doubao-1-5-pro-32k-250115 | $0.0880 | — | $0.2240 |

A dash means the price feed lists no separate cache-hit rate for that model — Qwen and Doubao rows return `cache: 0`, so a cache hit is not billed at a published discount there. Divide by 0.8 to get vendor list price: deepseek-flash is listed at $0.2985/$1.194, which matches DeepSeek's official peak price of $0.3 in / $1.2 out, and the cache rate $0.006 matches its published cache-hit price. Good sanity check that this is really a straight percentage.

## What one task costs

A single "review this module" run: 1M input tokens with nothing cached, 200K output tokens.

| Model ID | Cost |
| :--- | ---: |
| doubao-seed-1-6-flash-250615 | $0.048 |
| qwen-turbo | $0.045 |
| doubao-seed-1-6-250615 | $0.264 |
| qwen3-235b-a22b | $0.392 |
| deepseek-flash | $0.430 |
| kimi-k2.5 | $0.966 |
| qwen3-coder-480b-a35b-instruct | $1.181 |
| kimi-k2.7-code | $1.403 |
| deepseek-v4-pro | $1.719 |
| kimi-k3 | $4.706 |

Now the same task with 90% of the input served from cache. deepseek-flash drops from $0.430 to **$0.219**; kimi-k2.7-code drops from $1.403 to $0.849. Cache-hit pricing is the single biggest lever in this table, and it is where DeepSeek is far ahead: $0.0048 per 1M cached tokens against Kimi's cheapest $0.0800 — 16× apart.

## Three things that will bite you

**DeepSeek's off-peak discount does not follow you.** DeepSeek's own docs list two prices: peak and off-peak, with off-peak at half of peak, and peak defined as 01:00–04:00 and 06:00–10:00 UTC on weekdays (excluding Chinese public holidays). Poixe publishes one number per model, and it equals DeepSeek's peak price. If your workload is batched into DeepSeek's cheap window anyway, going direct can halve the bill again; if you run interactive coding sessions in Beijing business hours, the single relay price is simply what you pay.

**Model IDs moved underneath.** DeepSeek's pricing page states that `deepseek-v4-flash` and `deepseek-v4-flash-vision-exp` are retired names, now served by **DeepSeek-V4.1-Flash-1214** and billed at Flash price. The legacy names still resolve, so nothing breaks — but a benchmark you ran against one name last month is not evidence about the model answering through it today.

**The catalog is not the vendor catalog.** There is no GLM row and, on this snapshot, no `kimi-k3.2-flash` — Kimi's newest Flash ID went live on Kimi's own platform on December 28 and had not appeared in this gateway's `/v1/models` list yet. Always check the ID list before you promise a team a migration.

## How to call it

The endpoint is OpenAI-compatible, so one configuration covers all four families:

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"deepseek-flash","messages":[{"role":"user","content":"hi"}]}'
```

Minimum top-up is **$5**, billing is in USD, and the same balance can be pointed at Claude and Gemini IDs if you want to mix families in one agent.

## Sources

- [Poixe AI pricing page](https://poixe.com/pricing) and public price feed `backend.poixe.com/api/tool/price_v2`, snapshot 2026-12-29
- [Poixe AI documentation: 模型价格](https://docs.poixe.com/cn/docs/models-pricing/pricing)
- [DeepSeek API docs: Models & Pricing](https://api-docs.deepseek.com/quick_start/pricing)
- [Poixe AI model catalog](https://api.poixe.com/v1/models) — 188 IDs on 2026-12-29
