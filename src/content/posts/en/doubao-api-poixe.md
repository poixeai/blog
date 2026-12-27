---
title: "Doubao API on Poixe: 12 doubao model IDs, 20% off prices, and the seed-1.6 problem (December 2026)"
pubDatetime: 2026-12-27T07:05:00Z
modDatetime: 2026-12-27T07:05:00Z
description: "Poixe AI lists 12 doubao model IDs in its 188-model line-up, all from the 2025 doubao 1.5 / seed-1.6 generations. Here is the full ID list with list price and 20% off price, a working curl call, why Volcengine's length-tiered billing does not show up in the relay table, and why Doubao-Seed-Evolving scored 17.2 on ProgramBench Pro."
tags: [doubao, bytedance, api-gateway, poixe, pricing]
draft: false
ogImage: "../../../assets/images/blog/doubao-api-poixe-cover.png"
---

![Volcengine Ark model pricing table for Doubao models, December 2026](../../../assets/images/blog/doubao-api-poixe-cover.png)

*Screenshot: docs.volcengine.com/docs/ark/model-pricing, the "online inference (standard)" table. The list starts at Doubao-Seed-Evolving; the 1.6 generation Poixe still sells is no longer in it. Captured 2026-12-27.*

Ask for "豆包 API" on a Chinese forum and half the answers are about Volcengine console paperwork. The shortcut route is a relay that already holds a Volcengine (火山引擎) account — and Poixe is one of them: its `/v1/models` returns **188 IDs, 12 of which are `doubao-*`** (checked 2026-12-27 15:00 CST).

The catch is that all 12 are from 2025. ByteDance's own price page now starts at Doubao-Seed-Evolving and Doubao-Seed-2.1/2.2. So this is a piece with two halves: how to call the doubao IDs that exist, and what you give up by using them.

## The 12 doubao model IDs on Poixe

Prices are USD per million tokens. Poixe bills list price minus the platform discount, currently 20% off (the same "8 折" that applies across the gateway).

| Model ID | What it is | List price (in / out) | Poixe price (in / out) |
| :--- | :--- | :--- | :--- |
| `doubao-seed-1-6-250615` | seed-1.6, thinking on/off, vision | $0.11 / $1.10 | $0.088 / $0.88 |
| `doubao-seed-1-6-thinking-250615` | seed-1.6, deep-thinking build | $0.11 / $1.10 | $0.088 / $0.88 |
| `doubao-seed-1-6-flash-250615` | seed-1.6 fast tier, 10ms TOPT | $0.02 / $0.20 | $0.016 / $0.16 |
| `doubao-1-5-pro-256k-250115` | 1.5 Pro, 256K context | $0.68 / $1.20 | $0.544 / $0.96 |
| `doubao-1-5-pro-32k-250115` | 1.5 Pro, 32K | $0.11 / $0.28 | $0.088 / $0.224 |
| `doubao-1-5-pro-32k-character-250228` | 1.5 Pro role-play build | $0.11 / $0.28 | $0.088 / $0.224 |
| `doubao-1-5-thinking-pro-250415` | 1.5 reasoning | $0.55 / $2.20 | $0.44 / $1.76 |
| `doubao-1-5-thinking-vision-pro-250428` | 1.5 reasoning + vision | $0.40 / $1.20 | $0.32 / $0.96 |
| `doubao-1-5-vision-pro-32k-250115` | 1.5 vision, 32K | $0.40 / $1.20 | $0.32 / $0.96 |
| `doubao-1.5-vision-pro-250328` | 1.5 vision Pro (newer build) | $0.40 / $1.20 | $0.32 / $0.96 |
| `doubao-1.5-vision-lite-250315` | 1.5 vision Lite | $0.20 / $0.60 | $0.16 / $0.48 |
| `doubao-1-5-lite-32k-250115` | 1.5 Lite, text only | $0.04 / $0.08 | $0.032 / $0.064 |

Note the naming inconsistency: three IDs use `1.5` with a dot and the rest use `1-5`. Copy them from `/v1/models` rather than typing them from memory — a typo returns a 400 `model_not_found`, not a silent fallback.

![Poixe docs, list of covered model families including Doubao](../../../assets/images/blog/doubao-api-poixe-2.png)

*Screenshot: docs.poixe.com — 豆包（Doubao）is one of the eight covered model families, and 火山引擎（Volcengine）is named as a provider. Captured 2026-12-27.*

## Call it like any OpenAI model

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "doubao-seed-1-6-flash-250615",
    "messages": [{"role": "user", "content": "用一句话解释豆包是什么"}],
    "max_tokens": 200
  }'
