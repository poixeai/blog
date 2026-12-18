---
title: "Gemini API free tier in 2026: which Gemini 4 models are free, the rate limits, and when a relay key is cheaper"
pubDatetime: 2026-12-18T02:00:00Z
modDatetime: 2026-12-18T02:00:00Z
description: "Gemini 4 Hydrogen, the Live models and Transcribe are free of charge on the Gemini API free tier; Carbon, Neon, Nano Banana 3 and Lyria 4 are not. The published free-tier rate limits, the spend caps, and a price table for calling the same models through a relay at 8 折."
tags: [gemini, api-pricing, free-tier, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/gemini-api-free-tier-2026-cover.png"
---

![Google AI Studio's Gemini Developer API pricing page showing the Free, Paid and Enterprise tiers](../../../assets/images/blog/gemini-api-free-tier-2026-cover.png)

*Google AI Studio's pricing page on December 18, 2026: the Free tier still exists, but the list of models it covers is much shorter than it used to be.*

The Gemini API still has a free tier in December 2026 — it is just not the whole catalogue any more. On Google's pricing page, **Gemini 4 Hydrogen, the Live voice models and the Transcribe models are "Free of charge"**, while **Gemini 4 Carbon and Gemini 4 Neon carry the line "not available on the Free tier"**, and image and music models such as Nano Banana 3 and Lyria 4 are marked "Not supported".

Here is what the free tier actually covers, the rate limits Google publishes for it, and the point where paying list price through a relay is cheaper and simpler.

## Which Gemini models are on the free tier

From the Gemini Developer API pricing page (Standard tier, USD per 1M tokens, captured December 18, 2026):

| Model | Free tier | Paid tier |
|---|---|---|
| Gemini 4 Carbon | Not available | $4.00 in / $20.00 out, cache $0.20 |
| Gemini 4 Neon | Not available | $3.00 / $15.00, cache $0.15 |
| Gemini 4 Hydrogen | Free of charge | $1.50 / $7.50, cache $0.075 |
| Gemini 3.8 Flash | Free of charge | $0.75 / $3.75 until Dec 31, 2026; $1.50 / $7.50 from Jan 1, 2027 |
| Gemini 3.5 Flash-Lite | Free of charge | $0.30 / $2.50 |
| Gemini Live 1 | Free of charge | text $0.75 / $4.50; audio $3.00 / $12.00 per 1M (or $0.005 / $0.018 per minute) |
| Gemini Live Duplex 1 | Free of charge | $0.09 per minute audio, $0.105 audio + video at 1 FPS |
| Gemini Transcribe 1 | Free of charge | $1.25 / $7.50 per 1M audio tokens |
| Nano Banana 3 (image) | Not supported | paid only |
| Lyria 4 (music) | Not supported | paid only |

Two things stand out in that table. The frontier reasoning tier — Carbon and Neon — is paid-only, so the free tier is a path to the Flash/Hydrogen class rather than the top of the line. And the 3.8 Flash and 3.6 Flash prices double on January 1, 2027: $0.75 / $3.75 is introductory pricing that runs out at the end of this month.

## What "free of charge" gives up

Google's Free tier card lists four things: limited access to certain models, free input and output tokens, Google AI Studio access, and **"Content used to improve our products"**. The per-model tables repeat the same flag: "Used to improve our products: Yes" on the free tier, "No" on the paid tier.

That is the real price of the free tier. For a weekend project it is fine. For client code, support transcripts or anything under an NDA, it is usually the line that pushes teams to a paid key. Grounding with Google Search is also marked "Not available" on the free tier for the Gemini 3.x Flash models.

## The free-tier rate limits Google publishes

Rate limits are measured on three meters — requests per minute (RPM), input tokens per minute (TPM) and requests per day (RPD) — and they apply **per project, not per API key**. RPD quotas reset at midnight Pacific time, and preview or experimental models get tighter limits.

![Google AI Studio rate limits page showing how limits work and the spend-based limit table](../../../assets/images/blog/gemini-api-free-tier-2026-2.png)

*The rate-limits page explains the three meters and the spend caps; per-project numbers for standard text models are read from the AI Studio dashboard. Screenshot 2026-12-18.*

The free-tier rows Google spells out on that page:

| Model | Free tier |
|---|---|
| Gemini Live 1 | 5 RPM, 65,000 TPM, 20 requests per day; 5 concurrent sessions |
| Gemini Live Duplex 1 | 1 concurrent session, 5 RPM, 65,000 TPM, 5 requests per day |
| Gemini Transcribe 1 | 30 RPM, 100,000 TPM, 300 requests per day |
| Gemini Transcribe Live 1 | 50,000 TPM |
| Gemini 4 Live | 65,000 TPM |
| Gemini Decision 2 | 200 RPM, 50,000 TPM, 10,000 requests per day |
| Nano Banana 3, Lyria 4 | Not supported |

Twenty Live sessions a day and five Duplex sessions a day are demo quotas, not production ones. For the standard text models, Google now says the numbers live in the AI Studio rate-limit dashboard rather than in the docs table.

There is a second, invisible meter on paid accounts: **spend-based rate limits** over a rolling 10-minute window — $10 per 10 minutes on Tier 1, $200 on Tier 2 and Tier 3. Free accounts are marked N/A. Hitting any limit returns `429 RESOURCE_EXHAUSTED`. Usage tiers are unlocked by prepay credit: Tier 1 needs a billing account and $5 added, Tier 2 $100 total, Tier 3 $1,000 total.

## The same models at 8 折 through a relay

Poixe AI resells Gemini under the official model IDs (`gemini-4-hydrogen`, `gemini-4-neon`, `gemini-3.8-flash`, `gemini-3.5-flash-lite`, `gemini-2.5-flash` and others) on one key, base `https://api.poixe.com/v1`, at 8 折 off official list prices at the 2000 top-up level. Comparing per 1M tokens (Poixe price data checked December 18, 2026):

| Model | Official in / out | Poixe at 8 折 |
|---|---|---|
| gemini-4-hydrogen | $1.50 / $7.50 | $1.20 / $6.00 |
| gemini-4-neon | $3.00 / $15.00 | $2.40 / $12.00 |
| gemini-3.8-flash | $0.75 / $3.75 | $0.60 / $3.00 |
| gemini-3.5-flash-lite | $0.30 / $2.50 | $0.24 / $2.00 |
| gemini-2.5-flash | $0.30 / $2.50 | $0.24 / $2.00 |

Gemini 4 Hydrogen's cached input is $0.075 on Google's list, so about $0.06 at 8 折. The plan needs $5 minimum to start, which is roughly 5M Hydrogen input tokens or 5.5M 3.5 Flash-Lite input tokens before you run out — and the same key covers 185 models (checked December 18, 2026), so you are not buying a separate Google billing relationship just to call one model. Do not confuse either price list with Poixe's own free-model list (106 models on December 17, 2026): the two catalogues overlap but are not the same set.

## When the free tier still wins

- A prototype, a script, a class project, or a bot with under 20 voice sessions a day: stay on the free tier.
- Gemini 4 Neon or Carbon, Nano Banana 3, Lyria 4, more than 5 concurrent Live sessions, or anything requiring Google Search grounding on a Flash model: the free tier can't do it.
- Customer data, code or documents you cannot hand to a provider that trains on it: paid, whether direct or through a relay.
- No Google Cloud billing set-up in your country, or you want one key across Gemini, Claude and GPT: a relay is the shorter path.

Switching is two lines: set the base URL to `https://api.poixe.com/v1`, pick `gemini-4-hydrogen`, and keep the rest of your request — Chat Completions, Responses, Anthropic Messages or Gemini Content — untouched.

## Sources

- Google AI Studio — Gemini Developer API pricing (free tier, per-model prices, January 2027 price change): https://ai.google.dev/gemini-api/docs/pricing
- Google AI Studio — Rate limits (three meters, per-project rules, spend-based limits, usage tiers): https://ai.google.dev/gemini-api/docs/rate-limits
- Poixe docs — pricing logic (official list price, then platform discount): https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe model list: https://api.poixe.com/v1/models (185 models, checked 2026-12-18)
- Poixe price data: https://backend.poixe.com/api/tool/price_v2 (gemini/default prices, checked 2026-12-18)
- Poixe free models page: https://poixe.com/products/free (106 free models as of 2026-12-17)
