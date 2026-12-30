---
title: "Why API relay prices are lower than list: the 0.8× price sheet, where the discount comes from, and what still bills at full price"
pubDatetime: 2026-12-30T17:20:00Z
modDatetime: 2026-12-30T17:20:00Z
description: "Chinese API relays advertise 8.0 折 on official list prices. Here is the public price feed behind it (1,389 rows, 8 vendors, 188 model names), the mechanisms that make 20% off possible, the parts that never get discounted, and when going direct is still cheaper."
tags: [api-gateway, pricing, llm-api, api-relay]
draft: false
ogImage: "../../../assets/images/blog/api-relay-why-cheaper-cover.png"
---

![Poixe AI pricing page, 8.0 折 badges with struck-through list prices](../../../assets/images/blog/api-relay-why-cheaper-cover.png)

*Poixe's pricing page, captured 2026-12-31: every paid row shows a struck-through list price, the discounted price, and an 8.0 折 badge; rows marked "free" bill nothing.*

Search "为什么中转 API 便宜" or "why are AI API relays cheaper" and you get folklore: stolen keys, subscription arbitrage, "they're mining your prompts." Some of that exists. But the large relays publish a price feed you can read, and the arithmetic in it is boring: they take the provider's list price and multiply by 0.8.

Here is what the public sheet actually contains, where a 20% discount can come from, and the cases where the relay is *not* the cheapest option.

## What the public price feed shows

`GET https://backend.poixe.com/api/tool/price_v2` returns roughly 395 KB of JSON with no authentication. Parsed on **2026-12-31**, it held **1,389 rows** across 8 vendors — chatgpt 900, claude 196, qwen 100, gemini 92, grok 34, kimi 25, doubao 24, deepseek 18 — covering **188 distinct model names**, exactly the 188 ids returned by `GET https://api.poixe.com/v1/models`.

Every single row carries `level_config: {"2000": 0.8}`. The name is a leftover from an earlier tier system; Poixe's docs say the Level system was retired on **December 8, 2026** and replaced by one platform-wide discount. Two exceptions worth knowing: 696 of the 1,389 rows are priced `0 / 0 / 0` (channels that are listed but not sold — e.g. `chatgpt/groq/gpt-5.4-mini`), and the `cli2api` channel rows carry **0.6** instead of 0.8.

| Model (default channel) | List in / out per 1M | × 0.8 |
|---|---|---|
| gpt-5.4-mini | $0.75 / $4.50 | $0.60 / $3.60 |
| gpt-6.3-astra | $8.00 / $40.00 | $6.40 / $32.00 |
| claude-opus-5-6 | $4.00 / $20.00 | $3.20 / $16.00 |
| claude-sonnet-5-6 | $2.00 / $10.00 | $1.60 / $8.00 |
| gemini-4-carbon | $4.00 / $20.00 | $3.20 / $16.00 |
| gemini-4-neon | $3.00 / $15.00 | $2.40 / $12.00 |
| kimi-k3 | $2.94 / $14.71 | $2.35 / $11.77 |
| deepseek-flash | $0.2985 / $1.194 | $0.24 / $0.96 |

Two rows there are not round numbers, and that is the tell. `kimi-k3` lists $2.94 instead of Moonshot's $3.00; `deepseek-flash` lists $0.2985 instead of DeepSeek's $0.30 peak rate. Both are CNY list prices converted to USD — a 2% and 0.5% difference respectively, and the kind of thing you only see when the intermediary is doing honest arithmetic on somebody else's rate card.

## Where a 20% discount can come from

Poixe's docs describe the billing in three steps: compute the official cost from the provider's list price, apply the platform discount, deduct the discounted amount. The discount is a policy decision, but the room for it comes from things that exist in every provider's own pricing:

![Poixe Docs: billing in three steps — official cost, platform discount, deduct from balance](../../../assets/images/blog/api-relay-why-cheaper-2.png)

*Poixe Docs, Model Pricing, captured 2026-12-31: the official cost is calculated first, the platform discount applies on top of it, and only the discounted amount leaves the balance.*

| Source | Documented example |
|---|---|
| Platform discount | Every paid row × 0.8 in the public feed; docs example: $1 list → $0.80 charged |
| Batch APIs at 50% | OpenAI Batch API, Claude Message Batches, Gemini Batch API all bill half of list |
| Cached input | Claude cache read $0.20 vs $4 input (5%); GPT-5.4-mini $0.075 vs $0.75 (10%) |
| Off-peak pricing | DeepSeek halves all rates outside 01:00–04:00 and 06:00–10:00 UTC, Mon–Fri |
| Regional / currency list price | Kimi K3 ¥-denominated price → $2.94; DeepSeek ¥ price → $0.2985 |
| Subscription-backed channels | The `cli2api` rows sit at 0.6 for some models — flat-rate coding plans bridged to an API |
| Free models | The pricing page carries "free" badges; the site's free section has quoted ~106 models |

