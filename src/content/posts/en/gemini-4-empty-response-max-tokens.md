---
title: "Gemini 4 returns empty content: max_tokens is eaten by thinking (measured on Carbon, Neon, Hydrogen, Helium)"
pubDatetime: 2026-12-29T00:30:00Z
modDatetime: 2026-12-29T00:30:00Z
description: "Gemini 4 Carbon, Neon, Hydrogen and Helium can answer HTTP 200 with finish_reason=length and no text at all. The reason: max_tokens is shared with thinking tokens. Measured numbers for 256 to 8192 caps, the official thinking levels, and what actually fixes it through an API."
tags: [gemini, api-troubleshooting, max-tokens, thinking, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/gemini-4-empty-response-cover.png"
---

![Google AI Studio docs: max_output_tokens includes thought tokens, and hitting the limit returns truncated or empty output](../../../assets/images/blog/gemini-4-empty-response-cover.png)

*Google AI Studio's Gemini docs, section "Token limits and max_output_tokens" (captured 2026-12-29).*

You send a normal request to `gemini-4-carbon`, get HTTP 200, and the payload has `finish_reason: "length"` plus a message that contains only `role` — no `content` key, no error object, no exception. That is the **Gemini 4 empty response** problem, and it is not a Poixe bug: Google's own docs describe it as expected behaviour.

The short version: on Gemini 4 models, `max_tokens` (native name `max_output_tokens`) covers **thinking tokens and answer tokens together**. A small cap lets the model burn the whole budget reasoning, hit the limit, and return nothing to show for it. The fix is either a much bigger `max_tokens` or a lower thinking level — not a retry.

## What the empty response looks like

From a run on Poixe AI's OpenAI-compatible endpoint (`https://api.poixe.com/v1/chat/completions`) on **2026-12-28 23:00–23:15 UTC**, `gemini-4-carbon` with `max_tokens: 256` and a simple word problem:

- HTTP status: **200**
- `finish_reason`: `"length"`
- `message` keys: `["role"]` — the `content` field is absent, not an empty string
- `usage.completion_tokens`: **256** — exactly the cap

`gemini-4-neon` behaved the same at 256. `gemini-helium` and `gemini-4-hydrogen` returned the same `finish_reason` but exposed the wasted budget in a `reasoning` field (`529` and `646` characters for the 256-token runs) plus `usage.completion_tokens_details.reasoning_tokens = 256`.

So the tell is not `content == ""`. On Carbon and Neon there is often no `content` field at all — code that does `choice["message"]["content"].strip()` throws `KeyError`, and code that treats `None` as a normal answer prints a blank page.

## The measurement: 256, 2048, 4096, 8192

Same prompt (a two-train arithmetic question, 126 prompt tokens), 22 requests over the two windows, one model at a time:

| Model | max_tokens 256 | 2048 | 4096 | 8192 |
|---|---|---|---|---|
| gemini-4-carbon | length, 0 chars (message: `role` only) | length, 2,700 chars, cut mid-formula | stop, 2,772 chars | stop, 2,811 / 3,019 chars |
| gemini-4-neon | length, 0 chars (`role` only) | length, 2,103 chars, cut mid-formula | stop, 3,061 chars | stop, 2,565 chars |
| gemini-4-hydrogen | length, 0 chars, 529 reasoning chars | stop, 1,946 chars | — | stop, 2,335 chars |
| gemini-helium | length, 0 chars, 646 reasoning chars | length, 869 chars, 1,689 reasoning tokens | — | stop, 2,428 chars |

A separate run at `max_tokens: 512` on Carbon returned `content: null` with 512 reasoning tokens — still nothing visible. In other words, **256 and 512 are guaranteed empty** for this kind of prompt on all four models, 2048 is a lottery, and **8192 is the first cap where every model in the test returned a complete answer**.

## Why Google says this is normal

Google's Gemini docs page on thinking states it plainly: `max_output_tokens` "sets the maximum number of tokens a response can generate, **including thought tokens**". When the model hits the cap while reasoning, it stops with status `"incomplete"` and "returns truncated or **empty output** (while still billing for any thinking tokens generated)". The docs' own advice is to "lower `thinking_level` (`low` or `medium`) instead of setting a small `max_output_tokens`".

The default thinking levels explain why Helium and Neon are the worst offenders:

| Model | Default thinking | Supported levels |
|---|---|---|
| gemini-4-carbon | medium | low, medium, high |
| gemini-4-neon | high | low, medium, high, xhigh |
| gemini-4-hydrogen | high | low, medium, high, xhigh |
| gemini-helium | high | minimal, low, medium, high, xhigh |

The same page warns that `xhigh` "can cause overthinking or exhaust `max_output_tokens` on simpler prompts such as text or JSON extraction" — which is exactly what a 256-token cap does with default-high signals.

## Three fixes, ranked by how well they worked

**1. Raise the cap to 8192.** Dull, and the only one that returned complete answers on all four models. If you use `max_completion_tokens` or `max_output_tokens` instead of `max_tokens`, the semantics are the same.

**2. Lower the thinking level on the native Gemini route.** Calling `https://api.poixe.com/v1beta/models/<id>:generateContent` with `x-goog-api-key` and `generationConfig.thinkingConfig.thinkingLevel` is the officially supported lever. Measured at `maxOutputTokens: 256`:

- `gemini-4-carbon` + `thinkingLevel: "low"` → 709 characters of visible text, `finishReason: "MAX_TOKENS"` (truncated, but no longer blank).
- `gemini-4-neon` + `thinkingLevel: "low"` → still 0 characters, `thoughtsTokenCount: 256`. Neon's default is `high` and it needed more room even at `low`.

**3. `reasoning_effort: "low"` on the OpenAI-compatible route.** It partially maps: Carbon at `max_tokens: 256` came back with 730 visible characters (still `length`), Neon returned nothing. Do **not** send an OpenRouter-style `reasoning: {"effort": "low"}` object — Gemini rejected it with `400 Invalid JSON payload received. Unknown name "reasoning": Cannot find field.`

## An empty answer still costs tokens

In the 256-token runs, `completion_tokens` was 256 and all of it was reasoning — you pay for a thought you never see. At Poixe AI's 8.0 折 prices (list price × 0.8, from the site's price API on 2026-12-29):

