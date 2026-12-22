---
title: "Claude Opus 5.6 API on Poixe AI: model ID, 20% off price, and a curl call (December 2026)"
pubDatetime: 2026-12-22T12:20:00Z
modDatetime: 2026-12-22T12:20:00Z
description: "Claude Opus 5.6 (claude-opus-5-6) and Claude Sonnet 5.6 (claude-sonnet-5-6) are now on Poixe AI: $3.20/$16 and $1.60/$8 per million input/output tokens at the 20% platform discount. Model IDs, Anthropic Messages and OpenAI-compatible curl calls, Claude Code env setup, and five 5.5-to-5.6 migration traps."
tags: [claude-opus-5-6, claude-sonnet-5-6, poixe, api-gateway, claude-code]
draft: false
ogImage: "../../../assets/images/blog/claude-opus-5-6-poixe-api-cover.jpg"
---

![Claude Opus 5.6 and Claude Sonnet 5.6 launch key art](../../../assets/images/blog/claude-opus-5-6-poixe-api-cover.jpg)

*Anthropic's launch graphic for Claude Opus 5.6 and Claude Sonnet 5.6, released on 21 December 2026.*

**Both Claude 5.6 models are now listed on Poixe AI.** Anthropic launched `claude-opus-5-6` and `claude-sonnet-5-6` on 21 December 2026; when I pulled [Poixe's model list](https://api.poixe.com/v1/models) on 22 December, the endpoint returned 188 unique IDs and both 5.6 IDs were in it, less than 24 hours after launch. This is the copy-paste half of the launch: the exact IDs, what the platform's 20% discount turns them into, and the requests that work.

## Model IDs and price

| Model | Poixe model ID | Anthropic list price (in / out / cache read) | Poixe at 20% off (in / out / cache read) |
|---|---|---|---|
| Claude Opus 5.6 | `claude-opus-5-6` | $4.00 / $20.00 / $0.20 | **$3.20 / $16.00 / $0.16** |
| Claude Sonnet 5.6 | `claude-sonnet-5-6` | $2.00 / $10.00 / $0.10 | **$1.60 / $8.00 / $0.08** |

Per million tokens, USD. Poixe's price endpoint lists the Anthropic list price for each model with a `0.8` multiplier, which is where the discounted column comes from. Both models have a 1M-token context window, 128K max output, adaptive thinking that is always on, and five effort levels (`low`, `medium`, `high`, `xhigh`, `max`). Opus 5.6 defaults to `medium` effort, Sonnet 5.6 too.

![Claude Platform Models overview showing claude-opus-5-6 and claude-sonnet-5-6 with pricing](../../../assets/images/blog/claude-opus-5-6-poixe-api-2.png)

*Claude Platform's Models overview, checked 22 December 2026. The two 5.6 IDs sit at $4/$20 and $2/$10 on Anthropic's own API.*

## Calling Claude Opus 5.6 on Poixe

Native Anthropic Messages clients use the main endpoint at `https://api.poixe.com/v1/messages` with an `X-Api-Key` header:

```bash
curl https://api.poixe.com/v1/messages \
  -H "Content-Type: application/json" \
  -H "anthropic-version: 2023-06-01" \
  -H "X-Api-Key: $POIXE_API_KEY" \
  -d '{
    "model": "claude-opus-5-6",
    "max_tokens": 1024,
    "messages": [{"role": "user", "content": "Summarise this stack trace in one line."}]
  }'
```

OpenAI SDKs and anything that speaks Chat Completions can stay on the `/v1` base:

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "claude-sonnet-5-6",
    "messages": [{"role": "user", "content": "What broke between Sonnet 5.5 and 5.6?"}]
  }'
```

Poixe's docs are explicit that it does not translate between protocols: a Chat Completions request goes to the vendor's own Chat Completions-compatible implementation, so structured-output and thinking parameters follow that protocol's shape, not Anthropic's.

## Claude Code setup

Claude Code talks Anthropic Messages, so the base URL has **no `/v1`**:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-6
```

Inside a session, `/model` switches between `claude-sonnet-5-6` and `claude-opus-5-6` without restarting. Two operational notes: the main endpoint has a hard 120-second timeout from Cloudflare, so long agent turns are better pointed at one of the bare-metal secondary endpoints in the [Poixe docs](https://docs.poixe.com/cn/api-reference/introduction/base-url); and a $5 top-up is the minimum on the platform.

## Five traps when moving 5.5 code to 5.6

- **You cannot turn thinking off.** Adaptive thinking is always on for Opus 5.6 and Sonnet 5.6, and requests that disable it return an error. Scripts that set `thinking` to off must be updated: lower the effort level and raise `max_tokens` instead.
- **Sonnet 5.6 bills more tokens for the same work.** Anthropic says that at default settings in Claude Code, Sonnet 5.6 costs about 10% more than Sonnet 5.5 despite the identical per-token price, because it pulls more context in to check its work. For cost-sensitive loops, drop the effort level.
- **Opus 5.6 blocks part of pretraining research.** Requests touching pretraining data, tokenizers, architecture or optimizers are routed to an earlier model — Anthropic expects this to hit under 0.1% of sessions, but agent benchmarks that touch ML code may see silent model substitution.
- **Opus 5.6 carries a 30-day data-retention requirement** on Anthropic's own API: organisations set up for zero data retention have to change a setting first or get a 400. Sonnet 5.6 does not.
- **Fast mode is not in this list.** The $8/$40 fast tier (Google Cloud-hosted, up to 2.5x speed) has no separate model ID in Poixe's model list; the only Claude 5.6 IDs exposed are `claude-opus-5-6` and `claude-sonnet-5-6`.

## Why route it through a relay at all

The reason is arithmetic, not novelty: 20% off list on identical model IDs, because Poixe charges official list price and then applies its platform discount rather than re-quoting a multiplier. Opus 5.6 through the platform is $3.20 input / $16 output — below Anthropic's own $4/$20 — and the same key reaches 188 models, includes $5 minimum top-up and accepts the three main protocols. If you are only ever going to call Claude, the saving is 20% and the extra hop; if you already run Claude Code next to Codex CLI or a coding model, it is one key instead of three.

## Sources

- Anthropic, Claude Opus 5.6 and Sonnet 5.6 announcement (21 December 2026): https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6
- Claude Platform docs, Models overview (pricing and model IDs): https://platform.claude.com/docs/en/about-claude/models/overview
- Poixe AI model list, checked 22 December 2026 (188 IDs, `claude-opus-5-6` and `claude-sonnet-5-6` present): https://api.poixe.com/v1/models
- Poixe AI pricing: https://poixe.com/pricing
- Poixe docs, billing and platform discount: https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe docs, Anthropic Messages protocol: https://docs.poixe.com/cn/api-reference/text-api/anthropic-messages/overview
- Poixe docs, Claude Code setup: https://docs.poixe.com/cn/use-cases/code/claude-code
- StockAnalysis, "Anthropic keeps prices flat on new Claude Opus 5.6 and Sonnet 5.6" (21 December 2026): https://stockanalysis.com/news/anthropic-launches-claude-opus-sonnet-5-6/
