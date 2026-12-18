---
title: "How to get a ChatGPT API key in 2026: 6 steps, the $5 minimum and a cheaper base URL"
pubDatetime: 2026-12-18T04:10:00Z
modDatetime: 2026-12-18T04:10:00Z
description: "There is no ChatGPT API key inside your Plus plan: keys are issued on the OpenAI API platform, need a phone-verified account and a $5 minimum prepaid top-up. Here are the exact steps, the fine print, and a base URL that bills the same models at 8.0 折."
tags: [openai-api, chatgpt, api-key, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/chatgpt-api-key-how-to-get-cover.png"
---

![OpenAI Developers quickstart page, section "Create and export an API key"](../../../assets/images/blog/chatgpt-api-key-how-to-get-cover.png)

*OpenAI's Developer quickstart, checked 2026-12-18: the first key needs a supported mobile number for phone verification. Source: developers.openai.com.*

Search "ChatGPT API key" and half the results imply your ChatGPT Plus or Pro subscription comes with one. It doesn't. ChatGPT is a chat product; API keys are issued by the OpenAI API platform, billed from a separate prepaid balance, and the only place the two meet is a monthly API-credit benefit for eligible Pro and Business plans. Here is the exact path, checked against OpenAI's own documentation on December 18, 2026.

## What a ChatGPT API key actually is

An OpenAI API key is a secret string tied to one organization and one project. Creating it is free; every request bills tokens to that project's credit balance. OpenAI's Business help page states it directly: ChatGPT Business "is separate from the API platform" and "does not include API usage — API usage is billed separately." The same holds for Plus and Free. So you need two things: a key, and a funded balance.

## How to create a key, step by step

1. **Sign in at platform.openai.com.** The API is only offered in [supported countries](https://developers.openai.com/api/docs/supported-countries); elsewhere requests return 403.
2. **Open the API keys page** at platform.openai.com/api-keys, or a project's own **API Keys** tab (Projects → select project → API Keys).
3. **Create a new secret key.** Give it a name, choose the project, pick permissions (All, Restricted or Read only), and set an expiry date. Where the project offers it, attach a monthly hard spend limit in USD.
4. **Copy the secret straight away.** OpenAI's help article is blunt: "a full secret key is only shown when you create it." Lose it and you create a new key and delete the old one.
5. **Phone verification for your first key.** The quickstart warns: "To create your first API key, you need a supported mobile number for phone verification."
6. **Fund the organization.** Add payment details in Billing and buy credits (minimum $5), or claim subscription API credits if your plan qualifies.

A minimal first call, using the model from OpenAI's quickstart:

```bash
export OPENAI_API_KEY="sk-..."
curl https://api.openai.com/v1/responses \
  -H "Authorization: Bearer $OPENAI_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gpt-6.3-astra","input":"Say hi in one line."}'
```

## The $5 minimum and the fine print

OpenAI's prepaid billing article, read on 2026-12-18:

| Item | What OpenAI documents |
|---|---|
| Creating a key | Free |
| Minimum first credit purchase | $5 (the form defaults to $10) |
| Auto-reload | On by default during setup; minimum recharge $5 |
| Credit expiry | 1 year after purchase |
| Refunds | Non-refundable unless law, contract or an approved exception applies |
| Running out | Requests return a billing error, `credit_balance_exhausted` |
| ChatGPT Plus / Free | No API credits included |
| ChatGPT Pro $100 / $200 / $500 | $100 / $200 / $500 in API credits per month |
| Business seats | $20 per Standard seat, $100 per Premium seat, pooled at $500 per workspace per month |

Subscription API credits are their own benefit with their own rules: the subscription and API organization must be owned by the same person on the same email, unused monthly credits expire at the end of the billing cycle, and they can only be spent on OpenAI — not moved to another vendor.

## The same models at a cheaper base URL

If paying OpenAI is awkward where you live (see [OpenAI API in China](/blog/posts/en/openai-api-china/)) or you simply want a lower per-token price, a relay changes one line in your client instead of your code.

Poixe AI bills listed models at the vendor's official token price times the platform discount — the docs use **8.0 折 (20% off)** as the example. Top-up also starts at $5; checkout runs through Stripe, and the docs list card, Alipay, WeChat Pay, ACH and Link among the methods shown on the payment page. On 2026-12-18 the model list returned 185 models.

Three steps: create an account, top up at poixe.com/billing, then create a token at poixe.com/token — name it, set an expiry, a USD quota for that key, and optionally per-key rate and model limits. The base URL is `https://api.poixe.com/v1` (Anthropic Messages uses `https://api.poixe.com` with no `/v1`).

```bash
export POIXE_API_KEY="sk-..."
curl https://api.poixe.com/v1/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -d '{"model":"gpt-6.3-astra","messages":[{"role":"user","content":"Hello!"}]}'
```

GPT-6 family prices in USD per million tokens (official list vs Poixe after the 0.8 discount, snapshot 2026-12-18):

| Model | Official in / cached / out | Poixe in / cached / out |
|---|---|---|
| gpt-6.3-astra | $8 / $0.40 / $40 | $6.40 / $0.32 / $32 |
| gpt-6.2-sol | $2 / $0.10 / $10 | $1.60 / $0.08 / $8 |
| gpt-6.1-terra | $1 / $0.05 / $5 | $0.80 / $0.04 / $4 |
| gpt-6-luna | $0.10 / $0.01 / $0.50 | $0.08 / $0.008 / $0.40 |

## Errors you will hit on day one

- **401 `invalid_api_key`** — the key was deleted, expired, or copied with a trailing space.
- **403 country not supported** — the account or IP is outside OpenAI's supported list.
- **`credit_balance_exhausted`** — the organization has no credits left; on a relay the equivalent is the account balance or the key's own quota running out.
- **429** — rate limit or quota exhausted; wait or move to a higher usage tier.
- **model not found** — the model ID is wrong for that key or relay. On a relay, take the ID from its `/v1/models` list, e.g. `gpt-6.3-astra`.

## Sources

- OpenAI Developer quickstart: https://developers.openai.com/api/docs/quickstart
- Where do I find my OpenAI API key?: https://help.openai.com/en/articles/4936850-where-do-i-find-my-openai-api-key
- Managing projects in the API platform: https://help.openai.com/en/articles/9186755-managing-projects-in-the-api-platform
- Setting up and managing prepaid API billing: https://help.openai.com/en/articles/8264644-setting-up-and-managing-prepaid-api-billing
- API credits benefit for eligible ChatGPT subscriptions: https://help.openai.com/en/articles/20001626-api-credits-benefit-for-eligible-chatgpt-subscriptions
- ChatGPT Business overview (API billed separately): https://help.openai.com/en/articles/8792828-chatgpt-business-overview
- Supported countries: https://developers.openai.com/api/docs/supported-countries
- Poixe docs — tokens, top-up, pricing: https://docs.poixe.com/cn/docs/dashboard/create-tokens.md · https://docs.poixe.com/cn/docs/dashboard/top-up.md · https://docs.poixe.com/cn/docs/models-pricing/pricing.md
- Poixe model list and price snapshot: https://api.poixe.com/v1/models · https://backend.poixe.com/api/tool/price_v2 (both 2026-12-18)
