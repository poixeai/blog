---
title: "Codex CLI in China: Install, Configure a Domestic Model and Skip the ChatGPT Login (2026)"
pubDatetime: 2026-12-16T23:05:00Z
modDatetime: 2026-12-16T23:05:00Z
description: "Codex CLI 国内使用指南: install on a slow npm network, the config.toml that talks to an OpenAI-compatible gateway, why you don't need a ChatGPT login, and which model IDs to try."
tags: [codex, api-gateway, china, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-china-cover.png"
---

![Poixe Docs Codex CLI page in Chinese](../../../assets/images/blog/codex-cli-china-cover.png)

*The Poixe Docs Codex CLI page (Chinese) — install, config.toml and the env variable it expects. Screenshot 2026-12-17.*

Codex CLI is OpenAI's open-source terminal coding agent (138k+ stars on GitHub, Rust rewrite, Apache-2.0). It is easy to get running outside China: install, sign in with ChatGPT, done. Inside China the two steps that break first are the install (npm from the default registry can crawl or time out) and the sign-in (a ChatGPT account and overseas network). Neither is mandatory. Codex CLI accepts a plain API key against any OpenAI Responses-compatible gateway, and that includes domestic models — if you pick the right model ID.

This is the setup we use against Poixe AI, plus the China-specific fixes.

![openai/codex repository on GitHub](../../../assets/images/blog/codex-cli-china-2.png)

*openai/codex on GitHub — 138.8k stars, latest release 0.178.0 at capture time. Screenshot 2026-12-17.*

## What you need

| Item | Value |
|---|---|
| Node.js + git | `node -v` and `git --version` both print a version |
| API token | From the [Poixe dashboard](https://poixe.com/dashboard), must be able to call the OpenAI Responses protocol |
| Base URL | `https://api.poixe.com/v1` (with `/v1`) |
| Config file | `~/.codex/config.toml` (`C:\Users\You\.codex\config.toml` on Windows) |
| Key variable | `K_CODEX` (a name you choose; the key itself lives in the shell) |

No ChatGPT subscription is needed for this path. A Poixe token starts at $5, and the platform bills official list price × 0.8 across 186 models ([pricing](https://poixe.com/pricing), checked 2026-12-17).

## Install without fighting npm

OpenAI's official [CLI docs](https://learn.chatgpt.com/docs/codex/cli) list four install methods. Which one is least painful in China depends on your network:

| Method | Command | Notes for China |
|---|---|---|
| npm | `npm install -g @openai/codex` | Most familiar; switch to a domestic registry first if it stalls |
| Standalone installer (macOS/Linux) | `curl -fsSL https://chatgpt.com/codex/install.sh \| sh` | Downloads from chatgpt.com; fine if that host is reachable |
| Standalone installer (Windows) | `powershell -ExecutionPolicy ByPass -c "irm https://chatgpt.com/codex/install.ps1 \| iex"` | Run in a fresh PowerShell window |
| Homebrew | `brew install --cask codex` | Needs Homebrew itself installed first |

If npm hangs or crawls, point it at npmmirror for the install and switch back afterwards:

```bash
npm install -g @openai/codex --registry=https://registry.npmmirror.com
```

We checked that `https://registry.npmmirror.com/@openai/codex` answers 200 on 2026-12-17. Using `--registry` on the one command avoids leaving your whole npm setup pointed at a mirror. Then confirm with `codex --version`.

## The config.toml

Create the file (on macOS/Linux `mkdir -p ~/.codex` first) and paste:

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

Then export the key in the same shell you launch Codex from:

```bash
echo 'export K_CODEX="your-poixe-key"' >> ~/.bashrc
source ~/.bashrc
echo $K_CODEX
```

Three details cause most failed first runs. `base_url` must end in `/v1` — the opposite of Claude Code, which takes the bare host. `wire_api = "responses"` is not optional: Codex speaks the OpenAI Responses API, not legacy Chat Completions. And `env_key` holds the *name* of a variable, never the key itself.

## Skip the ChatGPT login

With a custom provider and its own `env_key`, Codex reads the environment variable directly; `codex login` is not part of this path. If you previously signed in with ChatGPT, the cached credential in `~/.codex/auth.json` can mask which route is active. Check `codex login status`, run `codex logout` to clear it, and add `forced_login_method = "api"` if you want the machine to stay on the API-key route permanently.

## Running on domestic models

Poixe's `/v1/models` returned 186 IDs on 2026-12-17, including `deepseek-flash`, `deepseek-v4-pro`, `kimi-k2.7-code`, `kimi-k2.6` and `qwen3-235b-a22b-instruct-2507`. Swap the `model =` line to try one. Two catches worth knowing before you do:

- **Responses support matters.** Codex only sends Responses requests. Poixe's protocol list covers OpenAI Responses, but per-model support on the gateway side is not guaranteed; a model that only speaks Chat Completions will fail with a 400 or 404 rather than fall back.
- **The safe defaults are still the Codex models.** Poixe's Codex doc recommends `gpt-5.2-codex` (default), `gpt-5.1-codex-mini` (cheapest), `gpt-5.1-codex-max` (long refactors) and `gpt-5-codex` (conservative). Test a domestic ID with a one-line prompt before trusting it with a repo.

The platform also lists 106 free models with a `:free` suffix — handy for smoke tests, subject to the same Responses caveat.

## When the network is the problem

The main endpoint `api.poixe.com` sits behind Cloudflare, which imposes a 120-second hard cap per request. A long Codex agent loop can hit it and receive an HTML timeout page instead of JSON. Two fixes, from the [Base URL docs](https://docs.poixe.com/cn/api-reference/introduction/base-url):

| Symptom | Change |
|---|---|
| Requests die at ~120 s | Use a direct node: `https://api-eu-central-1-dc8.poixe.com/v1` (or `dc15`) |
| Carrier blocks the main domain | Swap the host for `https://de-fsn-std.api-px.com/v1` or `https://nl-ams-cn.api-px.com/v1` |

Keep the `/v1` suffix and the same token when you swap hosts; the direct nodes have no 120-second cap but are single points, so implement client-side failover between dc8 and dc15.

## Quick error map

| Error | Likely cause |
|---|---|
| 401 | `echo $K_CODEX` prints an empty line, or the key lacks the model's permission |
| 404 / model not found | Model ID typo, or that model has no Responses endpoint on the gateway |
| 400 | `wire_api` set to `"chat"`, or a `/v1/v1` base URL |
| HTML page, not JSON | The 120-second Cloudflare cap — move to a direct node |
| npm install stalls | Default registry unreachable; install with `--registry=https://registry.npmmirror.com` |

## Sources

- Poixe Docs — Codex CLI (install, config.toml, env, model picks): https://docs.poixe.com/cn/use-cases/code/codex
- Poixe Docs — Base URLs (main / direct / backup, 120 s cap): https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe Docs — pricing logic (official price × platform discount): https://docs.poixe.com/cn/docs/models-pricing/pricing
- OpenAI Codex CLI docs — install methods: https://learn.chatgpt.com/docs/codex/cli
- openai/codex repository (stars, license, releases): https://github.com/openai/codex
- Poixe model list, 186 IDs and `deepseek-flash` / `kimi-k2.7-code` / `qwen3-235b-a22b-instruct-2507` present: https://api.poixe.com/v1/models (checked 2026-12-17)
- Poixe pricing page: https://poixe.com/pricing
