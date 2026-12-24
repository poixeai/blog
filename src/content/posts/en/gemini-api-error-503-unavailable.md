---
title: "Gemini API error 503 UNAVAILABLE: the retry that works, the three different 429s, and what 402/403 mean (2026)"
pubDatetime: 2026-12-25T05:30:00Z
modDatetime: 2026-12-25T05:30:00Z
description: "A Gemini API 503 UNAVAILABLE is capacity, not your quota. Here is the error body, the exponential-backoff retry Google recommends (SDK reboots: 4 tries, 1s to 60s), why 429 hides three separate limits, what 402 payment_required and 403 permission_denied mean now, and which errors never surface at all."
tags: [gemini-api, api-errors, rate-limit, api-gateway, google-gemini]
draft: false
ogImage: "../../../assets/images/blog/gemini-api-error-503-unavailable-cover.png"
---

![Google AI Studio docs, API troubleshooting: Retry strategy](../../../assets/images/blog/gemini-api-error-503-unavailable-cover.png)

*Screenshot: ai.google.dev/gemini-api/docs/troubleshooting, "Retry strategy", captured 2026-12-25.*

A Gemini API `503 UNAVAILABLE` is the error you meet when Google has no capacity for the model you asked for. It is not your quota, your key, or your parameters. The retry strategy is published; the part people get wrong is treating every Gemini failure as the same problem, because Google now hands out error codes from two different systems depending on which endpoint you call.

## Two Gemini APIs, two sets of error names

Google moved the reference docs to `aistudio.google.com/docs`. The newer **Interactions API** returns `snake_case` codes in `error.code`: `service_unavailable`, `rate_limit_exceeded`, `quota_exceeded`, `too_many_requests`, `payment_required`, `permission_denied`, `deadline_exceeded`. The classic **`generateContent`** endpoint (`POST /v1beta/models/{model}:generateContent`) still returns a numeric `error.code` plus a gRPC-style `error.status` in capitals: `INVALID_ARGUMENT`, `RESOURCE_EXHAUSTED`, `UNAVAILABLE`.

