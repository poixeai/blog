---
title: "Codex CLI with DeepSeek: the official config.toml, model names and real cost (2026)"
pubDatetime: 2026-12-19T02:15:00Z
modDatetime: 2026-12-19T02:15:00Z
description: "DeepSeek now documents Codex CLI as a first-class client: a one-click script, or a models.json plus config.toml pair that points Codex at deepseek-flash or deepseek-v4-pro over the Responses API. The exact files, the model IDs a relay actually serves, and peak vs off-peak pricing at 20% off list."
tags: [codex, deepseek, api-gateway, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-deepseek-cover.png"
---

![DeepSeek API Docs, Integrate with Codex page](../../../assets/images/blog/codex-cli-deepseek-cover.png)

*DeepSeek API Docs, "Integrate with Codex" (captured 2026-12-19): the one-click setup script is option 1; the manual models.json + config.toml route sits further down.*

Codex CLI is OpenAI's terminal coding agent, and until recently running it on another vendor's model meant community workarounds. That changed with DeepSeek: its API docs now ship an **Integrate with Codex** page, because DeepSeek's API speaks the OpenAI Responses API natively. One configuration file covers Codex CLI, the ChatGPT desktop app and the Codex IDE extension for VS Code. Here is what DeepSeek's guide actually says, which model names exist, and what the setup costs.

## What DeepSeek provides

| | deepseek-flash | deepseek-v4-pro |
|---|---|---|
| Served by | DeepSeek-V4.1-Flash-1214 | DeepSeek-V4-Pro-0813 |
| Context / max output | 1M / 384K tokens | 1M / 384K tokens |
| Vision | Yes | No |
| Responses API, tool calls | Yes | Yes |
| Concurrency limit (DeepSeek API) | 2,500 | 500 |

`deepseek-flash` is the ID to use today. The older `deepseek-v4-flash` name is still accepted, but those requests are served by V4.1-Flash-1214 and billed at Flash prices. On Poixe's `/v1/models` list you will find `deepseek-flash`, `deepseek-v4-flash` and `deepseek-v4-pro`.

## Option A: the one-click script

DeepSeek's own installer handles both files:

```bash
bash <(curl -fsSL https://cdn.deepseek.com/api-docs/codex-deepseek-setup-en.sh)
```

Windows users run `irm https://cdn.deepseek.com/api-docs/codex-deepseek-setup-en.ps1 | iex` in PowerShell. Launch Codex at least once beforehand so `~/.codex` exists. Three menu entries matter: **1** configures `deepseek-flash` (which also accepts image input), **2** configures `deepseek-v4-pro`, and **9** removes every DeepSeek setting and restores the stock Codex config. On first run the script asks for a `sk-` key from the DeepSeek Platform.

The script backs up your existing `config.toml` to `~/.codex/backup-deepseek/`, writes the model catalog `~/.codex/models.json`, then edits `config.toml`. It requires Codex **0.164 or later** and turns on Alpha Search web search by default. For `deepseek-flash` it also routes tool calls through Code Mode and enables Computer Use and Browser Use.

## Option B: the two files, and how to point them at a relay

`models.json` comes first. It gives Codex the metadata OpenAI's built-in models normally carry: `context_window` 1048576, reasoning levels (low, high, max), `tool_mode: "code_mode_only"`, `minimal_client_version` 0.164.0 and, for `deepseek-flash`, `input_modalities` including `image`.

Then `~/.codex/config.toml`:

```toml
model = "deepseek-flash"
model_provider = "deepseek"
preferred_auth_method = "apikey"
forced_login_method = "api"
model_reasoning_effort = "high"
model_catalog_json = "~/.codex/models.json"

[model_providers.deepseek]
name = "deepseek"
base_url = "https://api.deepseek.com/"
wire_api = "responses"
experimental_bearer_token = "<your DeepSeek API Key>"
supports_standalone_web_search = true
```

Two edits turn that into a relay setup. Point `base_url` at `https://api.poixe.com/v1` (it must include `/v1`), and replace the inline token with an environment variable so the key is not sitting in a plain-text file:

```toml
[model_providers.poixe]
name = "poixe"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

Export `K_CODEX` in the shell you launch `codex` from and keep `model = "deepseek-flash"` and `model_catalog_json` unchanged. Poixe's Codex CLI page uses the same `env_key` pattern.

| Field | Job | Trip wire |
|---|---|---|
| `model` | Default model | A name that is not in `/v1/models` |
| `model_provider` | Must match the `[model_providers.<id>]` section | Typo between the two |
| `forced_login_method = "api"` | Skips the ChatGPT login | A stale `auth.json` may still route requests |
| `wire_api = "responses"` | Codex speaks Responses, and DeepSeek supports it | `"chat"` breaks tool calls |
| `model_catalog_json` | Declares 1M context and reasoning levels | Missing: Codex falls back to defaults |
| `env_key` vs `experimental_bearer_token` | Read the key from the environment vs inline | Unset variable gives 401 |

## Peak and off-peak: what a turn costs

DeepSeek prices these models in two windows. Peak is **01:00–04:00 and 06:00–10:00 UTC, Monday to Friday** (Beijing 09:00–12:00 and 14:00–18:00), excluding Chinese public holidays. Off-peak is everything else, including all weekends, and costs exactly half. Poixe starts from the same official prices and applies its **8.0 折 (20% off) platform discount** on top.

| Model | Window | Input / 1M | Output / 1M | At 8.0 折 |
|---|---|---|---|---|
| deepseek-flash | Peak | $0.30 | $1.20 | $0.24 / $0.96 |
| deepseek-flash | Off-peak | $0.15 | $0.60 | $0.12 / $0.48 |
| deepseek-v4-pro | Peak | $1.32 | $3.96 | $1.06 / $3.17 |
| deepseek-v4-pro | Off-peak | $0.66 | $1.98 | $0.53 / $1.58 |

Cache hits are the other lever: $0.006 per 1M on Flash and $0.044 on V4-Pro at peak. A long Codex session resends the conversation every turn, so most input is cache-hit input — but the cache belongs to a model and a provider, so switching either one starts cold. Poixe has a $5 minimum top-up.

![DeepSeek Models & Pricing page](../../../assets/images/blog/codex-cli-deepseek-2.png)

*DeepSeek's Models & Pricing table (captured 2026-12-19), including the footnote that defines peak hours.*

## Errors when you switch

- **Model not found.** Use `deepseek-flash` or `deepseek-v4-pro`. Do not guess a dated ID such as `-1214`; check `GET /v1/models` first.
- **401 on a fresh install.** A ChatGPT session cached in `~/.codex/auth.json`, or an `env_key` variable that was never exported. Run `codex login status` and echo the variable in the same shell.
- **`/v1/v1` in the path.** `base_url` ends at `/v1`; the client appends the rest.
- **Old sessions disappeared.** They were not deleted. DeepSeek's doc notes that Codex groups history by login method: ChatGPT-subscription sessions and third-party API sessions are kept apart, and only the active group is listed.
- **Web search off.** Put `web_search = "disabled"` at the top of `config.toml`, before the first `[section]`, and restart. On DeepSeek's own API, Alpha Search's Search and Fetch calls bill $0.75 per 1,000 successful requests; on a relay, availability depends on the gateway.
- **Long turns dying near two minutes.** Poixe's main endpoint sits behind Cloudflare with a 120-second forced timeout that can return an HTML page instead of JSON. Its docs list direct secondary endpoints without that CDN cap (about 600 seconds) for long streaming runs.

## Sources

- DeepSeek API Docs, Integrate with Codex — https://api-docs.deepseek.com/quick_start/agent_integrations/codex/
- DeepSeek API Docs, Models & Pricing (peak/off-peak and footnotes) — https://api-docs.deepseek.com/quick_start/pricing
- Poixe AI Docs, Codex CLI — https://docs.poixe.com/en/use-cases/code/codex
- Poixe AI Docs, Base URL (120-second CDN timeout) — https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe AI Docs, Pricing (platform discount) — https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe AI model list — https://api.poixe.com/v1/models
- Poixe AI pricing — https://poixe.com/pricing
