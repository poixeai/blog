---
title: "Fastest LLM API in December 2026: time-to-first-token measured on 8 models (and 2 that returned 503)"
pubDatetime: 2026-12-26T07:20:00Z
modDatetime: 2026-12-26T07:20:00Z
description: "Streaming TTFT and tokens per second measured on 8 models through one Poixe API key: DeepSeek V4 Flash 1.1s to first token, GPT-6.3 Astra 2.6s, Gemini never streamed a delta, Qwen3-32B ignored max_tokens — and both Claude models returned 503 model_overloaded."
tags: [llm-api, latency, benchmark, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/fastest-llm-api-latency-benchmark-cover.png"
---

![Poixe docs page for the 503 model_overloaded error](../../../assets/images/blog/fastest-llm-api-latency-benchmark-cover.png)

*Poixe's error reference for `503 model_overloaded` — the exact response two Claude models returned during this test (screenshot 26 December 2026).*

"Fastest LLM API" usually means a leaderboard of tokens per second, which is the wrong number for anyone building an agent. What you feel is **time to first token** — the gap between pressing enter and seeing something happen — and what you pay is tokens, at a different price per model. So we measured both, on one key, in one sitting.

## How the test was run

- **When:** 26 December 2026, 15:05–15:15 CST, from a home Linux box to `https://api.poixe.com/v1/chat/completions`.
- **Request:** `stream: true`, `stream_options: {include_usage: true}`, `max_tokens: 120`, one fixed prompt ("write a Python function that merges two sorted lists, then explain it in two sentences").
- **Runs:** 3 per model, 1.5 seconds apart. TTFT is the first SSE chunk that carries text **or** reasoning content; tokens/s = completion tokens ÷ (total − TTFT).
- **Models:** 10 candidates picked from the 188 ids returned by `/v1/models` that day. Two never answered.

## Time to first token and throughput

| Model | TTFT (median) | 120 tokens, total | Tokens/s | First chunk |
|---|---|---|---|---|
| deepseek-v4-flash | 1.12 s | 1.56 s | 261 | reasoning |
| deepseek-v4-pro | 2.04 s | 4.15 s | 60 | reasoning |
| gpt-6.3-astra | 2.65 s | 4.02 s | 80 | content |
| gemini-4-hydrogen | no delta | 3.32 s | 36 | single chunk |
| gemini-4-neon | no delta | 5.44 s | 22 | single chunk |
| gpt-5.6-luna | 2.98 s | 3.99 s | 119 | content |
| gpt-6.2-sol | 3.32 s | 4.55 s | 97 | content |
| qwen3-32b | 2.41 s | 29.28 s | 39 | reasoning |
| claude-sonnet-5-6 | — | — | — | 503 |
| claude-haiku-5-5 | — | — | — | 503 |

Median of three runs. `gpt-6.2-sol` had one 15.1 s outlier that the median hides; `qwen3-32b` did not produce 120 tokens (see below), so its total is not comparable.

## Four things the table hides

**1. The fastest first token was all thinking.** DeepSeek V4 Flash streams `reasoning_content` first, so the 1.12 s is when thinking started, not when the answer did. In two of three runs the entire 120-token budget went to reasoning and the visible `content` field came back empty. If you cap `max_tokens` at 120 on a reasoning model, you may get nothing you can print.

**2. Gemini through Chat Completions did not stream.** Both `gemini-4-neon` and `gemini-4-hydrogen` returned a 200 with **zero** incremental deltas — the whole answer arrived as one final chunk. For a chat UI that means the model looks stalled until it is finished, and it is why they sit at the bottom of the table: their "TTFT" is really total time. If streaming matters, call the Gemini-native protocol; per Poixe's [protocol compatibility page](https://docs.poixe.com/en/api-reference/introduction/protocols), the gateway does not convert between protocols, so each route is the provider's own implementation.

![Poixe docs: text API protocol compatibility](../../../assets/images/blog/fastest-llm-api-latency-benchmark-2.png)

*Four text protocols, one base URL, no conversion between them — and capacity that is not shared across them.*

**3. Qwen3-32B ignored `max_tokens`.** Asked for 120 output tokens, it returned 1,714, 840 and 1,025 across three runs (86–93% of them reasoning), taking 27–38 seconds each. At Poixe's 8-折 output price of $0.88/M that is still under $0.002 a call, but an agent loop that expects short answers will pay in latency.

**4. Both Claude models were out of capacity.** `claude-sonnet-5-6` and `claude-haiku-5-5` returned `503 model_overloaded` — not a rate limit, not a billing problem. Twenty minutes later, `claude-sonnet-5-6` answered 200 on the **Anthropic Messages** route (`/v1/messages`) with the same key. That is the documented behaviour: capacity is per channel and uneven across protocols, so a 503 on one route does not mean the model is down. Retry with backoff, switch model, drop a pinned provider, or switch protocol.

## Price next to speed

List price per 1M tokens from Poixe's price feed on 26 December 2026, with the 8-折 (×0.8) price you actually pay:

| Model | Input (8 折) | Output (8 折) | Output tokens/s |
|---|---|---|---|
| gpt-5.6-luna | $0.16 | $0.96 | 119 |
| deepseek-v4-flash | $0.24 | $0.96 | 261 |
| qwen3-32b | $0.22 | $0.88 | 39 |
| gpt-6.2-sol | $1.60 | $8.00 | 97 |
| gpt-6.3-astra | $6.40 | $32.00 | 80 |
| gemini-4-hydrogen | $1.20 | $6.00 | 36 |
| gemini-4-neon | $2.40 | $12.00 | 22 |
| deepseek-v4-pro | $1.07 | $3.22 | 60 |

For an interactive coding agent, `gpt-5.6-luna` is the interesting row: ~3 s to first token, 119 tokens/s, and output at $0.96/M — about 1/33 of GPT-6.3 Astra. `deepseek-v4-flash` is 2.5× faster to first token and about the same factor faster to finish, but budget for its thinking tokens and do not set a tight `max_tokens`. Reach for GPT-6.3 Astra or DeepSeek V4 Pro when the task is hard enough that a retry costs more than the tokens.

## Run it yourself

```python
import time, requests
t0 = time.perf_counter()
r = requests.post("https://api.poixe.com/v1/chat/completions",
    headers={"Authorization": f"Bearer {KEY}"},
    json={"model": "gpt-5.6-luna", "stream": True,
          "stream_options": {"include_usage": True},
          "max_tokens": 120,
          "messages": [{"role": "user", "content": "Count to 100."}]},
    stream=True)
for line in r.iter_lines(decode_unicode=True):
    if line and line.startswith("data:") and line[5:].strip() != "[DONE]":
        print(round(time.perf_counter() - t0, 3), line[:90]); break
```

A single-machine measurement on one afternoon, not a provider-wide benchmark: run it at your own peak hour before you re-order your fallback list. Both 503s and the Gemini single-chunk behaviour are reproducible against the same endpoints today.

## Sources

- Poixe docs — Model overloaded (503): https://docs.poixe.com/en/api-reference/introduction/errors/common/model-overloaded
- Poixe docs — Text API protocol compatibility: https://docs.poixe.com/en/api-reference/introduction/protocols
- Poixe docs — Prompt caching (cache affinity routing): https://docs.poixe.com/en/api-reference/introduction/prompt-caching
- Poixe price feed (`/api/tool/price_v2`, queried 2026-12-26) and `GET https://api.poixe.com/v1/models` (188 ids)
- Raw run data: 3 streaming requests per model, 26 December 2026 15:05–15:15 CST