Note what is missing from that list: nothing here requires stealing anything. A relay that buys at volume, schedules async work into batch windows, keeps its cache hit rate up and passes a 20% platform discount is running a thin retail margin, not a crime.

## What still bills at full price

The discount applies to the official cost, so anything the provider charges a premium for keeps the premium:

- **Cache writes.** Claude Opus 5.6 lists cache writes at $5 per 1M for the 5-minute TTL (1.25× input) and $8 for 1 hour (2×). At 0.8× that is $4.00 and $6.40 — still a multiple of a plain input token.
- **Thinking tokens.** Gemini 4 Carbon bills reasoning tokens at the output rate, so a "cheap" answer with 3,000 thinking tokens is three times the price.
- **Gemini cache writes from January 12, 2027** cost 1.25× the base input rate with a default 5-minute TTL — a new line item for anyone on Google's side of the sheet.
- **Image and video models.** These are not per-token. Poixe's own billing rows add a separate "image output" component (per million tokens) or per-image/per-second units, so the 0.8× headline is not the whole price.
- **Tool calls billed by the vendor.** DeepSeek's Search and Fetch APIs bill $0.75 per 1,000 requests; those units pass through at their own rate.

## Worked example: is 8.0 折 actually the cheapest way to run the job?

A 10M-input / 2M-output job, priced three ways:

| Model | List | Relay at 0.8× | Provider batch (−50%) |
|---|---|---|---|
| gpt-5.4-mini | $16.50 | $13.20 | $8.25 |
| claude-sonnet-5-6 | $40.00 | $32.00 | $20.00 |
| claude-opus-5-6 | $80.00 | $64.00 | $40.00 |
| gemini-4-carbon | $80.00 | $64.00 | $40.00 |
| deepseek-flash (peak) | $5.40 | $4.30 | $2.70 |

The batch column is the one people forget. If a job can wait 24 hours, the provider's own batch endpoint at 50% off beats a 20% relay discount on every row. The same is true of DeepSeek: direct off-peak is $0.15 in / $0.60 out, which is half of the peak rate the relay sheet is built on — $2.70 against $4.30 for the same job.

So the honest summary is: **a relay's 8.0 折 is a convenience discount for synchronous traffic, not a floor.** You get 20% off and one bill in USD with Alipay top-ups (minimum $5). If you can batch, schedule off-peak, or hit cache, the provider's own discounts are larger.

## How to check any relay's sheet yourself

1. `curl -s https://backend.poixe.com/api/tool/price_v2 | head -c 2000` — if there is no public feed, that alone is a data point.
2. Compare the list column with the vendor's pricing page. Mismatches of 2% are usually FX; mismatches of 50% are a different business model.
3. Multiply by the discount and check one real request against `usage` in the response.
4. Look for rows priced 0 — they are usually channels that are listed but not on sale, not free models.
5. Check whether the sheet distinguishes providers. Poixe does: the same model name can have an `openai` row and an `openrouter` row with different prices, and `default` picks between them.

## Red flags

- **A frontier model at 0.4× or less, with no batch or off-peak story.** The gap has to be funded by something: resold subscription access, resold accounts, or leaked keys. Anthropic's terms forbid reselling its services and training competing models on outputs, and enforcement lands on the account that made the calls.
- **No public price feed and no per-model discount field.** You cannot verify what you are being charged.
- **Model substitution.** A relay can bill for `claude-opus-5-6` and route to something cheaper. The response's `model` field and a fingerprint check are your only evidence; the relay test checklist covers how to run one.

## Sources

- [Poixe AI price feed (public JSON)](https://backend.poixe.com/api/tool/price_v2) — parsed 2026-12-31: 1,389 rows, 8 vendors, 188 model names, `level_config` 0.8 / cli2api 0.6
- [Poixe AI pricing page](https://poixe.com/pricing) and [Poixe Docs — Model Pricing](https://docs.poixe.com/en/docs/models-pricing/pricing) — billing in three steps, Level system retired 2026-12-08
- [Poixe API model list](https://api.poixe.com/v1/models) — 188 ids, 2026-12-31
- [Anthropic — Pricing](https://platform.claude.com/docs/en/about-claude/pricing) — cache write 1.25× / 2×
- [OpenAI — API pricing](https://developers.openai.com/api/docs/pricing) and [Batch API](https://developers.openai.com/api/docs/guides/batch)
- [Anthropic — Batch processing](https://platform.claude.com/docs/en/build-with-claude/batch-processing)
- [Google — Gemini API pricing](https://ai.google.dev/gemini-api/docs/pricing) and [Batch API](https://ai.google.dev/gemini-api/docs/batch-api)
- [DeepSeek — Models & Pricing](https://api-docs.deepseek.com/quick_start/pricing) — peak and off-peak rates, checked 2026-12-31
- [Anthropic — Commercial Terms of Service](https://www.anthropic.com/legal/commercial-terms) — D.4 use restrictions
