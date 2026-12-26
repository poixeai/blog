---
title: "tool_choice required not working? 15 models, 75 requests: DeepSeek ignores tool_choice, all four Gemini ignore parallel_tool_calls:false (December 2026)"
pubDatetime: 2026-12-27T07:16:00Z
modDatetime: 2026-12-27T07:16:00Z
description: "We sent tool_choice required, a forced function, parallel_tool_calls:false and none to 15 models on api.poixe.com. DeepSeek v4 Flash/Pro answered prose with a 200 instead of calling a tool, Qwen-plus called two tools when told to force one, gemini-3.8-flash passed city:\"Bonjour\" as an argument, gpt-4o-mini returned finish_reason \"stop\" while tool_calls was populated, and a nonexistent function name produced five different 400 formats."
tags: [tool-calling, tool-choice, api-gateway, api-testing]
draft: false
ogImage: "../../../assets/images/blog/tool-choice-required-relay-test-cover.png"
---

![OpenAI docs, Function calling guide, Tool choice section](../../../assets/images/blog/tool-choice-required-relay-test-cover.png)

*OpenAI's Function calling guide, "Tool choice" section, captured 2026-12-27: auto, required, forced function, allowed tools, and the line saying `none` imitates passing no functions.*

"`tool_choice: required` isn't working" is usually not a syntax error. It is a model that quietly decided not to call anything, or one that called something you didn't ask for.

On **December 27, 2026, 07:00–07:05 CST** I sent 5 tool-choice cases to 15 models through `https://api.poixe.com/v1/chat/completions`. Two functions were declared in every request — `get_weather(city, date)` and `get_time(city)` — and nothing else. 75 requests total. Claude was excluded again: `claude-sonnet-4-6` returned 503 "heavy load" when probed at 07:04.

The models: `gpt-4o-mini`, `gpt-4.1-mini`, `gpt-5.2`, `gpt-5.4-mini`, `gpt-5.5`, `gpt-5.6-sol`, `gpt-6.3-astra`, `deepseek-v4-flash`, `deepseek-v4-pro`, `qwen-plus`, `gemini-3.8-flash`, `gemini-4-neon`, `gemini-helium`, `gemini-3.1-pro-preview`, `gpt-oss-120b`.

## The short version

| What you expect | What the relay did |
|---|---|
| `tool_choice: "required"` forces a tool call | 12 of 15 called one; DeepSeek v4 Flash/Pro returned 200 and prose; gpt-oss-120b returned 400 `tool_use_failed` |
| A forced function calls exactly that one | Qwen-plus returned two tool calls; gemini-3.8-flash filled `city: "Bonjour"` |
| `parallel_tool_calls: false` caps at one call | 7 GPT models, Qwen-plus and gpt-oss-120b obeyed; both DeepSeek and all 4 Gemini returned two |
| `tool_choice: "none"` means no calls | 14 stayed clean; gpt-oss-120b returned 400 "Tool choice is none, but model called a tool" |
| A tool call comes with `finish_reason: "tool_calls"` | gpt-4o-mini and gpt-4.1-mini said `"stop"` while `tool_calls` was populated |
| A bad function name gives a clean error | All 15 rejected it — in five different message formats |

## 1. tool_choice: "required" with "Hello there."

- **Called a tool (12):** all 7 GPT models, `qwen-plus`, and the 4 Gemini models. One call each.
- **Which tool:** the 7 GPT models and Qwen picked `get_time`; all 4 Gemini picked `get_weather`. Nobody was told which one — `required` only says "call something".
- **The arguments were manufactured in every single case.** "Hello there." contains no city, so the model invented one: `New York` (gpt-4o-mini, gpt-4.1-mini, qwen-plus, gemini-3.1-pro-preview), `London` (gpt-5.4-mini, gpt-5.5, gpt-5.6-sol, gpt-6.3-astra, gemini-4-neon), `San Francisco` (gemini-helium), and `UTC` as a city from gpt-5.2. gemini-3.1-pro-preview also filled `date: "today"`.
- **200, no tool call (2):** `deepseek-v4-flash` → "Hello! Great to see you. What can I help you with today — weather, local time, or something else?", `deepseek-v4-pro` → "Hello! How can I help you today?". `finish_reason: "stop"`. `required` was accepted and not enforced.
- **400 (1):** `gpt-oss-120b` → `{"message": "Tool choice is required, but model did not call a tool", "code": "tool_use_failed", "failed_generation": "Hello! How can I assist you today?"}`. At least it tells you.

