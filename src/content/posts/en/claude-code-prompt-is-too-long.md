---
title: "Claude Code says \"prompt is too long\": 200K or 1M depends on the model, plus 6 fixes and the gateway setting (December 2026)"
pubDatetime: 2026-12-25T07:25:00Z
modDatetime: 2026-12-25T07:25:00Z
description: "Claude Code's \"prompt is too long\" error is not an outage or a rate limit — the conversation plus attachments has outgrown the model's context window. Current Claude models ship a 1M window, older ones stop at 200K, and behind a relay like Poixe the two behave differently. Here is what counts toward the window, what we measured on api.poixe.com, and the six fixes from Anthropic's own error reference."
tags: [claude-code, anthropic, context-window, api-gateway, troubleshooting]
draft: false
ogImage: "../../../assets/images/blog/claude-code-prompt-is-too-long-cover.png"
---

![Claude Code docs, Error reference: "Prompt is too long", screenshot 25 December 2026](../../../assets/images/blog/claude-code-prompt-is-too-long-cover.png)

*Claude Code docs, Error reference — "Prompt is too long", screenshot 25 December 2026.*

`Prompt is too long` is the one Claude Code error that people misread in both directions. It is not an outage, and it is not a rate limit. The Claude Code docs define it in one line: *the conversation plus attached files exceeds the model's context window.* In an interactive session the same condition prints as `Context limit reached · /compact or /clear to continue`.

The surprise in December 2026 is the number behind it. Most current Claude models have a **1M-token** context window, but plenty of models still on sale stop at 200K — and a relay sees both.

## Which limit applies to your session

Straight from Anthropic's models table (checked 25 December 2026):

| Model (Anthropic API id) | Context window |
|---|---|
| Claude Fable 5.2, Opus 5.6, Sonnet 5.6, Haiku 5.5 | 1M tokens |
| Claude Opus 5.5 / 5, Opus 4.8 / 4.7 / 4.6 | 1M tokens |
| Claude Sonnet 5.5 / 5, Sonnet 4.6 | 1M tokens |
| Claude Opus 4.5, Sonnet 4.5, Haiku 4.5 | 200K tokens |

