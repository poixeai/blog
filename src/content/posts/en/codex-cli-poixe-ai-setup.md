---
title: "Codex CLI + Poixe AI: the config.toml that works, model picks, and slash commands worth knowing"
pubDatetime: 2026-12-16T16:20:00Z
modDatetime: 2026-12-16T16:20:00Z
description: "Point OpenAI's Codex CLI at Poixe AI: install, config.toml with Base URL /v1 and wire_api responses, K_CODEX env key, which gpt-5.x-codex model to pick, and the slash commands that save you."
tags: [codex, claude-code, api-gateway, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-poixe-cover.png"
---

![OpenAI Codex CLI terminal session](../../../assets/images/blog/codex-cli-poixe-cover.png)

*Codex CLI at work in a terminal. Image: OpenAI Codex CLI / Poixe docs.*

Codex CLI is OpenAI's open-source coding agent for the terminal, written in Rust. It reads your repository, edits files and runs commands in whatever directory you start it in. Out of the box it wants an OpenAI account; point it at an API gateway instead and you can run it on a single key alongside Claude Code, Gemini CLI and whatever else you already pay for.

This is the setup from the Poixe docs, plus the bits that trip people up.

![Poixe docs page for Codex CLI](../../../assets/images/blog/codex-cli-poixe-docs.png)

*The Poixe docs' Codex CLI page — install, configuration and slash command reference.*

## What you need

| Item | Value |
|---|---|
| Node.js + git | `node -v`, `git --version` both return |
| API token | Created in the [Poixe dashboard](https://poixe.com/dashboard), must support the OpenAI Responses protocol |
| Base URL | `https://api.poixe.com/v1` (note the `/v1`) |
| Config file | `~/.codex/config.toml` |
| Env variable | `K_CODEX` |

Install it globally:

```bash
npm install -g @openai/codex
codex --version
```

## The config.toml

```toml
model_provider = "codex"
model = "gpt-5.2-codex"
model_reasoning_effort = "high"
disable_response_storage = true

[model_providers.codex]
name = "codex"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

Then export the key — never paste it into the file:

```bash
echo 'export K_CODEX="your-poixe-key"' >> ~/.bashrc
source ~/.bashrc
```

Three things about this file cause almost every failed first run:

- **`base_url` ends in `/v1`.** This is the opposite of Claude Code, which takes the bare host. Copy it exactly.
- **`wire_api = "responses"` is mandatory.** Codex speaks OpenAI Responses, not legacy Chat Completions. A gateway that only offers Chat Completions will not connect.
- **`env_key` is a variable name, not the key.** Codex reads `K_CODEX` from your shell environment.

If you also run Claude Code and want both on one token, keep the Anthropic side on `https://api.poixe.com` (no `/v1`) with its own env var.

## Which Codex model to pick

The docs recommend five, each with a clear job:

| Model | Best for |
|---|---|
| `gpt-5.2-codex` | Default and most capable: refactors, debugging, cross-file changes, multi-step work |
| `gpt-5.1-codex` | Stable everyday default for a team |
| `gpt-5.1-codex-mini` | Cheapest: quick fixes, scaffolding, small diagnostics |
| `gpt-5.1-codex-max` | Long or deep tasks: large refactors, migrations, long agent loops |
| `gpt-5-codex` | Conservative pick when you need older behaviour or tighter cost control |

You can switch mid-session with `/model`, or launch with `codex --model gpt-5-codex`. Separate from the config, `model_reasoning_effort` trades tokens for thinking depth.

## First run: look before you edit

Start inside the project directory and run `codex`. On first launch pick API-key mode over ChatGPT login, since `K_CODEX` is set.

The docs suggest splitting bigger asks in two. First have it survey:

```bash
codex "Scan the project structure, find the auth and routing entry points, and propose a plan. Don't modify code yet."
```

Once the plan looks right, let it implement and test. Interactive mode explains its plan before acting and asks for approval at key steps.

## Slash commands that earn their keep

| Command | What it does |
|---|---|
| `/diff` | Shows working-tree changes, untracked files included |
| `/review` | Spins up an independent reviewer that reads the diff and suggests fixes without touching your files |
| `/permissions` | Switches approval mode: Auto, Read-only (advisory), Full Access |
| `/compact` | Compresses a long session into a summary to free context |
| `/init` | Generates an `AGENTS.md` where you pin repo rules, test commands and off-limits files |
| `/status` | Current model, token usage, writable directories |
| `/mention` | Attaches specific files or paths to context |

For scripts and automation there is `codex exec`: `codex exec --json "run lint and propose fixes"` emits JSONL, `-o result.txt` writes the final answer to a file, and `codex exec resume --last` continues the previous run.

## Gateway-specific notes

Two things differ from talking to OpenAI directly:

1. **Encrypted reasoning content is filtered.** Poixe strips `reasoning.encrypted_content` fields on the Responses API, because encrypted reasoning fragments aren't portable across organisations or keys. That's expected behaviour, not an error.
2. **Long runs and the 120-second cap.** The primary endpoint sits behind Cloudflare, which cuts requests at 120 seconds. Normal Codex turns are fine; very long streaming turns can stall. The docs list a secondary endpoint without the CDN cap on the [Base URL page](https://docs.poixe.com/en/api-reference/introduction/base-url) — same key, just a different host.

A few smaller habits from the docs: `/review` never edits your tree (you apply the suggestions yourself), web search is a cached index by default and `--search` switches it to live, and Windows support is still experimental — run it under WSL. Put long-lived repo rules into `AGENTS.md` rather than repeating them every session.

One token, one balance, any model. That's the appeal of routing Codex through a gateway: you can compare `gpt-5.2-codex` against another family without opening a second billing account.

## Sources

- Poixe docs — Codex CLI: https://docs.poixe.com/en/use-cases/code/codex (checked 2026-12-16)
- Poixe docs — Base URL: https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe docs — Protocols: https://docs.poixe.com/en/api-reference/introduction/protocols
- Poixe docs — Encrypted reasoning content filtering: https://docs.poixe.com/en/api-reference/introduction/differences/reasoning-encrypted_content
- OpenAI Codex CLI reference: https://developers.openai.com/codex/cli/reference
- Poixe AI pricing: https://poixe.com/pricing
