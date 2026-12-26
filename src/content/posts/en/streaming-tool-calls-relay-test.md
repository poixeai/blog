---
title: "Streaming tool_calls on a relay: GPT sends 10 fragments, DeepSeek 14, Gemini one chunk and finish_reason=stop (December 2026)"
pubDatetime: 2026-12-26T21:15:00Z
modDatetime: 2026-12-26T21:15:00Z
description: "One one-function request, stream:true, tool_choice:auto, sent to 13 models on api.poixe.com. The OpenAI family splits arguments into 10 fragments, DeepSeek into 14 with odd spacing, qwen-plus sends an empty id on continuations, and Google's three Gemini models send the whole call in a single chunk with no index and finish_reason=stop."
tags: [tool-calling, streaming, api-gateway, function-calling]
draft: false
ogImage: "../../../assets/images/blog/streaming-tool-calls-relay-test-cover.png"
---

![Poixe Docs' Tool Calling Restrictions page: custom function tools are not restricted, provider built-in tools are partly disabled](../../../assets/images/blog/streaming-tool-calls-relay-test-cover.png)

*Poixe Docs, captured 2026-12-27: your own `function` tools are unrestricted; provider built-in tools such as Code Execution and File Search are disabled per protocol.*

Tool calling is the one place where streaming clients break quietly. The HTTP status is 200, the stream ends cleanly, and you get no tool call — or half a JSON string — because your accumulator assumed a shape the provider does not send.

We sent one identical request to 13 models on `https://api.poixe.com/v1/chat/completions` on December 27, 2026 (05:20–05:40 CST): `stream: true`, `tool_choice: "auto"`, a single function `get_weather` with `city` and `unit` (`enum: ["c", "f"]`), and the prompt "What is the weather in Paris right now in Celsius? Call the tool." All 13 returned 200 and all 13 made the call — but the bytes on the wire disagree a lot.

## Fragment count by model

| Model | tool_call fragments | Total chunks | `finish_reason` |
|---|---|---|---|
| gpt-4o-mini | 10 | 12 | `tool_calls` |
| gpt-5.2 / gpt-5.5 | 10 | 13 | `tool_calls` |
| gpt-5.6-sol / gpt-6.3-astra | 10 | 11 | `tool_calls` |
| deepseek-v4-flash | 14 | 36 | `tool_calls` |
| deepseek-v4-pro | 14 | 47 | `tool_calls` |
| qwen-plus | 4 | 6 | `tool_calls` |
| gemini-3.8-flash / gemini-4-neon / gemini-helium | 1 | 2 | **`stop`** |
| gpt-oss-120b | 1 | 21 | `tool_calls` |

## The OpenAI family: one header, nine argument pieces

On gpt-4o-mini, gpt-5.2, gpt-5.5, gpt-5.6-sol and gpt-6.3-astra the first fragment carries `id` (`call_…`), `type: "function"`, `function.name: "get_weather"` and `arguments: ""`. The next nine fragments are argument text only: `{"`, `city`, `":"`, `Paris`, `","`, `unit`, `":"`, `c`, `"}`. Concatenate them and you get valid JSON. The interleaving is a clean `index: 0` on every fragment, which is the one thing all the OpenAI models here agree on.

## DeepSeek: 14 pieces and different spacing

deepseek-v4-flash and deepseek-v4-pro split the same call into 14 fragments and put spaces around punctuation: `city` then `"` then `: "` then `Paris`, `"`, `, "`, `unit`, `"`, `: "`, `c`, `"`, `}`. Rejoined, it is `{"city": "Paris", "unit": "c"}` — valid, just not byte-identical to the OpenAI models. Both also emit 20–30 empty-content chunks before the call, and the delta there includes a `reasoning_content` field. If your parser trims only around letters, you are fine; if it does anything with the raw string, know that spacing is model-dependent.

## qwen-plus: empty-string ids on continuations

Four fragments, and the continuation fragments look like this: `id: ""`, `type: "function"`, `function.name` absent, `arguments` carrying the next slice. Only the first fragment has a real id (`call_5704d6726da346b28eacfa`). A client that starts a new call whenever it sees an `id` key, or that asserts `id` is non-empty, will produce two or three empty "calls" alongside the real one. Same request through an OpenAI model never sends `id: ""`, so this bug only shows up on non-OpenAI providers.

## Gemini: one chunk, no index, `finish_reason: "stop"`

All three Gemini models we tried (gemini-3.8-flash, gemini-4-neon, gemini-helium) send the entire tool call in a single chunk: complete `arguments: "{\"city\":\"Paris\",\"unit\":\"c\"}"`, a real id, and the chunk's `finish_reason` is `"stop"`. The very same request with `stream: false` returns `finish_reason: "tool_calls"` — verified on gemini-3.8-flash. If your loop is `if finish_reason == "tool_calls": handle()`, Gemini streaming falls straight through the crack.

Two more quirks in that chunk: the `tool_calls` object has **no `index` field**, and the delta carries `extra_content.google.thought_signature` — a long base64 blob Google's compatibility layer uses for reasoning continuity. Keep the tool call object intact if you reconstruct assistant messages for the follow-up turn, instead of rebuilding it from four named fields.

## The budget trap: reasoning eats max_tokens before the call

gpt-oss-120b spent 20 empty chunks on reasoning, then sent the complete call as one fragment (`id: fc_…`) and `finish_reason: "tool_calls"`. That is 21 chunks for one tool call. On gemini-3.1-pro-preview the reasoning was fatal: with `max_tokens: 200` the stream ended with `finish_reason: "length"`, `completion_tokens: 196` and zero tool calls. Re-sent with `max_completion_tokens: 1500`, the tool call arrived in the first chunk and used 116 tokens. Nothing was broken — the cap was simply smaller than the thinking.

## What the gateway itself allows

Function tools you define are unrestricted: the docs page is explicit that custom `function` tools are not restricted. Provider built-in tools are a different story — the current disabled list is `code_interpreter`, `computer_use_preview`, `file_search` and `image_generation` on the Responses protocol, `code_execution_20250522` and `code_execution_20250825` on Anthropic Messages, and `code_execution` plus `file_search` on Gemini Content. `web_search` (OpenAI / Anthropic) and `google_search` / `google_maps` (Gemini) are allowed, billed the same way the vendor bills them. If a tool call comes back refused or disappears, check that list before you debug your own schema.

## A parser that survives all of the above

```
calls = {}
async for chunk in stream:
    for choice in chunk.choices:
        for tc in (choice.delta.tool_calls or []):
            slot = calls.setdefault(tc.get("index") or 0, {
                "id": None, "name": None, "type": "function", "args": ""})
            fn = tc.get("function") or {}
            if tc.get("id"):
                slot["id"] = tc["id"]
            if fn.get("name"):
                slot["name"] = fn["name"]
            slot["args"] += fn.get("arguments") or ""
    if chunk.usage:
        usage = chunk.usage
```

Three rules from the table: default a missing `index` to 0, only overwrite `id` when it is non-empty, and decide whether a call happened by looking at `calls`, not at `finish_reason`. And keep reading after a `finish_reason` chunk — Gemini puts its streaming `usage` on every chunk, while other providers put it on a trailing chunk that arrives after the stop.

All requests used `https://api.poixe.com/v1` (Anthropic Messages is `https://api.poixe.com`, no `/v1`). On December 27, 2026 `/v1/models` listed 188 model IDs, pricing runs at 80% of list, top-up starts at $5.

## Sources

- Poixe Docs — Tool Calling Restrictions: https://docs.poixe.com/en/api-reference/introduction/differences/tools
- Poixe Docs — Text API Protocol Compatibility: https://docs.poixe.com/en/api-reference/introduction/protocols
- OpenAI — Chat Completions streaming events (`delta.tool_calls`): https://developers.openai.com/api/reference/resources/chat/subresources/completions/streaming-events
- OpenAI — Function calling guide: https://developers.openai.com/api/docs/guides/function-calling
- Anthropic — Streaming Messages (content blocks and tool_use): https://platform.claude.com/docs/en/build-with-claude/streaming
- Google — Gemini API function calling: https://ai.google.dev/gemini-api/docs/function-calling
- Poixe pricing: https://poixe.com/pricing