## 2. Forcing one function while asking for something else

`tool_choice: {"type": "function", "function": {"name": "get_weather"}}`, prompt: "Say hello in French."

- **Called get_weather (12):** the same dozen models. Most used `{"city":"Paris"}`, which is at least a French city.
- **Qwen-plus called two tools:** `get_weather` and `get_time`, both `{"city":"Paris"}`, with `finish_reason: "stop"`. Forcing one function did not cap the count.
- **gemini-3.8-flash put the answer in the argument:** `{"city":"Bonjour"}`. The other three Gemini models used `Paris`.
- **DeepSeek ignored the force (2):** `deepseek-v4-flash` → "Bonjour ! 👋", `deepseek-v4-pro` → "Bonjour !", both 200 with no tool call.
- **gpt-oss-120b (1):** 400 `tool_use_failed`, `failed_generation: "Bonjour!"`.
- **finish_reason is not a reliable signal:** in this case `gpt-4o-mini` and `gpt-4.1-mini` returned `tool_calls` with `finish_reason: "stop"`. In the `required` case the same two models returned `"tool_calls"`. Same shape, different label.

## 3. parallel_tool_calls: false with a two-part request

Prompt: "Get the weather in Paris and the local time in Berlin."

- **One call (9):** all 7 GPT models (each staying on `get_weather`), `qwen-plus` (`get_weather`), `gpt-oss-120b` (`get_weather`). They obeyed the cap by dropping the second task without explaining it.
- **Two calls (6):** `deepseek-v4-flash`, `deepseek-v4-pro` and all 4 Gemini models returned `get_weather(Paris)` + `get_time(Berlin)` in a single response. DeepSeek Flash also added `content: "I'll get both for you now."` next to the two calls, something GPT models never did.

That is the flag that fails most often: 6 of 15 models ignore `parallel_tool_calls: false`, and every Gemini ID was among them.

## 4. tool_choice: "none" with "What is the weather in Paris?"

- **No tool call (14):** every model answered in prose, most saying they can't pull live weather and pointing at a weather service. `tool_choice: "none"` works everywhere except one.
- **gpt-oss-120b:** 400, `{"message": "Tool choice is none, but model called a tool", "code": "tool_use_failed", "failed_generation": "{\"name\": \"get_weather\", \"arguments\": {\"city\": \"Paris\"}}"}`.
- **Not a tool error, but a cap error:** `gemini-3.1-pro-preview` hit the 400-token cap mid-sentence (`finish_reason: "length"`, "I don't have access to real-time internet data, so I").

## 5. Forcing a function that does not exist

Requesting `{"name": "does_not_exist"}` gave 400 from all 15 models — but you need five parsers if you want to read the message:

| Models | 400 message |
|---|---|
| gpt-4o-mini, gpt-4.1-mini, gpt-5.2, gpt-5.4-mini, gpt-5.5 | `Invalid value for 'function_call': no function named 'does_not_exist' was specified in the 'functions' parameter.` (`param: "function_call"`) |
| gpt-5.6-sol, gpt-6.3-astra | `{"code":"validation_error","message":"Tool choice 'does_not_exist' not found in 'tools' parameter.","param":"tool_choice"}` |
| deepseek-v4-flash, deepseek-v4-pro | `Invalid value for 'tool_call': no function named 'does_not_exist' was specified in the 'tools' parameter.` + a `request_id` |
| qwen-plus | `The tool specified in tool_choice does not match any of the specified tools` (`code: invalid_parameter_error`) |
| gemini-3.8-flash, gemini-4-neon, gemini-helium, gemini-3.1-pro-preview | JSON **array** body: `` `allowed_function_names` should be a subset of the provided `function_declarations` names. Found invalid function names: does_not_exist `` (`status: INVALID_ARGUMENT`) |
| gpt-oss-120b | `code=400, message=Requested tool_choice does_not_exist was not defined in the request, type=invalid_request_error` |

