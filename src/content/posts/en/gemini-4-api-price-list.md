---
title: "Gemini 4 API price: what Carbon, Neon, Hydrogen and Helium cost per million tokens (December 2026)"
pubDatetime: 2026-12-29T15:20:00Z
modDatetime: 2026-12-29T15:20:00Z
description: "Gemini 4 API pricing checked on December 29, 2026: gemini-4-carbon $4/$20, gemini-4-neon $3/$15, gemini-4-hydrogen and gemini-helium $1.50/$7.50 list — $3.20/$16, $2.40/$12 and $1.20/$6 on Poixe AI at 8.0折. Plus the January 1 Flash doubling, the January 12 cache-write change and the tokens Google bills as output."
tags: [gemini, google, api-pricing, llm-api]
draft: false
ogImage: "../../../assets/images/blog/gemini-4-api-price-list-cover.png"
---

![Poixe pricing page filtered to the three gemini-4 model IDs, showing list and discounted prices](../../../assets/images/blog/gemini-4-api-price-list-cover.png)

*Poixe's pricing page filtered to `gemini-4`: list price struck through, 8.0折 price next to it. Screenshot by the author, 2026-12-29.*

"Gemini 4" is not one model and there is no `gemini-4-pro`. Google shipped the generation under element names — Carbon, Neon, Helium, Hydrogen — and only three of them carry the `gemini-4-` prefix in the API. If you searched for a Gemini 4 price list, this is it: every Gemini 4 ID that Poixe AI lists as of **December 29, 2026**, its official rate, its Poixe rate, and the three billing rules that change the effective price.

## The price table

Official prices are Google's published paid-tier rates per 1M tokens, read from the [Gemini Developer API pricing page](https://ai.google.dev/gemini-api/docs/pricing) on December 29, 2026. Poixe prices are the same list price at the platform's 8.0折 (20% off) discount, confirmed against Poixe's price feed (`price_v2`) the same day.

| Model ID | Google in / out | Google cached in | Poixe in / out | Poixe cached in |
| :--- | ---: | ---: | ---: | ---: |
| `gemini-4-carbon` | $4.00 / $20.00 | $0.20 | $3.20 / $16.00 | $0.16 |
| `gemini-4-neon` | $3.00 / $15.00 | $0.15 | $2.40 / $12.00 | $0.12 |
| `gemini-4-hydrogen` | $1.50 / $7.50 | $0.075 | $1.20 / $6.00 | $0.06 |
| `gemini-helium` | $1.50 / $7.50 | $0.075 | $1.20 / $6.00 | $0.06 |
| `gemini-3.8-flash` | $0.75 / $3.75 (through Dec 31) | $0.075 | $0.60 / $3.00 | $0.06 |
| `gemini-3.7-flash` | $0.75 / $3.75 | $0.075 | $0.60 / $3.00 | $0.06 |
| `gemini-3.6-flash` | $0.75 / $3.75 (through Dec 31) | $0.075 | $1.20 / $6.00 | $0.12 |

Two details in that table are easy to miss. `gemini-helium` has **no `4-` prefix** even though it sits with the Gemini 4 family in Google's docs, so copy the ID rather than guessing it. And Poixe's list price for `gemini-3.6-flash` is already the post-promotion $1.50/$7.50 while Google still shows $0.75/$3.75 through December 31 — until January 1, calling `3.6-flash` directly at Google is half of Poixe's rate.

## What each model is actually for

