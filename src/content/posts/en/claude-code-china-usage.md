---
title: "Claude Code in China: Install, Set Up a Relay API Key and Fix the Common Errors (2026)"
pubDatetime: 2026-12-16T22:10:00Z
modDatetime: 2026-12-16T22:10:00Z
description: "Install Claude Code on macOS, Windows or WSL, point ANTHROPIC_BASE_URL at an Anthropic-compatible endpoint, and fix Invalid API Key, 404, 400 and 120-second timeouts."
tags: [claude-code, api-gateway, china, setup]
draft: false
ogImage: "../../../assets/images/blog/claude-code-china-usage-cover.png"
---

![Poixe Docs Claude Code page with a terminal session demo](../../../assets/images/blog/claude-code-china-usage-cover.png)

*Screenshot: Poixe Docs' Claude Code page, captured 2026-12-17. The setup section sits right below this terminal demo.*

Claude Code is Anthropic's terminal coding agent, and its official setup page lists [Anthropic supported countries](https://www.anthropic.com/supported-countries) as a requirement next to operating system and RAM. If you sign in with a claude.ai account you also need a paid plan. So for developers in mainland China the usual route looks like this: install the CLI, then connect it to an Anthropic-compatible endpoint with an API key. Nothing else about the tool changes — same terminal UI, same slash commands, same editing and git workflow.

Here is the whole path, plus the errors you are most likely to hit in the first ten minutes.

## 1. Install Claude Code

The native installer is the one Anthropic recommends, and it updates itself in the background:

```bash
# macOS, Linux, WSL
curl -fsSL https://claude.ai/install.sh | bash
```

```powershell
# Windows PowerShell
irm https://claude.ai/install.ps1 | iex
```

Homebrew (`brew install --cask claude-code`) and WinGet (`winget install Anthropic.ClaudeCode`) work too, but those installs need manual upgrades. Anthropic's system requirements are macOS 13+, Windows 10 1809+, Ubuntu 20.04+, Debian 10+, 4 GB RAM. Check the result with:

```bash
claude --version
```

## 2. Get an API key without an overseas card

Create a token in the Poixe AI console and top up — the minimum is **$5**. The key is billed per token at **8.0 折 (80% of the official list price)**, and the same key covers the **186 models** currently returned by `/v1/models`, Claude models included.

For Claude Code the base URL is `https://api.poixe.com`, with **no `/v1`** at the end. This is the single most common setup mistake: Anthropic Messages requests go to `{base}/v1/messages`, so a base that already ends in `/v1` becomes `/v1/v1/messages` and every request 404s.

If the main domain is unstable on your network, the same docs list two backup domains on `api-px.com`: `https://de-fsn-std.api-px.com` (built for throughput) and `https://nl-ams-cn.api-px.com` (built for routing quality). Same token, same protocols, and because they skip Cloudflare the 120-second timeout disappears as well.

## 3. Set three environment variables

```bash
# macOS, Linux, WSL
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-5
```

To keep it, append the same three `export` lines to `~/.bashrc` or `~/.zshrc` and open a **new** terminal — a shell that is already running will not see the change. On Windows:

```powershell
setx ANTHROPIC_BASE_URL "https://api.poixe.com"
setx ANTHROPIC_API_KEY "sk-..."
setx ANTHROPIC_MODEL "claude-sonnet-5-5"
```

Then start a session inside your project:

```bash
cd /path/to/your/project
claude
```

Claude Code reads these variables when the process starts. Exporting them in one terminal tab does nothing for a `claude` already running in another.

**Model names.** Poixe keeps vendor model names unchanged, so Claude IDs use hyphens: `claude-sonnet-5-5`, `claude-sonnet-5`, `claude-sonnet-4-6`, `claude-opus-5-5`. Pull the live list rather than typing from memory:

```bash
curl -s https://api.poixe.com/v1/models \
  -H "Authorization: Bearer $ANTHROPIC_API_KEY" | grep -o '"id":"[^"]*"' | grep claude
```

## 4. Common errors, in the order you hit them

| What you see | Why | Fix |
|---|---|---|
| `Invalid API Key · Please run /login` | `claude` started in a shell where `ANTHROPIC_API_KEY` or `ANTHROPIC_BASE_URL` is not exported | Run `echo $ANTHROPIC_API_KEY` in that same shell; restart the terminal after editing your profile |
| 404, or "model not found" on every request | Base URL contains `/v1` or a trailing path | Use exactly `https://api.poixe.com` |
| `400 context_management: Extra inputs are not permitted` | A newer Claude Code build sends a field the endpoint schema does not accept | Upgrade (2.1.27+ fixes it) or run `export CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1` |
| Request dies around 120 seconds, sometimes returning an HTML page | Cloudflare timeout on the main endpoint | Switch to a direct node such as `https://api-eu-central-1-dc8.poixe.com` (no CDN, ~600s limit), or a backup domain |
| Status line says `offline` | Claude Code probes Google to decide online status | Cosmetic, per Poixe's own FAQ — requests still work |
| Web Fetch fails | The fetch tool calls back to Claude for a safety check before loading a page | Keep a stable international connection or a global proxy; local edits are unaffected |

## 5. What a session costs

The discount is flat: official token price first, then 8.0 折. For the Claude models on the December 2026 price list (USD per 1M tokens):

| Model | Official in / out | Poixe AI in / out |
|---|---|---|
| claude-sonnet-5-5 | $2.00 / $10.00 | $1.60 / $8.00 |
| claude-sonnet-5 | $3.00 / $15.00 | $2.40 / $12.00 |
| claude-sonnet-4-6 | $3.00 / $15.00 | $2.40 / $12.00 |

Before you top up, there is a free bucket for coding agents called **CLI2API**: 10 requests per minute, **200 requests per day**, 2M tokens per day, the same for free and paid accounts, serving `claude-sonnet-4-6` and `claude-haiku-4-5-20251001`. The platform labels free resources as testing quota, not a production guarantee — enough to check that the install and the key work.

There is no spending cap by default, so watch the console usage page during long agent sessions. If you want to compare this route with a subscription, or judge relays before paying, see [Claude Code without a subscription](https://poixeai.github.io/blog/posts/en/claude-code-without-subscription/) and [How to choose a Claude Code API relay](https://poixeai.github.io/blog/posts/en/claude-code-china-relay-guide/).

## TL;DR

| Goal | Do this |
|---|---|
| Fresh install | `curl -fsSL https://claude.ai/install.sh \| bash`, then `claude --version` |
| Connect without a subscription | `ANTHROPIC_BASE_URL=https://api.poixe.com` + Poixe token, no `/v1` |
| Test for free | CLI2API Claude Code bucket, 200 requests/day |
| Long or timing-out requests | Direct node `api-eu-central-1-dc8.poixe.com`, or the backup domain |

## Sources

- Claude Code setup, system requirements and install commands: https://code.claude.com/docs/en/setup
- Anthropic supported countries: https://www.anthropic.com/supported-countries
- Poixe AI Claude Code guide (env vars, FAQ, offline note, Web Fetch note): https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe AI base URLs, backup domains and 120s timeout: https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI pricing logic (official fee first, then platform discount): https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe AI pricing page (snapshot 2026-12-16): https://poixe.com/pricing
- Poixe AI free models and CLI2API quotas: https://poixe.com/products/free
- Poixe AI model naming rules: https://docs.poixe.com/cn/api-reference/introduction/model-naming
- Poixe AI live model list (186 models, fetched 2026-12-17): https://api.poixe.com/v1/models
