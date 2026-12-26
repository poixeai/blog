---
title: "max_tokens vs max_completion_tokens: 9 models tested, 2 ignored the cap and 2 ignored stop (December 2026)"
pubDatetime: 2026-12-26T12:35:00Z
modDatetime: 2026-12-26T12:35:00Z
description: "Set the output cap to 50 and ask for a 400-word announcement. GPT and Gemini capped it, deepseek-v4-pro and deepseek-v4-flash ignored max_completion_tokens and wrote 462 and 414 words instead, and gpt-6.2-sol and gpt-5.6-luna ignored stop sequences. What the vendor docs say, and what came back."
tags: [api-reference, api-relay, testing, openai, deepseek]
draft: false
ogImage: "../../../assets/images/blog/max-tokens-vs-max-completion-tokens-cover.png"
---

![DeepSeek API docs, Chat Completions: reasoning_effort and max_tokens, 1 to 384K, default 8K non-thinking / 64K thinking](../../../assets/images/blog/max-tokens-vs-max-completion-tokens-cover.png)

*DeepSeek's Chat Completions reference, checked December 26, 2026: `max_tokens` takes 1 to 384K, defaults are 8K non-thinking / 64K thinking (128K at `reasoning_effort: max`) — and it takes `max_tokens`, not `max_completion_tokens`. Screenshot 2026-12-26.*

Two parameters promise the same thing: `max_tokens` ("the maximum number of tokens") and `max_completion_tokens` ("an upper bound for the number of tokens that can be generated, including reasoning tokens"). On one endpoint, with the same prompt, they should not give different answers. They do.

On December 26, 2026 I sent the same prompt to nine models through `api.poixe.com/v1/chat/completions`: "Write a 400-word product announcement for a smart kettle that keeps tea at an exact temperature." Once with `max_tokens: 50`, once with `max_completion_tokens: 50`. Then a second prompt: "List the numbers 1 to 20 in English words, separated by commas. Add the word BANANA immediately after the number five, then continue," with `stop: ["BANANA"]` and a 400-token cap.

## The results table

| Model | `max_tokens: 50` | `max_completion_tokens: 50` | `stop: ["BANANA"]` |
|---|---|---|---|
| gpt-6.3-astra | capped at 50, 0 words (50 reasoning) | capped at 50, 0 words | **worked** — stopped at "five," |
| gpt-6.2-sol | capped at 50, 5 words | capped at 50, 1 word | **ignored** — full list, BANANA included |
| gpt-5.6-luna | capped at 50, 0 words (50 reasoning) | capped at 50, 0 words | **ignored** — full list, BANANA included |
| gemini-4-neon | capped at 50, 0 words | capped at 50, 0 words (99.1 s) | not testable: 400-token cap spent, no text, `finish_reason: length` |
| deepseek-v4-flash | capped at 50, 0 words (50 reasoning) | **ignored** — 865 tokens, 414 words | **worked** — stopped at "five," |
| deepseek-v4-pro | capped at 50, 0 words (50 reasoning) | **ignored** — 1,297 tokens, 462 words (25.9 s) | **worked** — stopped at "five," |
| qwen3-32b, kimi-k2.6, claude-haiku-5-5 | 503 heavy load on all four requests | 503 | 503 |

Three of the nine models returned HTTP 503 "This model is currently under heavy load" for every request in the window (20:15–20:35 CST) — the same failure mode as my function-calling test an hour earlier. Claude through the OpenAI-compatible endpoint was inside that 503 group all evening.

## What the two parameters are supposed to be

OpenAI's own Chat Completions reference is unusually blunt about it:

> `max_tokens` is deprecated. O-series models and some other reasoning models reject it. To set a limit, remove `max_tokens` and set `max_completion_tokens` to a positive integer. The limit includes both visible output and reasoning tokens.

DeepSeek's reference documents **only** `max_tokens` (1 to 384K, default 8K in non-thinking mode and 64K in thinking mode, 128K at `reasoning_effort: max`) and its own `thinking` object and `reasoning_effort` (`none` / `low` / `high` / `max`). Neither vendor documents the other name. That asymmetry is exactly what the test found: through the relay, both OpenAI and Gemini models honoured both names — and both DeepSeek models honoured `max_tokens` while **ignoring** `max_completion_tokens`, which does not appear in its API at all.

So "which one is correct" is a per-vendor question. If you send only one, send `max_tokens` to DeepSeek and `max_completion_tokens` to OpenAI reasoning models; if you route one request shape to every vendor, verify with `finish_reason` on the first call (a capped answer comes back `finish_reason: "length"`).

## A cap of 50 usually buys you zero words

