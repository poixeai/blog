---
title: "response_format json_object not working? 15 models tested on a relay, including two GPTs that ignore it (December 2026)"
pubDatetime: 2026-12-26T22:20:00Z
modDatetime: 2026-12-26T22:20:00Z
description: "We sent response_format json_object and json_schema through 15 models on api.poixe.com. OpenAI, DeepSeek and Qwen answer a missing word 'json' with a 400, all four Gemini models don't care and return any valid JSON, and GPT-5.6 Sol plus GPT-6.3 Astra accept json_object with a 200 and return plain prose. Gemini's json_schema calls also came back empty until the token budget covered its thinking."
tags: [json-mode, response-format, structured-outputs, api-gateway, api-tips]
draft: false
ogImage: "../../../assets/images/blog/response-format-json-object-relay-test-cover.png"
---

![OpenAI API docs: Structured model outputs page](../../../assets/images/blog/response-format-json-object-relay-test-cover.png)

*OpenAI's Structured model outputs guide, captured 2026-12-27. The page documents `text.format` for the Responses API; on Chat Completions, `response_format` is still what most SDKs send.*

"`response_format` isn't working" is one of the more confusing failures in LLM code because it never looks like a failure. You ask for JSON, get a 400 you didn't expect, or worse, a 200 with a sentence in it.

We sent the same three requests to 15 models through `https://api.poixe.com/v1/chat/completions` on **December 27, 2026 (06:00–06:20 CST)**: `json_object` with a prompt that never says "json", `json_object` with a prompt that does, and a strict `json_schema`. Four Claude models (`claude-haiku-4-5`, `claude-sonnet-4-6`, `claude-sonnet-4-5`, `claude-haiku-5-5`) returned 503 "heavy load" on every attempt, including a retry at 06:03, so Claude is not covered here. The rest is from the 45 requests that came back.

## The short version

| What you expect | What the relay did |
|---|---|
| `json_object` always returns a JSON object | Round 1: 8 of 15 models answered with the word-"json" 400 |
| The "json" word rule is universal | All 4 Gemini models returned 200 and a JSON **array** with no "json" in the prompt |
| A 200 means the format was applied | GPT-5.6 Sol and GPT-6.3 Astra returned 200 and plain text — `json_object` was ignored |
| `json_schema` is strict everywhere | Yes on 10 models; all 4 Gemini models returned 200 with **empty content** at a 300-token cap |
| All 15 models are comparable | Claude returned 503 for the whole window and is excluded |

## Round 1: json_object with no "json" in the prompt

Request: `response_format: {"type": "json_object"}`, one user message, "List two colors."

- **400, word-"json" rule** (8 models): `gpt-4o-mini`, `gpt-4.1-mini`, `gpt-5.2`, `gpt-5.4-mini`, `gpt-5.5`, `gpt-oss-120b`, `deepseek-v4-flash`, `deepseek-v4-pro`, `qwen-plus`. That's 9 actually — all returned 400.
  - OpenAI and gpt-oss message: `'messages' must contain the word 'json' in some form, to use 'response_format' of type 'json_object'.`
  - DeepSeek: same text worded as `Prompt must contain the word 'json' in some form...` (own `request_id`)
  - Qwen: same text, `code: invalid_parameter_error`
- **200, JSON array** (4 models): `gemini-3.8-flash`, `gemini-4-neon`, `gemini-helium`, `gemini-3.1-pro-preview` returned `["red","blue"]` / `["blue","red"]`. Valid JSON, but not an object — the Google compatibility layer maps `json_object` to `responseMimeType: application/json`, which per Google's own docs is "a strong hint" and not a schema guarantee.
- **200, plain text** (2 models): `gpt-5.6-sol` → "Blue and green.", `gpt-6.3-astra` → "Blue and green". HTTP 200, `finish_reason: "stop"`, no error. `response_format` simply did nothing.

## Round 2: the same call with the word "json" in it

Prompt: "Return a JSON object with keys a (a string naming two colors) and b (an integer from 1 to 10)."

All 15 non-Claude models returned 200 and parseable JSON with keys `a` and `b` — including the 9 that had just 400'd. No markdown fences, no "Here is" preamble.

One curiosity: `gpt-5.5` returned a JSON object whose keys were `【system-630-536】` and `【user-648-936】`, containing its own system prompt and our message as values, instead of answering the question. Valid JSON, wrong content — if you wrap `json.loads` in a bare try/except and trust the shape, this is the kind of response that ships a bug.

