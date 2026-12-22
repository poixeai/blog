---
title: "Claude Haiku 5.5 API pricing: $0.10/$0.50 per million, a 5x cliff over 100K tokens, and the 30% tokenizer surcharge (December 2026)"
pubDatetime: 2026-12-22T07:40:00Z
modDatetime: 2026-12-22T07:40:00Z
description: "Claude Haiku 5.5 (claude-haiku-5-5) costs $0.10 per million input and $0.50 per million output for prompts up to 100K tokens — 10x cheaper than Haiku 4.5 — then jumps to $0.50/$2.50 for any request over 100K, cache reads included. Full price table, the 30% tokenizer catch, 400 errors when migrating from 4.5, and Poixe AI's 8.0 折 price ($0.08/$0.40)."
tags: [claude, claude-haiku-5-5, api-pricing, anthropic, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/claude-haiku-5-5-api-pricing-cover.jpg"
---

![Anthropic's Claude Haiku 5.5 announcement card](../../../assets/images/blog/claude-haiku-5-5-api-pricing-cover.jpg)

*Anthropic's Claude Haiku 5.5 announcement card, from anthropic.com/claude-haiku-5-5.*

If you are searching for **Claude Haiku 5.5 API pricing**, the short answer: **$0.10 per million input tokens and $0.50 per million output tokens** — for prompts up to 100,000 tokens. Push a single request past 100K and the whole request is billed at **$0.50 / $2.50**, five times more. The model ID is `claude-haiku-5-5`, it shipped on **October 7, 2026**, and it does not retire before October 7, 2027.

That 100K cliff is the whole pricing story, and it is why a Haiku 5.5 bill can look 10x cheaper one day and 5x more expensive the next.

## Claude Haiku 5.5 price table (official, 2026-12-22)

All figures below come from the Claude Haiku 5.5 model page and the Claude Platform price list, read on 2026-12-22.

| Line item | Prompt ≤ 100K tokens | Prompt > 100K tokens |
|---|---|---|
| Input | **$0.10** | **$0.50** |
| Output (thinking tokens included) | **$0.50** | **$2.50** |
| 5-minute cache write | $0.125 | $0.625 |
| 1-hour cache write | $0.20 | $1.00 |
| Cache read | $0.01 | $0.05 |
| Batch API (50% off) | $0.05 / $0.25 | $0.25 / $1.25 |

For context, Claude Haiku 4.5 is $1 / $5, Sonnet 5.6 is $2 / $10 and Opus 5.6 is $4 / $20. On short prompts Haiku 5.5 is **10x cheaper than Haiku 4.5**; Anthropic's own framing is that it costs about **75% less to run** on average, because real workloads tend to drift over the 100K line.

## The 100K cliff, explained the way the docs do

Two details matter more than the table:

- **The threshold counts every input token in the request** — cache reads and cache writes included. It is evaluated per request, not per conversation. A request over the line pays the higher rates even when most of its prompt was a cache hit, and earlier requests keep the price they were billed at.
- **Crossing it makes the entire request 5x more expensive**, not just the overflow. A 101K-token prompt costs five times a 99K-token prompt, even though it is only 2% longer.

So "Haiku for long context" is a trap. The model has a 1M-token window, but its economical zone is the first 100K, which is roughly 75K English words — fine for classification, extraction, routing and summaries, tight for whole-repo agent sessions.

## The second surcharge: a tokenizer that counts ~30% more tokens

The model page notes that Haiku 5.5 uses the same newer tokenizer as Claude 4.7 and later models, so **the same text counts as approximately 30 percent more tokens than on Claude Haiku 4.5**.

That eats into the headline saving. Same prompt, same output length:

| | Tokens billed | Official cost (≤100K prompt) | Poixe at 8.0 折 |
|---|---|---|---|
| Haiku 4.5, 1M text tokens in / 200K out | 1.0M / 0.2M | $2.00 | $1.60 |
| Haiku 5.5, same text | ~1.3M / ~0.26M | **$0.26** | **$0.21** |

Still about 7.7x cheaper for identical text — just not 10x. Re-tokenize a real sample before you promise your team a 90% cut.

## What Poixe AI charges

Poixe AI bills listed models at the vendor's official USD price times **0.8** (the `level_config` `2000: 0.8` column), with top-ups from **$5**. As of **2026-12-22**, `claude-haiku-5-5` is in `GET https://api.poixe.com/v1/models` and in the price table with `input: 0.1, cache: 0.01, output: 0.5`:

| Model ID on Poixe | Official list (in / out) | Poixe at 8.0 折 | Cache read |
|---|---|---|---|
| `claude-haiku-5-5` | $0.10 / $0.50 | **$0.08 / $0.40** | $0.008 |
| `claude-haiku-4-5` | $1 / $5 | $0.80 / $4.00 | $0.08 |
| `claude-sonnet-5-6` | $2 / $10 | $1.60 / $8.00 | $0.16 |
| `claude-opus-5-6` | $4 / $20 | $3.20 / $16.00 | $0.16 |

One thing to verify on your own bill: the Poixe price table stores a **single** input/output pair for `claude-haiku-5-5` (the ≤100K rates) and does not carry a separate long-prompt row. The upstream vendor prices by prompt length, so whether a >100K-token request through the relay is billed at $0.08/$0.40 or at the higher tier is worth checking against a real invoice before you build a long-context pipeline on it.

![Claude Haiku 5.5 model page on Claude Platform docs showing the model ID, 1M context and $0.10/$0.50 starting price](../../../assets/images/blog/claude-haiku-5-5-api-pricing-2.png)

*Claude Haiku 5.5 model page on platform.claude.com, captured 2026-12-22: `claude-haiku-5-5`, 1M context, 128K max output, "From $0.10" input.*

## What you get at that price

Per Anthropic's launch benchmarks: GDPval-AA v2.1 **1620** vs 735 for Haiku 4.5 (GPT-6 Luna 1437, Sonnet 5.5 1840), OSWorld 2.1 computer use **72.4%** vs 15.7%, Humanity's Last Exam 45.9% without tools vs 10.2%, Terminal-Bench 4.0 39.2% vs 0.0%. Specs: 1M-token context, 128K max output (300K on the Batch API with the `output-300k-2026-03-24` beta header), adaptive thinking with the `effort` parameter and default effort `medium`, knowledge cutoff June 2026.

## Migrating from Haiku 4.5: the 400 errors

Anthropic's changelog is blunt: code written for Haiku 4.5 can break. On Haiku 5.5 these return **400**:

- manual extended thinking (`budget_tokens`) — thinking is adaptive now; steer it with `effort`
- the sampling parameters `temperature`, `top_p` and `top_k` — omit them
- assistant message prefill
- the `computer_20250124` tool — use `computer_toolset_20260801` on the Claude API and Google Cloud, or `computer_20251124` on Amazon Bedrock

Two more fine-print items: the minimum cacheable prompt is **512 tokens** (cached prompts usually need to be 4,096), and US-only inference via `inference_geo` adds a **1.1x multiplier** on all token categories — including the higher >100K rates. Thinking blocks only work in the account that produced them, or a linked account.

## Using Haiku 5.5 in Claude Code (and when not to)

Haiku 5.5 is available in Claude Code. On Poixe, the Anthropic-compatible base URL has **no `/v1`**:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=$POIXE_API_KEY
claude --model claude-haiku-5-5
```

Treat it as a subagent and utility model: summaries, compaction, classification, routing, quick edits. Long Claude Code sessions burn through 100K fast, and that flips the request price 5x — pair it with Sonnet 5.6 or Opus 5.6 for the main loop.

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"claude-haiku-5-5","messages":[{"role":"user","content":"Classify this ticket: card declined"}]}'
```

## Sources

- [Anthropic announcement: Introducing Claude Haiku 5.5](https://www.anthropic.com/claude-haiku-5-5)
- [Claude Haiku 5.5 changelog (pricing, breaking changes)](https://claude.com/changelog/claude-haiku-5-5)
- [Claude Haiku 5.5 model page: model ID, specs, pricing tiers, tokenizer note](https://platform.claude.com/docs/en/models/haiku-5-5/overview)
- [Claude Platform pricing: model pricing, long-context pricing, batch and caching](https://platform.claude.com/docs/en/about-claude/pricing)
- [Poixe AI model list](https://api.poixe.com/v1/models) and `https://backend.poixe.com/api/tool/price_v2` (both queried 2026-12-22), [Poixe pricing](https://poixe.com/pricing)