```

`https://api.poixe.com/v1` is the base URL for OpenAI SDKs; the same key covers the other 176 models, top-ups start at $5, and the Anthropic-style base is `https://api.poixe.com` without `/v1`.

## The price gotcha: Volcengine bills by input length, Poixe shows one line

ByteDance's seed-1.6 introduced tiered pricing by input length. For a request that lands in a bucket, *all* tokens are billed at that bucket's rate:

| Input length | Volcengine price (CNY per M in / out) | ~USD |
| :--- | :--- | :--- |
| 0–32K | ¥0.8 / ¥8 | $0.11 / $1.10 |
| 32K–128K | ¥1.2 / ¥16 | $0.16 / $2.20 |
| 128K–256K | ¥2.4 / ¥24 | $0.33 / $3.30 |

Poixe's table has exactly one row per model: $0.11 / $1.10, which is the 0–32K bucket. If a long-context call is billed at the flat rate, long prompts are a bargain; if it is billed at the official tier, your estimate needs the table above. Check a real invoice with the usage endpoint before committing a workload to 128K+ prompts.

## What the official line-up looks like now

The Volcengine price page on December 27, 2026 lists **Doubao-Seed-Evolving** at ¥3.00 / ¥15.00 (cut from ¥6 / ¥30 on December 15), Doubao-Seed-2.2-turbo at ¥3.00 / ¥15.00, Doubao-Seed-2.1-pro at ¥6.00 / ¥30.00, Doubao-Seed-2.1-lite at ¥0.80 / ¥2.70, 2.1-turbo at ¥3.00 / ¥15.00, plus the 2.0 pro / lite / mini tiers. The 1.6 rows are gone from the standard inference table; a third-party price tracker dates that removal to November 24, 2026 and calls the old ¥0.8 / ¥8 price frozen.

None of those newer models are on Poixe yet. That is not unusual for a relay, and it is the honest reason to look elsewhere if you need ByteDance's current flagship — on Poixe today the newest doubao is a June 2025 checkpoint.

## Two things our own tests turned up

- **Capacity.** In the 102-ID probe we ran on the morning of December 27, the two doubao IDs tested both came back **503 `model_overloaded`** ("This model is currently under heavy load"). That is a capacity signal, not a bad request: retry, or pick another model.
- **Coding is not its job.** On ProgramBench Pro, where coding agents rebuild 37 real applications in eight hours, **Doubao-Seed-Evolving scored 17.2** at high effort — ninth of eleven models, with Qwen3.8 Max at 15.9 and GLM 5.3 Flash at 13.6 below it. The 1.6 generation on Poixe was not in the test at all. For agentic coding, the top four configurations on that benchmark were all Claude or GPT.

## So who should use doubao on Poixe

- **Cheap vision experiments.** `doubao-1.5-vision-lite-250315` at $0.16 / $0.48 per million tokens is the cheapest way on the gateway to caption a folder of images or run an OCR-style pass.
- **Chatbot / character work.** The `character` build at $0.088 / $0.224 is built for persona replies, and Chinese output quality is its home turf.
- **High-volume, low-stakes text.** `doubao-seed-1-6-flash-250615` at $0.016 / $0.16 costs roughly one tenth of a mid-tier flagship per million tokens.

If you need seed-2.1/2.2 or Seed-Evolving, you will have to go to Volcengine directly for now — and budget in CNY, remembering that audio input is billed separately at ¥45 per million tokens (¥2.25 cached) versus ¥3.00 for text.

## Sources

- Poixe model list, checked 2026-12-27 15:00 CST (12 `doubao-*` IDs among 188): https://api.poixe.com/v1/models
- Poixe price API (`price_v2`, used for list prices): https://backend.poixe.com/api/tool/price_v2
- Poixe docs, supported models and providers: https://docs.poixe.com/cn/docs/models-pricing/models
- Poixe docs, pricing and discount logic: https://docs.poixe.com/cn/docs/models-pricing/pricing
- Volcengine Ark model pricing: https://docs.volcengine.com/docs/ark/model-pricing?lang=zh
- Doubao-Seed-1.6 launch pricing (tiered by input length): https://finance.sina.com.cn/tech/roll/2025-06-12/doc-inezsyzc9165531.shtml
- Pricemon, doubao-seed-1-6 price freeze note: https://pricemon.net/models/doubao-seed-1-6
- ProgramBench Pro leaderboard: https://lab.einsia.ai/programbench-pro/
