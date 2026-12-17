---
title: "Function calling API 2026: one weather tool in OpenAI, Claude and Gemini formats"
pubDatetime: 2026-12-17T12:20:00Z
modDatetime: 2026-12-17T12:20:00Z
description: "Function calling works the same way on every vendor, but the JSON is not portable. Here is the same get_weather tool in OpenAI Chat Completions, Responses, Anthropic Messages and Gemini, plus which built-in tools a relay blocks."
tags: [function-calling, api-tips, openai, anthropic, gemini]
draft: false
ogImage: "../../../assets/images/blog/function-calling-api-cover.png"
---

![OpenAI Developers: the Function calling guide](../../../assets/images/blog/function-calling-api-cover.png)

*OpenAI's Function calling guide, which now leads with Responses API examples. Screenshot 2026-12-17.*

Function calling — also called tool calling — is the same idea on every major API: you describe a function as JSON Schema, the model decides to call it and returns structured arguments, your code runs the function and sends the result back, and the model writes the final answer. What changes between vendors is the field names, the shape of the arguments, and the ID you have to echo back.

Below is one `get_weather` tool written four ways, checked against the official OpenAI, Anthropic and Google docs on **December 17, 2026**, followed by the part nobody documents: which tools a gateway will actually let through.

## The loop is identical

1. Send the user message plus a list of tool definitions.
2. The model returns a tool call instead of (or before) text.
3. You execute whatever it asked for.
4. You append the call and the result to the conversation and send it again.
5. The model answers with the result in hand.

Everything below is just step 1 and step 4 in different dialects.

## OpenAI: Chat Completions and Responses

**Chat Completions** nests everything under `function`:

```json
{
  "model": "gpt-5.6-terra",
  "tools": [{
    "type": "function",
    "function": {
      "name": "get_weather",
      "description": "Get the current weather for a city.",
      "parameters": {
        "type": "object",
        "properties": { "location": { "type": "string" } },
        "required": ["location"]
      }
    }
  }],
  "messages": [{ "role": "user", "content": "Weather in Paris?" }]
}
```

The reply arrives as `choices[0].message.tool_calls[]`, each entry with `id` and `function.name` / `function.arguments` — and `arguments` is a **JSON string**, not an object, so you parse it yourself. You then send back the assistant message and one message per call:

```json
{ "role": "tool", "tool_call_id": "call_abc123", "content": "{\"temp_c\": 25}" }
```

**Responses API** flattens the tool and drops the wrapper: `{"type": "function", "name": "get_weather", "description": "...", "parameters": {...}}`. The output is an item with `type: "function_call"` carrying `call_id`, `name` and a JSON-encoded `arguments` string; you return `{"type": "function_call_output", "call_id": "call_abc123", "output": "..."}`.

Two OpenAI-specific rules worth knowing: the docs state that **GPT-6 Astra and GPT-6.1 Sol require the Responses API for tool calling**, and `tool_search` (deferring rarely used tools so they only load when needed) is supported only on `gpt-5.4` and later. `tool_choice: {"type": "function", "name": "get_weather"}` forces one function, and `parallel_tool_calls: false` caps the turn at a single call.

## Claude: Anthropic Messages

Anthropic uses `input_schema` instead of `parameters`, and the arguments come back as a real JSON object:

```json
{
  "model": "claude-sonnet-5-5",
  "max_tokens": 1024,
  "tools": [{
    "name": "get_weather",
    "description": "Get the current weather for a city.",
    "input_schema": {
      "type": "object",
      "properties": { "location": { "type": "string" } },
      "required": ["location"]
    }
  }],
  "messages": [{ "role": "user", "content": "Weather in Paris?" }]
}
```

When Claude wants the tool it returns `stop_reason: "tool_use"` and a `tool_use` content block with `id`, `name` and `input`. To answer, append the assistant's content as-is, then a user message containing a `tool_result` block:

```json
{
  "role": "user",
  "content": [{
    "type": "tool_result",
    "tool_use_id": "toolu_01A...",
    "content": "15 degrees Celsius, partly cloudy"
  }]
}
```

`tool_choice: {"type": "auto", "disable_parallel_tool_use": true}` asks for at most one call per turn; `{"type": "tool", "name": "get_weather"}` forces one. One billing detail from the docs: sending any `tools` array automatically adds a tool-use system prompt, which counts as input tokens — **286 tokens** for Claude Sonnet 5.5 and Opus 5.5 with `auto` or `none`, and more when you force a tool.

