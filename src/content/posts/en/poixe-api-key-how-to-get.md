---
title: "Poixe AI API key: how to create a token, set the quota, and make your first call (2026)"
pubDatetime: 2026-12-27T12:10:00Z
modDatetime: 2026-12-27T12:10:00Z
description: "Poixe API key, end to end: where to create a token, which fields actually matter (quota, expiry, rate and model limits), the three auth headers the gateway accepts, and what a missing or wrong key returns. Tested on 2026-12-27."
tags: [api-gateway, api-key, poixe, quickstart]
draft: false
ogImage: "../../../assets/images/blog/poixe-api-key-how-to-get-cover.png"
---

![Poixe Docs: Create a Token page](../../../assets/images/blog/poixe-api-key-how-to-get-cover.png)

*Poixe Docs, "Create a Token", captured 2026-12-27. The heading "Dashboard" sits above the page title.*

"Poixe API key" is not a separate thing from a token: Poixe's own docs say API Key, API Token and 令牌 all mean the same object — the credential you paste into a client so it can call models on your balance. Getting one takes about a minute; the parts people get wrong are the quota fields and the error codes. Here is the whole path, checked against the docs and the live API on 2026-12-27.

## Before the key: account and balance

You need a Poixe account (sign-in lives at `poixe.com/dashboard`) and money in the account. Top-ups happen at `poixe.com/billing`:

| Item | Detail |
|---|---|
| Currency | USD |
| Online top-up | Stripe checkout: Link, cards (Visa/Mastercard), ACH, Alipay, WeChat Pay — whatever the payment page shows |
| Manual top-up | For invoices, contracts or large amounts, arranged with the team from the billing page |
| Minimum | $5 as of our 25 December check of the billing flow |

One sentence in Poixe's own onboarding doc is worth reading twice: the platform does not set a spending cap on your behalf, so your balance is the only ceiling. That is why a runaway loop (an agent retrying a long context) shows up as a balance drain, not as a blocked request.

## Create the token

1. Open `poixe.com/token` and click **Create New Token**.
2. Fill in four fields: **name** (use something like `prod-backend` or `test-script`), **expiration**, **authorized quota** in USD (or unlimited), and **quantity** if you want several tokens at once.
3. Copy the value immediately. The docs are explicit that the full plaintext usually is not shown again later.

Optional restrictions sit on the same form and are the cheapest safety net:

- **Rate limit** — cap this token at M requests per N seconds, so a test script cannot hammer the gateway.
- **Model restriction** — limit which models this token may call, so a front-end token can't reach an expensive model by typo.

Note that these are extra constraints on top of the account-level global rate limit; the token list page also lets you edit quota/expiry, disable a token temporarily, or delete it.

## Two token types that do not mix

Poixe splits credentials in two:

- **API token (business token)** — created at `poixe.com/token`, used to **call models** on `api.poixe.com`.
- **System token** — used to **manage the account** through the system API (balance and similar). The docs warn the two are not interchangeable.

There is a documentation bug here worth knowing about: while writing this we tested `GET https://sys.poixe.com/api/account/balance` (the path printed on the system-token page) and it returned **404 page not found**, while `GET https://sys.poixe.com/api/account` answers **401** with `{"error":{"message":"Missing or invalid Authorization header",...}}`, i.e. the right route. If you build a balance monitor, use the second URL.

## The rule that catches people: key quota vs account balance

Poixe documents two separate failure modes:

1. **Account balance is short** → the request fails even if this token still has quota left.
2. **Token quota is short while the account has balance** → that token is **automatically disabled** rather than silently over-spending.

So a token that suddenly stops working is often not an auth problem — it is a token that hit its own budget and got switched off. Keep the token quota above what you expect, and use separate tokens per environment so one exhausted script doesn't take down production.

## Your first call: three protocols, three headers

The gateway speaks three dialects from the same key:

