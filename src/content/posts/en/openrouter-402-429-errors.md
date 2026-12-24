---
title: "OpenRouter 402 and 429 errors: what each code means and how to fix it (December 2026)"
pubDatetime: 2026-12-25T02:10:00Z
modDatetime: 2026-12-25T02:10:00Z
description: "OpenRouter 402 and 429 read from the official docs: the three separate causes of a 402 (balance, per-key cap, in-flight spending budget), the :free caps of 20 requests per minute and 50 or 1,000 per day, when Retry-After is missing, and the three-line base_url switch to a relay that bills at 0.8x official list."
tags: [openrouter, api-errors, api-gateway, pricing]
draft: false
ogImage: "../../../assets/images/blog/openrouter-402-429-errors-cover.png"
---

![OpenRouter API docs, Errors and Debugging: the error response shape and status codes](../../../assets/images/blog/openrouter-402-429-errors-cover.png)

*Screenshot: openrouter.ai/docs/api_reference/errors-and-debugging, captured 2026-12-25.*

A 402 sitting inside a retry loop and a 429 after a night of cheap `:free` calls look like the same kind of failure, and neither is fixed by "try again". OpenRouter's own docs split the problem into three limit systems — credit, budget and rate — and each one talks back with a different status code, a different header and a different fix. Here is the whole thing in one page, straight from the December 2026 docs.

## The error shape, and the 200s that are still errors

OpenRouter returns `{ error: { code, message, metadata? } }` with the HTTP status matching `error.code`. Two things trip people up:

- If the request was accepted and the failure happened while the model was producing output, the HTTP status is `200` and the error is in the body — at `response.error` or on `choices[0].error` next to partial content.
- In a stream, a rate limit hit mid-generation arrives as an SSE event with `finish_reason: "error"` instead of an HTTP 429, because the 200 was already sent.

So a client that only looks at `response.status_code` will happily log "success" and an empty answer.

## Status codes worth memorising

| Code | Meaning per the docs |
|---|---|
| 400 | Bad request: invalid or missing params, CORS |
| 401 | Invalid credentials: expired, disabled or wrong key |
| 402 | Insufficient credits — or the in-flight spending budget |
| 403 | Budget cap, guardrail block, permissions or moderation |
| 408 | Request timed out |
| 429 | Rate limited |
| 502 | Chosen model is down or returned an invalid response |
| 503 | No available provider meets your routing requirements |

## 402 is not only "your balance is zero"

Three separate things produce a 402:

1. **Account balance** at or below zero — this also blocks free models.
2. **The key's own credit cap** (`limit`, `limit_remaining` in `GET /api/v1/key`).
3. **In-flight spending budget.** OpenRouter bills a request when it finishes, so it reserves an up-front estimate of every paid request that is running or recently completed. That total is capped at a fraction of your balance, and the fractions and ceilings are dynamic and unpublished. It does not apply to free models, pure BYOK traffic, or enterprise/subscription/invoice accounts.

Don't guess which one hit you. The error's `metadata.limit_source` tells you:

| `limit_source` | What it means | What fixes it |
|---|---|---|
| `openrouter_credits` | Balance can't cover the request, or one request is too expensive for the budget | Add credits, or shrink the request |
| `openrouter_key_limit` | That key's own cap is spent | Raise the key limit |
| `openrouter_in_flight_budget` | Other requests filled the budget; balance is fine | Wait for `Retry-After`, then retry |

Only the in-flight case is a wait-and-retry. A 402 without a `Retry-After` header is not. Every one of those errors also carries a `remedy_hint` string — the docs say to branch on `limit_source`, not on the hint text.

Two endpoints give you the numbers before you hit a wall: `GET /api/v1/key` returns `usage`, `usage_daily`, `limit_remaining`, `budgets`, `effective_budget` and `free_model_daily_requests`; `GET /api/v1/credits` returns `total_credits` and `total_usage` (remaining is the difference). The second needs an account-level management key or an admin's personal key and returns 403 otherwise. Everything is in USD.

Spend caps set by an org — guardrail budgets, workspace budgets — come back as **403**, not 402. The message ends with "$X of $Y used; resets <ISO instant>." Windows are UTC: daily at 00:00 UTC, weekly on Monday 00:00 UTC, monthly on the 1st.

## 429: three limits, three different waits

| Limit you hit | `Retry-After` | `X-RateLimit-Reset` |
|---|---|---|
| Per-IP burst limits (key management, analytics) | Yes | Yes |
| Free-model and daily key-management limits | No | Yes |
| New-account limits | No | No |
| Provider rate limits on inference | Only when every provider tried sent one | No |

