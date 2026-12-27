---
title: "Gemini on an API relay: 10 of 24 small requests timed out at 55 seconds, gemini-4-neon answered in 2 to 3 (December 2026)"
pubDatetime: 2026-12-27T08:45:00Z
modDatetime: 2026-12-27T08:45:00Z
description: "While testing prompt caching we logged the clock on every Gemini call through Poixe: 24 requests with 1,700-token prompts, 14 answers, 10 timeouts at the 55-second client limit, and ok-latency spread from 2.3 s to 50.8 s for a 16-token reply. Above 5,000 tokens the same window gave 13 of 15 answers, and a 15,500-word prompt on gemini-helium never came back at all. Endpoints, headers and the 120-second CDN wall included."
tags: [gemini, api-gateway, latency, troubleshooting]
draft: false
ogImage: "../../../assets/images/blog/gemini-relay-slow-timeouts-cover.png"
---

![Poixe Docs, 非格式化错误: a CDN force timeout at 120 seconds returns an HTML page instead of JSON](../../../assets/images/blog/gemini-relay-slow-timeouts-cover.png)

*Poixe's error docs: when a request is cut by the CDN at 120 seconds, the client gets an HTML page instead of JSON (docs.poixe.com, captured 2026-12-27).*

Gemini latency on a relay is usually discussed as "it feels slow". During the [prompt-caching test](/blog/posts/en/gemini-prompt-caching-poixe/) I logged the elapsed time of every single call, and in one 35-minute window the numbers were stark: of 24 requests carrying a ~1,700-token prompt and asking for the word OK, **10 never returned within 55 seconds** — while `gemini-4-neon` answered all three of its Chat Completions calls in 2.3 to 3.2 seconds.

## What was sent

- **When:** 27 December 2026, 16:05–16:40 CST, one Poixe key, from one machine, through the same local HTTP proxy for every call.
- **Endpoints:** `https://api.poixe.com/v1/chat/completions` (OpenAI format) and `https://api.poixe.com/v1beta/models/<id>:generateContent` (native, `x-goog-api-key`).
- **Request:** three calls per model per endpoint, 4 s apart, `max_tokens: 16`, answer "OK".
- **Client timeout:** 55 s. A call is listed as a timeout when it was still open at second 55 — the API may have finished later.
- **Models:** `gemini-3.8-flash`, `gemini-4-neon`, `gemini-4-hydrogen`, `gemini-helium`.

## ~1,700-token prompts: 14 answers, 10 timeouts

| Model | Chat Completions (3 calls, seconds) | Native endpoint (3 calls, seconds) |
| :--- | :--- | :--- |
| `gemini-3.8-flash` | 4.8 · 2.9 · 4.2 | timeout · 37.4 · 31.9 |
| `gemini-4-neon` | 2.3 · 2.7 · 3.2 | 12.0 · 5.7 · timeout |
| `gemini-4-hydrogen` | timeout · timeout · 50.8 | timeout · timeout · timeout |
| `gemini-helium` | timeout · timeout · 17.1 | timeout · 20.1 · 47.0 |

Read across: 6 of the 14 answers came back in under 5 s, 3 more in 5–20 s, and 5 took 20 s or longer — for 12 to 16 output tokens. The fastest path is Chat Completions on `gemini-4-neon` or `gemini-3.8-flash`; the slowest were the native endpoint on `gemini-3.8-flash` and both endpoints on `gemini-4-hydrogen`.

## Above 5,000 tokens: 13 of 15 answers, still 2 timeouts

The second batch repeated the test with a 4,656-word system block (5,000–5,038 prompt tokens), client timeout 60 s:

| Model / endpoint | Call 1 | Call 2 | Call 3 |
| :--- | :--- | :--- | :--- |
| `gemini-4-neon` / Chat Completions | timeout | 5.6 s | 5.7 s |
| `gemini-3.8-flash` / Chat Completions | timeout | 45.9 s | 8.7 s |
| `gemini-helium` / Chat Completions | 17.5 s | 8.5 s | 24.6 s |
| `gemini-4-neon` / native | 27.3 s | 14.1 s | 2.7 s |
| `gemini-3.8-flash` / native | 10.1 s | 5.0 s | 3.7 s |

And one step further up: a 15,520-word prompt (roughly 17,000 tokens at the same word-to-token ratio) on `gemini-helium` through Chat Completions **never came back** — 4 requests, 4 client timeouts at 110 seconds, no response body at all.

## Was it the relay, the proxy, or Google?

In the same minutes, through the same proxy, other endpoints answered normally: `deepseek-v4-flash` in 1.45 s (200), `gpt-5.4-mini` in 1.62 s (a fast 400 about `max_tokens`), `claude-haiku-4-5` in 1.46 s (503), and one `gemini-3.8-flash` call in 6.05 s (200). So the API edge and the proxy were responsive; the stalls were on the Gemini routes.

The responses carry a header that hints at why the paths differ: `poixe-balancer-provider`. Every Chat Completions call that answered reported `google`; the native `gemini-3.8-flash` calls reported **`vertex`** — and those were the 32–37 second ones. Same model ID, different endpoint, different upstream, different latency.

## The 120-second wall

Poixe's own docs describe what happens past this point: a request cut by the CDN at **120 seconds** returns an HTML page instead of a JSON error, which breaks clients that blindly call `response.json()` and abort with a parse error. Two practical consequences:

- Set the client timeout below 120 s (55–90 s is a reasonable band) so you get a clean timeout you can retry, not an HTML surprise at 120 s.
- Retry with backoff, and log the `poixe-balancer-provider` and `poixe-request-id` headers — the [error docs](https://docs.poixe.com/cn/api-reference/introduction/errors/unformatted) list both as the fields to record when the body is not JSON.

## What to do with this

1. **Latency-sensitive work** (interactive coding agents, chat): `gemini-4-neon` or `gemini-3.8-flash` on Chat Completions. They were the only two with zero timeouts in this window.
2. **Batch or background jobs**: `gemini-helium` and `gemini-4-hydrogen` are fine on price but were the flakiest here; give them a retry loop and a generous timeout.
3. **Don't mix endpoints in one pipeline.** The same model routed through `vertex` on the native endpoint behaved nothing like it did on Chat Completions.
4. **Very long prompts need a fallback.** 17,000 tokens on `gemini-helium` never returned in 110 s; keep a second model in your routing table, or trim the context.
5. **Re-measure before trusting any table**, including this one. Upstream capacity moves by the hour; this is 35 minutes of one account, not a vendor incident report.

If you want the structural limits rather than a snapshot: the marketplace's own [latency benchmark](/blog/posts/en/fastest-llm-api-latency-benchmark/) covers which families are fast by design, and the [timeout troubleshooting guide](/blog/posts/en/poixe-api-errors-timeout-troubleshooting/) covers the non-JSON error bodies in more detail.

## Sources

- Test data: 43 requests to `api.poixe.com` on 2026-12-27 16:05–16:40 CST (24 small-prompt calls across two endpoints, 15 medium-prompt calls, 4 large-prompt calls on `gemini-helium`), plus 4 control calls to other models in the same window.
- Poixe Docs, [Unformatted errors: the CDN timeout page](https://docs.poixe.com/cn/api-reference/introduction/errors/unformatted) and [Error overview](https://docs.poixe.com/cn/api-reference/introduction/errors/overview) (120-second CDN timeout, HTML bodies).
- Poixe Docs, [Prompt caching / cache affinity routing](https://docs.poixe.com/cn/api-reference/introduction/prompt-caching) (5-minute binding, 100 requests, released on channel error).
