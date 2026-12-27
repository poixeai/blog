---
title: "Gemini prompt caching through an API relay: 4,096-token floor, 95% off, and a cached_tokens field that only sometimes appears (December 2026)"
pubDatetime: 2026-12-27T08:45:00Z
modDatetime: 2026-12-27T08:45:00Z
description: "Gemini caches implicitly, has a 4,096-token minimum, and discounts cached input 95% on Gemini 4. We sent the same prefix to four Gemini models on Poixe, below and above the floor, on both endpoints: below it nothing is cached at all, above it hits show up as usage.prompt_tokens_details.cached_tokens or cachedContentTokenCount and cover about 59% of the prefix. Prices, cost math and the January 12, 2027 cache-write surcharge included."
tags: [gemini, prompt-caching, api-gateway, pricing]
draft: false
ogImage: "../../../assets/images/blog/gemini-prompt-caching-poixe-cover.png"
---

![Google AI Studio documentation, Context caching page: implicit caching, 95% less on Gemini 4 models](../../../assets/images/blog/gemini-prompt-caching-poixe-cover.png)

*Google's Context caching page (aistudio.google.com/docs/caching, captured 2026-12-27): implicit caching discounts cached input 95% on Gemini 4 and 90% on Gemini 3, but only above a 4,096-token floor — and from January 12, 2027 cache writes cost 1.25× the base input rate.*

Prompt caching tests on GPT and Claude are easy to write because those providers cache almost any repeated prefix. Gemini is different in three ways that break the usual assumptions: caching is **implicit only** on Gemini 4, it has a **4,096-token minimum**, and the hit is reported under a different field name depending on which endpoint you call. So I ran the same prefix through four Gemini models on Poixe, below and above the floor, on both the OpenAI-compatible endpoint and the native `generateContent` endpoint.

## How the test was run

- **When:** 27 December 2026, 16:05–16:40 CST, one Poixe key, `https://api.poixe.com/v1/chat/completions` and `https://api.poixe.com/v1beta/models/<id>:generateContent` (with `x-goog-api-key`).
- **Below the floor:** one 44-word paragraph repeated until the system block was 1,552 words — 1,673 to 1,710 prompt tokens depending on the model.
- **Above the floor:** the same paragraph repeated further, 4,656 words — 5,000 to 5,038 prompt tokens.
- **Calls:** three per model per endpoint, 4 seconds apart, identical `system` block, the user message "Reply with the single word OK.", `max_tokens: 16`.
- **Models:** `gemini-4-neon`, `gemini-4-hydrogen`, `gemini-helium`, `gemini-3.8-flash`.

## Below 4,096 tokens: nothing is cached, and nothing says so

| Model | Prompt tokens | Cached reported | Successful calls (latency) |
| :--- | ---: | :--- | :--- |
| `gemini-3.8-flash` | 1,673 | none | 3/3 Chat Completions: 4.8 s, 2.9 s, 4.2 s |
| `gemini-4-neon` | 1,710 | none | 3/3: 2.3 s, 2.7 s, 3.2 s |
| `gemini-4-hydrogen` | 1,710 | none | 1/3: 50.8 s (two 55 s timeouts) |
| `gemini-helium` | 1,710 | none | 1/3: 17.1 s (two 55 s timeouts) |

There is no error and no flag for "below the floor" — the `usage` object simply comes back without `prompt_tokens_details` in the OpenAI-format JSON, and the native JSON comes back without `cachedContentTokenCount`. In 24 calls at ~1,700 tokens across the two endpoints, no call reported a cached token. That matches Google's documented rule (4,096 minimum for Gemini 4 Neon/Carbon/Helium/Hydrogen and for Gemini 3.8 / 3.6 Flash), so it is not a relay bug — but it does mean a 2,000-token system prompt repeated 200 times a day earns exactly zero of the advertised 95%.

## Above 4,096 tokens: hits appear, and cover about 59% of the prefix

Prices here are list price per million tokens; Poixe's 8-折 discount (×0.8) applies to every component on the invoice. Cached input is 0.05× on Gemini 4 and 0.10× on Gemini 3.8 Flash, which is exactly what the gateway's price table holds: `gemini-4-neon` $3.00 / $0.15 cached, `gemini-helium` and `gemini-4-hydrogen` $1.50 / $0.075, `gemini-3.8-flash` $0.75 / $0.075.

| Model / endpoint | Call 1 | Call 2 | Call 3 |
| :--- | :--- | :--- | :--- |
| `gemini-4-neon`, Chat Completions | 60 s timeout | 5,038 prompt, no hit | 5,038 prompt, **2,969 cached** |
| `gemini-3.8-flash`, Chat Completions | 60 s timeout | 5,001 prompt, no hit | 5,001 prompt, no hit |
| `gemini-helium`, Chat Completions | 5,038 prompt, no hit | no hit | no hit |
| `gemini-4-neon`, native | 5,038 prompt, no hit | no hit | no hit |
| `gemini-3.8-flash`, native | 5,000 prompt, **2,960 cached** | **2,965 cached** | **2,965 cached** |