To wait: use `Retry-After` if present, else `X-RateLimit-Reset` (milliseconds since the Unix epoch), else exponential backoff with jitter.

The free-model caps are the ones people argue about, and they are printed plainly in the docs. Model IDs ending in `:free` are limited by how many credits you have bought, all time:

| Credits purchased | Requests per minute | Requests per day |
|---|---|---|
| Less than 10 | 20 | 50 |
| At least 10 | 20 | 1,000 |

The higher daily ceiling kicks in one credit below the threshold (currently 9) to absorb rounding and top-up fees. Key-management writes (create, update, delete keys) have their own 10,000-per-day limit. New accounts also get a temporary per-model requests-per-minute limit on some paid models until a few days after they first add credits; those 429s start with "Rate limit reached: new accounts are limited to…". OpenRouter's FAQ repeats the same numbers: 50 free-model requests a day, 1,000 once you have purchased 10 credits.

The OpenAI, Anthropic, Vercel and OpenRouter SDKs already honour `Retry-After` for the statuses they retry automatically — but none of them retries a 402, so that case is your code's job.

## Fixes that actually work

- **Free variant 429:** buy at least 10 credits (raises the daily cap 20×) or switch to the paid variant, which has no platform-level request cap.
- **Provider-side 429:** add fallback models or relax provider routing so more providers are eligible.
- **402 in-flight:** catch it, read `Retry-After`, retry explicitly. Reduce `max_tokens`, input size or image count so the estimate fits.
- **Mid-stream:** parse `finish_reason: "error"` in SSE, don't just check the status line.
- **Monitoring:** poll `GET /api/v1/key` and watch `free_model_daily_requests` — it shows the daily counter and ceiling, not the per-minute one.

## What a relay changes, and what it doesn't

Every provider has limits; the difference is what you're billed and whether caps are written down. Poixe AI's docs describe rate limits as a per-account global RPM tied to your account tier, with no fixed numbers published — the advice is exponential backoff, a queue in front of the client, contacting the team for higher concurrency, and checking service capacity at poixe.com/model. Billing works differently from OpenRouter: the official model price is computed first, then a platform discount is applied to it (the docs' example is 8折, so $1 of list-price usage deducts $0.80), USD balance. Top-up runs through Stripe — the page lists Link, Visa/Mastercard, ACH, Alipay and WeChat Pay — plus a manual invoice/contract route for companies. Its free page claims 57%+ of the catalogue is free, and `GET https://api.poixe.com/v1/models` returned 188 model IDs on 2026-12-25.

The error formats are the useful part when debugging: Poixe marks platform-side errors with `error.source: "system"` (insufficient balance, expired or disabled token), separate from upstream provider errors. So a "top up" problem and a "retry later" problem are distinguishable in a log line, which is more than a bare 402 gives you.

## Switch in three lines

```bash
# OpenAI-compatible clients
export OPENAI_BASE_URL=https://api.poixe.com/v1
export OPENAI_API_KEY=sk-poixe-...

# Anthropic Messages clients (no /v1 suffix)
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=sk-poixe-...
```

Model IDs are bare — `claude-sonnet-5-5`, `deepseek-v4-pro` — not namespaced with `anthropic/` and dots like OpenRouter's. Pull the current list from `/v1/models` and map the names before moving a config over.

## Sources

- OpenRouter docs, Errors and Debugging: https://openrouter.ai/docs/api_reference/errors-and-debugging (accessed 2026-12-25)
- OpenRouter docs, Limits (credit, budget and rate limits, Retry-After table, free-model caps, 402 handling): https://openrouter.ai/docs/api_reference/limits (accessed 2026-12-25)
- OpenRouter FAQ (5.5% card / 5% crypto purchase fee, 50 → 1,000 free requests): https://openrouter.ai/docs/faq (accessed 2026-12-25)
- Poixe AI docs, rate limits: https://docs.poixe.com/cn/docs/models-pricing/rate-limits.md (accessed 2026-12-25)
- Poixe AI docs, model pricing and 8折 example: https://docs.poixe.com/cn/docs/models-pricing/pricing.md (accessed 2026-12-25)
- Poixe AI docs, billing and top-up: https://docs.poixe.com/cn/docs/dashboard/top-up.md (accessed 2026-12-25)
- Poixe AI docs, error overview (`error.source: system`): https://docs.poixe.com/cn/api-reference/introduction/errors/overview.md (accessed 2026-12-25)
- Poixe AI `GET https://api.poixe.com/v1/models` → 188 IDs, model IDs verified 2026-12-25
