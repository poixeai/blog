---
title: "gpt-4o and gpt-4.1 shut down January 14, 2027: what 46 legacy model IDs still cost on the relay, and why 34 of them now return 503 (December 2026)"
pubDatetime: 2026-12-27T01:20:00Z
modDatetime: 2026-12-27T01:20:00Z
description: "OpenAI's deprecation page puts gpt-4o, gpt-4o-mini, gpt-4.1 and gpt-4.1-mini on a January 14, 2027 shutdown date, while gpt-3.5-turbo and gpt-4-0613 were already retired. Poixe's /v1/models still lists the old snapshots: 46 legacy IDs tested, 12 answered, 34 got 503 — and gpt-4-0613 costs 40x the input price of gpt-5.4-mini at 8折."
tags: [api-gateway, openai, pricing, model-deprecation]
draft: false
ogImage: "../../../assets/images/blog/gpt-4o-shutdown-legacy-model-prices-cover.png"
---

![OpenAI API deprecations page: Upcoming deprecations table with Jan 14, 2027 rows](../../../assets/images/blog/gpt-4o-shutdown-legacy-model-prices-cover.png)

*Screenshot: developers.openai.com deprecations page, "Upcoming deprecations", 2026-12-27 — gpt-4o, gpt-4o-mini, gpt-4.1 and gpt-4.1-mini all list **Jan 14, 2027**, replacement `gpt-6-luna`.*

OpenAI's deprecations page has an awkward row for anyone still hard-coding old model names: **gpt-4o, gpt-4o-2024-08-06, gpt-4o-2024-11-20, gpt-4o-mini, gpt-4o-mini-2024-07-18, gpt-4.1 and gpt-4.1-mini all shut down on January 14, 2027**. That is 18 days from today. The page's older rows are blunter still — gpt-3.5-turbo and gpt-4 already have shutdown dates in 2026.

The relay's `/v1/models` endpoint doesn't drop them. So on **December 27, 2026 (09:13–09:20 CST)** I pulled the model list and the price feed, picked out 46 legacy IDs, and sent each one a single request: `"Reply with the single word OK."`, `max_tokens: 64` (or `max_completion_tokens` where the gateway demands it).

## 12 of 46 still answer, 34 return 503

| Result | IDs | Which models |
| :--- | ---: | :--- |
| **200 OK** | 12 | gpt-4o-2024-08-06, gpt-4o-2024-11-20, gpt-4o-mini-2024-07-18, gpt-4.1-nano, qwen-max, gemini-2.5-flash-lite, gemini-2.5-flash, gemini-2.5-pro, gemini-3.1-flash-lite, gemini-3.5-flash-lite, o3-mini, gpt-5-mini |
| **503** "currently under heavy load" | 34 | gpt-3.5-turbo (all three snapshots), gpt-4 / gpt-4-0613, gpt-4-turbo, gpt-4-0125-preview, gpt-4-1106-preview, gpt-4o-2024-05-13, o1, o1-mini, o1-2024-12-17, o4-mini, o3, qwen3-0.6b / 1.7b / 4b / 8b / 14b / 32b, qwen-turbo, grok-3 / grok-3-mini / grok-3-mini-fast, doubao-1.5 lite / pro, kimi-k2.5, kimi-k2.6, claude-haiku-4-5-20251001, claude-sonnet-4-0, claude-opus-4-1-20250805 |

Two caveats on that table. First, `o3-mini` and `gpt-5-mini` only returned 200 after switching `max_tokens` → `max_completion_tokens`; with `max_tokens` they give `400 Unsupported parameter`. Second, the split does **not** map one-to-one onto OpenAI's shutdown dates: gpt-5-mini and o3-mini answer even though OpenAI lists them as retired, and claude-sonnet-4-0 sits in the 503 group for unrelated reasons. Treat this as a point-in-time reading (retried twice, 09:13 and 09:20 CST, same result), not a guarantee either way.

The current aliases are a different story — `gpt-4o`, `gpt-4.1`, `gpt-4.1-mini` and `gpt-4o-mini` all returned 200 in the same window, 18 days before their shutdown date.

## What the old IDs cost at the relay's 0.8× rate

