---
title: "Function calling API test: 6 models, 8 cases, zero wrong tool calls, and a 35x cost gap (December 2026)"
pubDatetime: 2026-12-26T11:25:00Z
modDatetime: 2026-12-26T11:25:00Z
description: "I sent the same three-tool schema to six models through one relay. All six passed all eight tool-use cases, but prompt tokens ranged 172 to 625 and 1,000 calls cost $0.07 to $2.46. Three of nine models returned 503 the whole window."
tags: [function-calling, api-relay, pricing, testing]
draft: false
ogImage: "../../../assets/images/blog/function-calling-api-relay-test-cover.png"
---

![Poixe Docs: Tool Calling Restrictions](../../../assets/images/blog/function-calling-api-relay-test-cover.png)

*Poixe's own docs page on tool calling: custom `function` tools are not restricted, provider built-in tools are. Screenshot 2026-12-26.*

Tool calling is supposed to be the part where models still differ. So I ran a small test: one OpenAI-compatible endpoint, three small tools, eight cases, nine models, at 19:00–19:20 CST on December 26, 2026.

The result was boring in a useful way. The six models that answered got **every case right** — correct function, valid JSON arguments, two parallel calls when asked for two things, no tool call when none was needed. What did differ was the bill: **$0.07 to $2.46 per 1,000 calls**, a 35× spread for identical output quality. And three of the nine models never answered at all.

## What I actually sent

Endpoint: `https://api.poixe.com/v1/chat/completions` with `tool_choice: "auto"`, non-streaming, `max_completion_tokens` 1200–1500. The tool block was three functions — `get_weather(city, date, unit)`, `convert_currency(amount, from, to)`, `create_ticket(title, priority)` — 944 characters of compact JSON schema. The eight cases: a plain weather ask, a currency conversion, "reply OK", a two-task prompt that needs two tools at once, the weather ask in Chinese, "list your tools without calling them", `1,200 USD` with a comma, and a weather question with no city named.

## Results

| Model | Cases passed | Prompt tokens (avg) | Completion tokens (avg) | Avg latency | Cost per call | Per 1,000 calls |
|---|---|---|---|---|---|---|
| gpt-5.6-luna | 8/8 | 179 | 38.6 | 1.36s | $0.000066 | $0.07 |
| deepseek-v4-flash | 8/8 | 546 | 105.6 | 1.10s | $0.000231 | $0.23 |
| gpt-6.2-sol | 8/8 | 179 | 34.5 | 2.48s | $0.000563 | $0.56 |
| deepseek-v4-pro | 8/8 | 609 | 107.8 | 2.22s | $0.001002 | $1.00 |
| gpt-6.3-astra | 8/8 | 179 | 37.2 | 5.72s | $0.002340 | $2.34 |
| gemini-4-neon | 8/8 | 363 | 132.5 | 9.08s | $0.002461 | $2.46 |

Costs use the token counts returned in each response `usage` and Poixe's December 26 prices from `backend.poixe.com/api/tool/price_v2`, after the 0.8× level discount: luna $0.16/$0.96 per million, deepseek-v4-flash $0.2388/$0.9552, gpt-6.2-sol $1.60/$8, deepseek-v4-pro $1.0746/$3.2239, gpt-6.3-astra $6.40/$32, gemini-4-neon $2.40/$12.

## Where the models actually differed

**The same schema cost 172 to 625 prompt tokens.** Every request carried the identical tool block and a one-line user message. The three GPT models counted 172–195 prompt tokens; gemini-4-neon 354–380; deepseek-v4-flash 539–562; deepseek-v4-pro 602–625. Each vendor's tokenizer and counting method is its own, so the number that matters is the one in the response you are billed on. If you staple 20 tools onto every request, that multiplier is where your margin goes.

**GPT models advertise a tool I never sent.** Asked to list their tools, gpt-6.3-astra, gpt-6.2-sol and gpt-5.6-luna all printed four names: the three I defined plus `multi_tool_use.parallel`. That wrapper is an OpenAI Responses-style construct leaking into the Chat Completions tool list. Harmless here, but it is a real name your tool-routing code can collide with.

