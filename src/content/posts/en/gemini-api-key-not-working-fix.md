---
title: "Gemini API key not working? 2026 fixes for 400 API_KEY_INVALID, 403 and blocked keys"
pubDatetime: 2026-12-18T05:20:00Z
modDatetime: 2026-12-18T05:20:00Z
description: "Gemini API key not working in 2026? Read the exact error first: 400 API_KEY_INVALID, 403 PERMISSION_DENIED, 401 UNAUTHENTICATED on a new auth key, leaked-key blocks, and the GEMINI_API_KEY vs GOOGLE_API_KEY trap — with fixes and a relay-key checklist."
tags: [gemini, api-key, troubleshooting, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/gemini-api-key-not-working-fix-cover.png"
---

![Google AI Studio's "Using Gemini API keys" documentation page](../../../assets/images/blog/gemini-api-key-not-working-fix-cover.png)

*Google AI Studio's API keys docs, captured 2026-12-18. Since May 28, 2026 every new AI Studio key is an auth key, and unrestricted standard keys are rejected.*

A Gemini API key that looks correct but returns 400 or 403 is rarely "expired". In 2026 the usual causes are narrower: an **unrestricted standard key** that Google now rejects, a **new auth key** that needs a minute to activate, or a **project-level block** over verification, billing or free-tier eligibility. Below are the exact responses measured on 2026-12-18, what each one means, and the fix.

## Reproduce the error in ten seconds

Google's REST API expects the key in an `x-goog-api-key` header, not in the URL:

```bash
curl "https://generativelanguage.googleapis.com/v1beta/models/gemini-3.8-flash:generateContent" \
  -H "x-goog-api-key: $GEMINI_API_KEY" \
  -H 'Content-Type: application/json' \
  -X POST -d '{"contents":[{"parts":[{"text":"hi"}]}]}'
```

Three real responses from that command, captured 2026-12-18:

| What you sent | HTTP | What comes back |
|---|---|---|
| A bad key | 400 | `status: INVALID_ARGUMENT`, `reason: API_KEY_INVALID`, message "API key not valid. Please pass a valid API key." |
| No key at all | 403 | `status: PERMISSION_DENIED`, `reason: ACCESS_DENIED`, "Permission denied on the service." |
| A good key, blocked project | 403 | `PERMISSION_DENIED`, "Your project has been denied access" |

The status code alone is not enough — read `error.details[].reason`. `API_KEY_INVALID` is about the key; `ACCESS_DENIED` or `FREE_TIER_VERIFICATION_REQUIRED` is about the project.

## Cause 1: it is an unrestricted standard key

Google AI Studio's key docs are explicit: starting **May 28, 2026**, all new keys created in AI Studio are **auth keys** — bound to a service account, restricted to the Generative Language API by default, with fast-acting leaked-key enforcement. And the Gemini API **rejects requests from unrestricted standard keys**; standard keys that have explicit restrictions applied still work.

Older unrestricted keys that sat dormant for a long time were blocked as of **May 7, 2026** and show a **Blocked** tag in AI Studio. Fix: create a new key in AI Studio (it will be an auth key), or open the key in AI Studio and apply **Restrict to Gemini API only**.

## Cause 2: a brand-new auth key returns 401 for a minute

Auth keys are not instant. Google's docs warn that newly created authorization keys can take **up to one minute to activate**, and an immediate request returns HTTP `401` (`UNAUTHENTICATED`). Wait about a minute and retry before you debug anything else.

## Cause 3: the wrong environment variable

The SDKs read `GEMINI_API_KEY` or `GOOGLE_API_KEY`, and when both are set, **`GOOGLE_API_KEY` takes precedence**. The `gemini-api` CLI is the exception: it reads `GEMINI_API_KEY` and ignores `GOOGLE_API_KEY`.

That precedence is the classic "new key doesn't work" bug — an old `GOOGLE_API_KEY` left in `~/.bashrc` or a `.env` silently wins. Run `env | grep GOOGLE` before blaming the key, and unset the stale one.

## Cause 4: 403 means the project, not the key

The troubleshooting guide maps each 403 to a different fix:

| Project status in AI Studio | Fix |
|---|---|
| Verification needed / `FREE_TIER_VERIFICATION_REQUIRED` | Verify your account with a mobile device in AI Studio, or set up billing to use the paid tier |
| Free tier unavailable | Creating a new key in the same project will not help — eligibility is evaluated at the project level. Link a Cloud Billing account to move to the paid tier |
| Billing issue | Fix the payment method or past-due balance in the AI Studio billing page; access returns automatically |
| Unavailable / policy suspension | Check the email on the project and the Cloud console suspension notice |

One trap worth knowing: `GET /v1beta/models` (`models.list`) only checks that the key exists. A `200` from the model list does **not** prove that `generateContent` or the Interactions API is enabled for your project.

## Cause 5: "Your API key was reported as leaked"

Leaked keys are blocked by default. The error text is literally `Your API key was reported as leaked. Please use another API key.` Generate a new key, update the app, and if you see charges you cannot explain, open a billing support case. Google's advice is blunt: never put keys in client-side code or public repos — keep them server-side or behind a proxy.

## Cause 6: the key is fine, the request is not

- **429 has two meanings.** `rate_limit_exceeded` is the per-minute cap; `quota_exceeded` is the daily quota, which resets at midnight Pacific. Retry only 408, 429 and 5xx with exponential backoff plus jitter — not 400, 402 or 403. The Python SDK already retries transient errors up to four times, starting near one second and capping at 60.
- **402 `payment_required`** means Prepay credits are gone. Do not retry; add credits or turn on auto-reload.
- **404 `model_not_found`** is usually a model name that does not exist, or a beta feature requested on `/v1` instead of `/v1beta`.
- **400 on `temperature`, `top_p` or `top_k`**: Gemini 3.5 Flash through all Gemini 4 models silently ignore in-range values, but out-of-range values return 400, and `top_k` returns 400 on the Interactions API. Drop those parameters.

## If the failing key belongs to a relay

Relays add their own key errors on top of the upstream ones. On Poixe AI, three auth headers are accepted on every protocol — `Authorization: Bearer <key>`, `x-api-key`, and `x-goog-api-key` — but sending two **different** values in one request returns `400 Conflicting Auth Headers`, even though the key itself is valid.

![Poixe AI docs: Conflicting Auth Headers 400 error](../../../assets/images/blog/gemini-api-key-not-working-fix-2.png)

*Poixe AI's error docs for conflicting auth headers. Screenshot 2026-12-18.*

Three more relay-specific cases, measured or documented on 2026-12-18:

- An invalid key on the OpenAI-compatible endpoint returns HTTP `400` with `"Incorrect API key provided."` and `source: system` — not a 401.
- A token locked for leak risk returns `403` with "Token locked due to a potential leak…". Only that token is disabled; your balance and other keys keep working. Create a new one.
- The Gemini protocol works too: `POST https://api.poixe.com/v1beta/models/<model>:generateContent` with `x-goog-api-key`. The OpenAI-compatible base URL is `https://api.poixe.com/v1`.

At the time of writing Poixe lists 185 models, bills at 8.0 折 (20% off list) with a $5 minimum top-up, and carries the Gemini 4 family:

| Gemini model | List price (in / out per 1M) | Poixe at 8.0 折 |
|---|---|---|
| gemini-3.8-flash | $0.75 / $3.75 | $0.60 / $3.00 |
| gemini-4-hydrogen | $1.50 / $7.50 | $1.20 / $6.00 |
| gemini-4-neon | $3 / $15 | $2.40 / $12.00 |
| gemini-4-argon | $4 / $20 | $3.20 / $16.00 |

If a relay key fails with 400 "Incorrect API key" while the same key works elsewhere, check for a second auth header first — that conflict is the most common self-inflicted cause.

## Sources

- Using Gemini API keys (auth keys, restrictions, env vars): https://aistudio.google.com/docs/api-key
- Gemini API troubleshooting (project 403s, leaked keys, retry strategy): https://aistudio.google.com/docs/troubleshooting
- Gemini API error codes (Interactions API): https://aistudio.google.com/docs/api-errors
- Gemini API reference (x-goog-api-key authentication): https://ai.google.dev/api
- Direct curl tests against generativelanguage.googleapis.com and api.poixe.com, 2026-12-18
- Poixe AI docs — conflicting auth headers, token locked, base URL, Gemini Content protocol: https://docs.poixe.com/en/api-reference/introduction/errors/common/auth-header-conflict · https://docs.poixe.com/en/api-reference/introduction/errors/common/token-locked · https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe AI pricing and model list: https://poixe.com/pricing · https://api.poixe.com/v1/models (2026-12-18)
