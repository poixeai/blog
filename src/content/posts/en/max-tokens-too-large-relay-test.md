---
title: "max_tokens is too large: the exact output ceiling for 38 models on one API (188 IDs tested, December 2026)"
pubDatetime: 2026-12-27T02:15:00Z
modDatetime: 2026-12-27T02:15:00Z
description: "We sent max_tokens: 1000000 to all 188 model IDs on api.poixe.com: 38 came back with an explicit ceiling (gpt-4o 16,384, gpt-4.1 32,768, gpt-5.x 128,000, DeepSeek 393,216, qwen-max 8,192), 26 accepted the number, 18 were refused by the model allowlist and 106 were 503. Plus: which models reject max_tokens and demand max_completion_tokens."
tags: [api-gateway, openai, troubleshooting, api-limits]
draft: false
ogImage: "../../../assets/images/blog/max-tokens-too-large-relay-test-cover.png"
---

![Poixe Docs, OpenAI Chat Completions protocol: the max_completion_tokens parameter entry](../../../assets/images/blog/max-tokens-too-large-relay-test-cover.png)

*Screenshot: docs.poixe.com, OpenAI Chat Completions protocol — `max_completion_tokens` is documented as "the maximum number of tokens the model can generate (including reasoning tokens)", a replacement for the deprecated `max_tokens`. Captured 2026-12-27.*

`max_tokens is too large: 1000000. This model supports at most 16384 completion tokens` is one of those errors that is more useful than the request that caused it. The message is generated upstream (the response carries `poixe-error-source: upstream`), so it carries the vendor's own number — which is exactly the figure that vendor docs tend to bury.

Between **10:01 and 10:16 CST on December 27, 2026**, I sent the same one-line request (`"Reply with the single word OK."`) to all **188 model IDs** returned by `GET https://api.poixe.com/v1/models`, each time with `max_tokens: 1000000` — and, where the model refused that field, `max_completion_tokens: 1000000`.

![Poixe Docs, Upstream Errors page: "the response body of an upstream error generally preserves the original error structure of the upstream protocol"](../../../assets/images/blog/max-tokens-too-large-relay-test-2.png)

*Screenshot: docs.poixe.com, Upstream Errors — the 400s in this test arrive with `poixe-error-source: upstream` and the provider's own error text.*

## What 188 IDs answered to a million-token request

| Response | IDs | What it was |
| :--- | ---: | :--- |
| **200 OK** | 26 | Accepted 1,000,000 as a ceiling and generated 5–98 tokens |
| **400, numeric ceiling** | 38 | OpenAI's `supports at most N completion tokens`, or DeepSeek/Qwen's `valid range [1, N]` |
| **400, allowlist** | 18 | 8 image models and 10 codex/pro IDs: `not allowed for provider default under relay format openai_completions` |
| **503 model_overloaded** | 106 | All 28 Claude on Chat Completions, all 17 Grok, all 12 Doubao, all 5 Kimi, most Qwen3 and o-series |

106 of 188 is a lot, and it was not transient: a retry fifteen minutes later still returned 503 on the same 106. Only `gemini-4-hydrogen` came back.

## The output ceilings, by family

The 38 models that answered with a number, grouped:

| Family | Ceiling | Field the limit applies to | IDs |
| :--- | ---: | :--- | :--- |
| `qwen-max` | 8,192 | `max_tokens` | 1 |
| `qwen-plus-2025-04-28` | 16,384 | `max_tokens` | 1 |
| gpt-4o family (incl. `gpt-4o-mini`) | 16,384 | `max_tokens` | 5 |
| gpt-4.1 family (incl. mini / nano) | 32,768 | `max_tokens` | 5 |
| `qwen-plus`, `qwen-plus-latest`, `qwen-long` | 32,768 | `max_tokens` | 3 |
| `gpt-oss-120b` / `gpt-oss-20b` | 65,536 | `max_tokens` | 2 |
| `o3-mini` | 100,000 | `max_completion_tokens` | 1 |
| gpt-5 family (5, 5.1, 5.2, 5.4, 5.5, 5.6 + snapshots) | 128,000 | `max_completion_tokens` | 17 |
| DeepSeek (`deepseek-flash`, `-v4-flash`, `-v4-pro`) | 393,216 | `max_tokens` | 3 |

The numbers are exact, not rounded — taking each one to the boundary confirms it: `gpt-4o-mini` 16,384 → 200 and 16,385 → 400; `gpt-5.2` 128,000 → 200 and 128,001 → 400; `deepseek-v4-flash` 393,216 → 200 and 393,217 → 400; `qwen-plus` 32,768 → 200 and 32,769 → 400.

