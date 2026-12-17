---
title: "Claude Code vs Codex CLI cost in 2026: same token price, different free quotas"
pubDatetime: 2026-12-17T05:40:00Z
modDatetime: 2026-12-17T05:40:00Z
description: "Claude Code and Codex CLI can share one Poixe AI key. At 8.0 折 the equivalent tiers cost the same per token — the real differences are the CLI2API free quota and how many tokens each agent burns."
tags: [claude-code, codex, pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-vs-codex-cli-cost-cover.png"
---

![Anthropic Claude pricing page showing Sonnet 5.5 and Haiku 5.5 rows](../../../assets/images/blog/claude-code-vs-codex-cli-cost-cover.png)

*Anthropic's pricing page, checked 2026-12-17: Claude Sonnet 5.5 at $2 / $10 per 1M tokens, Claude Haiku 5.5 at $0.10 / $0.50 for prompts up to 100,000 tokens. Source: platform.claude.com.*

"Which is cheaper, Claude Code or Codex CLI?" is usually answered from vibes. Once both agents run on the same gateway key — one prepaid balance at Poixe AI — you can put them on one bill and compare numbers. Here is the arithmetic as of **December 17, 2026**, from the vendors' own price pages and Poixe AI's billing rule.

## The per-token price is a tie

Poixe AI bills every model as **official USD list price × 0.8** (8.0 折). Anthropic and OpenAI list their equivalent tiers at the same numbers, so the discount lands on the same figures:

| Tier | Claude Code model | Poixe in / out per 1M | Codex CLI model | Poixe in / out per 1M |
|---|---|---|---|---|
| Frontier | `claude-fable-5-2` | $6.40 / $32.00 | `gpt-6.3-astra` | $6.40 / $32.00 |
| Mid | `claude-sonnet-5-5` | $1.60 / $8.00 | `gpt-6.2-sol` | $1.60 / $8.00 |
| Budget | `claude-haiku-5-5` (≤100k prompt) | $0.08 / $0.40 | `gpt-6-luna` | $0.08 / $0.40 |

Caching ties at the mid tier too: Claude Sonnet 5.5 charges $0.10 per 1M cache hits, gpt-6.2-sol charges $0.10 per 1M cached input tokens — $0.08 on both sides after the discount. The differences that remain are on specific rows, not on the families:

- `gpt-6.1-terra` sits between tiers at $1.00 / $5.00 official → $0.80 / $4.00.
- `gpt-6-sol` is $2.00 / $10.00 like gpt-6.2-sol, but its cached input is $0.20 instead of $0.10.
- Codex CLI ships its own model IDs — `gpt-5.2-codex` is the default in a fresh `config.toml`, with `gpt-5.1-codex`, `gpt-5.1-codex-mini` and `gpt-5.1-codex-max` alongside it. Those rows have their own prices on the pricing page; check them before assuming the $2 / $10 mid tier applies.

![OpenAI API pricing page with gpt-6.3-astra, gpt-6.2-sol, gpt-6.1-terra and gpt-6-luna rows](../../../assets/images/blog/claude-code-vs-codex-cli-cost-2.png)

*OpenAI's API pricing page, checked 2026-12-17: gpt-6.3-astra $8.00 / $40.00, gpt-6.2-sol $2.00 / $10.00, gpt-6.1-terra $1.00 / $5.00, gpt-6-luna $0.10 / $0.50. Source: developers.openai.com.*

## Where the two free buckets differ

Before any money changes hands, both agents get a daily free resource on the CLI2API buckets. They are not the same size:

| Free CLI resource | Requests/min | Requests/day | Token limits |
|---|---|---|---|
| Claude Code (Anthropic Messages) | 10 | 200 | 100k tpm / 2M tpd |
| Codex CLI (OpenAI Responses) | 20 | 1,000 | 200k tpm / 10M tpd |

The Codex bucket is five times larger on daily requests and on tokens. As of the December 16 free-page snapshot, the Claude Code bucket serves `claude-sonnet-4-6` and `claude-haiku-4-5-20251001`; the Codex bucket serves `gpt-5.4` and `gpt-5.4-mini`. Ten tasks a day fits inside 200 requests; the 1,000-request ceiling only starts to matter for scripted loops and batch refactors.

## What one coding task actually costs

Take a mid-size task: **200k input tokens with an 80% cache hit rate, and 10k output tokens**. That is 50k fresh input, 150k cached input, 10k output. On either mid-tier model:

| Line | Calculation | Cost |
|---|---|---|
| Fresh input | 0.05M × $1.60 | $0.080 |
| Cached input | 0.15M × $0.08 | $0.012 |
| Output | 0.01M × $8.00 | $0.080 |
| **Total per task** | | **$0.172** |

At the vendors' list price the same task is $0.215. Scale it to 300 tasks a month (15M fresh input, 45M cached input, 3M output):

| Setup | Monthly bill | Notes |
|---|---|---|
| `claude-sonnet-5-5` | $51.60 | mid tier, 80% cache hit |
| `gpt-6.2-sol` | $51.60 | identical math |
| `claude-haiku-5-5` | $2.76 | same tokens, budget tier |
| `gpt-6-luna` | $2.76 | identical math |
| `claude-sonnet-5-5`, no caching | $120.00 | client re-sends full context every turn |
| `claude-fable-5-2` / `gpt-6.3-astra` | $199.20 | frontier tier |

Two conclusions fall out of the table: the **model tier** moves the bill roughly 18x between budget and frontier, while the **agent** moves it zero at equal tiers.

## Where the bill actually diverges

- **Cache hit rate.** A coding agent re-sends its system prompt and repo context every turn. At an 80% hit rate the workload above costs $51.60 a month; with caching disabled it costs $120. Whether the relay routes repeats to the same upstream matters more than which vendor's logo is on the model. See [prompt caching and affinity routing](https://poixeai.github.io/blog/posts/en/prompt-caching-affinity-routing-explained/).
- **Reasoning effort.** Codex's `model_reasoning_effort = "high"` buys depth with output tokens, billed at $8.00/M on the mid tier. Medium effort on routine edits is usually the cheaper default.
- **Default model.** Codex CLI opens with `gpt-5.2-codex`, not `gpt-6.2-sol`. If you never switch, your bill is on the codex-model row, not the mid-tier row above.

## Running both on one key

Claude Code takes the bare host (no `/v1`):

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-5
```

Codex CLI takes the `/v1` suffix and the Responses protocol in `~/.codex/config.toml`:

```toml
model_provider = "codex"
model = "gpt-6.2-sol"
model_reasoning_effort = "medium"

[model_providers.codex]
name = "codex"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

Both draw from the same prepaid balance, which carries the 8.0 折 rate and starts at a $5 top-up. The catalog returned 186 models on December 17, 2026, about 106 of them free inside daily quotas.

## TL;DR

- Claude Code (`claude-sonnet-5-5`) and Codex CLI (`gpt-6.2-sol`) cost the same at Poixe AI's 8.0 折: **$1.60 input / $8.00 output per 1M tokens**, $0.08 cache hits.
- Budget tiers tie too: `claude-haiku-5-5` and `gpt-6-luna` are both $0.08 / $0.40.
- Free quota does not tie: **200 requests/day for Claude Code vs 1,000/day for Codex CLI**, 2M vs 10M tokens/day.
- A 200k-input / 10k-output task at 80% cache hit costs about **$0.17**; 300 tasks a month is **$51.60** on either mid-tier model.

## Sources

- Anthropic pricing (checked 2026-12-17): https://platform.claude.com/docs/en/about-claude/pricing
- OpenAI API pricing (checked 2026-12-17): https://developers.openai.com/api/docs/pricing
- Poixe AI pricing page: https://poixe.com/pricing
- Poixe AI free models and CLI2API quotas (snapshot 2026-12-16): https://poixe.com/products/free
- Poixe AI billing rule (official price × platform discount): https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe AI model list (`/v1/models`, 186 models): https://api.poixe.com/v1/models