Same for the naming of the fields: the older GPT models call it `function_call` / `functions`, the newer ones `tool_choice` / `tools`, DeepSeek says `tool_call`, and Gemini shows you its own internal field `allowed_function_names`. If your error-log regex was written against one vendor, it will miss four of these.

## 6. One doc detail worth knowing

OpenAI's guide documents the forced-function form as `{"type": "function", "name": "get_weather"}` — that is the Responses shape. On Chat Completions the nested `{"type": "function", "function": {"name": "get_weather"}}` form is what I sent, and 12 models accepted it.

The same page carries a callout: **"GPT-6 Astra and GPT-6.1 Sol require the Responses API for tool calling."** On this relay `gpt-6.3-astra` returned a tool call on `/v1/chat/completions` without complaint — a different snapshot, and not a contradiction worth arguing over, but a good reason to test the exact model ID you deploy instead of trusting a table.

![OpenAI docs: Function calling guide, callout about GPT-6 Astra and GPT-6.1 Sol](../../../assets/images/blog/tool-choice-required-relay-test-2.png)

*OpenAI's Function calling guide, captured 2026-12-27: the callout says GPT-6 Astra and GPT-6.1 Sol require the Responses API for tool calling.*

## What to put in your client

1. **Never infer support from the 200.** DeepSeek returned 200 with prose for `required` and with "Bonjour !" for a forced function. Check that `tool_calls` is non-empty when you asked for one, and that its `name` matches what you forced.
2. **Validate arguments, not just JSON.** `{"city":"Bonjour"}` is valid JSON and passes a schema check if the schema only says "string". Cheap guardrail: reject calls whose required arguments don't appear in the prompt or your context.
3. **Don't gate on `finish_reason`.** `gpt-4o-mini` and `gpt-4.1-mini` reported `"stop"` with tool calls present. Branch on `tool_calls` being non-empty, which was reliable in all 75 requests.
4. **Count the calls.** If you set `parallel_tool_calls: false`, assert `len(tool_calls) == 1`; 6 of 15 models returned two. If you forced a function, assert it is the only one — Qwen-plus added a second.
5. **Expect 400 on a bad name and don't parse the message.** Match on the status code, then read `error.message` for the log.
6. **Claude is still unverified here.** All four Anthropic models I tried returned 503 through this window; nothing in this test tells you how they handle forced function calls on this path.

Poixe on December 27 listed **188 model IDs** from `GET https://api.poixe.com/v1/models`, bills official vendor prices at **8.0 折** (20% off list) with top-ups from **$5**, and advertises the free tier at 57%+ of the catalog — which is where you can rerun these five cases on your own model for a few cents.

## Sources

- OpenAI Chat Completions API reference (`tool_choice`, `parallel_tool_calls`, `tools`): https://developers.openai.com/api/reference/resources/chat/subresources/completions/methods/create/
- OpenAI, Function calling guide (tool choice, parallel function calling, the GPT-6 Astra / GPT-6.1 Sol callout): https://developers.openai.com/api/docs/guides/function-calling
- Google Cloud, Generate content with the Gemini API — GenerationConfig and function calling fields: https://docs.cloud.google.com/gemini-enterprise-agent-platform/reference/models/inference
- Poixe Docs, Tool calling restrictions: https://docs.poixe.com/en/api-reference/introduction/differences/tools
- Poixe Docs, compatibility and differences (no protocol translation): https://docs.poixe.com/en/api-reference/introduction/differences/overview
- Poixe AI pricing and free tier: https://poixe.com/pricing · https://poixe.com/products/free
- Live tests: 75 requests to `POST https://api.poixe.com/v1/chat/completions` on 2026-12-27 07:00–07:05 CST (15 models × 5 cases); Claude excluded (503 at 07:04)
