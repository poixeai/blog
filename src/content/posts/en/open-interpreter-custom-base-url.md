---
title: "Open Interpreter custom API endpoint: config.toml providers, wire_api and the /v1 rule (2026)"
pubDatetime: 2026-12-21T13:18:00Z
modDatetime: 2026-12-21T13:18:00Z
description: "How to point the rewritten Open Interpreter (now a Rust fork of Codex) at a third-party API: model_providers in ~/.openinterpreter/config.toml, the responses / chat / messages wire_api values, why Anthropic-style endpoints drop /v1, and the desktop app's Use Chat Completions toggle. Poixe AI example: https://api.poixe.com/v1."
tags: [open-interpreter, coding-agent, openai-compatible, config, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/open-interpreter-custom-base-url-cover.png"
---

![GitHub social preview for openinterpreter/openinterpreter, showing 69k stars and 6k forks](../../../assets/images/blog/open-interpreter-custom-base-url-cover.png)

*GitHub's social preview for `openinterpreter/openinterpreter`, downloaded 2026-12-21: 69k stars, 6k forks. Apache-2.0.*

Open Interpreter is no longer the Python tool the older tutorials describe. The repository moved from `OpenInterpreter/open-interpreter` to `openinterpreter/openinterpreter`, now has **69,111** stars (queried 2026-12-21), and is written in Rust: its own README calls it "a fork of OpenAI's Codex, with a focus on emulating the agent harness that gets the best performance out of low-cost models." Latest release: **0.0.71** (7 December 2026).

That rewrite moved the custom-endpoint setting too. It now lives in TOML provider blocks, with a three-value `wire_api` field that decides whether the client calls `/responses`, `/chat/completions` or `/v1/messages`. Get that field or the base URL wrong and the first request fails with a 404 that looks like a bad key.

## Install and where the config lives

The install script is `curl -fsSL https://www.openinterpreter.com/install | sh` on macOS and Linux (`irm https://www.openinterpreter.com/install.ps1 | iex` on Windows). It drops an `interpreter` binary in `~/.local/bin`, plus the short alias `i`.

Settings are read from three places, in this order (later wins):

| Layer | Path / how to set |
|---|---|
| User config | `~/.openinterpreter/config.toml` |
| Project config | `.openinterpreter/config.toml` inside a trusted project |
| Per-run override | `interpreter -c key=value`, `--profile <name>` |

The project config only applies in a trusted project, and `/debug-config` inside the TUI prints the effective values and where each one came from — the fastest way to find out why the wrong URL is being called.

## The provider block, in full

A custom OpenAI-compatible relay is four lines plus a header:

```toml
model_provider = "poixe"
model = "deepseek-v4-flash"

[model_providers.poixe]
name = "Poixe"
base_url = "https://api.poixe.com/v1"
env_key = "POIXE_API_KEY"
wire_api = "responses"
```

Then `export POIXE_API_KEY=...`. The key is read from the environment variable named in `env_key`; the docs warn against inline tokens. `model` takes the provider's exact model ID, not a display name.

![Open Interpreter docs, Model Providers section with the model_providers.acme TOML block](../../../assets/images/blog/open-interpreter-custom-base-url-2.png)

*The docs' custom-provider example, captured 2026-12-21: `base_url`, `env_key` and `wire_api` are the three fields that decide whether a relay works.*

## wire_api: which path gets called

The value is not cosmetic. In the 0.0.71 source (`codex-rs/core/src/client.rs`), each value maps to a fixed path, and the client joins it to `base_url` after trimming the trailing slash:

| `wire_api` | Appended path | Full URL with `https://api.poixe.com/v1` |
|---|---|---|
| `responses` (default in docs) | `/responses` | `https://api.poixe.com/v1/responses` |
| `chat` | `/chat/completions` | `https://api.poixe.com/v1/chat/completions` |
| `messages` | `/v1/messages` | `https://api.poixe.com/v1/v1/messages` — wrong |

That last row is the trap. The Anthropic path already carries `/v1`, so for Anthropic Messages stop at the host — the same rule Poixe's own docs give for Claude Code:

```toml
[model_providers.poixe_anthropic]
name = "Poixe (Messages)"
base_url = "https://api.poixe.com"
env_key = "POIXE_API_KEY"
wire_api = "messages"
```

For Messages, the client swaps `Authorization: Bearer` for `x-api-key` and adds `anthropic-version: 2023-06-01` automatically (`codex-rs/model-provider/src/auth.rs`).

## When it returns 404 or "not supported"

- **404 on every request.** Check `/v1` twice: present for `responses` and `chat`, absent for `messages`. Putting the model name in `base_url` also produces 404s — the desktop docs list that as the first common mistake.
- **Model rejects `/responses`.** Poixe does not translate between protocols: a Responses request is routed to a vendor that supports Responses. If a model is chat-only there, switch `wire_api = "chat"`, or do a one-off run with `interpreter --chat-completions` (`interpreter exec --chat-completions "..."` for non-interactive).
- **Empty key.** `env_key` names a variable; if it is unset the provider has no credential to send. `/debug-config` shows whether the provider resolved.

## Desktop app: the other model picker

The desktop build ("Interpreter: The Desktop Agent") stores models individually: **Settings → Models → New Model → Custom endpoint**, then Base URL, API Key, Model ID. **Use Chat Completions** stays off by default; saving checks whether the endpoint answers Responses, and you flip the toggle only if it does not. Built-in presets cover OpenAI, OpenRouter, Ollama, LM Studio and NVIDIA NIM.

## Harness modes worth knowing

`/harness` selects the prompt/tool surface while still using the native runtime: `native`, `claude-code`, `claude-code-bare`, `zcode`, `kimi-code`, `kimi-cli`, `qwen-code`, `deepseek-tui`, `swe-agent`, `minimal`. Leave it unset and the app picks by provider or model: Claude IDs and `messages` providers get `claude-code`, `deepseek` gets `claude-code-bare`, Qwen gets `qwen-code`, Kimi gets `kimi-code`. `harness_guidance = false` strips the extra reliability blurb.

## Poixe AI numbers (checked 2026-12-20)

Poixe AI serves **186 model IDs** at list price × 0.8 on the 2,000 tier, about 106 of them free, with a $5 minimum top-up. Base URL `https://api.poixe.com/v1` for OpenAI-style calls; Anthropic Messages uses `https://api.poixe.com` without `/v1`. The Poixe API was unreachable during this check, so these figures are carried over from the previous day's verification.

## Sources

- Open Interpreter repository (source, tag `rust-v0.0.71`): https://github.com/openinterpreter/openinterpreter — `codex-rs/core/src/client.rs`, `codex-rs/codex-client/src/provider.rs`, `codex-rs/model-provider/src/auth.rs`
- Open Interpreter docs — Configuration: https://www.openinterpreter.com/docs/terminal/config
- Open Interpreter docs — Model Providers: https://www.openinterpreter.com/docs/terminal/providers
- Open Interpreter docs — Desktop, Connect a model: https://www.openinterpreter.com/docs/desktop/models
- Release 0.0.71 (2026-12-07): https://github.com/openinterpreter/openinterpreter/releases/tag/rust-v0.0.71
- Poixe AI pricing and protocol docs: https://poixe.com/pricing , https://docs.poixe.com
