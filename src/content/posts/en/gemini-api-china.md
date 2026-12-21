---
title: "Gemini API in China: how to call it, what it costs and the relay route (2026)"
pubDatetime: 2026-12-21T13:45:00Z
modDatetime: 2026-12-21T13:45:00Z
description: "Gemini API is not offered in mainland China, Hong Kong or Macau, so the first request usually fails before a model is reached. Three workable routes, the exact Poixe AI v1beta curl for Gemini Content, the per-million prices at 20% off list, and the errors you will hit."
tags: [gemini, api-gateway, china, pricing, api-relay]
draft: false
ogImage: "../../../assets/images/blog/gemini-api-china-cover.png"
---

![Poixe AI docs: the Google Gemini Content protocol page, showing the v1beta generateContent endpoint](../../../assets/images/blog/gemini-api-china-cover.png)

*Poixe AI's Gemini Content page, captured 2026-12-21. The endpoint carries the model name in the URL and authenticates with `x-goog-api-key`.*

If you try to call the Gemini API from mainland China, the request usually dies before a model is ever chosen. Google publishes a list of countries and territories where the Gemini API and Google AI Studio are available; **mainland China, Hong Kong and Macau are not on it**, while Taiwan is. That is a region restriction, not a bug in your code — and it is the reason "Gemini API 国内怎么用" returns pages of relay ads.

![Google AI Studio available regions page, captured 2026-12-21](../../../assets/images/blog/gemini-api-china-2.png)

*Google's available-regions page, captured 2026-12-21. The list runs Albania to Zimbabwe; China, Hong Kong and Macau do not appear.*

## The three routes, honestly compared

| Route | What it takes | Where it breaks |
|---|---|---|
| Google direct | A supported-region account, a network path out of China, and a card Google accepts | Network and billing are tied to the supported region; Google AI Studio redirects unsupported visitors to the regions page |
| API relay (e.g. Poixe AI) | An account, a key, and one of four protocol endpoints | You depend on the relay's model list and its 120-second CDN timeout |
| Self-hosted proxy | A server outside China plus your own Google key | You still need the supported-region key and card, and you now operate the proxy |

For most developers the relay is the shortest path, so the rest of this post is the practical part: endpoints, prices and errors.

## What Poixe AI actually exposes for Gemini

Poixe AI's docs describe **four text protocols** on one host: OpenAI Chat Completions, OpenAI Responses, Anthropic Messages and Google Gemini Content. One point matters more than the marketing: **the platform does not translate between protocols.** A Gemini Content request is sent to a vendor that implements Gemini Content; a Chat Completions request goes to that vendor's Chat Completions-compatible path. If a model does not support the protocol you picked, the call fails — switch protocol instead of retrying.

| Protocol | Base URL | Auth header |
|---|---|---|
| Gemini Content | `https://api.poixe.com/v1beta/models/<model>:generateContent` | `x-goog-api-key: $POIXE_API_KEY` |
| Chat Completions | `https://api.poixe.com/v1/chat/completions` | `Authorization: Bearer $POIXE_API_KEY` |
| Responses | `https://api.poixe.com/v1/responses` | `Authorization: Bearer $POIXE_API_KEY` |
| Anthropic Messages | `https://api.poixe.com` (no `/v1`) | `x-api-key` / bearer, per Anthropic docs |

Gemini Content puts the model in the URL and splits streaming into a second endpoint:

```bash
# non-streaming
curl "https://api.poixe.com/v1beta/models/gemini-2.5-flash:generateContent" \
  -H "x-goog-api-key: $POIXE_API_KEY" \
  -H 'Content-Type: application/json' \
  -X POST \
  -d '{"contents":[{"parts":[{"text":"Hello!"}]}]}'

# streaming (SSE)
curl "https://api.poixe.com/v1beta/models/gemini-2.5-flash:streamGenerateContent?alt=sse" \
  -H "x-goog-api-key: $POIXE_API_KEY" \
  -H 'Content-Type: application/json' \
  -X POST \
  -d '{"contents":[{"parts":[{"text":"写一段 Python 读取 CSV"}]}]}'
```

If your code already uses an OpenAI SDK, keep it: the same key works on `https://api.poixe.com/v1` with `base_url` pointed there. Model names follow `[prefix/]<base_model>[:free]` — `google/gemini-2.5-flash` pins the vendor, no prefix uses the default route, and `:free` works **only** on Chat Completions and only on the default route.

