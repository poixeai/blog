---
title: "Mistral Vibe CLI with Poixe AI: install, the config.toml provider block, and the stream-usage rule that breaks third-party models"
pubDatetime: 2026-12-25T06:40:00Z
modDatetime: 2026-12-25T06:40:00Z
description: "Mistral Vibe is Mistral's open-source (Apache-2.0) terminal coding agent. It signs in with a Mistral account by default, but a [[providers]] block in ~/.vibe/config.toml points it at any OpenAI-compatible gateway. Here is the working config for Poixe AI, the per-million-token prices, and the two things that break custom models: streamed token usage and max_context_length."
tags: [mistral-vibe, poixe, coding-agent, api-gateway, config]
draft: false
ogImage: "../../../assets/images/blog/mistral-vibe-poixe-api-cover.png"
---

![github.com/mistralai/mistral-vibe repository, screenshot 25 December 2026](../../../assets/images/blog/mistral-vibe-poixe-api-cover.png)

*`github.com/mistralai/mistral-vibe`, screenshot 25 December 2026: Apache-2.0, 5.8k stars, v3.2.9 the latest release.*

Mistral's [Vibe](https://github.com/mistralai/mistral-vibe) is an open-source terminal coding agent — "minimal CLI coding agent by Mistral", Apache 2.0, 5,754 stars and 114 releases as of 25 December 2026, with v3.2.9 published on 23 December. Mistral re-benchmarked its harness this week, which is [covered separately](/blog/posts/en/mistral-vibe-harness-upgrade/). What makes Vibe worth a second look for people outside Mistral's ecosystem is that its config accepts **any OpenAI-compatible provider**, not just Mistral's own API.

This post sets Vibe up against Poixe AI. Two things to know up front: Poixe does not list Mistral 5 Nano or Flash yet (188 models on `api.poixe.com/v1/models` on 25 December 2026, no `mistral` entries), so you will be running Vibe's harness with other people's models; and Vibe's harness is tuned for Mistral's models, which shows in the benchmark numbers below.

## Install

One-line installer for macOS and Linux. It checks for `uv`, installs it if missing, then installs or upgrades `mistral-vibe` with `uv tool`:

```bash
curl -LsSf https://mistral.ai/vibe/install.sh | bash
vibe --version
```

If you already use `uv`, `uv tool install --python 3.14 mistral-vibe` does the same on any platform. On Windows, install `uv` first, then run the same `uv tool install`. Vibe needs a GIL-enabled Python 3.12 or newer; the README pins `--python 3.14` because some dependencies do not ship wheels for 3.15 yet. If `vibe` is not found in a new terminal, run `uv tool update-shell`.

## Where the configuration lives

Vibe reads a `config.toml` in two places, and merges them:

- **Project**: the closest `.vibe/config.toml`, walking up from the working directory. It only loads when you trust that folder.
- **User**: `~/.vibe/config.toml`, plus optional read-only fragments in `~/.vibe/config.d/*.toml`.

`VIBE_HOME` moves the whole directory (`config.toml`, `.env`, agents, skills, logs). At startup Vibe warns about keys it does not recognise and suggests the right spelling; `vibe config schema` prints the full JSON schema, and `strict_config = true` (or `VIBE_STRICT_CONFIG=1`) makes an unknown key refuse to start — handy in CI.

## The provider block for Poixe

Add a provider preset and one or more model presets to `~/.vibe/config.toml`. This is the shape from Mistral's own docs, with Poixe's values:

```toml
active_model = "poixe-kimi"

[[providers]]
name = "poixe"
api_base = "https://api.poixe.com/v1"
api_key_env_var = "POIXE_API_KEY"
api_style = "openai"
backend = "generic"

[[models]]
name = "kimi-k2.7-code"
provider = "poixe"
alias = "poixe-kimi"
max_context_length = 128000
input_price = 0.768
output_price = 3.176

[[models]]
name = "deepseek-v4-flash"
provider = "poixe"
alias = "poixe-ds"
max_context_length = 128000
input_price = 0.2388
output_price = 0.9552

[[models]]
name = "claude-sonnet-5-6"
provider = "poixe"
alias = "poixe-sonnet"
max_context_length = 128000
input_price = 1.6
output_price = 8.0
```

```bash
export POIXE_API_KEY=sk-...      # or put it in ~/.vibe/.env
cd /path/to/project
vibe
```

Type `/model` inside a session to switch, `/status` to see the active model, provider and where the credential came from (shell, `.env` or the OS keyring — in that order of precedence). `active_model` must be the **alias**, not the upstream id. `input_price` and `output_price` are optional preset fields; the numbers above are Poixe's discounted (8 折) per-million-token prices for those three models, snapshotted 25 December 2026:

