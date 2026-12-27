---
title: "DeepSeek V4.1 Flash API price: $0.02 to $0.90 per million on OpenRouter, $0.30 direct, $0.24 on Poixe (December 2026)"
pubDatetime: 2026-12-27T15:10:00Z
modDatetime: 2026-12-27T15:10:00Z
description: "DeepSeek's own list price for deepseek-flash is $0.30 in / $1.20 out at peak and half that off-peak. The same open weights run on 99 OpenRouter endpoints from $0.02 to $0.90 per million input, and Poixe AI sells deepseek-v4-flash at 8.0 折 — $0.2388 / $0.9552. What snapshot names, quantization and card fees do to the bill."
tags: [deepseek, api-pricing, openrouter, api-gateway, llm-api]
draft: false
ogImage: "../../../assets/images/blog/deepseek-v4-1-flash-api-price-cover.jpg"
---

![OpenRouter model page for DeepSeek V4.1 Flash showing $0.05 / $0.24 per 1M and the provider price table](../../../assets/images/blog/deepseek-v4-1-flash-api-price-cover.jpg)

*OpenRouter's DeepSeek V4.1 Flash page, captured 2026-12-27: the summary card says $0.05 / $0.24 per 1M, and the provider table below it quotes five different prices for the same weights.*

**DeepSeek V4.1 Flash** is one of the cheapest capable models on the market, and the price you pay for it depends almost entirely on where you call it. Checked on **December 27, 2026**, the same open weights cost **$0.30 per million input tokens** on DeepSeek's own API at peak, **$0.02** on the cheapest OpenRouter endpoint, and **$0.2388** on Poixe AI after its 8.0 折 discount. That is a 15x spread for identical weights.

Here is each route with the numbers, and the places where the headline price is not the bill.

## DeepSeek's own price list

| Item (per 1M tokens) | Peak | Off-peak |
|---|---|---|
| Input, cache miss | $0.30 | $0.15 |
| Input, cache hit | $0.006 | $0.003 |
| Output | $1.20 | $0.60 |

Peak hours are **01:00–04:00 and 06:00–10:00 UTC, Monday to Friday**, excluding Chinese public holidays; everything else, including weekends, is off-peak. The API model name is `deepseek-flash`, and the pricing page names the serving build as **DeepSeek-V4.1-Flash-1214**. Context is 1M tokens with up to 384K output, and the Anthropic-format endpoint lives at `https://api.deepseek.com/anthropic`.

One footnote matters when you compare aggregators: DeepSeek still accepts the legacy names `deepseek-v4-flash` and `deepseek-v4-flash-vision-exp`, routing them to the 1214 build at Flash prices. So a gateway listing `deepseek-v4-flash` may be selling you the current model under the old name.

