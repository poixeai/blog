---
title: "Openference free API: 2 free models, a $1 balance gate and streaming-only calls (December 2026)"
pubDatetime: 2026-12-29T13:20:00Z
modDatetime: 2026-12-29T13:20:00Z
description: "Openference serves 2 free models right now: DeepSeek-V4.1-Flash-1214-Free until January 31, 2027 and Qwen4-35B-A3B-Uncensored-Free until December 31, 2026. Free calls need a $1 credit balance and stream=true — here is the exact rule set, the error codes, and how it compares to Poixe's 106 free names."
tags: [free-llm-api, api-gateway, deepseek, api-pricing, openrouter-alternative]
draft: false
ogImage: "../../../assets/images/blog/openference-free-api-cover.png"
---

![Openference free AI API page: two free models with their last free days](../../../assets/images/blog/openference-free-api-cover.png)

*Openference's free AI API page on December 29, 2026: two free model IDs, each with a published last free day in UTC. Screenshot by the author.*

Openference is one of the newer LLM gateways: one key, an OpenAI-compatible and an Anthropic-compatible endpoint, 76 models from 16 providers on its catalog page. Like everybody else in December 2026 it has a free tier — but the free tier has three gates that its own pricing page does not put in the headline.

Here is what actually happens when you try to use it, checked against Openference's own pages on December 29, 2026, and how it stacks up against Poixe's free models.

## What the free tier actually is

Two model IDs are free to call today:

| Model ID | Context | Vision | Tools | Last free day (UTC) | Beijing time |
| :--- | ---: | :--- | :--- | :--- | :--- |
| `DeepSeek-V4.1-Flash-1214-Free` | 1.0M | Yes | Yes | 31 Jan 2027 | Feb 1, 07:59 |
| `Qwen4-35B-A3B-Uncensored-Free` | 512K | Yes | Yes | 31 Dec 2026 | Jan 1, 07:59 |

Two earlier ones are already gone: `GLM-5.3-Flash-Free` ended December 4, and `DeepSeek-V4.1-Flash-1017-Free` ended December 22. That is the pattern — the free window is per model, not per account. When a model's last day passes, it is removed from `GET /v1/models` and `404 free_model_ended` comes back before any usage is counted. Already-retired IDs answer `404 model_retired`, and nothing is forwarded automatically.

Base URL is `https://api.openference.com/v1`. OpenAI format lives at `/v1/chat/completions`, Anthropic format at `/v1/messages`, plus `/v1/responses`, `/v1/embeddings` and `/v1/models`.

## Three gates before your first free token

**1. You need at least $1 on the balance.** An account without a subscription must hold a credit balance of at least $1 to call a free model. Below that, the request returns `402` with the code `free_model_requires_credits`. Free calls never spend that dollar — it is a deposit, not a charge. Minion, Boss and Teams subscribers skip the requirement.

**2. Streaming only.** Free models answer only when `stream: true`. Send a normal non-streaming request and you get `400 streaming_required`. This is the gate most people hit first, because every SDK defaults to streaming off.

**3. One shared 30 RPM counter.** Free models share a 30 requests/minute ceiling with your paid requests on the same account counter. Hit an in-flight cap and you get a `429` that clears when a request finishes; hit the daily allowance and you get `429 daily_usage_exceeded` with a `resets_at` timestamp.

A minimal call that clears all three:

```bash
curl -N https://api.openference.com/v1/chat/completions \
  -H "Authorization: Bearer $OPENFERENCE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"DeepSeek-V4.1-Flash-1214-Free","stream":true,
       "messages":[{"role":"user","content":"Say hello"}]}'
```

## Plans and paid rates, for context

| Plan | Price | Included usage |
| :--- | ---: | :--- |
| Free | $0/month | none — pay per token from credits |
| Minion | $20/month | $60/month in usage |
| Boss | $80/month | $180/month, no 5-hour limit |