![Anthropic's All models table, context window column, screenshot 25 December 2026](../../../assets/images/blog/claude-code-prompt-is-too-long-2.png)

*Anthropic's All models table, 25 December 2026: the context window column splits cleanly into 1M and 200K rows.*

All of those IDs are on Poixe: `api.poixe.com/v1/models` listed **188** models on 25 December 2026, including `claude-sonnet-5-6`, `claude-opus-5-6`, `claude-haiku-5-5` (1M) and `claude-sonnet-4-5`, `claude-haiku-4-5`, `claude-opus-4-5` (200K). Claude Code points at a relay with two environment variables and no `/v1` suffix — `ANTHROPIC_BASE_URL=https://api.poixe.com`, `ANTHROPIC_API_KEY=<Poixe token>` — which is what [docs.poixe.com](https://docs.poixe.com/en/use-cases/code/claude-code) recommends.

## What actually fills the window

Anthropic's context-window docs are blunt about the ingredients: the system prompt, every message in `messages` (tool results, images, documents included), your tool definitions, and the output Claude generates — including thinking. On Opus 4.5 and later, Sonnet 4.6 and later, Haiku 5.5 and the Fable/Mythos models, previous thinking blocks stay in the conversation and count as input tokens.

Claude Code's own walkthrough puts sample numbers on each piece: system prompt ~4,200 tokens, MCP tool names 120, user `CLAUDE.md` 320, project `CLAUDE.md` 1,800, skill descriptions 450 — before you have typed anything. Add file reads and a large MCP server and you can burn 100K tokens without a long chat. Anthropic's docs also warn that accuracy degrades as the window fills ("context rot"), so the biggest context is not automatically the best one.

## What we measured through Poixe

On 25 December 2026 we sent oversized prompts to `https://api.poixe.com/v1/messages` (Anthropic Messages protocol, `x-api-key`, `anthropic-version: 2023-06-01`) with a Poixe token:

| Model | Input tokens | Result |
|---|---:|---|
| `claude-haiku-5-5` | 240,020 | **200**, reply `ok`, usage echoed `anthropic/claude-haiku-5.5` |
| `claude-haiku-4-5` | 120,016 | **200**, reply `ok` |
| `claude-haiku-4-5` | ~315,025 | **400** `invalid_request_error`: "This endpoint's maximum context length is 200000 tokens. However, you requested about 315025 tokens (315009 of text input, 16 in the output). Please reduce the length of the input, or use the context-compression plugin to compress your prompt automatically." |

So the 1M window is reachable through the relay on a 1M model, and the 200K models fail with an explicit 400 instead of a vague timeout. One caveat we hit: a ~420,000-token single request to `claude-haiku-5-5` came back `429 rate_limit_error` twice, and `claude-sonnet-4-5` returned `503 model_overloaded` for the same body. A 1M window does not mean you should post 1M tokens in one turn; chunk it.

## Why a gateway shifts the boundary

Claude Code docs have a section just for this: *Context window behind an LLM gateway*. Claude Code gives a model it recognises the same window the model has on the Anthropic API, but **cannot detect a lower limit that the gateway or the server behind it enforces**. The documented fix if your gateway rejects requests above 200K tokens is to set `CLAUDE_CODE_AUTO_COMPACT_WINDOW=200000` so sessions compact at that boundary.

If Claude Code prints `⚠ Model "<id>" isn't recognized · context assumed to be 1m tokens`, it is guessing. Give it the real number with `CLAUDE_CODE_MAX_CONTEXT_TOKENS=<window>`, or map your gateway's ID to an Anthropic ID with `modelOverrides`. On Poixe you usually do not need either, because the IDs match Anthropic's own (`claude-sonnet-5-6` and so on).

## The six fixes, in the order the docs suggest

1. **`/compact`** — summarises older turns. It is itself a large request, so it is billed; you can steer it, e.g. `/compact Focus on test output and code changes`.
2. **`/clear`** — starts fresh and costs nothing. If `/compact` says *Not enough messages to compact*, the conversation is a single exchange and `/clear` is the only route.
3. **`/context`** — shows the breakdown: system prompt, tools, memory files, messages. It also warns `Context is 94k tokens past the 200k-token compaction window`.
4. **`/mcp disable <name>`** — drops the tool definitions of MCP servers you are not using.
5. **Trim memory files** — Anthropic's cost guide suggests keeping `CLAUDE.md` under 200 lines and moving workflow instructions into path-scoped rules or skills that load on demand.
6. **Fix the window config** — auto-compact is on by default; `/autocompact 500k`, `autoCompactWindow` in settings, or `CLAUDE_CODE_AUTO_COMPACT_WINDOW` change the threshold. Do not set `DISABLE_COMPACT` unless you mean it: the error line then drops `/compact` too.

A separate error that looks related but is not: `Request too large (max 32MB)` is about the raw request body before tokenisation, usually pasted files or images. The 200K/1M limit is about tokens.

## The price of a fat prompt

Context is billed per token, and one model has a step: Claude Haiku 5.5 charges more once a prompt passes 100,000 tokens.

| Claude Haiku 5.5 | Input | Output | Poixe at 8 折 (input / output) |
|---|---:|---:|---|
| Prompt ≤ 100K tokens | $0.10 / MTok | $0.50 / MTok | $0.08 / $0.40 |
| Prompt > 100K tokens | $0.50 / MTok | $2.50 / MTok | $0.40 / $2.00 |

Our 240,020-token Haiku 5.5 call came back with `cost: 0.12002` from the upstream — exactly $0.50 per million — so that single "ok" cost about $0.12 at list, ~$0.096 at Poixe's 80% rate. The 120,016-token Haiku 4.5 call reported $0.12 at $1 per million. Compacting early is cheaper than a 240K prompt, which is the real reason the 400 exists.

## Sources

- [Claude Code docs — Error reference: "Prompt is too long"](https://code.claude.com/docs/en/errors#prompt-is-too-long) — message variants (interactive line, Bedrock, gateway token, single-exchange forms) and the recovery list
- [Claude Code docs — Model configuration: Context window behind an LLM gateway](https://code.claude.com/docs/en/model-config#context-window-behind-an-llm-gateway) — `CLAUDE_CODE_AUTO_COMPACT_WINDOW`, `CLAUDE_CODE_MAX_CONTEXT_TOKENS`, `modelOverrides`
- [Anthropic — Context windows](https://platform.claude.com/docs/en/build-with-claude/context-windows) — what counts, thinking blocks, 600-image and 32MB request limits
- [Anthropic — Models overview (All models)](https://platform.claude.com/docs/en/models/overview#all-models) — context window per model, 25 December 2026
- [Anthropic — Pricing: long context pricing](https://platform.claude.com/docs/en/about-claude/pricing#long-context-pricing) — Haiku 5.5 tiers above 100K tokens
- [Claude Code docs — Manage costs](https://code.claude.com/docs/en/costs) — `/compact` cost, `CLAUDE.md` sizing, context tips
- Poixe AI: [Claude Code setup](https://docs.poixe.com/en/use-cases/code/claude-code) · [model list](https://api.poixe.com/v1/models) · [pricing](https://poixe.com/pricing) — 188 models and 8 折 pricing checked 25 December 2026; oversized-prompt tests run against `api.poixe.com/v1/messages` the same day
