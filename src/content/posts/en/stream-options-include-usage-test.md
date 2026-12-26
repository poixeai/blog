---
title: "stream_options include_usage on a relay: 13 models tested, and usage shows up even when you didn't ask (December 2026)"
pubDatetime: 2026-12-26T21:15:00Z
modDatetime: 2026-12-26T21:15:00Z
description: "We streamed the same chat request through 13 models on api.poixe.com with no stream_options, include_usage:true and include_usage:false. Usage came back every time, but the chunk it rides on differs by provider — Gemini repeats a running count on every chunk, GPT-6.3 Astra sends two finish chunks, and include_obfuscation:false is a 400 on Google and gpt-oss."
tags: [streaming, sse, openai-api, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/stream-options-include-usage-test-cover.png"
---

![Poixe Docs' protocol compatibility page: the system does not translate one protocol into another](../../../assets/images/blog/stream-options-include-usage-test-cover.png)

*Poixe Docs, captured 2026-12-27: the gateway forwards to each provider's own Chat Completions-compatible endpoint instead of converting protocols — which is why the same streaming field behaves differently per model.*

If you write streaming clients against an OpenAI-compatible API, you probably have `stream_options: {"include_usage": true}` hardcoded and a parser that grabs `usage` from the last chunk. That parser works. On a relay, the interesting part is *why* it works and where it quietly breaks.

We sent the same streamed request to 13 models on `https://api.poixe.com/v1/chat/completions` on December 27, 2026 (05:00–05:20 CST) in three variants — no `stream_options` at all, `include_usage: true`, and `include_usage: false` — plus one variant with `include_obfuscation: false`. Claude Haiku 4.5 returned 503 "heavy load" in every variant, so it is excluded. Everything below is from the 42 requests that returned 200.

## The short version

| What we assumed | What the relay actually did |
|---|---|
| Usage only arrives if you set `include_usage: true` | All 13 models returned a `usage` block with no `stream_options` at all |
| `include_usage: false` turns usage off | Still returned. The flag is accepted and ignored |
| Usage sits in one final chunk with `choices: []` | True for 3 OpenAI models; the other 10 attach it elsewhere |
| `include_obfuscation: false` trims payload | Works on 3 OpenAI models; 400 on all Gemini models and gpt-oss-120b |

## Usage always comes back

Not one of the 13 models omitted `usage` when `stream_options` was absent, and not one dropped it when we passed `include_usage: false`. OpenAI's own docs describe usage as an opt-in field, "only present when you set `stream_options: {"include_usage": true}`". The relay does not enforce that opt-in either way — each upstream's Chat Completions layer decides, and none of them took the hint.

Practical consequence: if you were skipping usage chunks to save bandwidth, you can't. If you were relying on the absence of `usage` to mean "this stream failed", don't.

## Where the usage block lands, model by model

| Model | Chunks | Where `usage` appears | Notes |
|---|---|---|---|
| gpt-4o-mini | 5+ | Final chunk, `choices: []` | Matches the OpenAI spec; `obfuscation` on every chunk |
| gpt-5.2, gpt-5.5 | 4–5 | Final chunk, `choices: []` | Same shape, `obfuscation` present |
| gpt-5.6-sol, gpt-6.3-astra | 2–3 | Second `finish_reason: "stop"` chunk | Two stop chunks in a row; adds `cost`, `is_byok`, `cost_details`; `id` starts `gen-`, `provider: "Azure"` |
| deepseek-v4-flash, deepseek-v4-pro | 10–40+ | On the finish chunk (has a choice) | Adds `prompt_cache_hit_tokens`; `model` says `deepseek-flash` |
| qwen-plus | 4 | Final chunk | — |
| gemini-3.8-flash, gemini-4-neon, gemini-helium, gemini-3.1-pro-preview | 2–5 | On **every** chunk, cumulative | Last chunk wins; counts include thinking tokens |
| gpt-oss-120b | 20–60 | Repeated on the last two chunks | Long silent reasoning before any text |

Four shapes in one endpoint, and none of them is wrong. Poixe's docs are explicit about why: the gateway does "no protocol conversion", so a Chat Completions request goes to whichever compatible implementation the provider runs — OpenAI's own, Azure's, a Google compatibility layer, or DeepSeek's server. You are reading that provider's stream, not a normalised one.

## The traps that actually cost money

**Gemini repeats a running count on every chunk.** Asking `gemini-3.8-flash` to list 1 to 10 produced two content chunks with `completion_tokens: 141` and then `146`. Read the first chunk and you under-bill; read the last one and you are fine. It also returns `completion_tokens` that include thinking tokens — 141 tokens for a 20-character answer — and no `completion_tokens_details`, so you cannot split reasoning from output the way you can on GPT.

**gpt-6.3-astra sends two finish chunks.** Chunk N carries `finish_reason: "stop"` with `usage: null`; chunk N+1 is a near-duplicate with `usage`, plus `cost: 0`, `is_byok: true` and `cost_details.upstream_inference_cost` (0.00036 for a 20-in / 5-out request in our run). A loop that `break`s on the first `finish_reason` will drop the usage block. That `cost` field is 0 and belongs to the upstream, not your Poixe bill.

**DeepSeek puts the numbers on the finish chunk itself.** `choices[0].delta` is an empty object, `finish_reason: "stop"` and `usage` sit together, and the usage object carries DeepSeek-specific cache counters (`prompt_cache_hit_tokens: 0`, `prompt_cache_miss_tokens: 32`). If your parser only looks at chunks where `choices` is an empty array, it will miss every DeepSeek call.

**`include_obfuscation: false` is not portable.** It trimmed the padding string from every chunk on gpt-4o-mini, gpt-5.2 and gpt-5.5 (4 chunks lost their `obfuscation` field). On Gemini it returns a 400: `Unknown name "include_obfuscation" at 'stream_options': Cannot find field.` On gpt-5.6-sol and gpt-6.3-astra it is redundant — those models never send the padding field. On gpt-oss-120b: `stream_options.include_obfuscation is not supported`.

**Two 400s worth knowing.** Send `stream_options` with `stream: false` and the relay rejects it: `The 'stream_options' parameter is only allowed when 'stream' is enabled.` Send it to `/v1/responses` and you get `Unknown parameter: 'stream_options.include_usage'` with `code: "unknown_parameter"` — Responses does not use `stream_options`; its `usage` arrives on the `response.completed` event instead.

## The other two protocols

On `/v1/responses`, the stream ended with `response.output_text.delta` events and a final `response.completed` object containing `usage`. On Anthropic's `/v1/messages`, streaming usage is split in two: `message_start` carries the input side, `message_delta` carries `output_tokens` plus `cache_creation_input_tokens` and `cache_read_input_tokens`. Neither takes `stream_options`, because neither protocol has that field.

## What to do with this

1. Don't gate on `include_usage`. Always look for `usage` in the stream.
2. Track the **last** chunk that has `usage`; don't `break` on `finish_reason`.
3. Treat `usage` as optional per chunk and tolerate `choices: []` and non-empty choices.
4. Skip `include_obfuscation` unless you are only calling OpenAI's own models.
5. On Gemini, expect `completion_tokens` to include thinking; budget for 3–5× the visible text.

Everything above is Chat Completions; base URL `https://api.poixe.com/v1` (Anthropic Messages goes to `https://api.poixe.com` with no `/v1`), 188 model IDs listed on December 27, 2026, list prices at an 80% rate on the pricing page and top-up from $5. Prices and model lists move; re-check `GET /v1/models` before you pin an ID.

## Sources

- Poixe Docs — Text API Protocol Compatibility: https://docs.poixe.com/en/api-reference/introduction/protocols
- Poixe Docs — Compatibility and Differences: https://docs.poixe.com/en/api-reference/introduction/differences/overview
- OpenAI — Chat Completions streaming events (`stream_options`, `obfuscation`, `usage`): https://developers.openai.com/api/reference/resources/chat/subresources/completions/streaming-events
- OpenAI — Streaming Responses (`response.completed`): https://developers.openai.com/api/docs/guides/streaming-responses
- Anthropic — Streaming Messages (`message_start`, `message_delta`): https://platform.claude.com/docs/en/build-with-claude/streaming
- Poixe pricing: https://poixe.com/pricing
