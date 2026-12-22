---
title: "Claude Code 2.1.354 made Opus 5.6 and Sonnet 5.6 the default: 6 things to check and how to pin models"
pubDatetime: 2026-12-22T22:15:00Z
modDatetime: 2026-12-22T22:15:00Z
description: "Claude Code 2.1.354 (21 December 2026) moves the opus alias to claude-opus-5-6 and sonnet to claude-sonnet-5-6 on most plans and providers, resets effort to medium, makes the default Opus require data retention, and changes cloud defaults. Here are the six changes, the ANTHROPIC_DEFAULT_OPUS_MODEL / SONNET / HAIKU pinning variables, and a gateway setup for Poixe AI at 8.0 折."
tags: [claude-code, claude-opus-5-6, claude-sonnet-5-6, model-config, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-2-1-354-default-models-cover.png"
---

![Claude Code changelog page showing 2.1.354 and the Opus 5.6 / Sonnet 5.6 defaults](../../../assets/images/blog/claude-code-2-1-354-default-models-cover.png)

*Claude Code's changelog page, captured 23 December 2026: 2.1.354 (21 December) added Opus 5.6 and Sonnet 5.6 as the default Opus and Sonnet models.*

**Claude Code 2.1.354, released on 21 December 2026, changed which model two of the three main aliases point to.** `opus` now resolves to `claude-opus-5-6` and `sonnet` to `claude-sonnet-5-6` on most plans and providers — both with a 1M-token context, at Anthropic's unchanged prices of $4/$20 and $2/$10 per million tokens. The two releases since (2.1.355, 2.1.356) are bug fixes only.

The switch is not a rename of one default. Six separate behaviours changed, and the ones that bite are the quiet ones.

## 1. The aliases moved, and so did the default

| Alias | Before 2.1.354 | Now |
|---|---|---|
| `opus` | Opus 5.5 | `claude-opus-5-6` |
| `sonnet` | Sonnet 5.5 | `claude-sonnet-5-6` |
| `default` | Sonnet 5.5 where it was Sonnet | Sonnet 5.6; outside Enterprise, an Opus default becomes Opus 5.6 where `opus` does |
| `haiku` | Haiku 5.5 | Haiku 5.5 (unchanged) |

Claude Code's model docs keep a version history of exactly this: v2.1.354 is where the aliases switch, while earlier builds resolved `opus` to 4.8, 5 or 5.5 depending on release.

## 2. Saved picks migrate; IDs written in settings stay

A saved Opus 5.5 or Sonnet 5.5 pick in your account moves to 5.6 — on Enterprise, once an admin allows it. A **full model ID written in settings does not move**, so a settings file that names `claude-opus-5-5` keeps you on 5.5. To go back for a session: `/model claude-opus-5-5`. On Enterprise plans, 5.6 models are off at first until an admin enables them, and the default stays Opus 5.5 for now.

## 3. Effort resets to medium; your auto-compact window is gone

Both 5.6 models start at `medium` effort. A level or auto-compact window you saved for Opus 5.5 or Sonnet 5.5 **does not carry over** — re-set it with `/effort` and `/autocompact`. The release also added Shift+Up/Down (in Apple Terminal, Ctrl+X then `=` or `-`) to change effort, but not on the Claude apps gateway or on the Claude API with telemetry off. If you built a cost or quality baseline on 5.5 with `high` effort, you are now measuring a different setting.

## 4. The default Opus now requires data retention

The most consequential line in the changelog: "Changed the default Opus to one that requires data retention, unless your organization is confirmed for zero data retention with it; to stay on Opus 5.5, set `ANTHROPIC_DEFAULT_OPUS_MODEL`." If you have a ZDR workflow that is not confirmed for Opus 5.6, pin the alias. The Claude apps gateway takes a related route: `auto_include_builtin_models` leaves Opus 5.6 and Sonnet 5.6 out, and they are refused until an admin lists them under `models`.

## 5. Cloud providers: quota failures, regions, Mantle

![Claude Code changelog 'Changed' bullets for 2.1.354, captured 23 December 2026](../../../assets/images/blog/claude-code-2-1-354-default-models-2.png)

*The "Changed" list under 2.1.354, 23 December 2026.*

- **Google Cloud's Agent Platform and most Bedrock regions** moved to 5.6. With no quota for the new models, requests fail or hang — the changelog tells you to set `ANTHROPIC_DEFAULT_OPUS_MODEL` and `ANTHROPIC_DEFAULT_SONNET_MODEL`.
- **Amazon Bedrock in the EU, Japan and Australia** stays on an older Opus and Sonnet while those regions have no 5.6 profile; `ANTHROPIC_BEDROCK_REGION_PREFIX=global` moves everything to global profiles.
- **Bedrock Mantle** does not have Opus 5.6 or Sonnet 5.6 yet.
- **Microsoft Foundry** now defaults to Sonnet 5.6: deploy `claude-sonnet-5-6` or set `ANTHROPIC_DEFAULT_SONNET_MODEL`.
- On most Bedrock regions `sonnet` and `opusplan` moved to Sonnet 5.6 (was 4.5) and to 5.6 on Claude Platform on AWS (was 4.6), which **turns the to-do list off**; `CLAUDE_CODE_ENABLE_TODO_TOOLS=1` keeps it. Bedrock sessions also started in auto mode if no mode was set (`disableAutoMode: "disable"` stops it).

## 6. Pinning models where you actually want them

These are the same variables Claude Code uses to pin models on third-party deployments; they work with an LLM gateway too, as long as the value is an ID that gateway serves:

| Variable | What it does |
|---|---|
| `ANTHROPIC_MODEL` | Session model; overrides the `model` key from any settings file |
| `ANTHROPIC_DEFAULT_MODEL` | Default for new sessions (v2.1.236+); applies only when no settings file sets `model` |
| `ANTHROPIC_DEFAULT_OPUS_MODEL` | What the `opus` alias resolves to (also `opusplan` in Plan Mode) |
| `ANTHROPIC_DEFAULT_SONNET_MODEL` | What `sonnet` resolves to (also `opusplan` outside Plan Mode) |
| `ANTHROPIC_DEFAULT_HAIKU_MODEL` | `haiku` and background tasks |
| `CLAUDE_CODE_SUBAGENT_MODEL` | Default model for subagents, teammates and workflow agents |
| `CLAUDE_CODE_ENABLE_GATEWAY_MODEL_DISCOVERY=1` | Fill the `/model` picker from the gateway's `/v1/models` |

`--model` overrides both the environment variable and the settings file. Append `[1m]` to a pinned ID only when that model has a 1M window and Claude Code wouldn't otherwise recognise it — the suffix is stripped before the ID is sent. `ANTHROPIC_DEFAULT_OPUS_MODEL_NAME` and `..._DESCRIPTION` change how the row appears in the picker when `ANTHROPIC_BASE_URL` points at a gateway; `..._SUPPORTED_CAPABILITIES` is for Bedrock, Vertex and Foundry only.

## A gateway setup for Poixe AI

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_DEFAULT_OPUS_MODEL=claude-opus-5-6
export ANTHROPIC_DEFAULT_SONNET_MODEL=claude-sonnet-5-6
export ANTHROPIC_DEFAULT_HAIKU_MODEL=claude-haiku-5-5
```

The base URL has no `/v1`: the SDK appends `/v1/messages`. Poixe's price endpoint lists `claude-opus-5-6` at $4/$0.20/$5/$20 and `claude-sonnet-5-6` at $2/$0.10/$2.50/$10 with a `0.8` multiplier, so the billed rates are:

| Model | List (in / cache read / cache write 5m / out) | Poixe AI at 8.0 折 |
|---|---|---|
| Claude Opus 5.6 | $4.00 / $0.20 / $5.00 / $20.00 | **$3.20 / $0.16 / $4.00 / $16.00** |
| Claude Sonnet 5.6 | $2.00 / $0.10 / $2.50 / $10.00 | **$1.60 / $0.08 / $2.00 / $8.00** |

Per million tokens, checked 22 December 2026; `/v1/models` returned 188 IDs that day, including `claude-opus-5-6`, `claude-sonnet-5-6` and `claude-opus-5-5` if you want to stay on the previous Opus. Pinning `ANTHROPIC_DEFAULT_OPUS_MODEL=claude-opus-5-5` is the same lever the changelog recommends for retention reasons.

## The honest trade-off

Nothing here is broken, but three things will surprise people in the first week: the thinking effort level you tuned is gone, `opus` now means a more expensive model that also self-checks more (so token bills move even at unchanged prices), and the retention requirement is attached to the model, not the client — a relay cannot make it disappear for a zero-retention organisation. If you run agents unattended, pin the aliases explicitly instead of relying on defaults, and check `claude --version` before you assume which default you got.

## Sources

- Claude Code changelog (2.1.354, 21 December 2026): https://code.claude.com/docs/en/changelog
- Claude Code docs, Model configuration (aliases, environment variables, version history): https://code.claude.com/docs/en/model-config
- Claude Code docs, Settings files and precedence: https://code.claude.com/docs/en/settings
- Claude Code CHANGELOG.md on GitHub: https://github.com/anthropics/claude-code/blob/main/CHANGELOG.md
- Anthropic, Claude Opus 5.6 and Claude Sonnet 5.6 launch post: https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6
- Poixe AI model list (188 IDs, 22 December 2026): https://api.poixe.com/v1/models
- Poixe AI pricing: https://poixe.com/pricing
- Poixe docs, Claude Code setup: https://docs.poixe.com/cn/use-cases/code/claude-code
