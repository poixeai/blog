---
title: "Claude Code API key free: what $0 actually gets you (December 2026)"
pubDatetime: 2026-12-18T12:00:00Z
modDatetime: 2026-12-18T12:00:00Z
description: "A free Claude Code API key exists: 200 requests a day on claude-sonnet-4-6 and claude-haiku-4-5 through Poixe's CLI2API bucket. The setup, the caps and the three gotchas, checked 2026-12-18."
tags: [claude-code, free-models, api-key, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-api-key-free-cover.png"
---

![Poixe docs Claude Code page](../../../assets/images/blog/claude-code-api-key-free-cover.png)

*Poixe's Claude Code page: one API token that speaks the Anthropic Messages protocol is all the setup needs. Source: docs.poixe.com/en/use-cases/code/claude-code, captured 2026-12-18.*

Claude Code itself isn't free — Anthropic's own plans start at Pro ($20/month, $17/month billed annually), and the free claude.ai plan doesn't include the coding agent. But the API key behind it doesn't have to cost anything. Poixe AI runs a free "CLI2API" bucket specifically for coding agents: **200 requests a day on `claude-sonnet-4-6` and `claude-haiku-4-5-20251001`**, no top-up required.

Here is what that free key actually covers, how to wire it up in four steps, and where it runs out. Figures below were pulled on December 18, 2026 from the free-tier data behind poixe.com/products/free and from the live model list.

## What "free" actually covers

There are two different free tiers on the platform: the CLI2API resources for coding agents, and the chat buckets where models take a `:free` suffix. They have separate quotas.

| Free resource | Limits | Models / protocol |
|---|---|---|
| CLI2API — Claude Code | 10 req/min, **200 req/day**, 100k tokens/min, 2M tokens/day | `claude-sonnet-4-6`, `claude-haiku-4-5-20251001` · Anthropic Messages |
| CLI2API — Codex | 20 req/min, **1,000 req/day**, 200k tokens/min, 10M tokens/day | `gpt-5.4`, `gpt-5.4-mini` · OpenAI Responses |
| Free chat, big-cup | 2 req/min, 5 req/day (20 after any top-up); 4k in / 2k out per request | Chat Completions |
| Free chat, small-cup | 20 req/min, 50 req/day (1,000 after top-up); 4k in / 4k out | Chat Completions |

Two details matter. First, the CLI2API resources list **identical limits on free and paid accounts** — they are free quota, not a trial that switches off once a card is on file. Second, Poixe's statistics endpoint counted **185 models total and 106 of them free** on 2026-12-18, but the coding-agent free list is deliberately short: only those two Claude models and two GPT models.

## Setup: a free Claude Code API key in four steps

1. **Create a token.** Register at poixe.com, open poixe.com/token and click "Create New Token". Give it a name, an expiry and optionally a quota lower than a dollar. Copy the value — the platform won't show it in full later.
2. **Install Claude Code** with Anthropic's native installer (the recommended route; npm is deprecated for new installs):

```bash
curl -fsSL https://claude.ai/install.sh | bash
```

3. **Point the environment at Poixe.** Anthropic clients take the base URL without `/v1`:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-4-6
```

![Claude Code env vars for a free API key](../../../assets/images/blog/claude-code-api-key-free-2.png)

*The environment block from Poixe's Claude Code page. Swap the model for one on the free list. Source: docs.poixe.com/en/use-cases/code/claude-code, captured 2026-12-18.*

4. **Run `claude` and check `/status`.** You should see the Poixe base URL, an "API key" line, and no claude.ai login. If `Login method` says your Claude account, the export didn't reach the process.

## What 200 requests a day means in practice

Claude Code is an agent: one "request" is one turn, not one chat message. A turn that reads two files, edits one and runs a test is three or more requests, and each request can carry thousands of prompt tokens. So the free bucket is realistic for:

- evaluating Claude Code on a small repository before subscribing;
- explaining code, small refactors, commit messages and one-file edits;
- a side project where you touch a handful of files a day.

It gets tight for long autonomous loops: 200 requests can vanish in an afternoon of multi-file refactors, and even before the request cap you hit **100k tokens per minute** and **2M tokens per day**. The Codex bucket is five times roomier at 1,000 requests/day and 10M tokens/day — a practical split is Claude Code for edits, Codex CLI when you need volume.

## Free Claude Code API key not working? Three gotchas

- **Base URL with `/v1`.** Claude Code speaks the Anthropic Messages protocol; the endpoint is `https://api.poixe.com`, with no `/v1`. OpenAI-compatible clients (Codex, Cline, SDKs) do add `/v1`.
- **The wrong credential variable.** Poixe's docs use `ANTHROPIC_API_KEY` (sent as `X-Api-Key`). If the first request comes back `401`, try `ANTHROPIC_AUTH_TOKEN` (sent as `Authorization: Bearer`) — that is Anthropic's own tie-breaker rule. `/status` shows which one Claude Code read.
- **A paid model name.** The free bucket only covers the four models listed above. Typing `claude-opus-5-5` on a zero-balance account won't fall back to free — set `ANTHROPIC_MODEL` explicitly and remember that a settings-file `env` block overrides a shell export.

## When $0 stops being the answer

Free quota is meant for testing and integration, as the platform's own free page says. Two limits push you to a top-up:

- **120-second timeout.** The main endpoint sits behind a Cloudflare CDN with a hard 120-second cut-off. Long agent runs should use a secondary endpoint (`api-eu-central-1-dc8.poixe.com` or `api-eu-central-1-dc15.poixe.com`, bare-metal with roughly 600 seconds).
- **Context and concurrency.** A paid balance unlocks all 185 models at **8.0 折 (20% off official list prices)**, with a $5 minimum top-up — the same token and the same endpoints, just no 4k-input chat caps and no daily shut-off. If you would rather fix the cost monthly, Claude Code Pro is $20/month; the break-even is roughly the point where your paid usage would cost more than $20 a month.

## TL;DR

- Free Claude Code API key = Poixe CLI2API bucket: **200 req/day, 10 rpm, 100k tpm, 2M tpd** on `claude-sonnet-4-6` / `claude-haiku-4-5-20251001`.
- Same limits on free and paid accounts; Codex bucket gets 1,000 req/day on `gpt-5.4` / `gpt-5.4-mini`.
- Base URL `https://api.poixe.com` without `/v1`; `ANTHROPIC_API_KEY`, then `ANTHROPIC_AUTH_TOKEN` if you get a 401.
- Paid models cost official list price × 0.8 with $5 minimum top-up; 185 models, 106 free (2026-12-18).

## Sources

- Poixe AI free-tier quotas for chat and CLI2API (query endpoint behind poixe.com/products/free, checked 2026-12-18): https://backend.poixe.com/api/tool/cli2api_free_model_summaries and https://backend.poixe.com/api/tool/free_model_summaries
- Poixe AI model statistics (106 free / 185 total, 2026-12-18): https://backend.poixe.com/api/tool/model_statistics
- Poixe AI free models page: https://poixe.com/products/free
- Poixe AI docs, Claude Code setup (base URL without `/v1`, env vars, native installer): https://docs.poixe.com/en/use-cases/code/claude-code
- Poixe AI docs, create a token: https://docs.poixe.com/en/docs/dashboard/create-tokens
- Poixe AI docs, base URLs and the 120-second timeout: https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe AI pricing (official list price and 8.0 折): https://poixe.com/pricing
- Poixe AI model list: https://api.poixe.com/v1/models
- Claude Code docs, authentication precedence (`ANTHROPIC_API_KEY` vs `ANTHROPIC_AUTH_TOKEN`): https://code.claude.com/docs/en/authentication
- Claude plans and pricing: https://claude.com/pricing
