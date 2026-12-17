---
title: "Claude Code with OpenRouter: three env vars, the 5.5% fee, and when a relay is cheaper (2026)"
pubDatetime: 2026-12-17T02:05:00Z
modDatetime: 2026-12-17T02:05:00Z
description: "OpenRouter's official Claude Code setup is three environment variables plus one you must leave empty. Here is the exact config, what the 5.5% platform fee adds to a Claude session, and the 20%-off relay route."
tags: [claude-code, openrouter, api-gateway, tutorial]
draft: false
ogImage: "../../../assets/images/blog/claude-code-openrouter-cover.png"
---

![OpenRouter documentation: Claude Code integration](../../../assets/images/blog/claude-code-openrouter-cover.png)

*OpenRouter's Claude Code integration page (captured 2026-12-17). The yellow box at the top is the catch: Claude Code is only guaranteed to work with the Anthropic first-party provider.*

Claude Code speaks the Anthropic Messages API, so any endpoint that speaks the same protocol can replace Anthropic's. OpenRouter publishes such an endpoint, and its docs give a three-variable setup with no local proxy. It works — but two details decide whether it works on your machine, and one number decides whether it is worth it.

## The three variables (and the one you must blank)

```bash
export OPENROUTER_API_KEY="sk-or-..."
export ANTHROPIC_BASE_URL="https://openrouter.ai/api"
export ANTHROPIC_AUTH_TOKEN="$OPENROUTER_API_KEY"
export ANTHROPIC_API_KEY=""   # must be explicitly empty
export CLAUDE_CODE_ENABLE_GATEWAY_MODEL_DISCOVERY=1   # optional model picker
```

| Variable | Value | Why it matters |
|---|---|---|
| `ANTHROPIC_BASE_URL` | `https://openrouter.ai/api` | **Not** `/api/v1`. Claude Code appends `/v1/messages`, so `/api/v1` becomes `/api/v1/v1/messages` and returns 404 |
| `ANTHROPIC_AUTH_TOKEN` | your OpenRouter key | Sent as `Authorization: Bearer`, which is what OpenRouter reads |
| `ANTHROPIC_API_KEY` | `""` (empty string) | Claude Code sends it as `x-api-key` and treats it as a direct Anthropic credential; a real key here can make it authenticate against Anthropic instead |
| `CLAUDE_CODE_ENABLE_GATEWAY_MODEL_DISCOVERY` | `1` | Optional; enables the gateway model picker |

Two failure modes come straight from the docs. If `OPENROUTER_API_KEY` is defined *after* the line that reads it (or injected later by a secrets manager), the token expands to an empty string and every request fails with an auth error. And if you put these in a project `.env`, nothing happens: the native Claude Code installer does not read `.env` files.

## Put it in a settings file instead

