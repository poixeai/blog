---
title: "OpenAI API 429 insufficient_quota: it is a billing error, not a rate limit — the five codes and how to fix each (December 2026)"
pubDatetime: 2026-12-25T06:05:00Z
modDatetime: 2026-12-25T06:05:00Z
description: "An OpenAI 429 with insufficient_quota is a billing state, not throttling. OpenAI's December 2026 docs split it into five codes — credit_balance_exhausted, three *_spend_limit_exceeded codes and organization_usage_limit_exceeded — each with its own fix. How to tell them apart from a real rate limit, why ChatGPT Plus does not fund the API, and what a 429 from a relay like Poixe AI means."
tags: [openai, api-errors, billing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/openai-api-429-insufficient-quota-cover.png"
---

![OpenAI Developers error codes page, 25 December 2026](../../../assets/images/blog/openai-api-429-insufficient-quota-cover.png)

*OpenAI's Error codes page on 25 December 2026: six 429 rows, and only two of them are about sending requests too fast.*

A `429` carrying `insufficient_quota` is the most misread error in the OpenAI API. The status code says "slow down", the error says "you have no quota", and your SDK raises the same `RateLimitError` for both. Retrying does nothing at all.

OpenAI's error-code guide now lists **six separate 429 rows**, and only two are rate limits. Here is how to tell them apart in half a minute, what each code wants you to change, and the billing defaults that cause most of these.

## A 429 is two different errors wearing one status code

| | Rate limit | Billing / quota |
|---|---|---|
| HTTP status | 429 | 429 |
| `error.type` | `rate_limit_error` | often still `insufficient_quota` |
| `error.code` | `rate_limit_exceeded`, `slow_down` | `credit_balance_exhausted`, `*_spend_limit_exceeded`, `organization_usage_limit_exceeded` |
| `Retry-After` header | Usually present — honour it | Meaningless |
| Does retrying help? | Yes | No |
| Clears by itself? | Within seconds | Only at the monthly reset, for spend limits |

OpenAI's guidance is blunt: "Retrying billing, spend, or quota errors won't restore API access. Update the relevant credits or limits before sending another request." The docs also warn that the broader `error.type` can still read `insufficient_quota` for several different billing conditions, so branch on `error.code`, not on the type.

## The five billing codes and the one setting each wants

| `error.code` | What it means | Fix | Where |
|---|---|---|---|
| `credit_balance_exhausted` | The organization has no prepaid credits left | Add credits (minimum purchase $5, default $10) | Organization billing |
| `organization_spend_limit_exceeded` | The organization reached an enforced monthly hard spend limit | Raise or remove the org spend limit, or wait for the monthly reset | Organization → Limits |
| `project_spend_limit_exceeded` | One project reached its own hard limit | Raise or remove that project's limit — other projects keep working | Project settings → Limits |
| `api_key_spend_limit_exceeded` | The API key reached its monthly hard limit | Raise or remove the key's limit, or wait for the reset — other keys keep working | API key settings |
| `organization_usage_limit_exceeded` | The organization reached the usage limit OpenAI assigned it | Request a higher approved usage limit | Organization → Limits |

The two rate-limit codes keep the old advice: `rate_limit_exceeded` → reduce request or token rate and wait at least `Retry-After` when it is present; `slow_down` → cut traffic and ramp it up gradually.

![OpenAI's Spend limits guide: spend alerts versus hard spend limits](../../../assets/images/blog/openai-api-429-insufficient-quota-2.png)

*Spend alerts only notify; hard spend limits return a 429 with an organization, project or API key code. Screenshot 25 December 2026.*

## The retry loop that makes it worse

The official SDKs raise `RateLimitError` for every one of these. If your worker treats every `RateLimitError` as transient, it will hammer a billing problem at full speed until the queue drains or the alert fires. Read the code first:

```python
import openai
from openai import OpenAI

BILLING_CODES = {
    "credit_balance_exhausted",
    "organization_spend_limit_exceeded",
    "project_spend_limit_exceeded",
    "api_key_spend_limit_exceeded",
    "organization_usage_limit_exceeded",
}

client = OpenAI()

try:
    response = client.responses.create(model="gpt-6.2-sol", input=prompt)
except openai.RateLimitError as err:
    code = getattr(err, "code", None) or ""
    if code in BILLING_CODES or err.type == "insufficient_quota":
        alert_billing_owner(code)   # a human has to act; retrying cannot help
        raise
    backoff_and_retry(err)          # a real rate limit, safe to retry
```

## Why this lands on people who never set a limit

- **ChatGPT is a separate balance.** A ChatGPT Plus or Pro plan does not fund the API. OpenAI's prepaid-billing help page says a ChatGPT balance "is separate and can't be used for API purchases". New API accounts start on prepaid billing.
- **The minimum credit purchase is $5** (default $10), and auto-reload is switched on by default during setup. When the balance drains, the next request is `credit_balance_exhausted`.
- **Purchased credits expire after one year** (180 days for credits bought in Japan after 13 November 2026) and are non-refundable outside narrow exceptions.
- **A negative balance is not an instant stop.** Usage processed while the balance runs out can land as a negative balance, which is deducted from your next purchase.
- **Hard-limit enforcement is not instantaneous.** OpenAI says recorded spend can slightly exceed the configured amount before the limit takes effect.

Usage tiers set the monthly usage limit OpenAI assigns you; that number is separate from spend limits you configure yourself:

| Tier | Qualification | Monthly usage limit |
|---|---|---|
| Free | User in an allowed geography | $100 |
| Build | $5 in total credit purchases | $500 |
| Launch | $100 in total credit purchases | $5,000 |
| Grow | $500 in total credit purchases | $200,000 |

## When the 429 comes from a relay

If your key belongs to a gateway rather than OpenAI — Poixe AI's OpenAI-compatible base is `https://api.poixe.com/v1`, and Anthropic Messages uses `https://api.poixe.com` without `/v1` — read the response headers before touching your code. Poixe labels the source: `Poixe-Error-Source: system` means the platform itself rejected the request (balance, expired token, permissions) with a fixed JSON body, and those are never worth retrying; `Poixe-Error-Source: upstream` means the model provider's error, including an upstream rate limit, was passed through in its own protocol shape. Fix the account, or back off — but never retry a billing code.

To check who is at fault, send one minimal request and log the status, `error.code` and `Poixe-Request-Id`. Poixe listed **188 model IDs** on 25 December 2026, prices at **20% off list** (8 折) and starts top-ups at **$5**.

## FAQ

**Does waiting fix insufficient_quota?** No. Only adding credits, raising the reached limit, or the monthly reset does. Only `rate_limit_exceeded` and `slow_down` are time-based.

**I just paid for ChatGPT Plus — why is the API still refusing requests?** They are different billing systems. Buy API credits inside the API organization's billing settings.

**Which codes should I alert on?** All five billing codes above. For `organization_usage_limit_exceeded`, only OpenAI can raise the ceiling.

## Sources

- [OpenAI API: Error codes](https://developers.openai.com/api/docs/guides/error-codes) — the six 429 rows and the "retrying won't restore access" note (read 25 December 2026)
- [OpenAI API: Rate limits](https://developers.openai.com/api/docs/guides/rate-limits) — usage tiers and `Retry-After` semantics
- [OpenAI API: Spend limits](https://developers.openai.com/api/docs/guides/spend-limits) — hard-limit behaviour and per-scope codes
- [OpenAI Help Center: Troubleshooting API rate limits and 429 errors](https://help.openai.com/en/articles/5955604-troubleshooting-api-rate-limits-and-429-errors)
- [OpenAI Help Center: Setting up and managing prepaid API billing](https://help.openai.com/en/articles/8264644-setting-up-and-managing-prepaid-api-billing) — $5 minimum, one-year expiry, ChatGPT balance separation
- Poixe docs: [system errors](https://docs.poixe.com/cn/api-reference/introduction/errors/system) · [upstream errors](https://docs.poixe.com/cn/api-reference/introduction/errors/upstream)
- Poixe AI: [model list](https://api.poixe.com/v1/models) (188 IDs) · [pricing](https://poixe.com/pricing)
- Related on this blog: [Poixe API errors decoded](/blog/posts/en/poixe-api-errors-timeout-troubleshooting/) · [Gemini API 429 RESOURCE_EXHAUSTED](/blog/posts/en/gemini-api-429-resource-exhausted/)
