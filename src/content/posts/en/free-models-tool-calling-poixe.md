---
title: "Free models on Poixe can call tools: 24 :free IDs tested, 13 answered, and Gemini's thought_signature trap (December 2026)"
pubDatetime: 2026-12-27T03:22:00Z
modDatetime: 2026-12-27T03:22:00Z
description: "I sent one get_weather schema to 24 Poixe :free model IDs. 13 returned a correct tool_call, 3 were rate-limited, 9 returned 503; the second round passed on 9 of 11, and the two Gemini failures came from dropping extra_content.google.thought_signature. The same request cost 57 to 244 prompt tokens."
tags: [function-calling, free-models, api-gateway, gemini, testing]
draft: false
ogImage: "../../../assets/images/blog/free-models-tool-calling-poixe-cover.png"
---

![Poixe Docs: scope of tool calling restrictions — custom function tools are not restricted](../../../assets/images/blog/free-models-tool-calling-poixe-cover.png)

*Poixe Docs, Tool Calling Restrictions: your own `function` tools are not restricted, only provider built-in tools are. Screenshot 2026-12-27.*

Poixe's free tier is advertised as a testing allowance — 80 callable `:free` IDs, 2 to 20 requests per minute depending on the bucket. So the first thing I wanted to know is whether **function calling** works there at all, or whether tools are a paid-only feature.

On **December 27, 2026, 11:08–11:20 CST**, I sent the same one-tool request to **24 `:free` IDs** (26 requests with retries; the list came from `backend.poixe.com/api/tool/free_paid_models`), through `POST https://api.poixe.com/v1/chat/completions`, `tool_choice: "auto"`, `max_tokens: 200`, prompt: "What's the weather in Paris right now? Use the get_weather tool."

## What the 24 IDs did

| Result | IDs | Count |
| :--- | :--- | ---: |
| 200, correct `tool_calls` | `gpt-4o-mini:free`, `gpt-4o:free`, `gpt-4.1-mini:free`, `gpt-5.2:free`, `gpt-5-mini:free`, `gpt-oss-120b:free`, `gemini-2.5-flash:free`, `gemini-2.5-flash-lite:free`, `gemini-2.5-pro:free`, `gemini-3-flash-preview:free`, `qwen-max:free`, `qwen-plus:free`, `qwen3-8b:free` | 13 |
| 429 `rpm_limit_exceeded` | `o4-mini:free` (twice), `claude-sonnet-4-20250514:free`, `gemini-2.5-pro:free` (first try) | 3 |
| 503 `model_overloaded` | `claude-sonnet-4-5-20250929:free`, `qwen3-coder-480b-a35b-instruct:free`, `qwen-turbo:free`, `doubao-seed-1-6-250615:free`, `doubao-seed-1-6-flash-250615:free`, `grok-4:free`, `grok-3-mini:free`, `qwq-plus:free`, `gpt-3.5-turbo:free` | 9 |

All 13 answers were `finish_reason: "tool_calls"` with `{"city": "Paris"}` (qwen models added a space: `{"city": "Paris"}`) and `content: ""` — no model answered in prose instead of calling the tool. The 429s are self-inflicted: my 4-second loop is 15 requests per minute, and the big-cup models are capped at **2 rpm** (5 requests/day without a top-up). `gemini-2.5-pro:free` answered 200 on the retry 12 seconds later.

## Round 2: feeding the tool result back

I sent a `role: "tool"` message with `{"temp_c": 7, "condition": "rain", "wind_kph": 18}` back to the 11 models that answered in the first batch. **9 finished cleanly** — gpt-4o-mini, gpt-4o, gpt-4.1-mini, gpt-5.2, gpt-oss-120b, qwen-max, qwen-plus, qwen3-8b, gemini-2.5-flash-lite — each returning a one-sentence answer containing 7°C, rain and 18 kph.

The two failures were the other Gemini models:

```text
400  gemini-2.5-flash:free, gemini-3-flash-preview:free
Function call is missing a thought_signature in functionCall parts.
```

