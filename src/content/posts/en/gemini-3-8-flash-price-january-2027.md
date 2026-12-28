---
title: "Gemini 3.8 Flash pricing doubles January 1, 2027: $0.75 to $1.50 input, and what Poixe charges today"
pubDatetime: 2026-12-28T02:10:00Z
modDatetime: 2026-12-28T02:10:00Z
description: "Google's Gemini 3.8 Flash and 3.6 Flash API prices double on January 1, 2027: input $0.75 to $1.50, output $3.75 to $7.50, cache reads and storage 2x. What a real workload costs before and after, and the Poixe AI 8 折 prices checked on 28 December 2026 (gemini-3.8-flash at $0.60/$3.00; gemini-3.6-flash already at $1.20/$6.00)."
tags: [gemini, gemini-3-8-flash, api-pricing, google, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/gemini-3-8-flash-price-january-2027-cover.png"
---

![Google AI Studio pricing page, Gemini 3.8 Flash standard pricing: $0.75 through December 31, 2026 and $1.50 starting January 1, 2027](../../../assets/images/blog/gemini-3-8-flash-price-january-2027-cover.png)

*Google AI Studio's Gemini 3.8 Flash pricing table, captured 28 December 2026: the introductory rates end on 31 December.*

If you call `gemini-3.8-flash` or `gemini-3.6-flash`, put a reminder on 31 December. Google's pricing page lists both Flash models at introductory rates through **31 December 2026** and at double those rates from **1 January 2027**. That is four days from now — here is exactly what changes, what it costs in real workloads, and what a relay like Poixe AI charges at today's snapshot.

## What doubles on January 1, 2027

Google's pricing page (checked 28 December 2026) shows the same dated rows under both **Gemini 3.8 Flash** and **Gemini 3.6 Flash**:

| Line (Standard, paid tier, per 1M tokens) | Through 31 Dec 2026 | From 1 Jan 2027 |
|---|---|---|
| Input | $0.75 | **$1.50** |
| Output (includes thinking tokens) | $3.75 | **$7.50** |
| Context cache read | $0.075 | **$0.15** |
| Context cache storage (per 1M tokens / hour) | $0.50 | **$1.00** |
| Free tier | Free of charge | Free of charge (unchanged) |

![Google AI Studio pricing page, Gemini 3.6 Flash: the same $0.75 to $1.50 and $3.75 to $7.50 increase starting January 1, 2027](../../../assets/images/blog/gemini-3-8-flash-price-january-2027-2.png)

*The Gemini 3.6 Flash section on the same page, captured 28 December 2026: identical dated rows, since 3.6 Flash is now listed as the previous-generation Flash.*

The Batch, Flex and Priority tabs show the same scheduled change (Google Cloud's pricing page lists introductory $0.75/$3.75 for 3.8 Flash, 3.7 Flash and 3.6 Flash through 31 December, then $1.50/$7.50). In other words, you cannot dodge the increase by moving to Batch or Flex — batch after 1 January costs what standard costs today.

## What Poixe AI charges right now (28 December snapshot)

Poixe AI bills every model at the official list price times **0.8**, tops up from **$5**, and exposes OpenAI-compatible endpoints at `https://api.poixe.com/v1` (Anthropic Messages at `https://api.poixe.com` without `/v1`). Its public price table (`https://backend.poixe.com/api/tool/price_v2`, queried 28 December 2026, 10:00 CST) currently shows:

| Model ID on Poixe | List (in / cache / out) | Poixe at 8 折 | If Poixe follows the Jan 1 list |
|---|---|---|---|
| `gemini-3.8-flash` | $0.75 / $0.075 / $3.75 | **$0.60 / $0.06 / $3.00** | $1.20 / $0.12 / $6.00 |
| `gemini-3.6-flash` | $1.50 / $0.15 / $7.50 | **$1.20 / $0.12 / $6.00** | already at the new level |
| `gemini-4-hydrogen` | $1.50 / $0.075 / $7.50 | **$1.20 / $0.06 / $6.00** | unchanged |
| `gemini-3.5-flash-lite` | $0.30 / $0.03 / $2.50 | **$0.24 / $0.024 / $2.00** | unchanged |

Per million tokens, USD. The `level_config` in that table is `0.8` for every Gemini entry, which is where the 8 折 column comes from.

Notice the asymmetric state: `gemini-3.6-flash` is already listed at the post-January figure ($1.50/$7.50 before discount), while `gemini-3.8-flash` still shows the expiring $0.75/$3.75. Poixe clearly updates its table model by model. Do not assume the 3.8 Flash entry flips the minute the clock passes midnight — and do not budget on the old number either.

## What it costs in real money

Two worked examples, using Google list prices:

| Workload (per month) | Today | From 1 Jan 2027 |
|---|---|---|
| 1M input + 200k output | $1.50 | **$3.00** |
| 10M input with 90% cache hits + 300k output | $2.55 | **$5.10** |

The doubling holds in both cases because cache reads and output also double. On Poixe at today's snapshot, the first workload costs **$1.20** on `gemini-3.8-flash`; if the 8 折 multiplier is applied to the new list price it becomes $2.40. The cache-heavy one is **$2.04** today, $4.08 after.

## Three ways to keep the bill flat

- **Gemini 4 Hydrogen instead of Flash.** Google lists Hydrogen at $1.50 in / $7.50 out — the same headline price as Flash after the increase — but its cache read is $0.075, half of Flash's new $0.15. On Poixe that is $1.20 / $0.06 / $6.00. One caveat: from **12 January 2027**, Google starts charging 1.25x the input rate for cache writes on all Gemini 4 models, with a default 5-minute TTL; for Gemini 4 there is no explicit cache storage line, only implicit caching.
- **Gemini 3.5 Flash-Lite for the simple 80%.** At $0.30 / $2.50 list ($0.24 / $2.00 on Poixe) it is a quarter of the price and unaffected by the 1 January change. Route classification, extraction and short summaries there, keep Flash for the hard calls.
- **Use Batch or Flex for anything that can wait an hour.** Those tiers stay at half of Standard, so a batch job submitted on 2 January costs roughly what the same job costs in Standard today.

## How to verify before you rewrite your config

Nothing about your code has to change — the model IDs stay `gemini-3.8-flash` and `gemini-3.6-flash`. Check what your gateway lists and charges:

```bash
curl -s https://api.poixe.com/v1/models | grep -o '"id":"gemini-3\.[678]-flash"'
```

On 28 December that endpoint returned 188 model IDs in total, with both Flash models present. A minimal call still works the same way:

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gemini-3.8-flash","messages":[{"role":"user","content":"ping"}],"max_tokens":16}'
```

If you are on Google's own API key or a Vertex deployment, the same doubling applies; if you are on a relay, ask the relay which list price it uses on 1 January. The one thing to avoid is hard-coding $0.75 per million input tokens in a budget sheet and discovering the problem on the January invoice.

## Sources

- [Gemini Developer API pricing (Google AI Studio)](https://aistudio.google.com/docs/pricing) — Gemini 3.8 Flash and 3.6 Flash sections with the dated rows, captured 28 December 2026
- [Gemini Enterprise Agent Platform pricing (Google Cloud)](https://cloud.google.com/gemini-enterprise-agent-platform/generative-ai/pricing) — introductory $0.75/$3.75 through 31 December 2026, $1.50/$7.50 from 1 January 2027 (3.8 Flash, 3.7 Flash, 3.6 Flash)
- [Gemini 4 caching and pricing changes](https://aistudio.google.com/docs/caching) — 1.25x cache writes from 12 January 2027, 5-minute default TTL
- [Poixe AI model list](https://api.poixe.com/v1/models) and price table `https://backend.poixe.com/api/tool/price_v2`, both queried 2026-12-28; [Poixe pricing](https://poixe.com/pricing), [free models](https://poixe.com/products/free)
