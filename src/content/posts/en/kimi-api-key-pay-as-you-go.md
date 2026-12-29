---
title: "Kimi API key: how to get one on the pay-as-you-go platform, the $1 top-up and the tier limits (December 2026)"
pubDatetime: 2026-12-29T21:25:00Z
modDatetime: 2026-12-29T21:25:00Z
description: "The Kimi API platform is not the Kimi Code membership. Where the key lives, the base URL, the $1 minimum top-up and $5 voucher, the six rate-limit tiers, what K3.2 Flash costs per million tokens, and the price gap versus a relay at 20% off."
tags: [kimi, api-key, pricing, moonshot]
draft: false
ogImage: "../../../assets/images/blog/kimi-api-key-pay-as-you-go-cover.png"
---

![Kimi Open Platform docs page Recharge and Rate Limiting with the six-tier table](../../../assets/images/blog/kimi-api-key-pay-as-you-go-cover.png)

*Kimi's Recharge and Rate Limiting page, captured 30 December 2026 (CST). Tiers are set by cumulative top-up.*

There are two things called "Kimi API key" in circulation. One comes with a Kimi Code membership, starts at a monthly subscription and only works on coding endpoints; the other is a plain pay-as-you-go key from the Kimi API Platform, where you top up a balance and pay per million tokens. This article is about the second one: how to get it, how little you can put in, and what the balance actually buys.

## What the platform key is not

The Kimi API Platform (platform.kimi.ai) bills on demand with no subscription — Moonshot's own product comparison page says so explicitly. Kimi Code, the coding subscription, is a separate product with its own key and base URLs; that one is covered in the [Kimi Code API key guide](https://poixeai.github.io/blog/posts/en/kimi-code-api-key/). If you just want to call `kimi-k3.2-flash` from a script, an agent or Claude Code, the platform key is the right object.

## How to get the key

1. Sign in at https://platform.kimi.ai/ and open **API Keys** in the console: https://platform.kimi.ai/console/api-keys
2. Create a key and copy it — it is shown once.
3. Put it in an environment variable instead of source code:

```bash
export MOONSHOT_API_KEY="YOUR_KIMI_API_KEY"
```

4. Point the client at `https://api.moonshot.ai/v1`:

```python
base_url="https://api.moonshot.ai/v1"
```

5. Pick a model ID from the current list: `kimi-k3.2-flash`, `kimi-k3.1-pro`, `kimi-k3.1-pro-highspeed`, `kimi-k3`.

The same key works with Chat Completions, Responses and Messages APIs, and with the OpenAI or Anthropic SDKs, so an existing Claude Code or Codex setup only needs the base URL, key and model swapped.

## The $1 top-up and the $5 voucher

A new account needs a balance before any call succeeds, and the minimum top-up is **$1** — much lower than the $5 floor most relays use. Moonshot adds one twist: when cumulative top-ups reach **$5**, you receive a **$5 voucher**. Vouchers do not count toward the cumulative total, so the $5 you get back does not push you into the next tier by itself.

The voucher also means the arithmetic is better than it looks for a first test: $5 in gets you $5 of balance plus $5 of voucher to spend.

## Rate limits are set by how much you topped up

Rate limits follow the account's cumulative recharge amount. The current table from Kimi's own docs:

| User level | Cumulative top-up | Concurrency | RPM | TPM | TPD | Web Search QPS |
|---|---:|---:|---:|---:|---:|---:|
| Tier 0 | $1 | 1 | 3 | 500,000 | 1,500,000 | 1 |
| Tier 1 | $10 | 15 | 100 | 2,000,000 | Unlimited | 3 |
| Tier 2 | $20 | 40 | 100 | 3,000,000 | Unlimited | 5 |
| Tier 3 | $100 | 50 | 200 | 3,000,000 | Unlimited | 10 |
| Tier 4 | $1,000 | 60 | 200 | 4,000,000 | Unlimited | 20 |
| Tier 5 | $3,000 | 100 | 300 | 5,000,000 | Unlimited | 50 |

Four details matter more than the headline numbers:

- **One quota covers every model.** Kimi's docs say rate limits are shared across all models, so a background batch job can starve an interactive session.
- **Quota is charged against `max_completion_tokens`,** not against what the model actually generates: if you set 64k output tokens and get a 300-token answer, the request still counts for 64k. Leaving the field unset counts the model default. For Tier 0 that is a real ceiling: a single 1M-context request is most of your daily 1.5M TPD.
- **429 comes with headers**, `X-RateLimit-Limit`, `X-RateLimit-Remaining` and `X-RateLimit-Reset`, which is what the backoff loop should read.
- **A single request has a 2-hour ceiling.** Past that, Kimi returns 504.