| Protocol | URL | Auth header |
|---|---|---|
| OpenAI-compatible | `https://api.poixe.com/v1/chat/completions` | `Authorization: Bearer $POIXE_API_KEY` |
| Anthropic Messages | `https://api.poixe.com/v1/messages` (SDK base URL is `https://api.poixe.com`, no `/v1`) | `x-api-key: $POIXE_API_KEY` |
| Gemini native | `https://api.poixe.com/v1beta/models/<id>:generateContent` | `x-goog-api-key: $POIXE_API_KEY` |

![Poixe Docs quickstart with the curl example](../../../assets/images/blog/poixe-api-key-how-to-get-2.png)

*Poixe Docs quickstart, captured 2026-12-27: export the key, then one curl.*

```bash
export POIXE_API_KEY='your-token-here'
curl https://api.poixe.com/v1/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -d '{"model":"gpt-5.2","messages":[{"role":"user","content":"Hello!"}]}'
```

Send only one kind of auth header per request — Poixe has a dedicated error page for multiple conflicting auth headers (`auth-header-conflict`), which is what you get when a client supplies both `Authorization` and `x-api-key` with different keys.

Looking for a model ID? `GET https://api.poixe.com/v1/models` is the source of truth. It listed **188 model IDs on 2026-12-27**, and, a detail we confirmed by accident, it returned **200 without any API key at all** — so you can pull the ID list before creating a token. Poixe fills requests at 20% off list prices (8.0 折); the free-tier page claims roughly 106 free models, which we have not re-verified as a list because that page is a client-side app.

## What a missing or wrong key actually returns

This is the part no quickstart tells you. We sent four bad requests on 2026-12-27:

| Request | HTTP | `error.message` |
|---|---|---|
| `/v1/chat/completions`, no auth header | 400 | `Incorrect API key provided. Ensure your key is valid and passed via Authorization: Bearer *** x-api-key, or x-goog-api-key.` |
| `/v1/chat/completions`, fake `Bearer` key | 400 | `Incorrect API key provided.` |
| `/v1/messages`, fake `x-api-key` | 400 | `Incorrect API key provided.` |
| `/v1beta/models/gemini-3-8-flash:generateContent`, no key | 400 | the long three-header message again |

All four bodies share the same wrapper: `"type":"invalid_request_error"`, `"source":"system"`, plus `details.request_id` (for example `2026122720030560274037`) and `details.note` reading "This error was generated by the system, not from any upstream provider."

Two practical consequences. First, **the status code is 400, not 401** — at Anthropic directly a bad `x-api-key` is a [401](/blog/en/claude-api-401-invalid-x-api-key/), so retry logic that branches on 401 will not fire here; key on `invalid_request_error` and `source: system` instead. Second, the auth check runs before the body check: a request with both a fake key and a nonsense model returns the key error first, which makes debugging order predictable.

If your error instead says `source: upstream`, the key worked and the model call itself failed — that is a different article ([Poixe API errors and timeouts](/blog/en/poixe-api-errors-timeout-troubleshooting/)). And if your key ever leaked, Poixe has a "token locked" state for that; rotate the token instead of retrying.

## Sources

- Poixe docs, Create a Token: https://docs.poixe.com/en/docs/dashboard/create-tokens (captured 2026-12-27)
- Poixe docs, API Keys (key vs account balance, key disabled on exhaustion): https://docs.poixe.com/en/api-reference/introduction/api-keys
- Poixe docs, Quickstart: https://docs.poixe.com/en/docs/get-started/quickstart
- Poixe docs, Top Up: https://docs.poixe.com/en/docs/dashboard/top-up
- Poixe docs, System Tokens: https://docs.poixe.com/cn/docs/dashboard/system-tokens (route tested: `/api/account/balance` 404, `/api/account` 401)
- Live API tests and model count, 2026-12-27: `https://api.poixe.com/v1/models`, `/v1/chat/completions`, `/v1/messages`, `/v1beta/models/...:generateContent`
- Pricing: https://poixe.com/pricing and https://docs.poixe.com/cn/docs/models-pricing/pricing.md