Prices below are per 1M tokens, list rate × the 0.8 default discount (Poixe charges 80% of list; top-up starts at $5).

| Model | List in / out | At 8折 in / out | Status |
| :--- | ---: | ---: | :--- |
| `gpt-4-0613` | $30 / $60 | **$24 / $48** | retired Oct 23, 2026 |
| `gpt-4-turbo-2024-04-09` | $10 / $30 | $8 / $24 | retired Oct 23, 2026 |
| `gpt-4o-2024-05-13` | $5 / $15 | $4 / $12 | 503 today |
| `gpt-4o-2024-08-06` | $2.50 / $10 | $2 / $8 | shuts Jan 14, 2027 |
| `gpt-4o-mini-2024-07-18` | $0.15 / $0.60 | $0.12 / $0.48 | shuts Jan 14, 2027 |
| `gpt-3.5-turbo-0125` | $0.50 / $1.50 | $0.40 / $1.20 | retired Oct 23, 2026 |
| `o1` | $15 / $60 | $12 / $48 | retired Oct 23, 2026 |
| `o3-mini` | $1.10 / $4.40 | $0.88 / $3.52 | 200 OK today |
| `claude-haiku-4-5-20251001` | $1 / $5 | $0.80 / $4.00 | 503 today |
| `gemini-2.5-flash-lite` | $0.10 / $0.40 | $0.08 / $0.32 | 200 OK today |
| `qwen3-8b` | $0.08 / $0.27 | $0.064 / $0.216 | 503 today |
| **`gpt-5.4-mini`** | $0.75 / $4.50 | **$0.60 / $3.60** | current |
| **`gemini-3.8-flash`** | $0.75 / $3.75 | $0.60 / $3.00 | current |
| **`deepseek-v4-flash`** | $0.30 / $1.19 | $0.239 / $0.955 | current |
| **`qwen-plus`** | $0.11 / $0.27 | $0.088 / $0.216 | current |
| **`gpt-6.3-astra`** | $8 / $40 | $6.40 / $32 | current |

Put those side by side and the "old model is cheap because it's old" instinct breaks:

- `gpt-4-0613` at $24 input / $48 output is **40× the input price** of gpt-5.4-mini and **13.3× its output price**. It even costs 3.75× more per input token than today's top-end gpt-6.3-astra.
- `gpt-3.5-turbo-0125` at $1.20 output is **5.6× qwen-plus** ($0.216).
- `o1` at $48 output is **4.3× gpt-5.2** ($11.20).
- The legacy models that *are* cheap are the small ones: gemini-2.5-flash-lite ($0.08 / $0.32), qwen3-8b, doubao-1-5-lite ($0.032 / $0.064), gpt-4o-mini. And current small models beat most of them anyway — deepseek-v4-flash costs $0.239 / $0.955 for a 2026-class model.

## Aliases, snapshots, and what to pin

An alias (`gpt-4o`) follows whatever OpenAI currently serves; a snapshot (`gpt-4o-2024-08-06`) is the thing with a shutdown date. On a relay both are strings in `/v1/models`, and the list keeps the old strings long after the upstream stops taking them — which is what the 34 503s look like in practice.

If the only reason you're looking at a 2024 model is price, the numbers above say the modern small models are cheaper and available. If you're pinning a snapshot for reproducibility, check the deprecation table first: gpt-4o/4.1 family gets 18 more days, and the replacement OpenAI names is gpt-6-luna. Anything that matters beyond 2027-01-14 should be moved before then, and re-tested after — a relay can route an ID for a while after the vendor shuts it down, or stop routing it without notice.

## Sources

- OpenAI API deprecations (shutdown dates, replacements): https://developers.openai.com/api/docs/deprecations
- Poixe model list: https://api.poixe.com/v1/models (188 IDs, fetched 2026-12-27 09:05 CST)
- Poixe price feed: https://backend.poixe.com/api/tool/price_v2 (fetched 2026-12-27 09:07 CST; `price_config` × `level_config` 0.8)
- Poixe pricing and top-up: https://poixe.com/pricing — 80% of list, top-up from $5
- Live test: 46 legacy IDs + 6 current aliases, one `POST /v1/chat/completions` each, 2026-12-27 09:13–09:35 CST