| Model | List input / output (per 1M) | Poixe 8.0 折 |
|---|---|---|
| gemini-4-carbon | $4 / $20 | $3.20 / $16 |
| gemini-4-neon | $3 / $15 | $2.40 / $12 |
| gemini-4-hydrogen | $1.50 / $7.50 | $1.20 / $6 |
| gemini-helium | $1.50 / $7.50 | $1.20 / $6 |

A 256-token empty answer on Carbon is roughly $0.004 of output. Cheap per call, expensive per thousand calls that produce nothing while your monitoring shows HTTP 200.

## The flakiness is a separate problem

Of the 22 requests above, one Carbon call returned **403** with a JSON **array** body (not the usual `{"error": {...}}` object) and one Carbon call at 8192 timed out client-side at 120 s. Latency for successful 8192 calls ranged from 7.5 s to **114.5 s** on the same prompt. Practical consequences: set your client timeout above 120 s for reasoning models, retry on 403/5xx, and check `finish_reason` before parsing text rather than assuming a 200 means an answer.

## A minimal guard

```python
r = client.chat.completions.create(
    model="gemini-4-carbon",
    max_tokens=8192,                     # thinking + answer share this budget
    messages=[{"role": "user", "content": prompt}],
)
choice = r.choices[0]
text = choice.message.content or ""
if choice.finish_reason == "length" or not text.strip():
    raise RuntimeError(f"empty or truncated: finish_reason={choice.finish_reason}")
```

If your pipeline is doing structured-output parsing, treat `finish_reason == "length"` as a hard failure. A truncated JSON fragment passes `if content:` and then fails deep inside `json.loads`.

## Sources

- Gemini thinking docs — *Token limits and `max_output_tokens`*, *Controlling thinking*: https://ai.google.dev/gemini-api/docs/thinking
- Poixe AI API base and model list: https://docs.poixe.com / https://api.poixe.com/v1/models
- Poixe AI pricing: https://poixe.com/pricing
- Measurements: Poixe AI `POST /v1/chat/completions` and `POST /v1beta/models/gemini-4-carbon:generateContent` etc., 2026-12-28 23:00–23:15 UTC (22 OpenAI-compatible requests + 4 native requests)