![DeepSeek's Models & Pricing page showing deepseek-flash peak and off-peak rates](../../../assets/images/blog/deepseek-v4-1-flash-api-price-2.jpg)

*DeepSeek's Models & Pricing page, captured 2026-12-27. The pricing block lists peak and off-peak for cache hit, cache miss and output.*

## OpenRouter: two listings, 99 endpoints

OpenRouter does not serve the model itself; it routes to third parties. On December 27 its models API showed two separate listings:

| Listing | Endpoints | Input range | Output range |
|---|---|---|---|
| `deepseek/deepseek-v4.1-flash` (the Sep 10 build) | 29 | $0.05 – $0.58 | $0.20 – $2.40 |
| `deepseek/deepseek-v4.1-flash-1214` (the Dec 14 build) | 70 | $0.02 – $0.90 | $0.10 – $3.65 |

The cheapest endpoints are quantized. PrimaLabs serves the 1214 build at **$0.02 / $0.10** with `mxfp4` weights and a $0.018 cache-read price; Wafer serves the older build at **$0.05 / $0.24** (`mxfp4`, $0.018 cache read). The cheapest full-precision-ish option is Morph at **$0.034 / $0.201** in `fp8` with $0.001 cache reads. For comparison, CoreWeave's `fp8` endpoint on the older listing is $0.13 / $0.59 with $0.002 cache reads.

What that means in practice:

- **The summary card is the floor, not your bill.** The model page shows $0.05 / $0.24 per 1M. With OpenRouter's default "Balanced" routing, the blended figure on the page was $0.0792 per 1M, and the provider table showed Relace taking 37.3% of traffic at $0.15 input, CoreWeave 22.4% at $0.13, River 7.1% at $0.12 and Wafer only 6.0% at $0.05. If you want the cheapest endpoint, pick the "Floor" routing mode or pin a provider.
- **Cheap input can come with expensive cache reads.** Wafer and PrimaLabs both charge $0.018 per million for cache reads, nine times CoreWeave's $0.002. Agent loops that re-send a long prompt every turn can spend more there than they save on input.
- **Card top-ups carry a fee.** OpenRouter's own pricing page says credit purchases cost 5.5% on the Standard plan and 8% on Business, checked December 27. Your effective price is the list price × 1.055.
- **Snapshot names are not cosmetic.** The $0.05 headline belongs to the September 10 build; if you need the December 14 update, call the `-1214` ID explicitly rather than the undated one.

## Poixe AI: 8.0 折, flat, no peak pricing

[Poixe AI](https://poixe.com/pricing) lists the model as `deepseek-v4-flash` at a list price of $0.2985 input / $1.194 output, with a 0.8 multiplier applied — **$0.2388 input, $0.9552 output, $0.0048 cache hit** per million tokens. It does not change with time of day: there is no peak or off-peak schedule.

Two things to know. First, Poixe publishes the flat rate, so at 20:00 UTC you pay $0.2388 where DeepSeek direct charges $0.15 — off-peak direct is cheaper. During DeepSeek's peak windows Poixe is 20% cheaper than direct. Second, Poixe does not say which snapshot it serves under the legacy `deepseek-v4-flash` ID, and its catalog is the main draw: 188 model IDs on December 27, one key for OpenAI-compatible Chat Completions, Responses and Anthropic Messages (`https://api.poixe.com`, no `/v1` for Messages), top-ups from $5.

## What 1M input + 200K output actually costs

| Route | Cost | With 5.5% top-up fee |
|---|---|---|
| OpenRouter, PrimaLabs 1214 (mxfp4) | $0.04 | $0.042 |
| OpenRouter, Morph 1214 (fp8) | $0.074 | $0.078 |
| OpenRouter, Wafer (0910, mxfp4) | $0.098 | $0.103 |
| DeepSeek direct, off-peak | $0.27 | — |
| Poixe AI, 8.0 折 | $0.43 | — |
| DeepSeek direct, peak | $0.54 | — |

Now the cache-heavy case — a 1M-token prompt that is 80% cached, plus 100K output: DeepSeek direct peak is **$0.1848**, Poixe **$0.1471**, CoreWeave on OpenRouter **$0.0866**, Wafer **$0.0484**, PrimaLabs **$0.0284**. Quantization and cache pricing move the bill more than the input price on the card does.

## The short version

- If you need the newest build and full `fp8` weights, direct DeepSeek off-peak at $0.15 / $0.60 is hard to beat, and `deepseek-flash` always points at 1214.
- If you want the absolute floor, OpenRouter's quantized 1214 endpoints at $0.02 / $0.10 are 15x cheaper than list — accept `mxfp4`, a slow provider and $0.018 cache reads.
- If you want one key across vendors, an 8.0 折 flat price and no peak schedule, Poixe at $0.2388 / $0.9552 sits between the two.
- Always read the snapshot ID and the quantization flag before trusting a price. "DeepSeek V4.1 Flash" now covers at least three builds (0910, 1017, 1214) at three different prices.

## Sources

- DeepSeek API Docs, Models & Pricing (checked 2026-12-27): https://api-docs.deepseek.com/quick_start/pricing
- DeepSeek API Docs, Change Log, DeepSeek-V4.1-Flash-1214 (2026-12-14): https://api-docs.deepseek.com/updates
- OpenRouter models API: https://openrouter.ai/api/v1/models · endpoints for `deepseek/deepseek-v4.1-flash`: https://openrouter.ai/api/v1/models/deepseek/deepseek-v4.1-flash/endpoints · endpoints for `-1214`: https://openrouter.ai/api/v1/models/deepseek/deepseek-v4.1-flash-1214/endpoints
- OpenRouter model page: https://openrouter.ai/deepseek/deepseek-v4.1-flash
- OpenRouter pricing (5.5% Standard / 8% Business credit fee, checked 2026-12-27): https://openrouter.ai/pricing
- Poixe AI pricing and price API (`deepseek-v4-flash`, 0.8 level): https://poixe.com/pricing · https://backend.poixe.com/api/tool/price_v2
- Poixe AI `/v1/models` (188 IDs, 2026-12-27): https://api.poixe.com/v1/models