![Google's pricing page for Gemini Carbon: $4.00 input, $20.00 output, implicit caching only, no free tier](../../../assets/images/blog/gemini-4-api-price-list-2.png)

*Google's own Gemini Carbon entry, the source of the $4/$20 column. Screenshot by the author, 2026-12-29.*

| Model | Google's own description | Free tier on Google? |
| :--- | :--- | :--- |
| Gemini Carbon | Most capable reasoning model: complex software engineering, deep math and science, autonomous multi-step agents, long decode up to 1M tokens | No |
| Gemini Neon | Frontier intelligence with fast end-to-end completion: software engineering, knowledge work, science; unified 1M context | No |
| Gemini Helium | High-volume workloads, parallel subagents, complex everyday tasks; five thinking levels, automatic video processing | Yes (free of charge) |
| Gemini Hydrogen | Everyday coding and agentic workflows; unified 1M context, long decode up to 1M tokens | Yes (free of charge) |

The retired name in this family is Argon: it was deprecated in favour of Carbon ([what happened to Gemini 4 Argon](/blog/posts/en/gemini-4-argon-deprecated-carbon/)). If a tutorial tells you to set `gemini-4-pro`, it is wrong — the frontier pair is Carbon and Neon.

## Worked monthly bill

One workload, four models: 30M input tokens a month with 10% cache hits (27M fresh + 3M cached) and 8M output tokens. Real amounts, not per-token comparisons:

| Model | List price | Poixe price (8.0折) |
| :--- | ---: | ---: |
| `gemini-4-carbon` | $280.00 | $214.88 |
| `gemini-4-neon` | $210.00 | $161.16 |
| `gemini-4-hydrogen` / `gemini-helium` | $105.00 | $80.58 |
| `gemini-3.7-flash` / `gemini-3.8-flash` | $52.50 | $40.38 |
| `gemini-3.8-flash` from January 1 | $105.00 | $80.76 |
| `gemini-3.6-flash` on Poixe today | $105.00 | $80.76 |

## Three billing traps

**1. Thinking tokens are output tokens.** Google's pricing page states that every token the model processes is billed, including thinking tokens, and — when grounding is on — the internal tool system instructions and function declarations. A Carbon request that "only returns 300 words" can still bill thousands of output tokens. Carbon and Neon also refuse the free tier entirely.

**2. Caching is implicit only, and the price changes on January 12, 2027.** Carbon, Neon, Helium and Hydrogen support implicit caching only; explicit caching is not supported (the table column literally says so). The page carries a warning: starting January 12, 2027, cache writes on all Gemini 4 models cost **1.25× the base input rate**, with a default minimum 5-minute TTL for the 95% read discount (0.05×), and you can opt out ahead of time. Prompt-cache hit behaviour on Gemini through a relay was covered in [Gemini prompt caching on Poixe](/blog/posts/en/gemini-prompt-caching-poixe/).

**3. Flash doubles on January 1, 2027.** `gemini-3.8-flash` and `gemini-3.6-flash` go from $0.75/$3.75 to **$1.50/$7.50** per million tokens on January 1, cache from $0.075 to $0.15, and cache storage from $0.50 to $1.00 per million tokens per hour. For a workload like the one above, that is exactly 2× ($40.38 → $80.76 on Poixe). If your January roadmap assumes today's Flash price, rebudget it now.

Independent of price: Google Search grounding gives 5,000 free search requests a month shared across Gemini 3 and newer models, then $14 per 1,000 requests, and it is not available on the free tier for Carbon, Neon or 3.8 Flash.

## Calling these IDs on Poixe

Poixe lists 188 model IDs as of December 29, 2026, and `gemini-4-carbon`, `gemini-4-neon`, `gemini-4-hydrogen` and `gemini-helium` are among them. OpenAI-compatible endpoint:

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gemini-4-neon","messages":[{"role":"user","content":"Reply with OK"}]}'
```

Gemini's own protocol also works on the same key — `POST https://api.poixe.com/v1beta/models/gemini-4-neon:generateContent` with an `x-goog-api-key` header. Top-ups start at $5, and the 20% discount applies before the deduction, which is the order described in [Poixe's pricing docs](https://docs.poixe.com/en/docs/models-pricing/pricing). For the protocol-level details, see [Poixe base URL guide](/blog/posts/en/poixe-base-url-guide/).

The honest caveat: on Google's own API, Helium and Hydrogen are **free of charge on the free tier** (in exchange for Google using that content to improve its products), and paid tiers start without a minimum top-up. Poixe's advantage here is the 20% discount on the paid models, one key across 188 models and access without a Google Cloud billing profile — not cheaper Helium than zero.

## Sources

- [Gemini Developer API pricing](https://ai.google.dev/gemini-api/docs/pricing), read 2026-12-29 (Carbon, Neon, Helium, Hydrogen, 3.8 Flash and 3.6 Flash rows; the January 12 cache-write warning)
- [Poixe AI pricing page](https://poixe.com/pricing) and `https://backend.poixe.com/api/tool/price_v2`, 2026-12-29
- `https://api.poixe.com/v1/models` — 188 IDs, 2026-12-29
- [Poixe docs: how billing works](https://docs.poixe.com/en/docs/models-pricing/pricing)
- [Poixe docs: Google Gemini Content protocol](https://docs.poixe.com/en/api-reference/text-api/google-gemini-content/overview)
