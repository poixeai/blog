---
title: "Grok API key: how to get one at console.x.ai, the new api.grok.com base URL, and grok-4.7 pricing (December 2026)"
pubDatetime: 2026-12-30T07:20:00Z
modDatetime: 2026-12-30T07:20:00Z
description: "The Grok API key still comes from console.x.ai, but the developer docs moved: docs.x.ai now redirects to docs.grok.com, the quickstart calls the company SpaceXSI, and the base URL in every example is https://api.grok.com/v1. Here are the exact steps, every grok-4.7 price line, and the one-key relay route at 20% off."
tags: [grok, xai, api-key, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/grok-api-key-cover.png"
---

![Grok API documentation Quickstart page: Step 1 create a SpaceXSI account at console.x.ai, Step 2 generate an API key, Step 4 first request with grok-4.7](../../../assets/images/blog/grok-api-key-cover.png)

*The Grok API Quickstart on docs.grok.com, screenshotted 30 December 2026. The docs now call the company SpaceXSI and the console is still console.x.ai.*

If you searched for a Grok API key and landed on a stale tutorial, two things moved under you. In December 2026, `docs.x.ai` started returning a 301 to **docs.grok.com**, where the docs describe the company as **SpaceXSI (xAI)** — "SpaceX Super Intelligence" — and every code sample now points at a new base URL: **`https://api.grok.com/v1`**. The key itself is unchanged: you still create it at **console.x.ai**.

Here is the full path from zero to a working `grok-4.7` call, the official price sheet, and what changes if you buy the same model through a relay at 8.0 折.

## Where a Grok API key comes from

The Quickstart on docs.grok.com lists four steps, and only the first two involve a browser:

1. **Create an account at console.x.ai** and load it with credits. The docs call the product SpaceXSI; the console URL is still on the x.ai domain.
2. **Generate the key** on the API Keys page (`console.x.ai/team/default/api-keys`), then export it:

```bash
export XAI_API_KEY="your_api_key"
```

3. **Install an SDK.** xAI's own SDKs are now `@grok/sdk` (JavaScript) and `xai-sdk` (Python); the OpenAI SDK works too if you override `base_url`.
4. **Send the first request** to `grok-4.7` on the **Responses API**:

```bash
curl https://api.grok.com/v1/responses \
  -H "Authorization: Bearer $XAI_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"grok-4.7","input":"Fix this function and explain the bug"}'
```

## Base URL: api.grok.com still answers on api.x.ai

As of 30 December 2026, both hostnames are live. A request to `api.grok.com/v1/models` and the same request to `api.x.ai/v1/models` with a dummy key both returned HTTP 400 with the identical body: `Incorrect API key provided. You can obtain an API key from https://console.x.ai.` (tested 30 December 2026). So existing scripts pinned to `api.x.ai` are not broken today — but the official examples, the SDK defaults and the docs are all on `api.grok.com` now, which is the one to write into new code.

Billing is prepaid: you buy credits in the console, set an optional auto top-up (minimum **$5** per top-up), and if your invoiced billing limit is the default **$0**, requests are rejected the moment the credit balance hits zero. Monthly invoiced billing exists but is disabled by default and has to be requested from sales. Bank-transfer purchases take 2–3 business days to land; Indian cards can only pay through guest checkout.

## What grok-4.7 costs

The pricing page (read 30 December 2026) is short enough to paste in full. Every row has a **long-context cliff at 200k prompt tokens**: once a request reaches 200k, all tokens in it bill at the higher rate, not just the excess.

| Model | Context | Input / 1M | Cached input / 1M | Output / 1M | ≥ 200k prompt |
|---|---|---|---|---|---|
| grok-4.7 | 500k | $2.00 | $0.50 | $6.00 | $4.00 / $1.00 / $12.00 |
| grok-4.6 | 500k | $2.00 | $0.50 | $6.00 | $4.00 / $1.00 / $12.00 |
| grok-4.5 | 500k | $2.00 | $0.30 | $6.00 | $4.00 / $0.60 / $12.00 |
| grok-4.3 | 1M | $1.25 | $0.20 | $2.50 | $2.50 / $0.40 / $5.00 |

Four discounts and surcharges sit on top:

- **Batch API: 20% off** standard rates for grok-4.7, 4.6, 4.5 and 4.3 (results usually within 24 hours, requests don't count toward rate limits).
- **Priority processing: 2x** standard rates.
- **US regional endpoint: 1.1x** global prices.
- **Grok 4.7 Fast** is the same model on faster infrastructure at 2x standard rates (1.5x for long-context), but it is **not on the public API** — it only exists inside Grok Build and is billed through that plan.

Image, video and voice have their own meters: `grok-imagine-image-2.0` from $0.04 per image at 1K-low up to $0.08 at 2K-medium, video at $0.020–$0.080 per second, speech-to-speech on `grok-voice-3.0` at $0.08 per minute, speech-to-text at $0.10 per hour REST or $0.20 streaming, and text-to-speech at $15 per million characters. Server-side tools are per call: web search and code execution $5 per 1,000 calls, X search $5 per 1,000 posts.

## Is there a free Grok API key?

Nothing on the official pricing page offers free API credits as of 30 December 2026 — the docs describe prepaid credits only, and the one mention of a free tier is the Grok Build plan, whose free tier explicitly does **not** include Grok 4.7 Fast. Treat "free Grok API key" pages as either the Grok app (not the API) or third-party resellers.

## The one-key route at 20% off

Poixe AI lists the same model as `grok-4.7` alongside 187 other IDs (188 in `/v1/models` on 30 December 2026), and the price feed shows 8.0 折 on top of xAI's list price:

| Route | Input / 1M | Cached / 1M | Output / 1M |
|---|---|---|---|
| xAI direct (list) | $2.00 | $0.50 | $6.00 |
| Poixe (8.0 折) | $1.60 | $0.40 | $4.80 |

The OpenAI-compatible base URL is `https://api.poixe.com/v1`; the Anthropic-style endpoint for Claude Code is `https://api.poixe.com` without `/v1`. Minimum top-up is $5. Two honest caveats: Poixe's price feed lists a single rate per model, so xAI's ≥200k long-context doubling is not broken out there — check a long request on your own bill; and the 8.0 折 applies to the text models listed, not to xAI's image, video or voice meters, which Poixe does not list in `/v1/models`.

## Two pitfalls from the docs

- **The redirect.** `docs.x.ai/docs/...` now 301s to `docs.grok.com/developers/...`; bookmarked deep links land on new paths, and old code snippets that hard-code `api.x.ai` are on a hostname the docs no longer print. Every docs page also has a `.md` twin (append `.md` to the URL), which is the fastest way to diff the official text against a tutorial.
- **Ramp limits return 429.** The December release notes added one new failure mode: sudden sharp increases in usage on a model return `429` with the code `slow_down`. It is a ramp limit, not your balance.

![docs.grok.com pricing page with grok-4.7 at $2.00 input, $0.50 cached input, $6.00 output per million tokens, and $4.00 / $1.00 / $12.00 above 200k prompt tokens](../../../assets/images/blog/grok-api-key-2.png)

*The Text API pricing table on docs.grok.com, screenshotted 30 December 2026. The long-context columns only apply when the prompt reaches 200k tokens.*

## Sources

- [Grok API Quickstart](https://docs.grok.com/developers/quickstart) and [Get started overview](https://docs.grok.com/overview) — docs.grok.com, read 30 December 2026
- [Grok API pricing](https://docs.grok.com/developers/pricing) and [Release notes](https://docs.grok.com/developers/release-notes)
- [Manage billing](https://docs.grok.com/console/billing) — prepaid credits, $5 auto top-up, invoiced billing
- [grok.com/product/api](https://grok.com/product/api) — official product page and og:image
- [Poixe AI models list](https://api.poixe.com/v1/models) and price feed `backend.poixe.com/api/tool/price_v2` — checked 30 December 2026 (188 model IDs; grok-4.7 8.0 折)
- [Poixe AI pricing](https://poixe.com/pricing) · [Poixe docs](https://docs.poixe.com)