## Prices per million tokens (checked 2026-12-21)

Poixe bills at the vendor's official list price first, then applies the platform discount — the docs use 8 折 (20% off) as the example, and the price snapshot carries `0.8` on the 2,000 tier. Gemini rows in that snapshot, USD per 1M tokens:

| Model | List in / out | After 20% off |
|---|---|---|
| `gemini-2.5-flash-lite` | 0.10 / 0.40 | 0.08 / 0.32 |
| `gemini-2.5-flash` | 0.30 / 2.50 | 0.24 / 2.00 |
| `gemini-3.7-flash` | 0.75 / 3.75 | 0.60 / 3.00 |
| `gemini-3.8-flash` | 0.75 / 3.75 | 0.60 / 3.00 |
| `gemini-helium` | 1.50 / 7.50 | 1.20 / 6.00 |
| `gemini-3.1-pro-preview` | 2.00 / 12.00 | 1.60 / 9.60 |
| `gemini-4-neon` | 3.00 / 15.00 | 2.40 / 12.00 |

`/v1/models` returned **186 IDs** on 2026-12-21, 20 of them Gemini (from `gemini-2.5-flash` up to `gemini-helium`, `gemini-4-carbon`, `gemini-4-hydrogen`, `gemini-4-neon`). The free page claims roughly 106 free models (57%+), but remember the `:free` suffix is Chat Completions only.

## Paying from China

The billing docs say top-ups are in USD through Stripe, with Link, cards (Visa/Mastercard), ACH, **Alipay and WeChat Pay** listed as typical options — the exact menu is shown on the payment page. There are two paths: online self-service, or manual top-up for contracts, invoices and corporate procurement. Minimum top-up is the $5 shown on the billing page.

## Errors you will hit, in order

- **Bad key.** Tested 2026-12-21 with a dummy key on both `POST /v1beta/models/gemini-2.5-flash:generateContent` and `POST /v1/chat/completions`: HTTP **400** with `{"error":{"message":"Incorrect API key provided.","type":"invalid_request_error","source":"system"}}`. The keys come from the console's token page; a key also has its own budget cap, and when that runs out the system disables the key even if the account still has balance.
- **404 or "not supported" on a valid model.** Protocol mismatch. Gemini Content is not translated to Chat Completions; pick the protocol the model supports.
- **400 auth-header conflict.** Sending more than one different key header at once returns a dedicated error — send exactly the header your protocol uses.
- **Long responses cut at 120 seconds.** The main `api.poixe.com` endpoint sits behind Cloudflare with a hard 120-second timeout. For long streaming use the bare-metal endpoints (`https://api-eu-central-1-dc8.poixe.com`, `...-dc15...`), which allow roughly 600 seconds but are single points.
- **Main domain blocked by your ISP.** The docs list backup domains `https://de-fsn-std.api-px.com` and `https://nl-ams-cn.api-px.com`, identical in function.
- **429-style throttling.** Rate limits are per account and shared across all models and endpoints; the docs publish no fixed RPM, so add exponential backoff and check the model status page.

## Verdict

For a solo developer in China, the relay route removes two problems at once — the supported-region requirement and the overseas card — at 20% below list, and it keeps the official Gemini request shape if you want it. The trade-offs are real and worth writing down: no protocol translation, a 120-second cap on the main domain, and a model list you should re-check with `/v1/models` rather than trust from a blog post.

## Sources

- Google AI Studio — Available regions for Google AI Studio and Gemini API: https://ai.google.dev/gemini-api/docs/available-regions (checked 2026-12-21)
- Poixe AI docs — Google Gemini Content protocol: https://docs.poixe.com/en/api-reference/text-api/google-gemini-content/overview
- Poixe AI docs — Protocol compatibility: https://docs.poixe.com/en/api-reference/introduction/protocols
- Poixe AI docs — Model naming: https://docs.poixe.com/en/api-reference/introduction/model-naming
- Poixe AI docs — Base URL and timeouts: https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe AI docs — Billing and top-up: https://docs.poixe.com/en/docs/dashboard/top-up
- Poixe AI pricing docs: https://docs.poixe.com/en/docs/models-pricing/pricing
- Price snapshot and model list queried 2026-12-21: https://api.poixe.com/v1/models , https://backend.poixe.com/api/tool/price_v2 , https://poixe.com/pricing
