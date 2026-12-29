---
title: "Gemini API key reported as leaked: what the 403 means and the order to rotate in (December 2026)"
pubDatetime: 2026-12-29T17:30:00Z
modDatetime: 2026-12-29T17:30:00Z
description: "A 403 PERMISSION_DENIED that says \"Your API key was reported as leaked. Please use another API key.\" means Google has already blocked the key. Here is what triggers the block, Google's own four-step leak checklist, why you cannot see per-request logs on the Developer API, and how to scope a key so the next leak is cheap — on a Google key or on a relay token."
tags: [gemini, api-key, security, error-fix]
draft: false
ogImage: "../../../assets/images/blog/gemini-api-key-leaked-cover.png"
---

![Google AI Studio docs: "Leaked or blocked API keys" section with the 403 PERMISSION_DENIED error](../../../assets/images/blog/gemini-api-key-leaked-cover.png)

*Google's troubleshooting page for the 403, captured 2026-12-30. Source: aistudio.google.com/docs/troubleshooting.*

If a Gemini call starts returning `403 PERMISSION_DENIED` with the sentence **"Your API key was reported as leaked. Please use another API key."**, the decision has already been made for you: Google's systems detected the key on a public source and disabled it for the Gemini API. There is nothing to debug. The key will not work again.

This is the state of things after a key leak, plus the part most guides skip: what you can and cannot audit once it happens.

## Why a 403 and not a 401

An invalid or mistyped key gives you a 400. A working key from a project with billing problems gives you a billing error. "Reported as leaked" is its own case in Google's troubleshooting page, under *Leaked or blocked API keys*, and the reason is written plainly in the same document:

> We have identified a vulnerability where some API keys may have been publicly exposed. To protect your data and prevent unauthorized access, we have proactively blocked these known leaked keys from accessing the Gemini API.

So the block is Google-side, automatic, and triggered by a key appearing somewhere public — a GitHub repo, a screenshot, a front-end bundle, a pasted log. Google AI Studio is where you check which keys are blocked and where you generate the replacement.

## Rotate in this order

Google's API key page has a four-step leak response checklist. The ordering matters more than the steps:

| Step | What to do | Why this order |
|---|---|---|
| 1 | Generate a new key in Google AI Studio or the Cloud console | You need a working key before you remove anything |
| 2 | Deploy the application using the new key | Update env vars and any secret store, then confirm traffic flows |
| 3 | Disable or delete the compromised key | Google's docs are explicit: don't delete the old key until the new one is fully active, to avoid downtime |
| 4 | Audit usage: billing reports and API usage in AI Studio and Cloud console | The old key's spend is still on your account |

One safety net for step 3: a deleted Google Cloud API key can be undeleted (restored) within **30 days** of deletion. After that, it is gone.

## What you can and cannot audit afterwards

This is where expectations usually break. The Gemini Developer API (`generativelanguage.googleapis.com`) reports **aggregate** project and key usage metrics — not Cloud Audit Logs of type `DATA_READ`, not caller IP addresses (`callerIp`), not user-agent telemetry in Cloud Logging. In other words: you can see that usage happened and what it cost, but not who sent a given request. If you need per-request audit logs, IAM, or VPC Service Controls, Google's answer is the Gemini platform API (`aiplatform.googleapis.com`) instead.

Three practical places to look on the Developer API:

- **Billing → Reports**, filtered to the Gemini API service and grouped by SKU. That gives you the shape of the spike and the day it starts.
- **The AI Studio Usage page**, grouped by API key.
- **The "(unknown keys)" bucket.** Anything Google cannot match to a named key lands there: keys deleted more than 30 days ago, keys created without a display name, and requests made with other credentials such as OAuth. Seeing entries there is not by itself proof of theft.

Set **billing alerts** in the Cloud console before you need them — that is the one control Google lists under secret-management best practice.

## Make the next leak cheap

Google has spent 2026 tightening what a leaked key can even do. The mechanics, from its own docs:

