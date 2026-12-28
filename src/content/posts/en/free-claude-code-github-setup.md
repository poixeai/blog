---
title: "free-claude-code: run Claude Code on 61 providers for free (82k stars, checked December 2026)"
pubDatetime: 2026-12-28T03:25:00Z
modDatetime: 2026-12-28T03:25:00Z
description: "free-claude-code (Alishahryar1/free-claude-code) has 82,420 GitHub stars and routes Claude Code to 61 providers with 1.3B+ free tokens a month. What it actually does, the three-step install, the limits nobody mentions, and when a single relay is simpler."
tags: [claude-code, free-models, open-source, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/free-claude-code-fcc-cover.png"
---

![Claude Code running through free-claude-code's local proxy, from the project README](../../../assets/images/blog/free-claude-code-fcc-cover.png)

*The project's own screenshot: Claude Code talking to FCC, which forwards the request to whichever provider you configured.*

"Free Claude Code" is the most-searched version of a simple question: can you use the Claude Code CLI without paying Anthropic? The repository people mean is [Alishahryar1/free-claude-code](https://github.com/Alishahryar1/free-claude-code), and it is not small — **82,420 stars**, 12,696 forks and 569 open issues when I pulled the GitHub API on **28 December 2026**. Last push: 26 December.

It is not a crack and it does not give you Claude for free. It is a local Python proxy that accepts Claude Code's Anthropic-format requests and forwards them to a model you pick — usually one on a provider's free tier.

## What the repo actually is

| Item | Value (GitHub API, 28 Dec 2026) |
|---|---|
| Repository | `Alishahryar1/free-claude-code` |
| Stars / forks | 82,420 / 12,696 |
| Language | Python |
| Licence | AGPL v3 (README badge) |
| Supported harnesses | 12 (Claude Code, Codex, Pi, OpenCode, Cline, Hermes, Aider, Antigravity CLI, Grok Build, Muse Code, DeepSeek Harness, VS Code Chat) |
| Supported providers | 61 |
| Claimed free allowance | 1.3B+ tokens per month in total |
| APIs exposed | Anthropic Messages, OpenAI Chat Completions, OpenAI Responses, Gemini `generateContent` |

The 1.3B number is the sum of what the supported providers hand out on their own free tiers — NVIDIA NIM, Groq, Google AI Studio, OpenRouter's free pool, Cerebras and others. You still register for each key yourself, and each provider sets its own rate limit. FCC just removes the friction: one admin UI, one `MODEL` setting, automatic retries, and fallback across models and keys. The README says plainly that free-tier availability "may change" and that the project drops integrations when a provider's terms stop allowing it.

## Install and run (from the README)

```bash
# macOS / Linux
curl -fsSL "https://raw.githubusercontent.com/Alishahryar1/free-claude-code/main/scripts/install.sh" | sh

# 1. start the local server, open the Admin UI it prints
fcc-server

# 2. add a provider key (NVIDIA NIM is the default walkthrough), pick a model, Apply
# 3. launch Claude Code through the proxy
fcc-claude
```

Windows has a PowerShell installer it also runs a tray app. The default NVIDIA NIM model in the docs is `nvidia_nim/nvidia/nemotron-3.5-super-vl-120b-a12b`, and you can swap it from Claude Code's own `/model` picker — FCC models show up there.

![Free Claude Code Admin UI showing provider tiles with model counts from the project README](../../../assets/images/blog/free-claude-code-fcc-2.jpg)

*The Admin UI from the repo: each provider tile shows how many models it discovered; keys are stored in `~/.fcc/.env`.*

If you want to call it from other clients, the proxy listens on `http://127.0.0.1:8082`: OpenAI clients use `http://127.0.0.1:8082/v1`, Anthropic and Gemini clients use the bare host. There is also a custom-provider form — base URL, optional key, API format, and an empty model-ID list means it discovers models from `/v1/models`.

## The catches

- **You are not getting Claude.** Opus, Sonnet and Haiku are just role names in the picker; the request goes to whatever provider model you selected. Quality depends entirely on that model and its tool-calling support.
- **Free tiers expire.** The 1.3B tokens are 61 separate quotas that shift without notice. Treat the number as an upper bound, not a promise.
- **Install from the official repo only.** The README carries a warning about lookalike repositories and commands posted in issue comments. That is standard hygiene for a project with this many stars, and worth taking literally.
- **Token-saving add-ons are opt-in.** The installer offers RTK and Headroom, which the project credits with up to 90% lower token usage. They change what the model sees, so test them on a spare repo first.
- **Subscription logins are a grey area.** Routing a Claude Pro/Max login through an API proxy breaks Anthropic's terms; FCC's own path is free-tier API keys and open models, not your subscription cookie.

## The simpler alternative: one relay key

FCC makes sense when you want to harvest many free tiers and do not mind a local server. If you just want Claude Code to stop asking for a subscription, a relay is one config block instead of an installer.

Poixe AI exposes an Anthropic-compatible endpoint at `https://api.poixe.com` (no `/v1`; Claude Code appends `/v1/messages` itself). Put `ANTHROPIC_BASE_URL`, `ANTHROPIC_AUTH_TOKEN` and an empty `ANTHROPIC_API_KEY` in `~/.claude/settings.json`, and the same CLI bills per token: **8.0 折** of list price, top-up from **$5**, 188 model IDs on `/v1/models` checked 28 December 2026, plus a free tier the site describes as more than half its catalogue.

| | free-claude-code | Poixe relay |
|---|---|---|
| Install | Python proxy + installer | three env vars |
| Keys | 61 providers, one by one | one key |
| Price | each provider's free quota | list price × 0.8 |
| Best for | collecting free tiers, running Codex/Cline/Aider on the same proxy | one stable endpoint for Claude Code and Codex CLI |

Both are legitimate ways to run the CLI for less than $20 a month. FCC optimises for *free*; a relay optimises for *predictable*. Pick the one that matches why you're leaving the subscription.

## Sources

- GitHub repository and API: https://github.com/Alishahryar1/free-claude-code and `https://api.github.com/repos/Alishahryar1/free-claude-code` (queried 28 December 2026)
- README (features, install, provider catalog, API ports): https://raw.githubusercontent.com/Alishahryar1/free-claude-code/main/README.md
- Anthropic Claude Code setup docs (subscription requirement): https://code.claude.com/docs/en/setup
- Poixe AI: https://poixe.com/pricing, https://docs.poixe.com, `https://api.poixe.com/v1/models` (queried 28 December 2026)