Same HTTP status, different strings, so grep your logs for whichever surface you call. A 503 body on `generateContent` looks like this (as captured in Google's developer forum and the gemini-cli issue tracker):

```json
{"error":{"code":503,"message":"The model is overloaded. Please try again later.","status":"UNAVAILABLE"}}
```

The `message` text is not documented by Google — the forum reports are client-observed — but `code: 503` with `status: UNAVAILABLE` is the documented pairing on the troubleshooting page. On the Interactions API the same condition is `service_unavailable`, described as "The service is temporarily overloaded or down."

What 503 is **not**: a rate limit. Upgrading from Free to Tier 1 changes your 429s and does nothing for your 503s. It is also model-specific — a busy model fails while a sibling keeps answering — and Google publishes no recovery time, so any "wait 30 seconds" figure you see is anecdote.

## The retry that works

Google's troubleshooting guide names `429 RESOURCE_EXHAUSTED` and `503 UNAVAILABLE` as retryable and prescribes exponential backoff with jitter. Its official Python SDK applies that by default for transient errors: up to **four retries**, first delay roughly **1 second**, capped at **60 seconds**. If you talk raw REST, the rules from the same page:

- back off exponentially (1s, 2s, 4s, 8s…), add jitter so your fleet doesn't synchronise its retries
- retry only `429`, `408` and `5xx`; do **not** retry `400`, `402` or `403`
- cap the attempts

```js
async function generate(model, body, tries = 5) {
  let wait = 1000;
  for (let i = 0; i < tries; i++) {
    const res = await fetch(`https://api.poixe.com/v1beta/models/${model}:generateContent`, {
      method: "POST",
      headers: { "x-goog-api-key": process.env.POIXE_API_KEY, "Content-Type": "application/json" },
      body: JSON.stringify(body),
    });
    if (res.ok) return res.json();
    const err = await res.json().catch(() => ({}));
    const retryable = res.status === 429 || res.status === 408 || res.status >= 500;
    if (!retryable || i === tries - 1) throw new Error(`${res.status} ${JSON.stringify(err)}`);
    await new Promise(r => setTimeout(r, wait + Math.random() * 500));
    wait = Math.min(wait * 2, 60000);   // 1s → 2s → 4s → 8s, cap 60s
  }
}
```

Keep the fallback list short and real: if `gemini-4-neon` returns 503 twice in a row, the same prompt sent to `gemini-4-carbon` or `gemini-3.8-flash` is usually faster than waiting out capacity.

## 429 is three different problems

| Code (Interactions API) | `generateContent` status | What ran out | Recovery |
|---|---|---|---|
| `rate_limit_exceeded` | `RESOURCE_EXHAUSTED` | per-minute / per-second requests or tokens | backoff, slow down |
| `quota_exceeded` | `RESOURCE_EXHAUSTED` | daily quota (RPD) | the next reset, or ask for an increase |
| `too_many_requests` | `RESOURCE_EXHAUSTED` | short bursts | backoff |
| — | `RESOURCE_EXHAUSTED` | tier spend cap, rolling 10 minutes: Tier 1 $10, Tier 2/3 $200 | wait out the window, cut expensive calls |

Three things to know before you blame your key: limits apply **per project, not per API key** (a second key in the same project is not a second lane), requests-per-day quotas reset at **midnight Pacific**, and Google states that published limits are "not guaranteed and actual capacity may vary". On `generateContent` all four causes share `RESOURCE_EXHAUSTED`, so the message is the only signal: the quota 429 carries `"You exceeded your current quota…"`, a `quotaId` such as `GenerateRequestsPerDayPerProjectPerModel-FreeTier` and a `RetryInfo` block with `retryDelay` (e.g. `"48s"`). Read `retryDelay` instead of guessing; and if the quotaId ends in `PerDay`, backing off will just burn attempts.

## 402, 403, 404, 500, 504: the table Google actually documents

![Google AI Studio docs, API errors: standard API error codes](../../../assets/images/blog/gemini-api-error-503-unavailable-2.png)

*Screenshot: aistudio.google.com/docs/api-errors, the 429 rows and the 503 `service_unavailable` / 504 `deadline_exceeded` rows, captured 2026-12-25.*

| Code | HTTP | Meaning | Action |
|---|---|---|---|
| `payment_required` | 402 | Prepay credit balance depleted | top up or enable auto-reload — do **not** retry |
| `permission_denied` | 403 | key lacks permission, project restricted, verification needed, billing issue, or key flagged as leaked | check status, verification and billing |
| `model_not_found` | 404 | wrong or unavailable model id | fix the id, fall back to another model |
| `api_error` | 500 | unexpected server fault | retry once or twice; then contact support |
| `deadline_exceeded` | 504 | request did not finish inside the deadline | raise or remove the client timeout |

Two 403 traps worth knowing. A project that is not eligible for the free tier returns `403 PERMISSION_DENIED` with `FREE_TIER_VERIFICATION_REQUIRED`, and creating a new key in that same project changes nothing — eligibility is evaluated per Google Cloud project, and the fix is linking billing. And a leaked key returns `403` with `"Your API key was reported as leaked. Please use another API key."` — Google also notes that a `200 OK` from `models.list` only proves the key exists; it does not mean `generateContent` is enabled for your project.

## Errors that never arrive as errors

- **Sampling parameters are ignored.** On Gemini 3.5 Flash, 3.5 Flash-Lite, 3.6, 3.7, 3.8 Flash and all Gemini 4 models, in-range `temperature`, `top_p` and `top_k` are silently dropped with HTTP 200 and no warning. Out-of-range values return 400, and the Interactions API returns 400 for `top_k`. If your output "ignores" temperature, that's why.
- **Thinking inflates the bill.** Gemini 3.x models think by default, which raises latency and token usage before you see a single sentence of output. Lower the thinking level if the task is simple.
- **Streaming hides 503s.** On `streamGenerateContent`, errors can arrive inside the SSE stream as `data: {"error":{"code":503,...}}` rather than as an HTTP status. The `@ai-sdk/google` issue tracker documents a case where a mid-stream error parsed as an empty chunk and the stream reported success — if your stream silently returns nothing, check for an error event before retrying.
- **Tool retrieval returns 400 for config reasons** (deferred tools without a server-side `tool_search`, missing `thought_signature`, stale stateless history) — not for capacity.

## Through a relay, read the header before the body

On Poixe AI the Gemini native endpoint is `https://api.poixe.com/v1beta/models/{id}:generateContent` with `x-goog-api-key`; the OpenAI-compatible base is `https://api.poixe.com/v1`. When an error comes from upstream — including a provider 503 — Poixe keeps the provider's original error body and marks the response with `Poixe-Error-Source: upstream` and `Poixe-Request-Id`. Errors produced by the platform itself use a fixed envelope with `error.source: "system"` (for example `{"error":{"message":"Token is expired.","type":"forbidden","source":"system",...}}`) and the same header pair. The docs say the platform already decides, per error type, whether a brief overload or rate limit is worth an automatic retry, so a system error with `source: system` will not clear by retrying the same request — fix the key or balance instead. Account has 188 model IDs (2026-12-25), official prices at 20% off, top-ups from $5.

