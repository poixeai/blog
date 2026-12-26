---
title: "CC Switch: one-click API provider switching for Claude Code, Codex and 17 more coding CLIs (December 2026)"
pubDatetime: 2026-12-26T04:20:00Z
modDatetime: 2026-12-26T04:20:00Z
description: "CC Switch is a free Tauri desktop app that switches API providers for Claude Code, Codex, Gemini CLI, Grok Build and 15 more CLI agents in one click, keeps MCP / Skills / Prompts in one panel, and adds local format routing, model aggregation and usage tracking. 164,084 GitHub stars queried on December 26, 2026; v4.0.62 shipped December 25. Install steps and the exact Poixe AI custom-provider fields."
tags: [claude-code, codex-cli, api-gateway, dev-tools]
draft: false
ogImage: "../../../assets/images/blog/cc-switch-claude-code-provider-switching-cover.png"
---

![CC Switch main window showing Claude Code providers: Kimi For Coding, DeepSeek, Claude Official, Codex, xAI and OpenCode Go, with Direct / Routing / Aggregation tabs and quota badges](../../../assets/images/blog/cc-switch-claude-code-provider-switching-cover.png)

*CC Switch 4.0 on the Claude Code page: provider cards with quota and balance badges, plus the Direct / Routing / Aggregation tabs. Screenshot: [farion1231/cc-switch](https://github.com/farion1231/cc-switch) README.*

Three coding agents installed means three config formats: `settings.json` for Claude Code, `config.toml` for Codex, `.env` and YAML for everything else. Every time you swap relays — or models — you are hand-editing one of them and hoping you did not clobber your hooks.

**CC Switch** (`farion1231/cc-switch`) hides that behind a desktop app. It had **164,084 GitHub stars** when we queried the GitHub API on **December 26, 2026**, and its latest release, **v4.0.62, was published on December 25, 2026**. It is a free, cross-platform Tauri 2 app covering **19 tools** and **90+ provider presets**.

## What it actually manages

| Tool | Provider mode | Local routing | Aggregation |
|---|---|---|---|
| Claude Code | Switch | ✓ | ✓ |
| Claude Desktop | Switch | ✓ | ✓ |
| Codex | Switch | ✓ | ✓ |
| Gemini CLI | Switch | ✓ | – |
| Grok Build | Switch | ✓ | – |
| Antigravity | Switch | ✓ | ✓ |
| OpenCode, Hermes, Pi, Kimi Code, MiniMax Code, DeepSeek Harness, Oh My Pi, GitHub Copilot CLI, Qoder CLI, WorkBuddy, CodeBuddy CLI, ZCode, OpenClaw | Coexist | – | – |

Two modes matter: **Switch** tools keep one active provider at a time (one click, from the window or the tray); **Coexist** tools get several providers written into their own config so you pick inside the tool. On first launch CC Switch imports whatever Claude Code, Codex, Gemini CLI, Grok Build and Antigravity already have as a provider named `default`, so nothing is lost.

## Install

| Platform | Command / file |
|---|---|
| macOS 12+ | `brew install --cask cc-switch` |
| Arch Linux | `paru -S cc-switch-bin` |
| Ubuntu 22.04+ / Debian 12+ | `CC-Switch-v4.0.62-Linux-x86_64.deb` (arm64 build exists) |
| Fedora and other RPM | `.rpm` or `.AppImage` |
| Windows 10+ | `.msi` or portable `.zip` (arm64 builds exist) |

Linux needs glibc 2.35+ and WebKitGTK 4.1 — RHEL, Rocky and Alma 8–9 are not supported yet.

## Adding Poixe AI as a custom provider

The add panel searches presets by name and domain, and merges a vendor's plans and regions into one row. If your relay is not in the list, choose a custom configuration. For Claude Code the three fields CC Switch writes are the same three lines you would export by hand:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com     # Anthropic Messages, no /v1
export ANTHROPIC_AUTH_TOKEN=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-6
```

For Codex the endpoint is the OpenAI-compatible one, and the key stays in an environment variable:

```toml
model_provider = "poixe"
model = "gpt-5.2-codex"

[model_providers.poixe]
name = "poixe"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "POIXE_API_KEY"
```

Poixe's `/v1/models` returned 188 model IDs on December 26, 2026, billed at the platform's 8.0 折 (20% off) rate on most models. The useful part: switching replaces only endpoint, key and model. Plugins, hooks, MCP servers and comments you added stay in the file, and CC Switch backs up each config before rewriting it. Claude Code picks up a switch without a restart; Codex, Gemini CLI and Grok Build need a fresh terminal.

![CC Switch Codex page in Aggregation mode: OpenAI Official as default plus six added providers with model counts and balances](../../../assets/images/blog/cc-switch-claude-code-provider-switching-2.png)

*Aggregation mode on the Codex page: one default provider plus six added providers, 13 models in one picker.*

## Routing and aggregation — and the cache catch

**Local routing** starts a proxy on your machine and converts between Anthropic Messages, OpenAI Chat Completions, OpenAI Responses and Gemini native, so an OpenAI-format relay can drive Claude Code and a Claude relay can drive Codex. It also adds a per-tool failover queue with a circuit breaker. Two limits: official providers cannot be routed (the exception is Codex's OpenAI Official), and when you quit CC Switch it writes the direct config back — keep the app running while you depend on routing.

**Aggregation** flattens several providers into one model list inside Claude Code (2.1.243 or later), Codex, Claude Desktop or Antigravity; each request goes to the provider of the model you picked. There is no failover, and switching models mid-session forces the new model to rebuild its prompt cache, so the first turn after a switch costs more than usual.

## Usage, quotas, and the caveats

The Usage page works without routing: it parses each tool's local session logs for requests, tokens, cache hit rate, output speed and spend by provider and model, with a yearly heatmap. Provider cards show subscription quotas ("5-hour 94% left") or API balances for Claude, ChatGPT, Gemini, SuperGrok, Kimi, Zhipu GLM, MiniMax, Volcengine Ark, DeepSeek, OpenRouter and others. Per-model prices can be imported from models.dev.

Three things the README does not lead with:

- **The repo is monetized by relays.** The README carries a dozen sponsor blocks — some offering "38% of official price" deals. A preset is not a recommendation.
- **The Accounts (Beta) panel proxies subscriptions** (Claude, ChatGPT, Copilot, xAI, Kimi Code) into other tools. CC Switch's own README warns that using a subscription outside the official client may violate the vendor's terms of service.
- **It ships fast.** v4.0.62 fixed two Codex session bugs — conversations lost after migrating history while Codex was open, and sessions hanging when an old aggregated model was unavailable — plus a save path that wiped the Codex settings you had picked. If you want stability, pin a version.

If you run one CLI against one provider, none of this is for you. If you rotate between two CLIs and two relays, it replaces a folder of hand-edited configs.

## Sources

- [CC Switch README and feature matrix](https://github.com/farion1231/cc-switch) — read December 26, 2026
- [CC Switch v4.0.62 release notes](https://github.com/farion1231/cc-switch/releases) — published December 25, 2026
- [CC Switch repository metadata via GitHub API](https://api.github.com/repos/farion1231/cc-switch) — 164,084 stars, queried December 26, 2026
- [CC Switch user manual](https://github.com/farion1231/cc-switch/blob/main/docs/user-manual/en/README.md) — routing, aggregation, MCP and session docs
- [Poixe AI protocol compatibility](https://docs.poixe.com/cn/api-reference/introduction/protocols.md) and [Claude Code setup](https://docs.poixe.com/cn/use-cases/code/claude-code.md)
- [Poixe AI models endpoint](https://api.poixe.com/v1/models) — 188 IDs on December 26, 2026
- [Poixe AI pricing](https://poixe.com/pricing)