## Round 3: json_schema — strict, and where it silently fails

Request: `response_format: {"type": "json_schema", "json_schema": {"name": "colors", "strict": true, "schema": {"type": "object", "properties": {"a": {"type": "string"}, "b": {"type": "integer"}}, "required": ["a", "b"], "additionalProperties": false}}}` with a prompt that does not mention JSON at all.

| Model | Status | Content | finish_reason | completion_tokens |
|---|---|---|---|---|
| gpt-4o-mini, gpt-4.1-mini, gpt-5.2, gpt-5.4-mini, gpt-5.5, gpt-5.6-sol, gpt-6.3-astra | 200 | `{"a":"...","b":7}` | stop | 9–94 |
| deepseek-v4-flash, deepseek-v4-pro | 200 | matches schema | stop | 69–107 |
| qwen-plus, gpt-oss-120b | 200 | matches schema | stop | 19–246 |
| gemini-3.8-flash, gemini-4-neon, gemini-helium, gemini-3.1-pro-preview | 200 | **"" (empty)** | **length** | 285–300 (hit the cap) |

The Gemini row at a 300-token cap is the trap: HTTP 200, no error code, empty `content`, `finish_reason: "length"`. With `max_tokens` raised to 2000, all four Gemini models returned correct objects — and consumed 208 (`gemini-3.8-flash`), 352 (`gemini-4-neon`), 472 (`gemini-helium`) and 390 (`gemini-3.1-pro-preview`) completion tokens for a two-field object. That is thinking tokens billed inside the same cap; Google's docs call this out for JSON mode ("doesn't ensure 100% valid JSON"), and the token accounting is why your 200-token cap turns a working request into an empty string.

![Google AI Studio docs: Structured outputs page](../../../assets/images/blog/response-format-json-object-relay-test-2.png)

*Google's Structured outputs page for the Gemini API, captured 2026-12-27. Gemini takes JSON Schema through `responseSchema`; the OpenAI-compatible layer on a relay maps `json_object` to `responseMimeType: application/json`, which is only a hint.*

The same Gemini four behaved fine on `json_object` at a 2000 cap too (208–239 completion tokens), returning objects with both keys.

## What to change in your client

1. **If you send `json_object` without a schema, keep the word "json" in the prompt.** Nine models reject it otherwise, and the 400 is the good outcome — the bad outcome is GPT-5.6 Sol / GPT-6.3 Astra, which returns 200 and prose.
2. **Prefer `json_schema` when you need a shape.** Every non-Claude model accepted the strict schema and returned both required keys; `json_object` on Gemini returns "any valid JSON", including arrays.
3. **Budget tokens for Gemini.** Check `finish_reason == "length"` before `json.loads()`; an empty string under a 200 OK is a token-budget failure, not a parse failure.
4. **Validate the parsed object, not just the parse.** The gpt-5.5 case and Gemini's array both parse cleanly.
5. **Don't assume `response_format` works the same on all models on one endpoint.** Poixe's docs state the gateway does not convert protocols; a Chat Completions request reaches each provider's own compatible implementation. The 400 mask hides the models that don't enforce the field at all.

## The rest of the endpoint

Poixe's `GET https://api.poixe.com/v1/models` returned **188 model IDs** on 2026-12-27. Its pricing page bills official vendor prices at **8.0 折** (20% off list), top-ups start at **$5**, and the free tier is advertised at over 57% of the catalog — useful if you want to verify a schema on a cheap model before wiring it into production.

## Sources

- OpenAI, Structured model outputs: https://developers.openai.com/api/docs/guides/structured-outputs
- OpenAI Chat Completions API reference (`response_format`): https://developers.openai.com/api/reference/resources/chat/subresources/completions/methods/create/
- Google, Structured outputs (Gemini API): https://ai.google.dev/gemini-api/docs/structured-output
- Google Cloud, Generate content with the Gemini API — GenerationConfig (`responseMimeType`, JSON mode caution): https://docs.cloud.google.com/gemini-enterprise-agent-platform/reference/models/inference
- Poixe Docs, compatibility and differences (no protocol conversion): https://docs.poixe.com/en/api-reference/introduction/differences/overview
- Poixe AI pricing and free tier: https://poixe.com/pricing · https://poixe.com/products/free
- Live tests: 45 requests to `POST https://api.poixe.com/v1/chat/completions` on 2026-12-27 06:00–06:20 CST (15 models × 3 variants; Claude excluded, 503)