## max_tokens or max_completion_tokens?

Twenty models (every gpt-5.x ID plus `o3-mini`) reject `max_tokens` outright: `Unsupported parameter: 'max_tokens' is not supported with this model. Use 'max_completion_tokens' instead.` Send `max_completion_tokens` and the same request works.

That rule is not stable for the newest IDs. In my rounds, `gpt-6.2-sol` returned that exact 400 for `max_tokens: 1000000` at 10:04 CST and then returned **200 six times in a row** for the same request at 10:16. `gpt-5.6-terra` refused `max_tokens: 32` at 10:15 and then accepted it six times two minutes later. Same key, same body. If you hit that error on a 5.6 or 6.x model, retry before rewriting your client — or just always send `max_completion_tokens`, which every gpt-5.x and gpt-6.x ID accepts.

Claude behaves differently again: `/v1/messages` with `max_tokens: 1000000` returned 200 for `claude-sonnet-5`, `claude-sonnet-5-6`, `claude-haiku-4-5` and `claude-haiku-5-5` — no ceiling error at all, just 4 output tokens.

## A million-token ceiling is not a million-token bill

The 26 IDs that accepted 1,000,000 were 15 Gemini IDs (`gemini-3.1-pro-preview` through `gemini-2.5-flash`, plus `gemini-4-neon`, `gemini-4-carbon`, `gemini-4-hydrogen`, `gemini-helium`) and 11 gpt-6.x / 5.6 IDs. All of them returned `finish_reason: "stop"` after 5 to 98 completion tokens, and `usage` reported only what was generated. Asking for a huge ceiling costs nothing extra — `gpt-6.3-astra` even accepted `max_tokens: 2000000`.

What *does* cost something is the input side. The same eight-token message reported very different `prompt_tokens`:

| Model | `prompt_tokens` for the same message |
| :--- | ---: |
| `gemini-3.8-flash`, `gemini-3.5-flash`, `gemini-3.1-pro-preview`, `gemini-3.1-flash-lite` | 8 |
| `gpt-5.x` / `gpt-6.x` (except 6.3-astra) | 13 |
| `gpt-4o-mini`, `gpt-4.1-mini` | 14 |
| `qwen-plus`, `qwen-max` | 15 |
| `deepseek-v4-flash` | 37 |
| `gemini-4-neon`, `-carbon`, `-hydrogen`, `gemini-helium` | 41 |
| `gpt-oss-120b` | 78 |
| `deepseek-v4-pro` | 90 |
| `gpt-6.3-astra` | **309** |

Tokenizers differ, so 8 vs 13 is noise. 13 vs 309 inside one family is not: `gpt-6.3-astra` bills 309 input tokens for a request whose visible text is seven words, every time (three runs, same number). At its $8-per-million list input price and the 0.8 discount, that is about **$0.002 of input per call** that your prompt never shows. `deepseek-v4-flash` (37) vs `deepseek-v4-pro` (90) is the same pattern.

## What to do when the error lands

1. Read the number in the message — it is the ceiling, and it is usually lower than the context window you configured.
2. If it says `Unsupported parameter: 'max_tokens'`, switch the field to `max_completion_tokens` before anything else.
3. Cap generation on purpose. A client that sends `max_tokens: 128000` to `gpt-5.2` will not be rejected, but a rambling answer can spend that budget; the ceiling is a worst case, not a target.
4. Treat the ceiling as per-channel: 106 of 188 IDs were returning 503 in the same window, so re-run the check before you hard-code anything from these tables.

## Sources

- Poixe Docs, OpenAI Chat Completions protocol (`max_completion_tokens`, `max_tokens`): https://docs.poixe.com/en/api-reference/text-api/openai-completions/overview
- Poixe Docs, Upstream errors (`poixe-error-source: upstream`, `Poixe-Request-Id`): https://docs.poixe.com/en/api-reference/introduction/errors/upstream
- Poixe model list: https://api.poixe.com/v1/models (188 IDs, fetched 2026-12-27 10:01 CST)
- Poixe pricing and top-up: https://poixe.com/pricing — 80% of list price, top-up from $5
- Live tests: 188 IDs × `max_tokens: 1000000` at 10:01–10:05 CST; boundary checks 10:08 CST; field flip-flop and repeat runs 10:11–10:16 CST; Claude via `/v1/messages` at 10:07 CST