## 60-second checklist

1. Read `error.status` (or `error.code` on the Interactions API) — 503 is capacity, 429 is a limit, 402 is money, 403 is permission.
2. 503: back off with jitter, 4–5 attempts max, then switch model id.
3. 429: find which limit — per minute, per day, or the 10-minute spend cap — and use `retryDelay` if present.
4. 402: stop retrying, top up.
5. 403: check billing status and whether the key was flagged as leaked; verify the project is eligible for the tier you think you're on.
6. Parameters seem ignored: check whether the model is a Gemini 3.5+ Flash or Gemini 4 model — they drop `temperature`/`top_p`/`top_k` silently.
7. Streaming returned nothing: look for an `error` event in the SSE payload.
8. On a relay, log `Poixe-Error-Source` and `Poixe-Request-Id` — that pair tells you whether to retry or to open a ticket.

## Sources

- Gemini API troubleshooting guide (retry strategy, SDK retry defaults, parameter ranges, 403/leaked-key behaviour, `models.list` caveat): https://ai.google.dev/gemini-api/docs/troubleshooting (2026-12-25)
- Google AI Studio docs, API errors (Interactions API codes, HTTP mapping, recommended actions): https://aistudio.google.com/docs/api-errors (2026-12-25)
- Google AI Studio docs, Rate limits (RPM/TPM/RPD, per-project limits, midnight Pacific reset, spend-based rate limits): https://aistudio.google.com/docs/rate-limits (2026-12-25)
- Google AI developers forum, 503 UNAVAILABLE and 429 RESOURCE_EXHAUSTED response bodies: https://discuss.ai.google.dev/t/gemini-503-apierror-503-unavailable-and-gemini-quota-exceeded-429-resource-exhausted/109678
- vercel/ai issue #24318, Gemini SSE error event parsed as an empty chunk: https://github.com/vercel/ai/issues/24318
- Poixe AI docs, Error Types Overview / Upstream Errors / System Errors: https://docs.poixe.com/en/api-reference/introduction/errors/overview.md , .../upstream.md , .../system.md (2026-12-25)
- Poixe AI docs, Google Gemini Content protocol: https://docs.poixe.com/en/api-reference/text-api/google-gemini-content/overview.md
- Poixe AI model list (188 IDs, checked 2026-12-25): https://api.poixe.com/v1/models ; prices: https://poixe.com/pricing