That was my test code's fault, not the gateway's. Gemini's tool calls come back with an extra field:

```json
{"id": "call_10860700764241694977", "type": "function",
 "function": {"name": "get_weather", "arguments": "{\"city\":\"Paris\"}"},
 "extra_content": {"google": {"thought_signature": "EsUC..."}}}
```

My loop rebuilt the assistant message from just `id` + `type` + `function` (what most hand-written agent loops do) and dropped `extra_content`. When I echoed the assistant message **verbatim** instead, all three Gemini models I retried returned 200: `gemini-2.5-flash:free`, `gemini-3-flash-preview:free` and `gemini-2.5-pro:free`. Rule: if a client round-trips tool calls, keep the whole message object, not the three fields you understand.

## Same request, 4.3× prompt tokens

The tool schema isn't free either — and two providers count it very differently. Prompt tokens for the identical request:

| `:free` ID | prompt_tokens | completion_tokens (reasoning) |
| :--- | ---: | :--- |
| `gemini-2.5-flash-lite:free` | 57 | 15 |
| `gpt-4o-mini:free` / `gpt-4o:free` / `gpt-4.1-mini:free` | 59 | 14 |
| `gemini-2.5-flash:free` / `gemini-3-flash-preview:free` | 62 | 16 / 59 |
| `gpt-oss-120b:free` | 135 | 38 (11 reasoning) |
| `gpt-5.2:free` | 140 | 17 |
| `qwen-plus:free` | 162 | 19 |
| `qwen3-8b:free` | 166 | 166 (146 reasoning) |
| `qwen-max:free` | 244 | 17 |

Three things to take from that table. Gemini and GPT-4o-class models charge ~60 prompt tokens for the same JSON schema that costs Qwen ~200. `qwen3-8b:free` spent **146 reasoning tokens** on a single tool call — more than every other model's entire completion. And the free tier caps input at **4,000 tokens per request**, which a fat tool schema eats into before your conversation starts.

## What this means in practice

- **Tools are not a paid feature.** Every free family I tested that was reachable (GPT, Gemini, Qwen) emits valid `tool_calls` on `:free` IDs; the docs only restrict provider *built-in* tools.
- **`:free` still means Chat Completions only.** Per the naming docs, `:free` cannot use a provider prefix and cannot use Responses or Anthropic Messages — [screenshot below]. So free-tier tool calling is a Chat Completions-only trick.
- **Budget for 503s.** 9 of 24 IDs returned `model_overloaded` during this 12-minute window — the same pattern we saw last week on the free list. Build a fallback list, not a single ID.
- **The two 400-class traps are different.** A 429 says slow down (and carries no `Retry-After`); a 503 says try another model; a 400 from Gemini says your loop dropped a field.

![Poixe Docs: :free rules — default routing only, OpenAI Chat Completions only](../../../assets/images/blog/free-models-tool-calling-poixe-2.png)

*Poixe Docs, Model Naming, section 3: `:free` can only use default routing and only the OpenAI Chat Completions endpoint. Screenshot 2026-12-27.*

## Sources

- [Poixe Docs — Tool Calling Restrictions](https://docs.poixe.com/en/api-reference/introduction/differences/tools) (custom `function` tools unrestricted)
- [Poixe Docs — Model Naming](https://docs.poixe.com/en/api-reference/introduction/model-naming) (`:free` rules)
- [poixe.com/products/free](https://poixe.com/products/free) — quotas: big cup 2 rpm / 5 rpd, 4,000 in / 2,000 out; small cup 20 rpm / 50 rpd, 4,000 in / 4,000 out
- `https://backend.poixe.com/api/tool/free_paid_models` — 80 `:free` IDs, 2026-12-27 11:00 CST
- Own requests to `https://api.poixe.com/v1/chat/completions`, 2026-12-27 11:08–11:20 CST (24 `:free` IDs (26 requests), one `get_weather` schema, round 2 with a tool result)
