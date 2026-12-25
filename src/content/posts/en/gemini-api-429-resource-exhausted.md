---
title: "Gemini API 429 RESOURCE_EXHAUSTED: which limit you hit, when it resets, and the fixes that work (December 2026)"
pubDatetime: 2026-12-25T05:05:00Z
modDatetime: 2026-12-25T05:05:00Z
description: "A Gemini API 429 is four different errors wearing one status code: RPM, TPM, RPD and a spend-based limit. How to tell them apart from the error code, when each resets, how usage tiers raise the ceiling, and the retry handler that clears it — plus what a 429 from a relay like Poixe AI actually means."
tags: [gemini, api-errors, rate-limits, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/gemini-api-429-resource-exhausted-cover.png"
---

![Google AI Studio's Gemini API rate limits documentation page](../../../assets/images/blog/gemini-api-429-resource-exhausted-cover.png)

*Google's Gemini API rate limits doc, screenshot 2026-12-25: RPM, TPM and RPD, applied per project and not per API key.*

`429 RESOURCE_EXHAUSTED` is the first error most Gemini developers meet, and the message is the least helpful part of it. One HTTP status, three documented error codes, four different limits behind them. A retry that works five seconds later tells you something completely different from one that keeps failing until 8am Pacific.

Google's own docs spell out the pieces, so here they are in one place: what each 429 means, which limit owns which reset schedule, how the usage tiers change the ceiling, and what to do when the 429 comes from a relay instead of your own Google project.

## Three error codes, one HTTP status

The Gemini API errors page maps three distinct `error.code` values to HTTP 429. The response body keeps its own error structure instead of returning a single fixed payload:

| error.code | HTTP | Google's description | Suggested fix |
|---|---|---|---|
| `rate_limit_exceeded` | 429 | You have exceeded the per-minute or per-second request or token limit | Wait and retry with exponential backoff |
| `quota_exceeded` | 429 | You have exceeded your daily quota | Wait until the quota resets or request a quota increase |
| `too_many_requests` | 429 | You have made too many requests in a short period of time | Wait and retry with exponential backoff |

Log the `code` field, not just the status — it is the only hint in the response that separates "slow down for ten seconds" from "come back tomorrow". On the Live API the same condition shows up as WebSocket close code `1011`, in the same bucket as `500 INTERNAL` and `503 UNAVAILABLE`.

## Four limits behind the 429

Google measures rate limits across three request dimensions, then adds a fourth that is denominated in dollars:

| Limit | What it counts | Window / reset | First thing to change |
|---|---|---|---|
| RPM | Requests per minute | Rolling minute | Pace requests, add backoff |
| TPM | Input tokens per minute | Rolling minute | Shorten context, stop resending long prompts |
| RPD | Requests per day | Resets at midnight Pacific time | Spread work, move to a model with higher RPD |
| Spend-based | Dollar value of tokens | Rolling 10-minute window | Smaller context and shorter outputs |

A few rules that cause most of the confusion:

- **Per project, not per API key.** Google states limits are applied per project. Minting a second key in the same project changes nothing.
- **Any one dimension can fail you.** The docs use the example of a 20 RPM limit: the 21st request fails even if TPM is well under its ceiling.
- **Cached input tokens count toward TPM at 1:1, but toward the spend limit at the discounted cached rate.** Long system prompts with prompt caching are cheap in dollars, still expensive in TPM.
- **Some limits are model- or tool-specific.** Image models carry images-per-minute (IPM); some models have tokens per day (TPD); Grounding with Google Search on Gemini 3 and newer defaults to 1,500 RPD per project on the Gemini Developer API.
- **Preview models are tighter.** The docs say rate limits are more restricted for experimental and preview models, and that specified limits are not guaranteed.

Spend-based limits depend on billing history and usage tier: Free is listed as N/A, Tier 1 caps at $10 per 10 minutes, Tier 2 and Tier 3 both at $200. Hitting one also returns `429 RESOURCE_EXHAUSTED`, and Google's advice is to wait, shrink expensive requests, and ask for an increase if it persists.

## Usage tiers: how the ceiling rises

| Tier | Prepay qualification | Postpay qualification | Tier spend cap |
|---|---|---|---|
| Free | Active project or free trial; some projects need verification | Same as Prepay | N/A |
| Tier 1 | Set up billing and make the minimum Prepay purchase (usually $5) | Set up and link an active billing account | $250 |
| Tier 2 | $100 total added to Prepay | Paid $100 + 3 days since first payment | $2,000 |
| Tier 3 | $1,000 total added to Prepay | Paid $1,000 + 30 days since first payment | $20,000–$100,000+ |

Upgrades are automatic once the criteria are met. Free to Tier 1 is usually instant, later tiers usually reflect within 10 minutes, and card payments clear right away while bank transfers can take days. Beyond Tier 3 there is a request form, with no guarantee of approval. The live per-model RPM/TPM/RPD numbers are only shown in AI Studio — the docs page links to the rate-limit dashboard instead of printing a static table.

## When the 429 isn't coming from your Google project

If you call Gemini through a relay, the tier table above does not govern your requests, because your key is not tied to a Google project. Poixe AI's rate-limits page describes its own system as a global per-user quota: all models and endpoints share one allowance, tied to your account allowance and benefits, and it updates immediately when that changes.

![Poixe AI documentation page on rate limits](../../../assets/images/blog/gemini-api-429-resource-exhausted-2.png)

*Poixe AI's rate limits page, screenshot 2026-12-25: one global per-user quota rather than per-model limits.*

Its advice is the same shape as Google's — exponential backoff, queue or throttle concurrency, contact the team for high-concurrency quotas — with one difference worth bookmarking: the error response headers. Every formatted non-200 response carries `Poixe-Error-Source` (`system` or `upstream`) and `Poixe-Request-Id`. If `source` is `upstream`, the vendor's error was passed back, and Poixe's docs say brief overload and rate-limit errors may already be retried automatically. If it says `system`, look at your account and token state instead. Request IDs are what support asks for first.

As of 2026-12-25 the `/v1/models` list has 188 IDs, 20 of them `gemini-*`, all priced at 0.8× the vendor's list rate:

| Model ID | Input $/M (list → Poixe) | Output $/M (list → Poixe) |
|---|---|---|
| `gemini-3.1-flash-lite` | 0.25 → 0.20 | 1.50 → 1.20 |
| `gemini-3.8-flash` | 0.75 → 0.60 | 3.75 → 3.00 |
| `gemini-helium` | 1.50 → 1.20 | 7.50 → 6.00 |
| `gemini-4-neon` | 3.00 → 2.40 | 15.00 → 12.00 |
| `gemini-4-carbon` | 4.00 → 3.20 | 20.00 → 16.00 |

Prices read from `backend.poixe.com/api/tool/price_v2` on 2026-12-25; the discounted column is the `price_config` value times the 0.8 level multiplier. Top-ups start at $5.

## A retry handler that respects 429s

Most "429 fixes" are just a loop that sleeps. The parts that matter are which statuses you retry, how long you wait, and noticing when a 429 is daily rather than per-minute:

```python
import random, time
from openai import OpenAI

client = OpenAI(base_url="https://api.poixe.com/v1", api_key="YOUR_KEY")

def ask(model: str, prompt: str, tries: int = 5):
    for i in range(tries):
        try:
            return client.chat.completions.create(
                model=model,
                messages=[{"role": "user", "content": prompt}],
                max_tokens=512,
            )
        except Exception as e:
            status = getattr(e, "status_code", None)
            if status not in (429, 500, 502, 503, 504) or i == tries - 1:
                raise
            wait = min(60, 2 ** i) + random.random()
            print(f"{status} — retrying in {wait:.1f}s")
            time.sleep(wait)
```

- Do not retry 400, 401 or 403 — those are request and auth errors, and retrying only burns quota.
- Keep the same request ID in your logs; the `Poixe-Request-Id` header is the support handle if a 429 turns into a ticket.
- If the backoff finishes and the 429 is still there after several minutes, it is probably `quota_exceeded` (RPD) rather than RPM. Retrying harder will not help; check AI Studio's rate-limit view or wait for the Pacific midnight reset.

## Quick answers

- **Does a new API key reset the quota?** No. Limits are per project, not per key.
- **Why does my ceiling not match the docs?** Limits depend on the model, your tier and whether it is a preview model, and Google notes they are not guaranteed. AI Studio shows the live numbers.
- **429 or 503?** 429 is a limit you hit; `503 UNAVAILABLE` is capacity on Google's side (see our [Gemini API 503 guide](/blog/posts/en/gemini-api-error-503-unavailable/)).
- **Still 429 after upgrading?** Tier upgrades can lag by minutes (or days for bank transfers), spend-based limits are evaluated on a rolling 10-minute window, and TPM is a separate wall from RPM.
- **Calling from a relay and Google's dashboard is quiet?** The 429 may be the relay's own account or its upstream pool. Read `Poixe-Error-Source` first, and note that Poixe also returns an HTML page instead of JSON if a request runs past its 120-second timeout — that one is not a 429.

## Sources

- Google AI Studio — Rate limits: https://ai.google.dev/gemini-api/docs/rate-limits
- Google AI Studio — API errors: https://ai.google.dev/gemini-api/docs/api-errors
- Google AI Studio — Troubleshooting guide: https://ai.google.dev/gemini-api/docs/troubleshooting
- Poixe AI docs — Rate Limits: https://docs.poixe.com/en/docs/models-pricing/rate-limits
- Poixe AI docs — Errors overview: https://docs.poixe.com/cn/api-reference/introduction/errors/overview
- Poixe AI docs — Upstream errors: https://docs.poixe.com/cn/api-reference/introduction/errors/upstream
- Poixe AI pricing: https://poixe.com/pricing · model list: https://api.poixe.com/v1/models (188 IDs, checked 2026-12-25) · price table: `backend.poixe.com/api/tool/price_v2` (snapshot 2026-12-25)
