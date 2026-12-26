---
title: "max_tokens vs max_completion_tokens on one API relay: 13 models, 3 different 400s and 200s with no text (December 2026)"
pubDatetime: 2026-12-26T20:35:00Z
modDatetime: 2026-12-26T20:35:00Z
description: "Same URL, same prompt, four request shapes: 13 models on api.poixe.com gave three different 400 messages (OpenAI 'unsupported parameter', a 'don't send both' rule, and Google's text/plain JSON array) — and gpt-oss-120b / gemini-4-neon returned 200 with an empty string because the token cap is shared with reasoning tokens."
tags: [api, max-tokens, debugging, openai, poixe-ai]
draft: false
---

Send `max_tokens` and the request comes back `400 Unsupported parameter`. Send `max_completion_tokens` to the same URL and another model on the same URL is fine — but returns `200` with `content: ""`. Nothing in the HTTP status tells you which model does which.

That's the whole finding. An API relay forwards your JSON; it does not normalise parameter names. Each vendor's validation shows through, one model at a time. We sent four request shapes to the same endpoint on `api.poixe.com` and recorded which ones came back 200, which came back 400, and which came back 200 with nothing inside.

## The test

- Endpoint: `POST https://api.poixe.com/v1/chat/completions`, one API key, 2026-12-27 04:05–04:40 CST (20:05–20:40 UTC on 2026-12-26).
- Prompt: `Reply with exactly one word: OK`.
- Four variants per model: `max_tokens: 16` only; `max_completion_tokens: 16` only; both; neither.
- 13 models gave a definitive answer. 8 returned `503 model_overloaded` for every variant during the window and are excluded: `claude-haiku-4-5`, `claude-sonnet-5-6`, `claude-opus-5-6`, `claude-fable-5-2`, `grok-4.7`, `kimi-k2.7-code`, `kimi-k3`, `o4-mini`.

| Model | `max_tokens` | `max_completion_tokens` | both | neither |
| :--- | :--- | :--- | :--- | :--- |
| `gpt-4o-mini` | 200 | 200 | **400** "at the same time is not supported" | 200 |
| `gpt-5.2` | **400** unsupported | 200 | **400** unsupported | 200 |
| `gpt-5.4` | **400** unsupported | 200 | **400** unsupported | 200 |
| `gpt-5.5` | **400** unsupported | 200 | **400** unsupported | 200 |
| `o3-mini` | **400** unsupported | 200 | **400** unsupported | 200 |
| `gpt-5.6-sol` | 200 | 200 | 200 | 200 |
| `gpt-6.3-astra` | 200 | 200 | 200 | 200 |
| `gemini-3.8-flash` | 200, empty, `finish_reason=length` | 200, empty, `length` | **400** Google `INVALID_ARGUMENT` | 200 |
| `gemini-4-neon` | 200, empty, `length` | 200, empty, `length` | **400** Google `INVALID_ARGUMENT` | 200 |
| `deepseek-v4-flash` | 200 | 200 | 200 | 200 |
| `deepseek-v4-pro` | 200 | 200 | 200 | 200 |
| `qwen-plus` | 200 | 200 | 200 | 200 |
| `gpt-oss-120b` | 200, empty, `length` | 200, empty, `length` | 200, empty, `length` | 200 |

## Three 400s, three different authors

**1. `gpt-4o-mini`: don't send both.** Accepts either name on its own, and rejects the pair with its own sentence, `invalid_request_error`:

```
Setting 'max_tokens' and 'max_completion_tokens' at the same time is not supported.
```

**2. `gpt-5.2`, `gpt-5.4`, `gpt-5.5`, `o3-mini`: drop `max_tokens`.** Same URL, same error text every time, `code: unsupported_parameter`, `param: max_tokens`:

```
Unsupported parameter: 'max_tokens' is not supported with this model. Use 'max_completion_tokens' instead.
```

This is OpenAI's documented stance. Its Chat Completions reference still lists `max_tokens`, marks it **deprecated**, and says "O-series models and some other reasoning models reject it. To set a limit, remove `max_tokens` and set `max_completion_tokens` to a positive integer. The limit includes both visible output and reasoning tokens."

**3. Gemini: Google's error, not the relay's.** Send both names to `gemini-3.8-flash` or `gemini-4-neon` and you get a 400 whose body is a **JSON array**, served as `text/plain; charset=utf-8`:

