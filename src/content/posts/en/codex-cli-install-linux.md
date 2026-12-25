---
title: "Codex CLI install on Linux: standalone installer vs npm vs Homebrew, how to update, and API-key login (Ubuntu and WSL, 2026)"
pubDatetime: 2026-12-25T17:10:00Z
modDatetime: 2026-12-25T17:10:00Z
description: "Install Codex CLI on Linux three ways — the standalone install.sh (no Node), npm install -g @openai/codex, or Homebrew cask — then update it, fix command not found or WSL mix-ups, and log in with an API key instead of ChatGPT, including a gateway base URL in config.toml."
tags: [codex-cli, install, linux, wsl, api-key, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-install-linux-cover.png"
---

![The openai/codex GitHub repository, showing 140k stars and the latest 0.180.0 release](../../../assets/images/blog/codex-cli-install-linux-cover.png)

*The [openai/codex](https://github.com/openai/codex) repository on December 25, 2026: 140k stars, latest release 0.180.0.*

Codex CLI is the terminal half of OpenAI's Codex: a Rust binary that reads your repo, edits files and runs commands in the directory you launch it from. The current release is **0.180.0** (published December 23, 2026), and the repo passed **140k stars** this week. Installing it on Linux is one command — but there are three install methods that behave differently, and they are the reason people end up with "codex: command not found" or two versions side by side.

## The three install methods (pick one)

| Method | Command | Needs Node? | Where it lands | Update |
|---|---|---|---|---|
| **Standalone installer** (macOS/Linux) | `curl -fsSL https://chatgpt.com/codex/install.sh \| sh` | No | `~/.local/bin/codex` | re-run the same curl |
| **npm** | `npm install -g @openai/codex` | Yes | npm global bin | `npm install -g @openai/codex` |
| **Homebrew** | `brew install --cask codex` | No | Homebrew caskroom | `brew upgrade --cask codex` |

The official [CLI page](https://developers.openai.com/codex/cli/) lists the curl and npm routes first for Linux, then the Homebrew cask. On a clean ubuntu-desktop or a devcontainer, the standalone script is the least friction: it ships a prebuilt binary and its sandbox helper, so you don't have to install or upgrade Node.js just to run an agent.

If you want a non-default location, set `CODEX_INSTALL_DIR` before running the installer. Everything else the CLI writes — `config.toml`, `auth.json`, sessions, logs, skills — lives under `CODEX_HOME`, which defaults to `~/.codex`, so moving the binary does not move your settings.

```bash
curl -fsSL https://chatgpt.com/codex/install.sh | sh
codex --version   # 0.180.0 as of 2026-12-25
```

## Updating Codex CLI

There is no `codex upgrade` command. You update by re-running whichever installer you used — the docs literally list the same command under "Install" and "Update". `codex --version` tells you what you have, and the [releases page](https://github.com/openai/codex/releases) shows what's new (0.180.0 added `--effort` in `codex exec` / `codex review`, `--verbosity`, and live progress for long MCP tasks).

One Linux-only gotcha: the standalone package cache sits under `CODEX_HOME/packages/standalone`, while the visible `codex` command goes to `~/.local/bin`. If that directory isn't on your `PATH`, the install succeeds and the shell still says `command not found`:

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

If you installed through npm and hit `EACCES` on global installs, don't `sudo` it — install Node with a version manager or switch to the standalone script.

## WSL: install inside Linux, not twice

On Windows + WSL2, do the install **inside the WSL shell**, run `codex` from your Linux project paths, and don't mix it with the Windows PowerShell installer on the same machine. The two builds keep separate `~/.codex` directories, so a login or key you set up in PowerShell is invisible to WSL — that's the most common "it works in PowerShell but not here" report. Pick WSL's Linux installer, and if you ever want the Windows app too, treat the two as independent installs.

![Codex CLI terminal session, model picker and plan view from the Poixe docs](../../../assets/images/blog/codex-cli-install-linux-2.png)

*Codex CLI's terminal UI: model line, `/model` switch, plan and exploration output. Image: [Poixe docs](https://docs.poixe.com/cn/use-cases/code/codex).*

## Sign in with ChatGPT, or with an API key

Run `codex login` for the browser flow. That's the default and it bills against your ChatGPT plan. For everything scripted — CI, cron, or just paying per token — use an API key instead. The official [auth docs](https://learn.chatgpt.com/docs/auth) pipe it through stdin so the key never lands in shell history as an argument:

```bash
printenv OPENAI_API_KEY | codex login --with-api-key
codex login status
```

Two details people trip on:

- **The key is stored in plaintext** at `~/.codex/auth.json` unless your OS credential store is available. Treat that file like a password.
- **API-key mode is not the same product.** It gets standard API pricing instead of plan credits, and some ChatGPT-workspace and cloud features are limited. Teams can force the choice with `forced_login_method = "api"` (or `"chatgpt"`). For non-interactive runs, `CODEX_API_KEY` supplies the key for a single process.

If your key is a gateway key rather than an OpenAI one, the login flow isn't what you want — point Codex at the gateway in `~/.codex/config.toml`:

```toml
model_provider = "codex"
model = "gpt-5.2-codex"

[model_providers.codex]
name = "codex"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

The `base_url` ends in `/v1`, `wire_api` must be `responses` (Codex doesn't speak legacy Chat Completions), and `env_key` is the *name* of a shell variable, not the key itself. [Poixe AI](https://poixe.com/pricing) serves 188 model IDs on one key at 20% off list price, starting from $5, over an OpenAI-compatible endpoint at `https://api.poixe.com/v1` — the fuller config and model picks are in [the Codex CLI + Poixe setup guide](https://poixeai.github.io/blog/posts/en/codex-cli-poixe-ai-setup/).

## Quick error table

| Symptom | Cause | Fix |
|---|---|---|
| `codex: command not found` after curl install | `~/.local/bin` not on `PATH` | add the export line above |
| `EACCES` on `npm install -g` | npm prefix owned by root | use a Node version manager or the standalone installer |
| works in PowerShell, not in WSL | two separate installs, two `~/.codex` | install once inside WSL |
| gateway connects, requests fail | missing `/v1` or wrong `wire_api` | `/v1` + `wire_api = "responses"` |
| `codex login` rejected | managed policy forbids it | check `forced_login_method` |

Install once, keep one copy, and decide up front whether you're spending plan credits or an API key — that single choice determines which of the other instructions you need.

## Sources

- OpenAI — Codex CLI overview and install commands (curl, npm, Homebrew): https://developers.openai.com/codex/cli/ · https://developers.openai.com/codex/cli.md
- OpenAI — Authentication (API key via stdin, `codex login status`, `auth.json`, `forced_login_method`): https://learn.chatgpt.com/docs/auth
- OpenAI — Environment variables (`CODEX_HOME`, `CODEX_INSTALL_DIR`, `CODEX_API_KEY`): https://learn.chatgpt.com/docs/config-file/environment-variables
- GitHub — openai/codex latest release `rust-v0.180.0`, published 2026-12-23; repo 140k stars: https://github.com/openai/codex/releases/tag/rust-v0.180.0 (checked 2026-12-25)
- Poixe docs — Codex CLI install and config: https://docs.poixe.com/cn/use-cases/code/codex
- Poixe AI pricing and live model list: https://poixe.com/pricing · `GET https://api.poixe.com/v1/models` → 188 ids on 2026-12-25