## What 1M tokens cost on the platform

![Kimi platform Model Inference Pricing page showing K3 and K2 tables](../../../assets/images/blog/kimi-api-key-pay-as-you-go-2.png)

*Kimi's Model Inference Pricing page, captured 30 December 2026 (CST). Prices per million tokens, excluding tax.*

| Model | Input | Output | Cached input | Cache write 5m / 1h |
|---|---:|---:|---:|---:|
| `kimi-k3.2-flash` | $0.30 | $1.20 | $0.006 | $0.30 / $0.60 |
| `kimi-k3.1-pro` | $2.00 | $10.00 | $0.20 | $2.00 / $4.00 |
| `kimi-k3.1-pro-highspeed` | $4.00 | $20.00 | $0.20 | $4.00 / $8.00 |
| `kimi-k3` | $3.00 | $15.00 | $0.30 | $3.00 / $6.00 |

Context caching is automatic, defaults to a 5-minute TTL, and cache writes are a separate line item — cached input is 2% of the normal input price, and each hit resets the TTL. Batch inference at 60% of list price is only available for `kimi-k3.1-pro` and `kimi-k3`, not for K3.2 Flash.

## Kimi direct vs a relay at 20% off

On Poixe AI the same Moonshot models are listed at official price minus 20% on a $5 minimum top-up. Checked on 30 December 2026 against `api.poixe.com/v1/models` (188 IDs) and the platform price list:

| Model | Kimi official (in / out) | Poixe list price before discount | Poixe at 8.0 折 |
|---|---:|---:|---:|
| `kimi-k3` | $3.00 / $15.00 | $2.94 / $14.71 | $2.35 / $11.77 |
| `kimi-k2.7-code` | $0.95 / $4.00 | $0.96 / $3.97 | $0.77 / $3.18 |
| `kimi-k3.2-flash` | $0.30 / $1.20 | not listed | — |

Two honest caveats. First, **`kimi-k3.2-flash` was not on the relay** at this snapshot — the only Kimi IDs there were `kimi-k2.5`, `kimi-k2.6`, `kimi-k2.7-code`, `kimi-k2.7-code-highspeed` and `kimi-k3`. If K3.2 Flash is the reason you are here, the Kimi platform is the only place to get it today. Second, the relay's cheap Kimi models are the **K2 generation**, and Moonshot says the entire K2 series will be retired by the end of December 2026 (new registrations were cut off on October 31). Cheap per token, short shelf life.

So the choice depends on the job: the platform's $1 entry and K3.2 Flash pricing are unbeatable for testing a Flash workload, while a relay makes sense if you already pay one bill for Claude, GPT, Gemini and Kimi and want the same key across all of them.

## Three things in the docs worth reading twice

1. **K3.2 Flash always thinks.** Thinking mode cannot be turned off; `reasoning_effort` has five levels (`low`, `medium`, `high`, `xhigh`, `max`) and **defaults to `max`**. Moonshot's own docs warn that the model over-thinks at max — set `low`/`medium`/`high` for everyday work and reserve `xhigh`/`max` for hard tasks, or you pay output tokens for deliberation you did not need.
2. **Cache prefixes match literally.** Any change to the prefix — a timestamp, a random ID, reordered tool definitions — kills reuse, and caches cannot be cleared manually; they expire after the TTL.
3. **K2 is leaving.** `kimi-k2.7-code`, `kimi-k2.7-code-highspeed` and `kimi-k2.6` are already closed to new users and scheduled for retirement at the end of December 2026, with `kimi-k2.5` marked deprecated. Do not start a long-lived project on those IDs.

## Sources

- Kimi API Platform, Quickstart / get your API key: https://platform.kimi.ai/docs/get-your-api-key
- Kimi API Platform, Model Inference Pricing: https://platform.kimi.ai/docs/pricing/chat
- Kimi API Platform, Recharge and Rate Limiting: https://platform.kimi.ai/docs/pricing/limits
- Kimi API Platform, introduction (shared rate limits, 2-hour timeout, 429/504): https://platform.kimi.ai/docs/introduction
- Kimi API Platform, Model List (models, context, deprecations): https://platform.kimi.ai/docs/models
- Kimi API Platform, Context Caching: https://platform.kimi.ai/docs/guide/context-caching
- Kimi K3.2 Flash quickstart (flat pricing, reasoning_effort levels): https://platform.kimi.ai/docs/guide/kimi-k3-2-flash-quickstart
- Poixe AI model list (188 IDs, checked 2026-12-30) and pricing: https://api.poixe.com/v1/models · https://poixe.com/pricing
