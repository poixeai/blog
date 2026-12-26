---
title: "Poixe free models in Claude Code and Codex CLI: the endpoint that refuses them (tested)"
pubDatetime: 2026-12-26T19:25:00Z
modDatetime: 2026-12-26T19:25:00Z
description: "`:free` models only answer on /v1/chat/completions. Sent the same free model to Anthropic Messages and OpenAI Responses, both returned 400 'Free models are only available via /v1/chat/completions'. What that means for Claude Code, Codex CLI, Cline and Aider, plus the free CLI2API bucket that does work."
tags: [claude-code, codex-cli, free-models, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/poixe-free-models-claude-code-codex-cover.png"
---

![Poixe Docs: Claude Code setup](../../../assets/images/blog/poixe-free-models-claude-code-codex-cover.png)

*Poixe's Claude Code guide: the prerequisite is a token that speaks the Anthropic Messages protocol. Free `:free` models don't — they only answer on Chat Completions. Screenshot 2026-12-27.*

Two things that are both true, and that don't combine: Poixe hands out a free tier with 80 callable `:free` IDs, and Claude Code / Codex CLI will happily talk to any base URL you give them. Put them together and you get a 400.

The rule is in Poixe's own model-naming docs: the `:free` suffix **can only use the OpenAI Chat Completions endpoint** — other protocols are not supported yet, and `:free` also can only use default routing (no provider pinning). We tested it rather than trusting the sentence.

![Poixe Docs: :free suffix rules](../../../assets/images/blog/poixe-free-models-claude-code-codex-2.png)

*Poixe Docs, Model Naming: three rules for `:free` — not every model supports it, default routing only, Chat Completions only. Screenshot 2026-12-27.*

## The test: same free model, three endpoints

All requests on 2026-12-27 03:09–03:12 CST, same prompt ("Reply with one word: OK"), 8–16 token cap, same API key:

| Endpoint | Model | Status | Response body |
| :--- | :--- | ---: | :--- |
| `POST /v1/chat/completions` | `gpt-4o-mini:free` | 200 | `OK` (echoed model `gpt-4o-mini-2024-07-18`) |
| `POST /v1/messages` | `claude-sonnet-4-5-20250929:free` | 400 | `Free models are only available via /v1/chat/completions.` |
| `POST /v1/messages` | `claude-sonnet-4-20250514:free` | 400 | same message |
| `POST /v1/responses` | `gpt-4o-mini:free` | 400 | same message |

It's a clean, consistent rejection — `invalid_request_error`, source `system`, not an upstream glitch. Anthropic-native and Responses-native clients simply can't reach the free bucket.

## So which coding tools can use a free model?

| Tool | Protocol to a custom provider | `:free` works? |
| :--- | :--- | :--- |
| Claude Code | Anthropic Messages | ✗ (400 above) |
| Codex CLI | OpenAI Responses (`wire_api = "responses"`) | ✗ (400 above) |
| Cline / Roo Code / Kilo Code | OpenAI Compatible → Chat Completions | ✓ |
| Aider | `openai/` + custom base URL → Chat Completions | ✓ |
| OpenCode | OpenAI-compatible provider → Chat Completions | ✓ |
| Cherry Studio / Chatbox / LobeHub | Chat Completions | ✓ |
| Grok Build (formerly Cursor), Zed, Continue | OpenAI-compatible base URL | ✓ |

Practically: the free IDs are a playground for chat-shaped clients, not for agent CLIs that need long contexts. Even where Chat Completions works, the free bucket caps you at **4,000 input tokens per request**, 2 rpm / 5 per day (big cup) or 20 rpm / 50 per day (small cup), and one of the two Claude free IDs answered 503 `model_overloaded` twice when we tried it.

## The free quota that Claude Code and Codex CLI are supposed to use

Under the same free-models page there's a separate pair of buckets, badged **CLI2API**, sized for coding agents and identical for free and paid accounts:

| Bucket | Requests/min | Requests/day | Tokens |
| :--- | ---: | ---: | :--- |
| CLI2API · Claude Code (Anthropic Messages) | 10 | 200 | 100k/min, 2M/day |
| CLI2API · Codex (OpenAI Responses) | 20 | 1,000 | 200k/min, 10M/day |

Verified live on 2026-12-27 03:15 CST — all four returned 200:

- `POST /v1/messages` → `claude-sonnet-4-6`, `claude-haiku-4-5-20251001`
- `POST /v1/responses` → `gpt-5.4`, `gpt-5.4-mini`

The wiring is what the docs describe. For Claude Code:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com   # no /v1 on the Anthropic path
export ANTHROPIC_API_KEY=$POIXE_API_KEY
```

For Codex CLI, `~/.codex/config.toml`:

```toml
model_provider = "codex"
model = "gpt-5.2-codex"
disable_response_storage = true

[model_providers.codex]
name = "codex"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

## "Can I just bridge the protocols?"

Yes in principle: run a local proxy (LiteLLM, claude-code-router, or a few lines of FastAPI) that accepts Anthropic Messages and forwards to `/v1/chat/completions` with the `:free` name. Two ceilings make it a demo rather than a workflow:

1. **4,000 input tokens.** A single coding-agent turn — system prompt, tool definitions, file excerpts — is usually well past that, and the relay answers 400 `The number of input tokens exceeds the maximum allowed for the free model.`
2. **2–20 requests/minute, 5–50 requests/day.** Fine for a scripted test, not for an agent loop that reads three files.

If the goal is "run Claude Code cheaply", the CLI2API bucket above is the supported path; if the goal is "run Claude Code on a free model", the answer today is that the free chat bucket only speaks Chat Completions.

## Two stale IDs in the docs

While testing, both Poixe pages that show you how to configure these CLIs still default to models that no longer answer:

- The Claude Code guide sets `ANTHROPIC_MODEL=claude-3-5-haiku-20241022`.
- The free-model sample on `poixe.com/products/free` selects `claude-3-5-haiku-20241022:free`.

Both return 400 `The model you requested has been deprecated. Please choose another model.` Swap in a current ID (`claude-sonnet-4-6` for Claude Code, `v1/messages`; `gpt-4o-mini:free` for a quick Chat Completions smoke test) before you debug your own setup.

## Sources

- [Poixe Docs — Model naming (`:free` suffix rules)](https://docs.poixe.com/en/api-reference/introduction/model-naming)
- [Poixe Docs — Claude Code (Anthropic Messages prerequisite, env setup)](https://docs.poixe.com/en/use-cases/code/claude-code)
- [Poixe Docs — Codex CLI (`wire_api = "responses"`, config.toml)](https://docs.poixe.com/en/use-cases/code/codex)
- [Poixe Docs — OpenCode](https://docs.poixe.com/en/use-cases/code/opencode)
- [poixe.com/products/free](https://poixe.com/products/free) — big cup / small cup / CLI2API quota cards, captured 2026-12-27 03:00 CST
- Own requests to `https://api.poixe.com/v1/chat/completions`, `/v1/messages`, `/v1/responses`, 2026-12-27 03:09–03:15 CST
- `https://api.poixe.com/v1/models` — 188 IDs, none with `:free`, 2026-12-27 03:10 CST
