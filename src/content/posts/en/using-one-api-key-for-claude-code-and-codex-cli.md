---
title: Using one API key for Claude Code and Codex CLI (2026 notes)
pubDatetime: 2026-12-16T09:00:00Z
modDatetime: 2026-12-16T09:00:00Z
description: Configure Claude Code and Codex CLI against one Anthropic Messages + OpenAI Responses gateway, and check the prices before you top up.
tags: [claude-code, codex, api-gateway]
draft: false
---

As of late 2026, Claude Code and Codex CLI speak different API protocols. Claude Code uses Anthropic Messages, while Codex uses OpenAI Responses. If you run both — or switch between them for different tasks — you end up maintaining two base URLs, two keys and two dashboards.

This note walks through pointing both agents at a single gateway and lists the details that matter during configuration.

## Claude Code: Anthropic Messages

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-5
```

Claude Code expects the base URL without `/v1`. Any Anthropic-format model listed on [the pricing page](https://poixe.com/pricing) works. For a cheap smoke test first, a `:free` model such as `claude-3-5-haiku-20241022:free` is enough to confirm the config.

## Codex CLI: OpenAI Responses

Edit `~/.codex/config.toml`:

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

Then export your key as `K_CODEX`. Here the base URL includes `/v1`, and `wire_api` must be `responses` — Codex will not connect to a Chat Completions-only gateway.

## What it costs

| Item | Detail |
|---|---|
| Platform rate | 80% of list price (e.g. GPT-6 Sol: $2.00 → $1.60 per 1M input tokens) |
| Live price table | [poixe.com/pricing](https://poixe.com/pricing) |
| Minimum top-up | $5 |
| Payment | Alipay, credit card, cryptocurrency |
| Free tier | ~100 models callable with a `:free` suffix (daily quota) |

## Things to watch

- The main endpoint sits behind Cloudflare with a 120-second request timeout. For very long streaming sessions, use the direct or backup endpoint documented at [docs.poixe.com](https://docs.poixe.com).
- Match the model name to the protocol: Codex needs a codex model (`gpt-5.2-codex`, `gpt-5.1-codex`, …), Claude Code needs an Anthropic-format model.
- If both agents share one token, set a spend limit on the token in the console so a runaway agent loop cannot drain the balance.

More setup notes: [docs.poixe.com](https://docs.poixe.com) · Platform: [poixe.com](https://poixe.com)

## Sources

- Claude Code setup with Poixe AI: https://docs.poixe.com/cn/use-cases/code/claude-code
- Codex CLI setup with Poixe AI: https://docs.poixe.com/cn/use-cases/code/codex
- Base URLs and request timeout: https://docs.poixe.com/cn/api-reference/introduction/base-url
- Pricing (platform rate and model list): https://poixe.com/pricing
- Free models and quotas: https://poixe.com/products/free