## Gemini: two paths, same model

Google's docs now lead with the newer **Interactions API**. Define the tool as `{"type": "function", "name": "get_weather", "description": "...", "parameters": {...}}`, and read `interaction.steps[]` for entries with `type: "function_call"` (fields `name`, `arguments`, `id`). Send the result back as a `function_result` step with `call_id`, and pass `store: false` if you manage history yourself.

The **generateContent** path Poixe exposes is still fully supported — Google's migration guide says so explicitly, and recommends Interactions only for new development. There the tool list is `tools: [{"functionDeclarations": [{ "name", "description", "parameters" }]}]`; the response is a part with `functionCall: { "name", "args" }`, and the next turn adds a `role: "user"` part with `functionResponse: { "name", "response", "id" }`. For Gemini 3 and later on `v1beta1`, `functionCall.id` must be matched in the response; parallel calls have to come back in one `Content` object, in the same order, or the request fails with a 400.

## Field cheat sheet

| Protocol | Tool schema key | Call marker | Result field | ID to echo |
|---|---|---|---|---|
| OpenAI Chat Completions | `tools[].function.parameters` | `message.tool_calls[]` | `role: "tool"` | `tool_call_id` |
| OpenAI Responses | `tools[].parameters` | output item `function_call` | `function_call_output` | `call_id` |
| Anthropic Messages | `tools[].input_schema` | content block `tool_use` | content block `tool_result` | `tool_use_id` |
| Gemini generateContent | `tools[].functionDeclarations[]` | part `functionCall` | part `functionResponse` | `id` (v1beta1, Gemini 3+) |
| Gemini Interactions | `tools[]` with `type: "function"` | step `function_call` | step `function_result` | `call_id` |

## What a relay changes: built-in tools

Custom functions work everywhere. Vendor **built-in** tools are a different story. Upstream charges for them separately (per call, per second, per file), which an aggregator cannot meter cleanly, so Poixe documents which ones it disables:

| Protocol | Disabled built-in tools | Still available |
|---|---|---|
| OpenAI Responses | `code_interpreter`, `computer_use_preview`, `file_search`, `image_generation` | `web_search` (billed like OpenAI) |
| Anthropic Messages | `code_execution_20250522`, `code_execution_20250825` | `web_search` |
| Gemini Content | `code_execution`, `file_search` | `google_search`, `google_maps` |

![Poixe Docs: Tool calling restrictions page](../../../assets/images/blog/function-calling-api-2.png)

*Poixe's 工具调用限制 page: custom functions are unrestricted; only vendor built-in tools are gated. Screenshot 2026-12-17.*

The docs frame it as "use what can be used; disable what cannot be billed or controlled", and say custom `function` tools are not restricted. Crucially, Poixe does **not** translate between protocols — a Chat Completions request calling a Claude model goes to Anthropic's own Chat Completions implementation, so the provider's own quirks still apply.

## Cost and endpoints

Tool definitions, tool results and the tool-use system prompt all bill as input tokens, so a long tool list is not free — `tool_search` exists for that reason. On Poixe every model is billed at the official rate minus **20% (8.0 折)**, with a **$5 minimum top-up** and 186 models on the list as of 2026-12-17. The base URL is `https://api.poixe.com/v1` for OpenAI-style protocols; Anthropic Messages and Gemini Content use `https://api.poixe.com` and `https://api.poixe.com/v1beta/models/<model>:generateContent` respectively.

## Sources

- OpenAI — Function calling guide: https://developers.openai.com/api/docs/guides/function-calling
- Anthropic — Tool use with Claude: https://platform.claude.com/docs/en/agents-and-tools/tool-use/overview
- Google — Function calling with the Gemini API: https://ai.google.dev/gemini-api/docs/function-calling
- Google Cloud — Migrate to the Interactions API: https://docs.cloud.google.com/gemini/platform/models/capabilities/interactions/migrate-to-interactions-api
- Poixe docs — Protocol compatibility: https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe docs — Tool calling restrictions: https://docs.poixe.com/cn/api-reference/introduction/differences/tools
- Poixe docs — Base URL: https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI pricing: https://poixe.com/pricing
- Model list: https://api.poixe.com/v1/models (186 models, checked 2026-12-17)
