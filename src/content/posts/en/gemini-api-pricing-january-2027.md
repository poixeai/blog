---
title: "Gemini API pricing changes twice in January 2027: Gemini 3.8 Flash doubles on January 1, cache writes cost 1.25x from January 12"
pubDatetime: 2026-12-21T23:10:00Z
modDatetime: 2026-12-21T23:10:00Z
description: "Google reprices the Gemini API twice in three weeks. Gemini 3.8 Flash and 3.6 Flash go from $0.75/$3.75 to $1.50/$7.50 per million on January 1, 2027, and from January 12 cache writes on Gemini 4 models cost 1.25x the base input rate. Official numbers, a monthly bill before and after, the cache_control opt-out, and what Poixe AI charges at its 8.0 折 rate today."
tags: [gemini, gemini-3-8-flash, api-pricing, google, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/gemini-api-pricing-january-2027-cover.png"
---

![Gemini 3.8 Flash pricing on the Google AI Studio pricing page: $0.75/$3.75 through December 31, 2026, $1.50/$7.50 from January 1, 2027](../../../assets/images/blog/gemini-api-pricing-january-2027-cover.png)

*Google AI Studio docs, pricing page for `gemini-3.8-flash`, captured 2026-12-22. The introductory rate ends on December 31.*

If you searched for **Gemini API pricing in January 2027**, there are two dates to put on the calendar, and they hit different models. On **January 1, 2027** the introductory price on Gemini 3.8 Flash and Gemini 3.6 Flash ends and both double. On **January 12, 2027** cache writes on every Gemini 4 model start costing 1.25x the base input rate. Everything below comes from the pricing and caching pages on `aistudio.google.com` (captured 2026-12-22) and the Poixe AI price table from the same day.

## January 1: Gemini 3.8 Flash and 3.6 Flash double

Both Flash models are on promotional pricing that runs out at the end of this month. The paid-tier numbers per million tokens:

| Gemini 3.8 Flash | Through Dec 31, 2026 | From Jan 1, 2027 |
|---|---|---|
| Input | $0.75 | **$1.50** |
| Output (including thinking tokens) | $3.75 | **$7.50** |
| Context caching (read) | $0.075 | $0.15 |
| Cache storage, per 1M tokens/hour | $0.50 | $1.00 |
| Batch | $0.375 / $1.875 | $0.75 / $3.75 |

Gemini 3.6 Flash carries the identical schedule, so the cheaper of the two stops existing on January 1. What does **not** move: Gemini Helium stays at $1.50/$7.50 (which is where 3.8 Flash lands), Gemini 3.5 Flash-Lite stays at $0.30/$2.50, Gemini 4 Carbon at $4/$20 and Gemini 4 Neon at $3/$15. The free tier for the Flash models is still listed as free of charge.

Run a client that leans on 3.8 Flash for 500M input and 50M output tokens a month and the list bill goes from **$562.50 to $1,125.00**. A single 1M-input / 200K-output request moves from $1.50 to $3.00. Batch halves both numbers, so if the work is not interactive, queue it before the deadline or accept the Batch rate ($0.75/$3.75) afterwards.

## January 12: cache writes cost 1.25x on Gemini 4

The caching docs add a second change covering all Gemini 4 models (Carbon, Neon, Hydrogen, Helium). Caching stays on by default; what changes is that tokens written to the cache are billed at 1.25x your service tier's base input rate, and a written prefix is guaranteed to stay eligible for the 95% read discount for a minimum TTL of 5 minutes. Cached reads stay at 0.05x, Gemini 3 and older models are untouched, and the Batch API stays on free implicit caching — for now.

| Gemini 4 model | Base input | Cache read (0.05x) | Cache write today | Cache write from Jan 12 (1.25x) |
|---|---|---|---|---|
| `gemini-4-carbon` | $4.00 | $0.20 | $0 | **$5.00** |
| `gemini-4-neon` | $3.00 | $0.15 | $0 | **$3.75** |
| `gemini-4-hydrogen` / `gemini-helium` | $1.50 | $0.075 | $0 | **$1.88** |

The docs are explicit about who loses: chats, coding assistants and agent loops that reuse a prefix keep getting the 95% discount as the cache refreshes, while single-turn or unique-prompt traffic pays 1.25x on cacheable input unless cache writes are turned off.

![Gemini 4 caching and pricing changes, January 12, 2027, from the Google AI Studio caching docs](../../../assets/images/blog/gemini-api-pricing-january-2027-2.png)

*The "Upcoming Gemini 4 caching and pricing changes" section of the caching docs, captured 2026-12-22.*

### How to opt out per request

You can add `cache_control` ahead of time; it takes effect when paid writes begin. On the Interactions API the field is input-only and is **not** inherited across `previous_interaction_id` turns, so pass it on every turn:

```python
from google import genai

client = genai.Client()

# Disable new cache writes for this turn.
interaction = client.interactions.create(
    model="gemini-4-neon",
    input="Summarize this unique document: ...",
    cache_control={"mode": "off"},
)

print(interaction.output_text)
```

Opting out disables new writes for that turn but still lets the request read prefixes already in the cache.

## What Poixe AI charges today (8.0 折)

Poixe lists 186 models as of 2026-12-22, bills the official price at 80% (20% off) and takes top-ups from $5. Snapshot from the price table that day, per million input / output tokens:

| Model ID | Poixe now | Poixe if list x 0.8 holds after Jan 1 |
|---|---|---|
| `gemini-3.8-flash` | $0.60 / $3.00 | $1.20 / $6.00 |
| `gemini-3.6-flash` | $1.20 / $6.00 | unchanged |
| `gemini-helium` | $1.20 / $6.00 | unchanged |
| `gemini-4-neon` | $2.40 / $12.00 | unchanged |
| `gemini-4-carbon` | $3.20 / $16.00 | unchanged |
| `gemini-3.5-flash-lite` | $0.24 / $2.00 | unchanged |

Two caveats so you are not surprised. First, the gateway has not published how the January 12 cache-write rate will be billed on its side; the price table only has input, cache (read) and output columns, with no separate write column. Second, `gemini-3.6-flash` is already charged at $1.50/$7.50 list ($1.20/$6.00) on 2026-12-22 even though Google's page still shows the $0.75/$3.75 promotion through December 31 — if you are running 3.6 Flash this week, check the invoice line rather than assume the promo applies.

## The awkward part: after January 1, Helium costs the same as 3.8 Flash

At $1.50 in and $7.50 out, Gemini 3.8 Flash will be priced exactly like **Gemini Helium**, the model Google shipped on December 18 with a 1M-token context window and five thinking levels — the one that Artificial Analysis scored level with Claude Opus 5.5 at roughly a third of the cost per task. On January 12 the cache-write change lands on both. Nothing in the pricing table says 3.8 Flash is cheaper to run than Helium once the promo ends, so if you are picking a default for 2027, benchmark both on your own prompts before assuming the "Flash" name means lower cost.

If you just need the cheapest Gemini workhorse, `gemini-3.5-flash-lite` is not part of either change: $0.30/$2.50 list, $0.24/$2.00 through Poixe.

## Before December 31

- Drain non-urgent backlogs on 3.8 Flash or 3.6 Flash while the promotional rate holds.
- Move batch jobs to the Batch API (half price) instead of paying full list after January 1.
- Test `gemini-helium` at $1.50/$7.50 as the replacement default — same price, newer model.
- For Gemini 4 single-shot prompts, add `cache_control: {"mode": "off"}` before January 12.
- Re-read your bill on January 2; if a gateway bills 3.6 Flash above the list promo, you know why.

## Sources

- Google AI Studio, Gemini Developer API pricing (captured 2026-12-22): https://aistudio.google.com/docs/pricing
- Google AI Studio, Gemini 3.8 Flash pricing: https://aistudio.google.com/docs/pricing#gemini-3.8-flash
- Google AI Studio, Gemini 3.6 Flash pricing: https://aistudio.google.com/docs/pricing#gemini-3.6-flash
- Google AI Studio, Context caching — Upcoming Gemini 4 caching and pricing changes: https://aistudio.google.com/docs/caching#gemini-4-caching-pricing-changes
- Poixe AI model list (186 models, 2026-12-22): https://api.poixe.com/v1/models
- Poixe AI price table (2026-12-22) and pricing page: https://backend.poixe.com/api/tool/price_v2 · https://poixe.com/pricing