Two things stand out. First, the field names: the OpenAI-format response puts the hit in `usage.prompt_tokens_details.cached_tokens`, the native response puts it in `usageMetadata.cachedContentTokenCount` (plus a `cacheTokensDetails` array) — if your client reads only one, you will believe caching never happens. Second, the hit is not 100% of the prefix: 2,960–2,969 tokens out of 5,000–5,038, about 59%, in both models that reported anything. Google's docs call implicit caching opportunistic — entries are evicted by capacity and request routing and the API never promises a full-prefix hit — so a repeated-text prefix earns roughly 60% here, not all of it.

![Poixe Docs, 提示词缓存（缓存亲和性路由）: cache is bound to a channel and cannot be shared across channels](../../../assets/images/blog/gemini-prompt-caching-poixe-2.png)

*Poixe's cache-affinity page: a binding pins user + model → channel for 5 minutes, at most 100 requests, and is released on any channel error (docs.poixe.com, 2026-12-27).*

Hits were also inconsistent between endpoints on the same prefix: `gemini-3.8-flash` reported nothing in two Chat Completions calls, then the native endpoint hit all three times; `gemini-4-neon` did the reverse. Poixe's [cache-affinity doc](https://docs.poixe.com/cn/api-reference/introduction/prompt-caching) explains why: caches live on one upstream account, and the affinity binding (5-minute TTL, 100 requests, dropped on any channel error) is best-effort routing, not a guarantee. Mixing endpoints during a test is enough to land on a different channel.

## What it saves, on real numbers

Twenty calls with the same 5,038-token prefix on `gemini-4-neon`, 16 output tokens each, one hit per call after the first:

| | Input only, list | With 8-折 | Saving |
| :--- | ---: | ---: | ---: |
| No caching | $0.302 | $0.242 | — |
| 2,969 tokens cached per call | $0.142 | $0.113 | −53% |

The same arithmetic on `gemini-helium` ($1.50/M in, $0.075/M cached): $0.0075 per uncached call against $0.0033 cached, also −56%. The reason the saving is ~53% rather than 95% is the partial hit: only 59% of the prefix gets the cached rate, the rest is billed as fresh input.

## The dates and the catches

- **January 12, 2027:** on all Gemini 4 models, cache **writes** will cost 1.25× the base input rate, in exchange for a default 5-minute TTL on the 95% read discount. Google says you can opt out of cache writes in advance — if you opt out, there is no discount to read.
- **Below the floor means zero.** 4,096 tokens is not a soft guideline; our 1,700-token prefix got no hit in either direction. If your system prompt is short, caching it is not a cost lever at all.
- **Gemini 4 models support implicit caching only** — the explicit `cachedContent` objects used on older Gemini models are not available, so there is no way to pin a cache or extend its life from the client.
- **TTL is best effort:** up to 24 hours in RAM, and Gemini 4 models may spill evicted prefixes to encrypted SSD storage for up to 12 hours. Sending requests far apart is the reliable way to lose the hit.
- **You cannot see it from billing granularity.** The field in the response is the only per-request confirmation; read and log it.

## Practical checklist

1. Put the stable block — system instructions, reference documents, tool schemas — first, and keep the total above 4,096 tokens before expecting any discount.
2. Read `prompt_tokens_details.cached_tokens` (Chat Completions) and `cachedContentTokenCount` (native); log the ratio, expect roughly 60% on a repeated text prefix.
3. Stay on one endpoint and one model per workload; the affinity binding is 5 minutes and 100 requests.
4. Re-check cost after January 12, 2027, when writes on Gemini 4 carry a 1.25× surcharge.

## Sources

- Google AI Studio, [Context caching](https://aistudio.google.com/docs/caching) (implicit caching, 4,096-token minimum, 95% / 90% discounts, January 12 2027 cache-write change) — read 2026-12-27.
- Poixe Docs, [Cache hit differences](https://docs.poixe.com/cn/api-reference/introduction/differences/cache) and [Prompt caching (cache affinity routing)](https://docs.poixe.com/cn/api-reference/introduction/prompt-caching).
- Poixe pricing data: `https://backend.poixe.com/api/tool/price_v2` (list price and cached price per model, `level_config` 0.8), fetched 2026-12-27.
- Test data: 39 requests to `api.poixe.com` on 2026-12-27 16:05–16:40 CST; token counts and cache fields as returned in each response.