Project-scoped config goes in `.claude/settings.local.json` under `env`, which is git-ignored by default:

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://openrouter.ai/api",
    "ANTHROPIC_AUTH_TOKEN": "sk-or-...",
    "ANTHROPIC_API_KEY": "",
    "CLAUDE_CODE_ENABLE_GATEWAY_MODEL_DISCOVERY": "1"
  }
}
```

Note that `env` values are literal strings — `$OPENROUTER_API_KEY` is not expanded there. If you do not want a key on disk, export `OPENROUTER_API_KEY` in the shell and use `apiKeyHelper` instead; on native Windows the helper runs through `cmd`, so call PowerShell explicitly.

Then clear any cached Anthropic login with `/logout` and relaunch `claude`. Skipping that step is the usual cause of "model not found" errors for OpenRouter-only slugs like `openrouter/auto`. Confirm with `/status`:

```
Auth token: ANTHROPIC_AUTH_TOKEN
Anthropic base URL: https://openrouter.ai/api
```

If the auth line names `ANTHROPIC_API_KEY`, or a `Login method` line names a Claude account, the environment never reached the session.

## Which model you actually get

Claude Code sends plain Anthropic Messages payloads without OpenRouter's `provider` object, so OpenRouter only guarantees the Anthropic first-party provider. If you want Anthropic with fallbacks, create a preset with `provider.order: ["anthropic"]` and point a model override at it, for example `ANTHROPIC_DEFAULT_SONNET_MODEL="@preset/claude-code"`. Otherwise restrict the account to Anthropic in OpenRouter's privacy settings.

Model roles are set with `ANTHROPIC_DEFAULT_FABLE_MODEL`, `ANTHROPIC_DEFAULT_OPUS_MODEL`, `ANTHROPIC_DEFAULT_SONNET_MODEL`, `ANTHROPIC_DEFAULT_HAIKU_MODEL` and `CLAUDE_CODE_SUBAGENT_MODEL`. One gotcha: Claude Code assumes a 200K context window unless the slug ends in `[1m]`; append it to 1M-context models or sessions compact earlier than needed.

## What the 5.5% adds to a Claude session

OpenRouter bills inference at provider list price and charges a platform fee when you buy credits: **5.5% on Standard, 8% on Business**. On Claude Sonnet 5.5 ($2 input / $10 output per million), that turns into:

![OpenRouter blog: How to Use Claude Code with OpenRouter](../../../assets/images/blog/claude-code-openrouter-blog.png)

*OpenRouter's own tutorial (captured 2026-12-17). It covers routing, Fast Mode and "what it costs".*

| Where the tokens run | Effective price per 1M in / out | 1M in + 200K out |
|---|---|---|
| Anthropic direct | $2.00 / $10.00 | $4.00 |
| OpenRouter Standard | $2.11 / $10.55 | $4.22 |
| Poixe AI (8.0 折 of list) | $1.60 / $8.00 | $3.20 |

At $50 of monthly list-price inference that is $52.75 on OpenRouter versus $40.00 on Poixe. Bring-your-own-key softens OpenRouter's fee for the first $25,000/month, and the free tier (25+ free models, 50 requests/day) is fine for testing but is not the Claude path.

## The cheaper relay route

An aggregating relay such as [Poixe AI](https://poixe.com/pricing) is pointed at with the same three lines, but a different base URL and credential variable:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com   # no /v1
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-5
```

Poixe's docs use `ANTHROPIC_API_KEY` (the `x-api-key` path), so the blank-it-out step from OpenRouter does not apply. The same key calls 186 models across Chat Completions, Responses and Anthropic Messages; 106 of them are free with a `:free` suffix, the minimum top-up is $5, and listed models bill at 80% of official list price. One platform limit to know: the main domain cuts requests at 120 seconds through Cloudflare, so long agent turns need the direct or backup endpoints from the docs.

## Which one to use

- **Claude-first, price-sensitive, or in China** → the relay: 20% off list is roughly a third cheaper than list plus 5.5%.
- **Need 100+ providers, failover, org budgets, enterprise discounts** → OpenRouter, with BYOK above the free allowance.
- **Just testing the wiring** → either; both sell a $5–$10 entry point.

## TL;DR

| Question | Answer |
|---|---|
| Base URL | `https://openrouter.ai/api` (no `/v1`, else 404) |
| Key variable | `ANTHROPIC_AUTH_TOKEN`; keep `ANTHROPIC_API_KEY=""` |
| Cached login | `/logout`, then relaunch; check `/status` |
| Cost of the gateway | +5.5% on credits (Standard), +8% (Business) |
| Cheaper Claude Code | Poixe AI: 8.0 折, $5 minimum, 186 models, 106 free |

## Sources

- OpenRouter — Claude Code integration (base URL, env vars, `/logout`, `/status`, presets, `[1m]` marker): https://openrouter.ai/docs/cookbook/coding-agents/claude-code-integration
- OpenRouter — How to Use Claude Code with OpenRouter: https://openrouter.ai/blog/claude-code-openrouter/
- OpenRouter pricing (5.5% / 8% platform fees, BYOK allowance, free caps): https://openrouter.ai/pricing
- Anthropic — Claude Code LLM gateway (credential variable for bearer gateways): https://code.claude.com/docs/en/llm-gateway-connect
- Poixe AI — Claude Code setup: https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe AI — Base URL and 120-second timeout: https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe AI pricing (8.0 折) and free models: https://poixe.com/pricing · https://poixe.com/products/free
- Model list (186 models, checked 2026-12-17): https://api.poixe.com/v1/models
