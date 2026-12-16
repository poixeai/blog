---
title: "Codex CLI API key setup: config.toml, env_key and \"not working\" fixes (2026)"
pubDatetime: 2026-12-16T19:05:00Z
modDatetime: 2026-12-16T19:05:00Z
description: "Codex CLI API key not working? The config.toml that connects to an API gateway, why env_key is not OPENAI_API_KEY, and how to read 401, 400 and model-not-found errors."
tags: [codex, api-gateway, troubleshooting, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-api-key-cover.png"
---

![OpenAI's Authentication docs page for ChatGPT and Codex clients](../../../assets/images/blog/codex-cli-api-key-cover.png)

*OpenAI's Authentication page lists the two supported sign-in methods for Codex CLI: ChatGPT login or API key. Screenshot 2026-12-17.*

Codex CLI is happy to run on an API key instead of a ChatGPT login. What it does not do is tell you in one place which environment variable it reads, what belongs in `config.toml`, and why a perfectly valid key can still come back as a 401. This is the config that works against an OpenAI-compatible gateway such as Poixe AI, followed by the "codex cli api key not working" cases people actually hit.

## Two ways to sign in, one cached credential

OpenAI's auth docs describe two sign-in paths for Codex CLI: **Sign in with ChatGPT** (subscription access) or **Sign in with an API key** (usage-based). For the API key path, pipe the key to the login command instead of pasting it into a file:

```bash
printenv OPENAI_API_KEY | codex login --with-api-key
codex login status
```

Whichever path you use, the credential is cached — in `~/.codex/auth.json` or your OS credential store (`cli_auth_credentials_store` picks which). Treat `auth.json` like a password: it contains tokens. Before switching from a ChatGPT login to a key, run `codex logout`. And if you never want ChatGPT sign-in to be used on that machine, the config key is `forced_login_method = "api"`.

One subtlety: `codex login --with-api-key` authenticates against OpenAI's own API. When you use a custom provider with its own `env_key` — the gateway case below — Codex reads that environment variable and no `codex login` is required. A stale ChatGPT login sitting in `auth.json` can mask which path is really being used, so check `codex login status` when in doubt.

## The config.toml that connects to a gateway

Create `~/.codex/config.toml` (on Windows: `C:\Users\You\.codex\config.toml`):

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
echo $K_CODEX          # must print the key, not an empty line
```

Each field has one job, and each one is also a popular way to break the setup:

| Setting | What it does | Common mistake |
|---|---|---|
| `base_url` | Gateway address, with `/v1` | Dropping `/v1`, or ending up with `/v1/v1` |
| `wire_api = "responses"` | Codex speaks the OpenAI Responses API | Setting `"chat"`; gateways must support Responses for Codex |
| `env_key` | **Name** of the environment variable | Pasting the key itself into this field |
| `model` | Must exist on the gateway | Copying a model name from a blog without checking |

Model names on Poixe AI are the upstream ones (the docs' [model naming](https://docs.poixe.com/en/api-reference/introduction/model-naming) page explains the optional `provider/` prefix and `:free` suffix). Checked against `GET https://api.poixe.com/v1/models` on 2026-12-17, the Codex family reads:

| Model | Suggested job |
|---|---|
| `gpt-5.3-codex` | Newest in the list; heavy refactors and multi-step work |
| `gpt-5.2-codex` | Docs' default first choice |
| `gpt-5.1-codex` | Stable everyday default |
| `gpt-5.1-codex-max` | Long-running agent loops, migrations |
| `gpt-5.1-codex-mini` | Cheapest: small fixes and scaffolding |
| `gpt-5-codex` | Conservative pick when you need older behaviour |

![Poixe docs: Model Naming page](../../../assets/images/blog/codex-cli-api-key-2.png)

*Poixe docs' Model Naming page: upstream names, an optional provider prefix, and a `:free` suffix.*

## env_key is not OPENAI_API_KEY

The most common "API key not working" report looks like this: `OPENAI_API_KEY` is exported, `config.toml` says `env_key = "K_CODEX"`, and every request returns 401. Codex does not guess — `env_key` names exactly one variable. There are two consistent setups:

- Keep `env_key = "K_CODEX"` and export `K_CODEX` (the Poixe docs' example).
- Or set `env_key = "OPENAI_API_KEY"` and stop exporting a second variable.

What never works is exporting one and naming the other. Shell matters too: an `export` appended to `~/.bashrc` does nothing for a zsh terminal, an IDE task, or a systemd unit. Run `echo $K_CODEX` in the exact terminal that starts Codex.

If all you want is to redirect the **built-in** OpenAI provider rather than define a new one, the docs offer `openai_base_url = "https://api.poixe.com/v1"` at the top of `config.toml`. That path uses OpenAI authentication (ChatGPT login or the credential from `codex login --with-api-key`), not `env_key`. Pick one approach; mixing them is how you get an authentication header sent twice.

## "Not working": symptom → cause → fix

| Symptom | Likely cause | Fix |
|---|---|---|
| 401 / invalid API key | Variable not visible in the launching shell, or a cached ChatGPT login | `echo $K_CODEX`; `codex login status`; `codex logout` |
| 400 "Conflicting API keys found across multiple auth headers" | Two auth headers with different keys sent at once | Send one; unset the stray `OPENAI_API_KEY` or duplicate `x-api-key` |
| 404 / model not found | Model ID not on the gateway | Compare with `GET https://api.poixe.com/v1/models` |
| Stream drops, tool calls misbehave | `wire_api` set to `"chat"` against a Responses-only gateway | `wire_api = "responses"` |
| Edits to `model_provider` ignored | Setting lives in a project `.codex/config.toml` | Codex ignores provider keys in repo-level config and prints a warning; move them to `~/.codex/config.toml` |
| HTML page instead of JSON | Hit the 120-second CDN timeout on the primary endpoint | Use a secondary or backup endpoint from the Base URL page |
| `reasoning.encrypted_content` missing | Filtered by the gateway on purpose | Expected, not an error |

Two commands shortcut most of this: `codex doctor` prints a diagnostic report covering installation, config, auth, runtime and Git, and `/debug-config` inside the TUI shows which config layers were loaded. Also confirm `CODEX_HOME` if your config file does not seem to be read — the default is `~/.codex`.

## Pricing and the free tier

Billing on Poixe is per token at the official price minus a flat platform discount: every request is computed at the provider's official rate, then **20% off (8.0 折)** is deducted, against a **$5 minimum top-up**. Of the 186 models listed on 2026-12-17, 106 are free to call — useful for testing, though the Codex models themselves are paid. If you also want Claude Code on the same balance, its base URL is `https://api.poixe.com` without `/v1`, and the Anthropic side takes the same token.

## Sources

- OpenAI — Codex CLI authentication: https://learn.chatgpt.com/docs/auth (checked 2026-12-17)
- OpenAI — Codex CLI overview: https://developers.openai.com/codex/cli/
- OpenAI — Codex CLI command reference: https://developers.openai.com/codex/cli/reference
- OpenAI — Advanced configuration (custom model providers): https://learn.chatgpt.com/docs/config-file/config-advanced
- Poixe docs — Codex CLI: https://docs.poixe.com/en/use-cases/code/codex
- Poixe docs — Model naming: https://docs.poixe.com/en/api-reference/introduction/model-naming
- Poixe docs — Error types: https://docs.poixe.com/en/api-reference/introduction/errors/overview
- Poixe docs — Base URL: https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe AI pricing: https://poixe.com/pricing
- Poixe AI free models: https://poixe.com/products/free
- Model list: https://api.poixe.com/v1/models (186 models, checked 2026-12-17)