Credits bought at checkout carry a **5% processing fee**, per the pricing page. The plans page and the pricing page also disagree slightly on one number: the plans docs list DeepSeek V4.1 Flash cached read at **$0.006**, the pricing page lists **$0.01**. And Openference's DeepSeek page says `DeepSeek-V4.1-Flash-1214` is 50% off between 14:00 and 24:00 UTC, with an `off_peak` object in `/v1/models` carrying the `windows_utc` schedule — so the same request costs different amounts depending on the hour.

## Free tier: Openference vs Poixe

![Openference Plans & Usage docs: Free, Minion, Boss, and the $1 balance rule for free models](../../../assets/images/blog/openference-free-api-2.png)

*The free-model rules live in the docs, not on the landing page: a $1 balance, 30 RPM, streaming required. Screenshot by the author.*

| | Openference | Poixe AI |
| :--- | :--- | :--- |
| Catalog | 76 models, 16 providers | 188 model IDs |
| Free models | 2, each dated | ~106 names (57%+), 80 callable `:free` IDs as of Dec 27 |
| Free ID format | exact ID, e.g. `DeepSeek-V4.1-Flash-1214-Free` | `<model>:free`, e.g. `gpt-4o-mini:free` |
| What free asks for | ≥$1 balance (or a plan) + `stream: true` | account balance, quota buckets |
| Rate limit | 30 RPM shared with paid traffic | 2 / 20 / 10 / 20 RPM by bucket, 4,000-token input cap |
| Expiry | published per model | none published; a runtime flag |
| Discount | list price | 20% off list (0.8 multiplier) |
| Minimum money in | $1 balance, +5% fee on credits | $5 top-up |

Price check on the paid side, per million tokens, list price versus Poixe after its 0.8 multiplier:

| Model | Openference in/out | Poixe in/out |
| :--- | ---: | ---: |
| DeepSeek V4.1 Flash | $0.30 / $1.20 | $0.2388 / $0.9552 |
| Kimi K3 | $3.00 / $15.00 | $2.352 / $11.768 |
| GPT-6.1 Terra | $1.00 / $5.00 | $0.80 / $4.00 |
| Claude Fable 5.2 | $8.00 / $40.00 | $6.40 / $32.00 |

## Who should use which

If you want one genuinely free model with a published expiry, a 1M context and tool calling, Openference's `DeepSeek-V4.1-Flash-1214-Free` is the cleaner deal: $1 parked on the account, streaming on, 30 RPM, and it runs to January 31. The Qwen4 uncensored one dies on December 31 UTC, so do not build on it this week.

If you need breadth — Claude, Gemini, Grok, Qwen3 — or you do not want to keep a balance on a second gateway, Poixe's free list is four times wider, but its free IDs are messier: the `:free` suffix is required, the model list endpoint shows none of them, and each request is capped at 4,000 input tokens.

Two pitfalls that apply to both: free models disappear without migration, so keep a paid fallback in your config; and both gateways count free traffic on the same rate-limit counter as paid traffic, so a burst of paid requests can starve your free calls.

## Sources

- Openference Free AI API — https://openference.com/free-ai-api
- Openference model page, DeepSeek-V4.1-Flash-1214-Free — https://openference.com/models/DeepSeek-V4.1-Flash-1214-Free
- Openference docs, Base URL & Authentication — https://docs.openference.com/getting-started/base-url-auth
- Openference docs, Plans & Usage — https://docs.openference.com/billing/plans
- Openference model catalog (76 models, 16 providers) — https://openference.com/models
- Openference pricing — https://openference.com/pricing
- Poixe AI pricing — https://poixe.com/pricing
- Poixe docs, Model Pricing — https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe free models list (free IDs, quotas, 4,000-token cap) — https://poixeai.github.io/blog/posts/en/poixe-free-models-list-2026/
- `GET https://api.poixe.com/v1/models` and `GET https://backend.poixe.com/api/tool/price_v2`, checked 2026-12-29
