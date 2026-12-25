---
title: "Claude Code with DeepSeek: API key, ANTHROPIC_BASE_URL and model names (2026)"
pubDatetime: 2026-12-17T06:00:00Z
modDatetime: 2026-12-25T08:35:00Z
description: "How to run Claude Code on DeepSeek: the Anthropic-format base URL, the env vars DeepSeek documents, deepseek-flash vs deepseek-v4-pro, peak/off-peak pricing, and fixes for the common errors."
tags: [claude-code, deepseek, api-gateway, configuration]
draft: false
ogImage: "../../../assets/images/blog/claude-code-deepseek-setup-cover.png"
---

![DeepSeek API docs page "Integrate with Claude Code" showing the env vars for Linux/Mac and Windows](../../../assets/images/blog/claude-code-deepseek-setup-cover.png)

*DeepSeek's own Claude Code integration page, captured 2026-12-17. Source: api-docs.deepseek.com.*

If you want Claude Code's terminal UI running on DeepSeek instead of Claude, you do not need a translator or a local proxy process. DeepSeek publishes an Anthropic-compatible endpoint of its own, so the change is a handful of environment variables — and one decision about which model name to ask for.

This is the configuration DeepSeek documents, what the two models cost today, and where the common "it doesn't work" cases come from.

## What you are actually changing

Claude Code always sends Anthropic Messages requests to whatever `ANTHROPIC_BASE_URL` points at. DeepSeek answers at `https://api.deepseek.com/anthropic`, which accepts that protocol directly — both `deepseek-flash` and `deepseek-v4-pro` list "Anthropic API ✓" on DeepSeek's Models & Pricing page. Nothing converts your requests: tool calls, thinking blocks and streaming arrive in the same shape Claude Code expects.

The same page lists Claude Code, Codex, OpenCode, OpenClaw, Hermes and several other agents under "Agent Integrations" — Claude Code is a first-class, documented target, not a hack.

## The environment variables DeepSeek documents

For macOS, Linux and WSL, DeepSeek's Claude Code page gives this block:

```bash
export ANTHROPIC_BASE_URL=https://api.deepseek.com/anthropic
export ANTHROPIC_AUTH_TOKEN=<your DeepSeek API Key>
export ANTHROPIC_MODEL=deepseek-flash[1m]
export ANTHROPIC_DEFAULT_OPUS_MODEL=deepseek-flash[1m]
export ANTHROPIC_DEFAULT_SONNET_MODEL=deepseek-flash[1m]
export ANTHROPIC_DEFAULT_HAIKU_MODEL=deepseek-flash
export CLAUDE_CODE_SUBAGENT_MODEL=deepseek-flash
export CLAUDE_CODE_EFFORT_LEVEL=max
export CLAUDE_CODE_AUTO_COMPACT_WINDOW=786432
```

Windows PowerShell gets the same keys with `$env:` syntax. Then `cd` into a project and run `claude`.

### ANTHROPIC_AUTH_TOKEN or ANTHROPIC_API_KEY?

Both are read by Claude Code; DeepSeek's Claude Code page uses `ANTHROPIC_AUTH_TOKEN`, and its Anthropic API guide uses `ANTHROPIC_API_KEY`. Pick one and keep it in the current shell — an old `ANTHROPIC_API_KEY` left over in `~/.bashrc` from another provider is the most common reason a *working* config suddenly returns `Invalid API Key`. If both are set, clear the one you are not using.

### Why the model overrides

Claude Code sends three tiers — Opus, Sonnet and Haiku — and a separate subagent model. On a non-Claude backend you map all of them yourself: `deepseek-flash[1m]` for the main tiers, plain `deepseek-flash` for the Haiku tier and subagents. DeepSeek also maps unknown `claude-*` names server-side (`claude-opus*` → `deepseek-v4-pro`, `claude-sonnet*`/`claude-haiku*` → `deepseek-flash`), but explicit overrides are easier to reason about.

## Model names and what they are

| Model ID | Served by | Context | Max output | Vision |
|---|---|---|---|---|
| `deepseek-flash` | DeepSeek-V4.1-Flash-1214 | 1M | 384K | Yes |
| `deepseek-v4-pro` | DeepSeek-V4-Pro-0813 | 1M | 384K | No |

Both support thinking and non-thinking modes (thinking is the default) and a 384K maximum output. The concurrency limit is 2,500 requests for `deepseek-flash` and 500 for `deepseek-v4-pro`.

Two naming notes: the `[1m]` suffix is DeepSeek's shorthand for the 1M-context variant on *its own* endpoint; and the legacy IDs `deepseek-v4-flash` and `deepseek-v4-flash-vision-exp` are still accepted but now route to V4.1-Flash-1214 at Flash prices. For agentic coding, DeepSeek's own docs default every tier to `deepseek-flash` — the Pro model is billed 3–4× higher and is described as a non-vision option for users who specifically want it.

