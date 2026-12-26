---
title: "Poixe API rate limits tested: 256 concurrent requests, 1,815 requests/minute, zero 429s (December 2026)"
pubDatetime: 2026-12-26T17:20:00Z
modDatetime: 2026-12-26T17:20:00Z
description: "Poixe's rate-limit docs give no number. We fired 2,845 requests at api.poixe.com — bursts of 256 concurrent, a sustained 1,815 requests/minute, mixed Chat Completions and Anthropic Messages — and collected zero 429s. Here are the latencies, the headers, and the 400 error that will bite you first."
tags: [api-relay, rate-limit, "429", poixe, testing]
draft: false
ogImage: "../../../assets/images/blog/poixe-rate-limit-test-cover.png"
---

![Poixe Docs: Rate Limits page](../../../assets/images/blog/poixe-rate-limit-test-cover.png)

*Poixe's Rate Limits page: a global per-user quota, tied to your account tier, with no number published. Screenshot 2026-12-27.*

Ask "what is the rate limit" in any relay's support channel and you get the same answer: it depends. Poixe's docs say the same thing in more words — rate limits are a **global, per-user quota**, tied to your account allowance and benefits, shared across all models and all endpoints, and there is no per-model quota. No RPM number is printed anywhere.

So we measured it. Between 01:01 and 01:09 CST on **December 27, 2026** we sent **2,845 requests** to `https://api.poixe.com/v1`, in bursts and in sustained runs, on a normal paid account. We never saw a 429. Not once.

## What the docs actually promise

The Rate Limits page lists three key points:

- **RPM** — the maximum number of requests per minute
- **Global quota** — all models and endpoints share one allowance
- **Takes effect immediately** when your allowance or benefits change

Nothing else. No tier table, no burst allowance, no header name to check. The advice when you do hit a limit is to retry with exponential backoff, queue or throttle, or contact the team for a quota review. There is a status page at `poixe.com/model` for capacity.

That is honest, but it leaves you writing a client without knowing whether 30 concurrent requests is fine or reckless.

## The test: bursts, then sustained

Everything below used `gpt-4o-mini` with the same one-line prompt ("Reply with one word: OK") and a 5–8 token cap, so latency isn't distorted by generation length. Requests were fired from a single Linux host through an HTTP proxy, so client-side connection setup is included in the timings.

| Simultaneous requests | All 200? | p50 | p95 | Slowest |
| ---: | :--- | ---: | ---: | ---: |
| 1 | 1 / 1 | 1.83 s | 1.83 s | 1.83 s |
| 4 | 4 / 4 | 1.76 s | 1.83 s | 2.77 s |
| 16 | 16 / 16 | 1.77 s | 1.92 s | 1.93 s |
| 64 | 64 / 64 | 1.58 s | 1.90 s | 3.48 s |
| 128 | 128 / 128 | 1.73 s | 2.03 s | 3.90 s |
| 256 | 256 / 256 | 1.88 s | 2.37 s | 3.80 s |

Two things stand out. First, zero non-200 responses — no 429, no 503, no connection resets. Second, **latency barely moved**: p50 stayed between 1.58 and 1.88 seconds even at 256 simultaneous connections, which is 64× more concurrency than most client scripts will ever throw.

Then we held the pressure for a full minute:

| Load | Requests completed | Errors | p50 | Slowest |
| :--- | ---: | ---: | ---: | ---: |
| 8 workers, 60 s | 433 | 0 | 1.07 s | 2.95 s |
| 32 workers, 60 s | 1,815 | 0 | 1.03 s | 3.05 s |

**1,815 requests in 60 seconds** — roughly 30 requests per second from one account, all HTTP 200, p50 about one second. The documented quota says every model and endpoint shares one allowance, so we also mixed protocols: 64 Chat Completions calls to `gpt-4o-mini` plus 64 Anthropic Messages calls to `claude-haiku-5-5` at the same instant. All 128 returned 200, p50 1.68 s, p95 2.1 s. The global-quota claim held up.

## What the response headers do (and don't) tell you

A normal response carries **no `x-ratelimit-*` headers at all** — no limit, no remaining, no reset, no `retry-after`. What you do get:

