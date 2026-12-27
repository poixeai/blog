---
title: "Gemini 4 Neon 2 release date: a leaked quota ID, no announcement, and a 400 on every endpoint (2026)"
pubDatetime: 2026-12-27T23:20:00Z
modDatetime: 2026-12-27T23:20:00Z
description: "gemini-4-neon-2-qcd showed up in Vertex AI quotas on December 18 and was reported on December 23. Google hasn't announced Neon 2, the AI Studio models and pricing pages list only gemini-4-neon, and Poixe returns 400 unknown for gemini-4-neon-2 on both endpoints. What the naming pattern hints at, and what to run today at 8.0 折."
tags: [gemini, api-release, api-pricing, google]
draft: false
ogImage: "../../../assets/images/blog/gemini-4-neon-2-release-date-cover.png"
---

![Google AI Studio's Models page on 2026-12-28: the Gemini 4 row shows three cards — Gemini Carbon (gemini-4-carbon), Gemini Neon (gemini-4-neon) and Gemini Helium (gemini-helium). No Neon 2](../../../assets/images/blog/gemini-4-neon-2-release-date-cover.png)

*Google AI Studio's Models page, captured 2026-12-28. Three Gemini 4 cards, no Neon 2.*

"Gemini 4 Neon 2 release date" started showing up in Google's autocomplete this week, and the reason is a single string: `gemini-4-neon-2-qcd`, spotted in a Vertex AI quota list on **December 18, 2026** and reported on **December 23** by the account that logs model-catalog changes. There is no model card, no price, no benchmark, and no Google blog post behind it. Here is what can actually be verified, what we got back from the API this morning, and what to run instead.

## Claim by claim

| Claim | Status on 2026-12-28 |
|---|---|
| `gemini-4-neon-2-qcd` appears in a Vertex AI quota list | Reported by third parties (Dec 18 sighting, Dec 23 write-up). Not confirmed by Google |
| Google has announced Gemini 4 Neon 2 | No. Nothing on the Gemini API changelog, the Models page, or the pricing page |
| A release date | None published. Holiday timing came from posts, not Google |
| A price or context window | None published |
| "Neon 2 Early Access" in the Gemini app | One circulating screenshot of unknown origin |
| `gemini-4-neon-2` answers an API call | **No** — 400 unknown model, tested below |

A quota row is an administrative entry: it can mean capacity for a pending launch, a limited preview, or an internal label that gets renamed. It is not a model you can call.

## What Google's own pages list today

On December 28, Google AI Studio's Models page shows three Gemini 4 cards — **Gemini Carbon** (`gemini-4-carbon`), **Gemini Neon** (`gemini-4-neon`), and **Gemini Helium** (`gemini-helium`). Its full Gemini 4 table adds Hydrogen (`gemini-4-hydrogen`), Argon (`gemini-4-argon`, marked Deprecated), Live (`gemini-4-live`) and Live Translate (`gemini-4-live-translate`). The pricing page lists Carbon, Neon, Helium and Hydrogen. No Neon 2 anywhere.

The naming pattern is the other tell. Gemini 4 models are named after elements with no version digits, and Helium's code drops the "4" entirely (`gemini-helium`, not `gemini-4-helium`). A `-2` in front of `-qcd` would break that pattern — which points more toward a retrained checkpoint or internal revision of Neon than a new tier.

## Live test on a relay: 200, 503, timeout, 400

We sent `gemini-4-neon-2` to api.poixe.com on 2026-12-28 at 07:04–07:06 CST:

| Model string | Endpoint | Result |
|---|---|---|
| `gemini-4-neon-2` | `POST /v1/chat/completions` | **400** "The model you requested is unknown" |
| `gemini-4-neon-2-qcd` | `POST /v1/chat/completions` | **400** unknown |
| `gemini-4-neon-2` | `POST /v1beta/models/…:generateContent` | **400** unknown |
| `gemini-4-neon` | both endpoints | **200** |
| `gemini-4-carbon` | chat completions | **200** |
| `gemini-4-hydrogen` | chat completions | **503** model_overloaded |
| `gemini-helium` | chat completions | no response inside 70s |

`GET /v1/models` returned **188 ids**, and the only Neon-family id in the list is `gemini-4-neon`. The relay is not hiding Neon 2 behind a new name; the model is simply not available from Google yet, so a relay cannot serve it.

## What to run today, and what it bills

Official list price vs Poixe at the standard 8.0 折 (checked 2026-12-28):

| Model | Official in / out | Official cache read | Poixe 8.0 折 |
|---|---|---|---|
| `gemini-4-carbon` | $4.00 / $20.00 | $0.20 | **$3.20 / $16.00** (cache $0.16) |
| `gemini-4-neon` | $3.00 / $15.00 | $0.15 | **$2.40 / $12.00** (cache $0.12) |
| `gemini-helium` | $1.50 / $7.50 | $0.075 | **$1.20 / $6.00** (cache $0.06) |
| `gemini-4-hydrogen` | $1.50 / $7.50 | $0.075 | **$1.20 / $6.00** (cache $0.06) |

Two pricing facts that matter more than the missing model: **Helium and Hydrogen are free of charge on Google's free tier**, while Carbon and Neon are not available there at all; and all four use implicit caching only — there is no explicit cache you can create. From **January 12, 2027**, cache writes on Gemini 4 models cost 1.25x the base input rate, with a default five-minute TTL for the 95% read discount (opt-out available).

A 50K-token prompt with a 2K-token answer costs, at 8.0 折: Carbon **$0.192**, Neon **$0.144**, Helium or Hydrogen **$0.072**. Since Helium is a current Gemini 4 card with a 1M-token context window and a configurable thinking-level control, it is the cheaper thing to point at while you wait — not the leaked id.

## If you want to be ready on day one

1. **Don't hardcode an unannounced id.** Put the model name in config and keep a fallback, the way you would for any preview.
2. **Watch three pages, not the timeline:** the [Gemini API changelog](https://aistudio.google.com/docs/changelog), the [Models page](https://aistudio.google.com/docs/models), and the [pricing page](https://aistudio.google.com/docs/pricing). A launch shows up there before it shows up in press.
3. **Don't trust benchmark charts for Neon 2.** Unreleased models have no published scores; behind the rumour there is a quota line, not a model card, a price or an evaluation table.
4. **Budget for the January 12 caching change** now, since it applies to whatever Gemini 4 model you pick next — including Neon 2 if it lands after that date.
5. **Note that Argon is already deprecated.** If you are still on `gemini-4-argon`, the move is to Carbon, not to a rumoured successor.

## Sources

- Google AI Studio, Models page — Gemini 4 cards (Carbon, Neon, Helium), full table incl. Hydrogen, Argon (Deprecated), Live, Live Translate (read 2026-12-28): https://aistudio.google.com/docs/models
- Google AI Studio, Gemini Developer API pricing — Carbon $4/$20, Neon $3/$15, Helium and Hydrogen $1.50/$7.50, cache prices, free-tier availability, January 12, 2027 cache-write change (read 2026-12-28): https://aistudio.google.com/docs/pricing
- Gemini Neon model page, `gemini-4-neon` (read 2026-12-28): https://aistudio.google.com/docs/models/gemini-4-neon
- Third-party leak reports on `gemini-4-neon-2-qcd`: https://shattered.io/gemini-4-neon-2-leak-one-quota-entry-zero-confirmations-dec-23/ and https://pasqualepillitteri.it/en/news/45772/gemini-4-neon-2-leak-model-id-shows-up
- Poixe AI live model list (188 ids) and price table, tested 2026-12-28: https://api.poixe.com/v1/models · https://backend.poixe.com/api/tool/price_v2 · https://poixe.com/pricing