| Model id on Poixe | Input | Cached input | Output |
|---|---|---|---|
| `kimi-k2.7-code` | $0.768 | $0.152 | $3.176 |
| `deepseek-v4-flash` | $0.2388 | $0.0048 | $0.9552 |
| `claude-sonnet-5-6` | $1.60 | $0.08 | $8.00 |

## The two gotchas

**1. Third-party servers must report token usage in streamed replies.** The docs put it plainly: the server needs to honour `stream_options.include_usage`, otherwise Vibe cannot account for a streamed turn. Poixe passes — we ran a streamed request against `https://api.poixe.com/v1/chat/completions` on 25 December 2026 with `"stream": true` and `"stream_options": {"include_usage": true}`; the connection returned 200 and the last `data:` chunk before `[DONE]` carried a `usage` object with prompt, completion and cached token counts. One quirk worth knowing: we asked for `deepseek-v4-flash` and the response's `model` field said `deepseek-flash`; Vibe keys off your alias, not the echoed name. A gateway that strips usage from the stream is the first place to look when a custom model fails mid-turn.

**2. Set `max_context_length` for models Vibe has never heard of.** Its built-in presets know Mistral's catalogue; for a model ID it cannot look up, you provide the window in the model preset. Use the number from the model vendor's own docs — the `128000` above is a placeholder, and should be replaced with whatever your chosen model actually advertises. Fragments in `config.d/` are read-only and merged in file-name order, so a drop-in file for a provider also works without touching the main config.

A third option that is not in the docs' quick example: if a provider issues short-lived tokens, replace `api_key_env_var` with `credential_command = ["your-token-helper", "--profile", "work"]`. Vibe runs it, reads the printed token and re-runs it whenever the provider refuses the old one. Poixe's keys are static, so you do not need this here.

## Is it worth mixing the harness and the model?

Be aware of what you are getting. Mistral's harness is tuned for Mistral's models, and Artificial Analysis' index only ever measured Mistral Vibe with a handful of models. On its live leaderboard (25 December 2026), Mistral Vibe scores **47.5 with Mistral 5 Flash (Max)** and **41.7 with Mistral 5 Nano (Max)** — but **21.4 with GPT-6 Luna (Max)** and **36.8 with GLM-5.3-Flash (Max)**, same harness, same maximum effort. Running a strong foreign model inside someone else's harness is not a way to get that model's headline score.

If you still want to, pick something built for tool use and check the price: `kimi-k2.7-code` at $0.768 / $3.176 per million tokens and `deepseek-v4-flash` at $0.2388 / $0.9552 are the two on Poixe that are actually aimed at coding work. Poixe tops up from $5, bills at 80% of list (8 折), and exposes the OpenAI-compatible endpoint at `https://api.poixe.com/v1` — see [docs.poixe.com](https://docs.poixe.com) and the [pricing page](https://poixe.com/pricing) for the live list. Telemetry is on by default (`enable_telemetry = true`); with a `api_base` outside `mistral.ai` Vibe says it stops sending crash reports to Mistral, and you can switch all of it off in `config.toml`.

## Sources

- [docs.mistral.ai — Vibe CLI: Install and setup](https://docs.mistral.ai/vibe/code/cli) — installer, uv, `vibe --setup`, update/reset
- [docs.mistral.ai — API keys and profiles](https://docs.mistral.ai/vibe/code/cli/api-keys-profiles) — `[[providers]]` / `[[models]]` example, key precedence, `credential_command`, `/model`, `/status`
- [docs.mistral.ai — Configuration](https://docs.mistral.ai/vibe/code/cli/configuration) — `config.toml` locations, `config.d/`, `VIBE_HOME`, `stream_options.include_usage` requirement, `max_context_length`, telemetry keys
- [github.com/mistralai/mistral-vibe](https://github.com/mistralai/mistral-vibe) — README, Apache-2.0, releases (5,754 stars; v3.2.9 latest, 25 December 2026)
- [Artificial Analysis — Coding Agent Benchmarks](https://artificialanalysis.ai/agents/coding-agents) — Mistral Vibe index scores per model, 25 December 2026
- Poixe AI: [model list](https://api.poixe.com/v1/models) · [pricing](https://poixe.com/pricing) · [docs](https://docs.poixe.com) — 188 models and 8 折 pricing checked 25 December 2026
- Related on this blog: [Mistral Vibe's new harness, read through Artificial Analysis' numbers](/blog/posts/en/mistral-vibe-harness-upgrade/)