```json
[{"error": {"code": 400, "message": "max_tokens and max_completion_tokens cannot both be set", "status": "INVALID_ARGUMENT"}}]
```

Four lines of code in my own probe script died on it — `AttributeError: 'list' object has no attribute 'get'` — because I assumed an object. If your client does `response.json()["error"]`, a Gemini refusal will look like a crash instead of a 400.

## GPT-6 accepts everything, which is worse than a rule

`gpt-5.6-sol` and `gpt-6.3-astra` returned 200 for all four shapes — `max_tokens` alone, `max_completion_tokens` alone, both at once, neither. Meanwhile `gpt-5.2`, three versions back, rejects `max_tokens` outright.

So code that works against the newest GPT-6 model and passes `max_tokens` (old SDK defaults, wrappers, half the tutorials) will 400 the moment you point it at `gpt-5.2`, `gpt-5.4`, `gpt-5.5` or `o3-mini`. DeepSeek and Qwen did the same thing: every variant 200, no complaints.

## The silent one: 200, `finish_reason: "length"`, empty content

With a 16-token cap, `gpt-oss-120b` and both Gemini models returned a successful response with `content: ""`. Raise the cap and the same prompt answers `OK`:

| Model | Cap | `completion_tokens` | `reasoning_tokens` | Content |
| :--- | ---: | ---: | ---: | :--- |
| `gpt-oss-120b` | 400 | 77 | 67 | `OK` |
| `gemini-4-neon` | none | 96 | not reported | `OK` |
| `gemini-3.8-flash` | 400 | 86 | not reported | `OK` |
| `gpt-6.3-astra` | 400 | 5 | 0 | `OK` |
| `deepseek-v4-flash` | 400 | 10 | 8 | `OK` |

The cap counts reasoning tokens. Anthropic's Messages docs say the same in one line: "Thinking tokens count toward your `max_tokens` limit." So a cap of 16 on a thinking model is not a low cap — it's a zero cap.

This is not only a 16-token curiosity. In a separate five-turn test at a **900-token** cap (written up in the next post), `gemini-4-neon` returned an empty string on all five turns, `deepseek-v4-flash` on two of five, and `gemini-3.8-flash` and `deepseek-v4-pro` were cut off mid-sentence. Every one of those was an HTTP 200 with `finish_reason: "length"` and no `error` object.

## What to actually send

1. **OpenAI `gpt-5.2` and newer, plus `o3`/`o4`:** `max_completion_tokens` only.
2. **Claude models, and anything on `/v1/messages`:** `max_tokens`. The Anthropic-native body has `max_tokens` (and thinking tokens and tools can make `usage.output_tokens` exceed it, per the docs).
3. **DeepSeek, Qwen, `gpt-oss`, Gemini via the OpenAI-compatible endpoint:** either name works today. Pick one and be consistent.
4. **Never send both.** Two vendors fail it, and one of them fails it in a format half the client libraries can't parse.
5. **Leave headroom on reasoning models** — 2,000–4,000 tokens, or omit the cap — and check `finish_reason == "length"` and an empty `content`. A 200 is not an answer.

## Two caveats

The Claude family was 503 `model_overloaded` for the entire test window, so this post makes **no claim** about how these parameters behave for Claude — only what Anthropic's docs say (Claude takes `max_tokens`, and thinking tokens count against it). Anything tested here is the OpenAI Chat Completions endpoint only; `/v1/messages` has its own parameter set.

Poixe's own numbers, checked the same hour: 188 model IDs on `GET /v1/models`, official list price × 0.8, minimum top-up $5, OpenAI-compatible base `https://api.poixe.com/v1`, Anthropic base `https://api.poixe.com` (no `/v1`). A relay saves you keys; it does not save you from reading the vendor's parameter docs.

## Sources

- [OpenAI API reference — Chat Completions, `create` (`max_completion_tokens`, `max_tokens` deprecation note)](https://developers.openai.com/api/reference/resources/chat/subresources/completions/methods/create.md)
- [Anthropic API reference — Messages (`max_tokens`, thinking tokens count toward it)](https://platform.claude.com/docs/en/api/messages)
- Own requests to `https://api.poixe.com/v1/chat/completions`, 2026-12-27 04:05–04:40 CST, 13 models × 4 parameter combinations
- `https://api.poixe.com/v1/models` — 188 IDs, 2026-12-27 04:02 CST
- [Poixe pricing](https://poixe.com/pricing) — 8.0 折, $5 minimum top-up
