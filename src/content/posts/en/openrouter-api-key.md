---
title: "OpenRouter API key: how to create one, the 5.5% credit fee, and the 50 → 1,000 free-request rule (2026)"
pubDatetime: 2026-12-24T22:30:00Z
modDatetime: 2026-12-24T22:30:00Z
description: "OpenRouter API key setup in 2026: sk-or-v1- format, Bearer header, the 5.5% fee on card credit purchases, 50 free requests per day (1,000 after $10), the 401 messages you will actually see, and what the same tokens cost at 20% off on Poixe AI."
tags: [openrouter, api-key, pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/openrouter-api-key-cover.png"
---

![OpenRouter pricing page showing platform fees 5.5% on Standard and 8% on Business](../../../assets/images/blog/openrouter-api-key-cover.png)

*OpenRouter's pricing table, captured 25 December 2026: the 5.5% Standard / 8% Business platform fee and the 50 requests/day free row are the two numbers that decide your real bill.*

Getting an OpenRouter API key takes about a minute. What trips people up is everything after: the key format, the fee that is charged when you buy credits instead of when you call a model, the free-tier ceiling, and the five different `401` messages that all sound like "bad key". All numbers below are from OpenRouter's own docs and pricing page, read on **25 December 2026**.

## Create the key and put it in the right header

1. Sign up at openrouter.ai and open the **API keys** page (`openrouter.ai/keys`).
2. Click create, give the key a name and, if you want, a per-key **credit limit** so a leaked key cannot drain the whole balance.
3. Copy the key once. It looks like `sk-or-v1-` followed by 64 lowercase hex characters, 73 characters total.
4. Send it as a `Bearer` token. The OpenAI-compatible base URL is `https://openrouter.ai/api/v1`:

```bash
export OPENROUTER_API_KEY="sk-or-v1-..."
curl https://openrouter.ai/api/v1/chat/completions \
  -H "Authorization: Bearer $OPENROUTER_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"anthropic/claude-sonnet-5.6","messages":[{"role":"user","content":"ping"}]}'
```

Two details from the authentication docs that people miss. Clients built on the Anthropic SDK can also send the key in `x-api-key`, but you must send **one** credential per request, not both. And model IDs are namespaced (`anthropic/claude-sonnet-5.6`, `openai/gpt-6.3-astra`), unlike Poixe AI's bare IDs (`claude-sonnet-5-6`, `gpt-6.3-astra`) — copy the exact string from `GET /api/v1/models` instead of guessing dots versus hyphens.

## The fee is on buying credits, not on requests

OpenRouter passes through provider list prices and charges its cut when you top up. The pricing page as of 25 December 2026:

| | Free | Standard (Pay-as-you-go) | Business |
|---|---|---|---|
| Platform fee | N/A | **5.5%** on card (min $0.80), 5% on crypto | **8%** |
| Models | 25+ free models, 4 free providers | 800+ | 800+ |
| Rate limits | 50 requests/day | Passthrough from provider | Passthrough from provider |
| BYOK | No | $25,000/month list-price inference free, then 5% | Same |

The FAQ gives the worked example: buying $5 of credits by card puts $5.00 on your balance and charges you **$5.80**; by crypto it charges **$5.25**. Fees are added on top of the credit amount, not deducted from it. Two billing footnotes worth knowing: OpenRouter reserves the right to expire unused credits after one year, and refunds are only available within 24 hours of purchase (platform fees are non-refundable, crypto payments never refundable). Payment methods are cards, crypto in USDC, and **Alipay** — but Alipay only appears for billing countries such as the US, China, Hong Kong, Japan, Singapore and Taiwan, and not on invoiced purchases.

## Free models: 50 a day, or 1,000 after $10

This is the part the marketing page doesn't spell out. Free variants are just the model slug plus a `:free` suffix — the models API returned 14 of them on 25 December 2026, including `z-ai/glm-5.3:free` and `google/gemma-4-31b-it:free` — and there is a router id `openrouter/free` that picks a free model for you.

| Credits purchased (all time) | Requests per minute | Requests per day |
|---|---|---|
| Less than $10 | 20 | **50** |
| At least $10 | 20 | **1,000** |

Per the limits doc, the higher ceiling kicks in one credit below the table threshold (about **9 credits**) to absorb rounding and top-up fees. Other catches: failed requests count toward the daily cap, a negative balance blocks free models until you add credits, and if you put a `:free` model in a fallback array and it is rate-limited, OpenRouter tries the next model in the array — which is a paid one and **gets billed**. Free and paid traffic also have separate data-policy settings, so check which providers your free requests are allowed to route to.

## When the key "doesn't work": the 401 messages decoded

| Error message | What it means | Fix |
|---|---|---|
| `Invalid API key: this is not an OpenRouter API key` | You passed an OpenAI or Anthropic key (`sk-...`, not `sk-or-...`) | Pass the OpenRouter key explicitly; SDKs silently fall back to `OPENAI_API_KEY` |
| `No API key in the Authorization header` | Header is `Bearer` followed by empty, `undefined` or `null` | The env var is unset in that process — export it and restart |
| `Missing Authentication header` | Header malformed, extra spaces or quotes | Send exactly `Authorization: Bearer <key>` |
| `Malformed authentication credential` | Invisible characters picked up by copy-paste | Copy the key again from the keys page |
| `API key expired` | The key passed its expiry date | Create a new key |
| `Invalid API key` (alone) or `User not found.` | Key deleted, disabled, or you used a **management key** for inference | Management keys cannot run chat completions; create a standard key |

For `402` (out of credit) and `429` (rate limit), we covered the exact payloads in [OpenRouter 402 and 429 errors](/blog/posts/en/openrouter-402-429-errors/).

## The same key, 20% cheaper on Poixe AI

OpenRouter's pass-through price plus a 5.5% purchase fee is easy to compare against a gateway that discounts the official list price. Numbers below are from `api.poixe.com/v1/models` (188 model IDs on 25 December 2026), Poixe's `price_v2` config (platform level **0.8**, i.e. 20% off official list) and the Poixe docs page captured below.

![Poixe docs billing page: official cost first, then the platform discount, $1 becomes $0.8 per 1M tokens](../../../assets/images/blog/openrouter-api-key-2.png)

*Poixe's billing docs: the official cost is computed first, then the platform discount is applied before deduction.*

| Model | Official list | OpenRouter effective (list + 5.5%) | Poixe AI (0.8 level) |
|---|---|---|---|
| Claude Sonnet 5.6 | $2 / $10 per 1M | $2.11 / $10.55 | **$1.60 / $8.00** |
| GPT-6.3 Astra | $8 / $40 per 1M | $8.44 / $42.20 | **$6.40 / $32.00** |

On $100 of Sonnet 5.6 tokens that is $105.50 through OpenRouter versus $80 through Poixe — a $25.50 gap for identical tokens. The rest of the differences: Poixe has a **$5 minimum** top-up (Stripe checkout with Link, Visa/Mastercard, ACH, Alipay, WeChat Pay; manual top-up for invoices), about **106 of 188 models callable free** with daily quotas (the free page says 57%+ of the catalogue), and the same key speaks OpenAI Chat Completions, OpenAI Responses and Anthropic Messages — the last one matters if you point Claude Code at `https://api.poixe.com` without `/v1`. On the other side, OpenRouter's 800+ catalogue, 100+ providers, `:batch` variants and provider fallback routing are still bigger; if you need a model that only OpenRouter lists, no discount makes up for the missing endpoint.

## Sources

- OpenRouter API keys & authentication: https://openrouter.ai/docs/api-reference/authentication
- OpenRouter FAQ (5.5% / 5% fees, $5 → $5.80 example, free tier, credit expiry, refunds, payment methods): https://openrouter.ai/docs/faq
- OpenRouter pricing table and markdown twin (snapshot 25 Dec 2026): https://openrouter.ai/pricing · https://openrouter.ai/pricing.md
- OpenRouter limits (50 → 1,000 free requests/day, 20 rpm, 9-credit threshold): https://openrouter.ai/docs/api_reference/limits
- OpenRouter free variant warning (fallback to paid is billed): https://openrouter.ai/docs/guides/routing/model-variants/free
- OpenRouter provider logging / separate free vs paid data policy settings: https://openrouter.ai/docs/guides/privacy/provider-logging
- Poixe AI model list (188 IDs, 25 Dec 2026) and pricing config (level 0.8): https://api.poixe.com/v1/models · https://backend.poixe.com/api/tool/price_v2
- Poixe AI pricing and top-up docs: https://docs.poixe.com/en/docs/models-pricing/pricing · https://docs.poixe.com/en/docs/dashboard/top-up
- Poixe AI free models: https://poixe.com/products/free