- **Standard vs auth keys.** Standard keys only identify a project, not a caller. Since **May 28, 2026**, every new key created in AI Studio is an **auth key**: bound to a Google Cloud service account, restricted to the Generative Language API (Gemini API) by default, and — the phrase in the docs — offering "fast-acting leaked key enforcement."
- **Unrestricted standard keys are rejected** by the Gemini API. Restricted ones keep working. Unrestricted keys caught dormant since **May 7, 2026** show a Blocked tag.
- **Restrict to the Gemini API only** in AI Studio: on the API Keys page, hover the "Unrestricted" label, "Add restrictions", then "Restrict key". This needs `apikeys.keys.update` on the project. If the key is shared with other Google APIs, you restrict it in the Cloud console instead — and after that, Gemini requests with it fail, so you need a separate Gemini key.
- **Origin restrictions** (IP ranges, HTTP referrers, Android/iOS app ID) narrow where the key works at all.
- **Never** embed a key in client-side code in production; Google's guidance is a backend proxy. Env vars locally, Secret Manager in production.

One timing gotcha when you create an auth key: they can take **up to one minute to activate**. An immediate `401 UNAUTHENTICATED` is expected — wait and retry.

## If you call through a relay, the equivalent controls

On a relay like Poixe AI (`https://api.poixe.com` for Anthropic Messages, `https://api.poixe.com/v1` for OpenAI-format calls), the Google key lives on the relay, not in your app. What you hold is a token, and it carries its own blast radius controls:

| Control | What it does |
|---|---|
| Authorized quota (USD) | Caps total spend for that token; hitting it disables the token while the account balance stays intact |
| Expiration | Short-lived tokens for tests |
| Rate limits | Per-token request rate (M requests per N seconds) |
| Model restrictions | Limits the token to a subset of models |
| Disable / delete | Stops calls immediately; deletion is permanent |

Poixe also does its own defensive locking. If its platform decides a token looks leaked, the response is a `403` whose body is generated by the system, not by an upstream vendor:

```json
{"error":{"message":"Token locked due to a potential leak. Please generate a new token to continue. ...","type":"forbidden","source":"system"}}
```

Only the locked token stops working — the account and its balance are unaffected, and other tokens keep running. The fix is the same shape as Google's: create a new token, replace it, delete the old one. And unlike the Gemini Developer API, the relay keeps request logs: `poixe.com/log` shows billed requests for the **most recent 3 days** with token name, requested and processed model, token counts, cost, latency, and request origin (IP) in the detail view — filterable by token name.

![Poixe Docs: Token restrictions — rate limits and model restrictions for a token](../../../assets/images/blog/gemini-api-key-leaked-2.png)

*Poixe's token restrictions page, captured 2026-12-30: per-token rate limits and model restrictions. Source: docs.poixe.com.*

## Quick reference

| Symptom | Cause | Fix |
|---|---|---|
| `403 PERMISSION_DENIED`, "Your API key was reported as leaked" | Google blocked the key after detecting public exposure | New key, redeploy, delete old, audit billing |
| `403` with `"source": "system"`, "Token locked due to a potential leak" | Relay-side defensive lock on the token | New token from the dashboard; account balance unaffected |
| `401 UNAUTHENTICATED` right after creating an auth key | Auth keys can take up to a minute to activate | Wait a minute, retry |
| `400` "API key not valid" | Wrong key, or an env var that still holds an old one | Check which key the shell or `settings.json` exports |

The pattern in both services is the same: the provider decided, the key is dead, and your only real lever is how much the dead key could have spent. That is a one-time setup question — a quota, an expiry, a model list — and it is worth doing before, not after, you get the 403.

## Sources

- Google AI Studio, "Using Gemini API keys" (key types, restrictions, leak response checklist, auth keys): https://aistudio.google.com/docs/api-key
- Google AI Studio, "Troubleshoot AI Studio" (leaked or blocked keys, the 403 message, blocked keys): https://aistudio.google.com/docs/troubleshooting
- Google Cloud, "Respond to abuse notifications and warnings" (compromised API keys): https://docs.cloud.google.com/docs/security/respond-to-abuse-misuse
- Google Cloud, "Authenticate by using API keys" (restrictions, undelete within 30 days): https://docs.cloud.google.com/docs/authentication/api-keys
- Poixe Docs, "Create a Token" (quota, expiry, rate limits, model restrictions): https://docs.poixe.com/en/docs/dashboard/create-tokens
- Poixe Docs, "Token Locked (403)": https://docs.poixe.com/en/api-reference/introduction/errors/common/token-locked
- Poixe Docs, "View logs" (3-day retention, fields, request origin): https://docs.poixe.com/en/docs/dashboard/logs
- Poixe AI pricing (official price × 0.8, $5 minimum top-up): https://poixe.com/pricing