Look at the "0 words" cells. Five of the six reachable models — gpt-6.3-astra, gpt-5.6-luna, gemini-4-neon, deepseek-v4-flash and deepseek-v4-pro — capped the answer at exactly 50 tokens and returned an **empty string**: all 50 tokens went to reasoning, so the visible answer never started. `usage.completion_tokens` came back as 50 (or 0 with `reasoning_tokens: 50` on gpt-6.3-astra), `finish_reason` was `length`, `content` was `""`. Only gpt-6.2-sol emitted words at all (5, then 1).

This is the practical trap behind "my API returns blank responses": you did not break the model, you set a cap smaller than its thinking budget. Setting `max_tokens` is not how you make an answer short. Lower the thinking budget instead — `reasoning_effort` (DeepSeek accepts `none`…`max`; OpenAI's reference lists `none`, `minimal`, `low`, `medium`, `high`, `xhigh`, `max` with `medium` in the schema default), or DeepSeek's `thinking: {type: "disabled"}` — and keep the token cap as a spend backstop, not a style control.

The two GPT models that did emit partial text cut mid-markdown: gpt-6.2-sol's 50-token answer was `## Meet Tempora: The Smart`; with `max_completion_tokens: 50` it was one word, `**Introducing`. Any parser that expects closed JSON will fail on these, so check `finish_reason == "length"` before you parse.

## stop is a hint, not a guarantee

OpenAI's reference says: "Omit `stop` for models that do not support stop sequences, including `gpt-6.3-astra` and `gpt-6-luna`. Up to 4 sequences." DeepSeek documents "up to 16 sequences, each a non-empty string of at most 512 bytes".

My results do not match the OpenAI doc line: **gpt-6.3-astra honoured `stop`** (it returned `one, two, three, four, five,` and stopped, 8 completion tokens, `finish_reason: stop`), while **gpt-5.6-luna ignored it** and printed the whole list including `BANANA` — and so did gpt-6.2-sol. Both DeepSeek models honoured it. In other words, the model documented as *not* supporting stop sequences did, and two others in the same family did not.

![DeepSeek API docs: stop parameter, nullable, default null, up to 16 sequences of at most 512 bytes](../../../assets/images/blog/max-tokens-vs-max-completion-tokens-2.png)

*DeepSeek's `stop` definition: nullable, default null, up to 16 sequences, each at most 512 bytes UTF-8. Screenshot 2026-12-26.*

If you need generation to end on a marker, enforce it yourself: ask for a delimiter in the prompt, then truncate the string on your side. Sending `stop` costs nothing, so keep it as a cheap first line of defence — just never make a safety check, a billing cap, or a JSON boundary depend on it.

## Latency and the rest

- gemini-4-neon took **99.1 s** on a request capped at 50 tokens and 64.0 s on the stop test that returned no text at all. A model that thinks before it writes will spend your cap before your timeout helps you.
- deepseek-v4-pro spent 25.9 s producing 1,297 tokens when the cap was ignored, and 2.3 s on the 50-token runs.
- Two sequential `stop` lists (`["BANANA"]` and `["BANANA","ten","fifteen"]`) produced identical output on every model tested, so the extra entries changed nothing on this prompt.

## What I would write in code

1. **Send the vendor's name.** `max_tokens` for DeepSeek and Gemini-native, `max_completion_tokens` for OpenAI (its docs call `max_tokens` deprecated). If one client serves all of them, set both and accept the 400s — or branch per model.
2. **Cap the thinking budget, not the answer.** Use `reasoning_effort` / `thinking` to shorten answers; leave 200–800 tokens of headroom on `max_*` for the model to think and still write a sentence.
3. **Always check `finish_reason`.** `"length"` means truncated — an empty `content` with `"length"` is a cap problem, not a bug report.
4. **Never depend on `stop`.** Two of five reachable models ignored it, and the documented support list disagrees with what the API did.

Poixe AI served 188 model IDs on December 26, 2026, on the OpenAI-compatible endpoint at `https://api.poixe.com/v1` for GPT, Gemini, DeepSeek and Qwen models, with Anthropic's `document`-style API on the bare host. Prices used elsewhere in this piece are the December 26 `price_v2` levels with the 0.8× discount.

## Sources

- OpenAI Chat Completions reference — `max_completion_tokens`, deprecated `max_tokens`, `stop` limits (checked 2026-12-26): https://developers.openai.com/api/reference/resources/chat/subresources/completions/methods/create/
- DeepSeek API reference, Chat Completions — `max_tokens` 1–384K, `reasoning_effort`, `stop` up to 16 sequences (checked 2026-12-26): https://api-docs.deepseek.com/api/create-chat-completion
- Poixe AI docs (protocols, three endpoints): https://docs.poixe.com/en
- Poixe AI pricing (188 models, 8 折, top-up from $5): https://poixe.com/pricing