- `poixe-request-id` — the ID support will ask for
- `poixe-balancer-model` — the upstream snapshot actually serving you (e.g. `gpt-4o-mini-2024-07-18`)
- `poixe-balancer-provider` — the vendor channel
- pass-through upstream headers, including `openai-processing-ms` on OpenAI channels
- `server: cloudflare`

So you cannot poll your headroom before a burst. You can only handle the failure after it happens — which is why the client-side pattern matters more than the exact number.

## The 120-second wall, and why we couldn't hit it

The error docs describe a second limit that isn't a rate limit: a request that crosses the CDN's forced timeout (**120 seconds**) comes back as an **HTML page, not JSON**. Their advice is to fall back to a secondary endpoint from the Base URL page. The Upstream Errors page adds two useful headers for triage: `Poixe-Error-Source: upstream` and `Poixe-Request-Id`.

![Poixe Docs: Unformatted Errors, CDN timeout page](../../../assets/images/blog/poixe-rate-limit-test-2.png)

*The "Unformatted Errors" page: 120 seconds of CDN timeout can hand you HTML instead of a JSON error. Screenshot 2026-12-27.*

We tried to hit 120 seconds with long outputs. We couldn't, because the relay is fast:

| Model | Output tokens | Wall time | Effective speed |
| :--- | ---: | ---: | ---: |
| deepseek-v4-flash | 8,000 | 17.1 s | ~468 tok/s |
| gpt-5.4-mini | 5,303 | 19.5 s | ~272 tok/s |
| gpt-4o-mini | 840 | 7.5 s | ~112 tok/s |

At those speeds, 120 seconds is 32,000–56,000 output tokens — past the output cap of most models on the gateway. In practice the timeout path is for stalled upstreams, not for long answers, and your parser should still check `content-type` before calling `response.json()`.

## The error that will actually bite you first

Not a 429. During the same session, `gpt-5.4-mini` returned a 400 for a perfectly ordinary request:

```json
{"error": {"message": "Unsupported parameter: 'max_tokens' is not supported with this model. Use 'max_completion_tokens' instead.",
 "type": "invalid_request_error", "param": "max_tokens", "code": "unsupported_parameter"}}
```

Two details worth knowing: the body was served with `content-type: text/plain`, so a strict JSON client that checks the header first will throw before it reads the message; and this class of parameter error is **not** retryable, unlike a 429. Model-specific parameter rules — `max_completion_tokens` on newer GPT models, `seed`/`logprobs` rejected by Gemini on the OpenAI-compatible endpoint — will cost you more debugging time than throttling ever will.

## A client that survives either way

1. **Cap concurrency yourself.** 16–32 in flight is comfortably inside what we measured; go higher only if you've measured your own key.
2. **Retry only 408/409/429/5xx**, with exponential backoff and jitter; never retry a 400.
3. **Check `content-type`** and treat an HTML body as a timeout, not an error message.
4. **Log `poixe-request-id`** on every failure — it's the one thing support can trace.
5. **Watch `poixe.com/model`** when latency jumps; it's the capacity view the docs point to.

## Limits of this test

One account, one cheap model, about eight minutes of traffic, one endpoint host. Free-tier models may be policed differently, and the docs explicitly tie limits to account tier, so your ceiling can differ. What the numbers do show: on a normal paid account at the end of December 2026, Poixe does not rate-limit at the scale where a self-hosted queue would.

## Sources

- [Poixe Docs — Rate Limits](https://docs.poixe.com/en/docs/models-pricing/rate-limits)
- [Poixe Docs — Unformatted Errors (120 s CDN timeout)](https://docs.poixe.com/en/api-reference/introduction/errors/unformatted)
- [Poixe Docs — Upstream Errors (`Poixe-Error-Source`)](https://docs.poixe.com/en/api-reference/introduction/errors/upstream)
- [Poixe Docs — Error Types Overview](https://docs.poixe.com/en/api-reference/introduction/errors/overview)
- [Poixe Docs — Base URL / backup endpoints](https://docs.poixe.com/en/api-reference/introduction/base-url)
- `https://api.poixe.com/v1/models` — 188 model IDs on 2026-12-27 01:00 CST
- Own measurements, 2,845 requests to `https://api.poixe.com/v1/chat/completions` and `/v1/messages`, 2026-12-27 01:01–01:09 CST
- [poixe.com/pricing](https://poixe.com/pricing) — list price with the 0.8 multiplier, $5 minimum top-up