**Chinese city names get normalized — or not.** For the Chinese prompt, gemini-4-neon and deepseek-v4-pro wrote `"city": "Hangzhou"`, while gpt-6.3-astra, gpt-6.2-sol, gpt-5.6-luna and deepseek-v4-flash passed `"city": "杭州"` straight through. Both are correct JSON; only one matches a strict English lookup table. If your function does exact matching, normalize on your side.

**Two models answer and call a tool in the same message.** deepseek-v4-flash returned a non-empty `content` string ("I'll look that up for you.") alongside `tool_calls` on two of its eight cases. Code that assumes `content == null` whenever tools fire will either double-print or crash.

**Latency had nothing to do with price.** gpt-5.6-luna averaged 1.36s and deepseek-v4-flash 1.10s, while gemini-4-neon averaged 9.08s — including 39.28s for the trivial "reply OK" request. gpt-6.3-astra hit 18.35s on the Chinese case. Reasoning tokens over the eight calls: 59 (astra), 37 (sol), 73 (luna), 319 (deepseek-v4-pro), 251 (deepseek-v4-flash).

**Nobody hallucinated a tool call.** All six returned a plain answer to "reply OK" and "list your tools", and all six asked *which city* instead of inventing one when the weather question had no city. In this sample the JSON schema's `required` fields held.

## The other three models were down

Three of nine models — `qwen3-32b`, `kimi-k2.7-code` and `claude-sonnet-5-6` — returned **HTTP 503 on every single request** (2 of them in the first sweep, all 3 within the second look at 19:03–19:20 CST, and still 503 when retried around 19:22):

```
{"error":{"message":"This model is currently under heavy load. Please switch to another model or try again later."}}
```

That is a third of the roster unavailable during a 20-minute window. If your agent loops over models, treat 503 as a routing signal, not as a failure to log and retry blindly — the error body tells you to switch.

## What a relay will block

Custom `function` tools are the safe part. Poixe's docs page on tool calling restrictions says the limits apply to **provider built-in tools**, because per-call or per-resource billing cannot be allocated reliably inside an aggregator. As of December 26, 2026 the disabled list is:

- **OpenAI Responses:** `code_interpreter`, `computer_use_preview`, `file_search`, `image_generation`
- **Anthropic Messages:** `code_execution_20250522`, `code_execution_20250825`
- **Google Gemini Content:** `code_execution`, `file_search`

Search tools (OpenAI/Claude `web_search`, Gemini `google_search` and `google_maps`) stay available and are billed the way the vendor bills them. If you need code execution, the documented escape hatch is to expose your own sandbox as a custom function.

![Poixe Docs: current disabled list by protocol](../../../assets/images/blog/function-calling-api-relay-test-2.png)

*The disabled list on the same page: the four OpenAI Responses built-in tools are off by default. Screenshot 2026-12-26.*

## What this test does not prove

Eight cases, one run, one relay, and no `strict` schema mode. I never fed a tool result back for the second turn, never tested 20 tools in one request, and never tested nested or array arguments. A 6/6 score on simple schemas says function calling is now table stakes, not that every model will survive your 15-tool production prompt. The numbers that will actually move your bill — prompt tokens per tool, hidden wrapper names, content-plus-tool-call returns, and how many models return 503 at once — are not things the vendor comparison tables show you.

## Sources

- Poixe docs, Tool Calling Restrictions (checked 2026-12-26): https://docs.poixe.com/en/api-reference/introduction/differences/tools
- Poixe docs, Base URL and protocol entry points: https://docs.poixe.com/en/api-reference
- Poixe pricing (8.0× discount shown, $5 minimum top-up): https://poixe.com/pricing
- Poixe price API snapshot, 2026-12-26: `https://backend.poixe.com/api/tool/price_v2`
- Model IDs and count (188) from `https://api.poixe.com/v1/models`, 2026-12-26
- Test run log, 8 cases × 8 models, 2026-12-26 19:00–19:22 CST (6 models answered; 3 returned 503)
