---
title: "Claude Code Without a Subscription: API-Key Route, Free Quotas and Real Cost (2026)"
pubDatetime: 2026-12-16T17:05:00Z
modDatetime: 2026-12-16T17:05:00Z
description: "How to run Claude Code without a claude.ai subscription: point ANTHROPIC_BASE_URL at an Anthropic-compatible relay, use the free CLI2API quota, and calculate real per-token cost."
tags: [claude-code, api-gateway, pricing, free-models]
draft: false
ogImage: "../../../assets/images/blog/claude-code-without-subscription-cover.png"
---

![Poixe AI free models page showing CLI2API free resources for Claude Code and Codex](../../../assets/images/blog/claude-code-without-subscription-cover.png)

*Screenshot: Poixe AI free models page, captured 2026-12-16. Claude Code gets its own CLI2API quota.*

Claude Code requires a paid plan if you sign in with a claude.ai account — the free plan does not include it, and Pro, Max and Ultra cost **$20, $100 and $200 per month** respectively (Pro is $17/month if billed annually). But Claude Code is also a standard API client: set `ANTHROPIC_API_KEY` and `ANTHROPIC_BASE_URL`, and it will talk to any endpoint that speaks the Anthropic Messages protocol. That is the "no subscription" route, and it is billed per token.

Here is what that route looks like in practice, what is free, and what a heavy day actually costs.

## How Claude Code runs without a subscription

Poixe AI exposes an Anthropic-compatible endpoint at `https://api.poixe.com`. The setup is three environment variables — the base URL has **no `/v1`** suffix for Anthropic-protocol clients:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-5
claude
```

No browser login is involved. Claude Code sees `ANTHROPIC_API_KEY`, asks once whether to use it, and starts the session. Everything else — the terminal UI, file editing, slash commands, `/resume` — behaves the same, because only the backend endpoint changed.

Pick the model deliberately. On this relay the Claude family is listed under hyphenated IDs such as `claude-sonnet-5-5`, `claude-sonnet-5` and `claude-sonnet-4-6`; the full list is the live `/v1/models` endpoint (186 models at the time of writing).

## The free quota before you spend anything

Poixe AI runs a separate free resource for coding agents called **CLI2API**. Its Claude Code bucket speaks Anthropic Messages, and the quota is the same for Level 0 and paid accounts:

| Limit | Claude Code (CLI2API) |
|---|---|
| Requests per minute | 10 rpm |
| Requests per day | 200 rpd |
| Tokens per minute | 100,000 tpm |
| Tokens per day | 2,000,000 tpd |

That is enough for smoke tests, small refactors and evaluating model quality on a real repo before adding credit. For comparison, the Codex bucket gets 20 rpm / 1,000 rpd / 10M tpd.

Two caveats. First, the platform says free resources are for testing and integration verification, not a guaranteed production service, and quotas can change. Second, the `:free` suffix used for the 106 free chat models only works over OpenAI Chat Completions — it is not a Claude Code path. For Claude Code, the CLI2API bucket is the free option.

## What it actually costs

Every listed model is billed at **8.0 折 — 80% of the official list price**, applied after the official token price is calculated. For the Claude models on the December 2026 price list (USD per 1M tokens):

| Model | Official in / out | Poixe AI in / out |
|---|---|---|
| claude-sonnet-5-5 | $2.00 / $10.00 | $1.60 / $8.00 |
| claude-sonnet-5 | $3.00 / $15.00 | $2.40 / $12.00 |
| claude-sonnet-4-6 | $3.00 / $15.00 | $2.40 / $12.00 |

Claude Code is token-hungry in the background: it resends conversation history and system prompts on every turn, so a single "hi" can carry tens of thousands of tokens. Poixe's own onboarding note warns about exactly this. Using `claude-sonnet-5-5` rates, three rough scenarios:

| Workload | Input tokens | Output tokens | Cost on Poixe AI |
|---|---|---|---|
| Light day (a few questions) | 1M | 100k | $2.40 |
| Medium day (edits across a small repo) | 3M | 300k | $7.20 |
| Heavy day (long agent sessions) | 10M | 1M | $24.00 |

Prompt caching changes these numbers materially. Poixe routes requests so cache hits stay sticky, and the Anthropic response still reports `cache_read_input_tokens` and `cache_creation_input_tokens`, so cached input is billed differently from fresh input. Check the actual `usage` block in your logs rather than trusting the table.

## Subscription vs API-key route

| | claude.ai subscription | API key through Poixe AI |
|---|---|---|
| Entry cost | Pro $20/mo, Max $100/mo, Ultra $200/mo | $5 minimum top-up |
| Billing unit | Rolling 5-hour + weekly usage limits shared across Claude apps | Per token, 8.0 折 on list |
| Models | Claude models | Claude + 186 models on one key |
| Limits | Soft usage thresholds | Rate limits by account level; no built-in spending cap |
| Payment | Credit card | Credit card, Alipay, crypto via Stripe |

The subscription wins if you want a flat bill and predictable usage ceilings. The API route wins if you want to pay only for what you use, switch models per task (Claude for planning, a cheap model for bulk edits), or share one key with Codex CLI and other tools. Because there is no spending cap by default, watch usage in the console and check the logs.

## Setup checklist and common errors

1. **`Invalid API Key · Please run /login`** — Claude Code did not see the environment variables. Confirm `ANTHROPIC_API_KEY` and `ANTHROPIC_BASE_URL` are exported in the current shell, and restart the terminal after editing `~/.bashrc`.
2. **400 `context_management: Extra inputs are not permitted`** — a version mismatch between new Claude Code builds (2.1.22/2.1.23) and gateway schemas. Upgrade to 2.1.27+ or set `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1`.
3. **A 120-second wall on long requests** — the main endpoint sits behind Cloudflare with a 120s timeout and may return an HTML page instead of JSON. Use streaming for long sessions, or the direct/backup endpoints in the docs.
4. **Wrong model name** — match the model to the protocol: Claude Code needs an Anthropic-format model such as `claude-sonnet-5-5`.

## TL;DR

| If you want… | Do this |
|---|---|
| Try Claude Code with zero spend | CLI2API Claude Code bucket (200 req/day, 2M tokens/day) |
| Pay per token, no monthly fee | `ANTHROPIC_BASE_URL=https://api.poixe.com` + key, $5 top-up |
| Flat monthly bill | Pro $20 / Max $100 / Ultra $200 subscription |

## Sources

- Claude plans and pricing (Pro $20/$17 annual, Max $100, Ultra $200; Claude Code on paid plans only): https://claude.com/pricing
- Claude Code setup and authentication: https://code.claude.com/docs/en/setup
- Poixe AI Claude Code setup: https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe AI free models and CLI2API quotas: https://poixe.com/products/free
- Poixe AI pricing and discount logic (8.0 折): https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe AI pricing page (snapshot 2026-12-16): https://poixe.com/pricing
- Poixe AI model naming and `:free` rules: https://docs.poixe.com/cn/api-reference/introduction/model-naming
- Poixe AI base URLs and 120s timeout: https://docs.poixe.com/cn/api-reference/introduction/base-url