![DeepSeek Models and Pricing page showing deepseek-flash and deepseek-v4-pro prices](../../../assets/images/blog/claude-code-deepseek-setup-2.png)

*DeepSeek's Models & Pricing table, captured 2026-12-17: cache-hit, cache-miss and output rates split into off-peak and peak. Source: api-docs.deepseek.com.*

## What it costs

DeepSeek prices per 1M tokens, in USD, with **peak hours at double the off-peak rate**. Peak is 01:00–04:00 and 06:00–10:00 UTC, Monday to Friday, excluding Chinese public holidays; every other hour is off-peak.

| Per 1M tokens (official DeepSeek API) | `deepseek-flash` off-peak | `deepseek-flash` peak | `deepseek-v4-pro` off-peak | `deepseek-v4-pro` peak |
|---|---|---|---|---|
| Input, cache hit | $0.003 | $0.006 | $0.022 | $0.044 |
| Input, cache miss | $0.15 | $0.30 | $0.66 | $1.32 |
| Output | $0.60 | $1.20 | $1.98 | $3.96 |

A coding task with 200K input tokens (80% cache hits) and 10K output tokens costs **$0.0125 off-peak / $0.025 peak** on `deepseek-flash` — the same token mix on Claude Sonnet 5.5 lists at $0.50 ($0.40 at Poixe's 8.0 折). The gap is the point: cache hits at $0.003 per million are two orders of magnitude below Sonnet's list price.

## Running the same thing through an API relay

Poixe AI exposes the Anthropic Messages protocol at `https://api.poixe.com` (no `/v1`) and bills **official price × 0.8**. Its model list on 2026-12-17 contained **186 models** (188 on 2026-12-25), including `deepseek-flash`, `deepseek-v4-flash` and `deepseek-v4-pro`. The setup is the same shape, except the model name needs the provider prefix:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=deepseek/deepseek-flash
claude
```

On a relay, the bare ID from `/v1/models` fails on the Anthropic endpoint with `400 Model deepseek-flash is not allowed for provider default under relay format anthropic_messages` — use `provider/model`, i.e. `deepseek/deepseek-flash`; the [model-prefix guide](https://poixeai.github.io/blog/posts/en/claude-code-deepseek-model-prefix/) has the full test matrix. The `[1m]` suffix is DeepSeek's own endpoint shorthand, so do not copy it. The relay keeps prompt-cache affinity per user + model so repeated context still bills at the cache-hit rate. One balance covers Claude, GPT and Gemini IDs too, minimum top-up is $5, and the main endpoint has a 120-second request cap.

## "Not working" fixes

| Symptom | Likely cause | Fix |
|---|---|---|
| `Invalid API Key · Please run /login` | Env vars not exported in this shell, or a leftover `ANTHROPIC_API_KEY` from another provider | Re-export in the current terminal; unset the conflicting key |
| `model not found` / 404 | Used the `[1m]` suffix or a legacy name the endpoint does not list | Use `deepseek-flash` or `deepseek-v4-pro`; on a relay, copy the ID from `/v1/models` |
| 404 on every request | Base URL missing the path | DeepSeek needs `https://api.deepseek.com/anthropic`; Poixe needs the bare host |
| `400 context_management: Extra inputs are not permitted` | Claude Code build newer than the gateway schema | Upgrade Claude Code, or set `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1` |
| Long request dies at 120s | Relay timeout (main Poixe endpoint) | Stream responses; see the relay's timeout docs |

## TL;DR

| Goal | Config |
|---|---|
| DeepSeek direct, 1M context | `ANTHROPIC_BASE_URL=https://api.deepseek.com/anthropic`, `ANTHROPIC_MODEL=deepseek-flash[1m]` |
| DeepSeek at 20% off + one key for everything | `ANTHROPIC_BASE_URL=https://api.poixe.com`, `ANTHROPIC_MODEL=deepseek/deepseek-flash` |
| Cheapest tier | `deepseek-flash` off-peak, $0.15 / $0.60 per 1M |

## Sources

- DeepSeek: Integrate with Claude Code (env vars, model overrides): https://api-docs.deepseek.com/quick_start/agent_integrations/claude_code/
- DeepSeek: Using the Anthropic API (base URL, model mapping): https://api-docs.deepseek.com/guides/anthropic_api/
- DeepSeek: Models & Pricing (versions, context, max output, peak/off-peak rates, concurrency): https://api-docs.deepseek.com/quick_start/pricing/
- DeepSeek V4 Preview release notes (V4-Pro / V4-Flash, 1M context, Anthropic interface): https://api-docs.deepseek.com/news/news260424/
- Claude Code docs (environment variables, setup): https://code.claude.com/docs/en/settings
- Poixe AI model list (186 models, checked 2026-12-17): https://api.poixe.com/v1/models
- Poixe AI pricing rules (official price × 0.8, USD top-up): https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe AI Claude Code setup (Anthropic Messages base URL without `/v1`): https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe AI pricing page (snapshot 2026-12-16): https://poixe.com/pricing
