---
title: "Claude Fable 5.2 API pricing: $8/$40 per million, 2.5% cache reads, and $6.40/$32 at Poixe AI (December 2026)"
pubDatetime: 2026-12-22T08:25:00Z
modDatetime: 2026-12-22T08:25:00Z
description: "Claude Fable 5.2 is Anthropic's most expensive standard model: $8 per million input tokens, $40 per million output, a 1M-token context and 128K output, with cache reads at 2.5% of input ($0.20) instead of 5%. Fast mode is $16/$80, Batch is $4/$20, and Poixe AI lists it at 8.0 折 — $6.40/$32. Five-model price table, when it beats Opus 5.6, four breaking changes and the 30-day retention rule."
tags: [claude, claude-fable-5-2, api-pricing, anthropic, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/claude-fable-5-2-api-pricing-cover.jpg"
---

![Anthropic's Claude Fable 5.2 and Mythos 5.2 launch card](../../../assets/images/blog/claude-fable-5-2-api-pricing-cover.jpg)

*Anthropic's launch card for Claude Fable 5.2 and Claude Mythos 5.2, released 9 November 2026.*

If you are looking up **Claude Fable 5.2 API pricing**, the short answer: **$8 per million input tokens and $40 per million output tokens**, a 1M-token context window, 128K max output, and the model ID `claude-fable-5-2`. That is double Claude Opus 5.6 and 20% cheaper than Claude Fable 5.1 ($10/$50). Cache reads are billed at **2.5%** of the input price — $0.20 per million — not the 5% that Opus 5.6 and Sonnet 5.6 pay.

Anthropic's own docs are blunt about who should buy it: *"For most workloads, start with the latest Claude Opus model, and move to Claude Fable 5.2 when your evals on a Claude Opus model at higher effort still don't meet your requirements."* This page is the bill for the workloads that pass that test.

## Claude Fable 5.2 price table (official, 2026-12-22)

All figures come from the Claude Fable 5.2 model page and Anthropic's pricing docs, read on 2026-12-22.

| Line item | Price per 1M tokens |
|---|---|
| Input | **$8.00** |
| Output | **$40.00** |
| 5-minute cache write | $10.00 |
| 1-hour cache write | $16.00 |
| Cache read | **$0.20** (2.5% of input) |
| Batch API (50% off) | $4.00 / $20.00 |
| Fast mode | $16.00 / $80.00 |

Released **9 November 2026**, retiring no sooner than **9 November 2027**. Knowledge cutoff is June 2026, thinking is adaptive and always on, and the default effort level is `high` (five levels: `low`, `medium`, `high`, `xhigh`, `max`).

## Where Fable 5.2 sits in the Claude lineup

![Claude Platform Docs page comparing Claude Fable 5.2 with Opus 5.6, Sonnet 5.6 and Haiku 5.5](../../../assets/images/blog/claude-fable-5-2-api-pricing-2.png)

*Claude Platform Docs, captured 2026-12-22: Fable 5.2 at $8/$40 against Opus 5.6, Sonnet 5.6 and Haiku 5.5.*

| Model | Model ID | List price (in / out) | Cache read | Default effort | Poixe at 8.0 折 |
|---|---|---|---|---|---|
| Claude Fable 5.2 | `claude-fable-5-2` | $8 / $40 | $0.20 | `high` | **$6.40 / $32.00** |
| Claude Fable 5.1 | `claude-fable-5-1` | $10 / $50 | $0.25 | — | $8.00 / $40.00 |
| Claude Opus 5.6 | `claude-opus-5-6` | $4 / $20 | $0.20 | `medium` | $3.20 / $16.00 |
| Claude Sonnet 5.6 | `claude-sonnet-5-6` | $2 / $10 | $0.10 | `medium` | $1.60 / $8.00 |
| Claude Haiku 5.5 | `claude-haiku-5-5` | from $0.10 / $0.50 | $0.01 | `medium` | $0.08 / $0.40 |

So Fable 5.2 costs exactly **2x Opus 5.6** on both input and output, and 4x Sonnet 5.6. Claude Mythos 5.2 has the same specs and pricing, but Anthropic sells it only to organizations verified through programs such as the Cyber Verification Program.

## What Poixe AI charges for it (queried 2026-12-22)

Poixe bills each model at the vendor's official USD rate times **0.8** (`level_config 2000: 0.8`), tops up from **$5**, and accepts the OpenAI Chat Completions, OpenAI Responses, Anthropic Messages and Gemini Content protocols.

- `GET https://api.poixe.com/v1/models` returned **188 model IDs** on 2026-12-22 16:00 CST, including `claude-fable-5`, `claude-fable-5-1` and `claude-fable-5-2`.
- In `price_v2`, the `claude/default/claude-fable-5-2` row is input 8, cache 0.2, output 40 — **$6.40 / $32.00** with cache reads at **$0.16** per million.
- The same check found `claude-opus-5-6` and `claude-sonnet-5-6` now listed too, at **$3.20/$16.00** and **$1.60/$8.00**. Mythos 5.2 is still absent (Anthropic gates it).
- Batch and fast-mode rates are not exposed through the relay; treat the price list as input, cache and output only.

Worked examples at list price → Poixe: a 200K-input, 20K-output call is **$2.40 → $1.92**; a full 1M-in, 1M-out job is **$48 → $38.40**; reading 100K cached tokens is **$0.02 → $0.016**.

## When 2x Opus 5.6 is worth paying

- **Benchmarks.** On the independent BenchLeader Index (data as of 21 December 2026), Claude Fable 5.2 ranks **#1 of 380 models at 86.3**, ahead of GPT-6.3 Astra (82.9) and Gemini 4 Neon (82.3); Claude Opus 5.5 sits at 78.6. Its best category is agents and tools (100), its weakest is long context (66). BenchLeader lists it at 110 tokens/s and a 72-second first answer at `xhigh` effort.
- **Cost per task, not per token.** At a 3:1 input-to-output blend the list price works out to $16 per million tokens, or **$12.80 on Poixe**. If Fable 5.2 one-shots a long agent task that Opus 5.6 retries twice, the 2x rate is the cheaper bill.
- **Long-horizon agent work** — multi-hour sessions, multistep research carried through to a finished document — is the use case Anthropic names.

## Four breaking changes from Fable 5.1

1. **Editing earlier turns returns 400.** Fable 5.2 enforces a prefix check on `system`, `tools` and every earlier message; a failed check errors with *"The block is bound to a different conversation"*. A beta workaround (`thinking-binding-controls-2026-08-01` plus `drop_block`) exists but raises output tokens.
2. **Most models can't read Fable 5.2 thinking blocks.** Switching back to Fable 5.1 silently drops that reasoning; only Claude Opus 5.6 keeps it.
3. **`computer_20251124` returns 400** on every platform except Amazon Bedrock. Declare `computer_toolset_20260801` instead.
4. **The advisor tool must be Fable 5.2 or Mythos 5.2.** A Fable 5.1 or Mythos 5.1 advisor errors with 400.

Two more rules hit every request, new or migrated: `thinking: {"type": "disabled"}` and `budget_tokens` return 400 (adaptive thinking is always on), forced `tool_choice` of `any` or `tool` returns 400, and Anthropic tells you to omit `temperature`, `top_p` and `top_k`. Fable 5.2 also **requires 30-day data retention** and is not available under legacy zero data retention unless Anthropic expressly authorises it — the same constraint that arrived with Opus 5.6.

## Calling claude-fable-5-2 on Poixe

OpenAI-compatible:

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"claude-fable-5-2","messages":[{"role":"user","content":"Refactor this module and explain the diff."}]}'
```

Anthropic Messages / Claude Code (base URL **without** `/v1`):

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=$POIXE_API_KEY
claude --model claude-fable-5-2
```

If your eval only clears at `xhigh` or `max`, price the effort level first: output tokens are where Fable 5.2 gets expensive, and $40 per million becomes $32 on Poixe.

## Sources

- [Anthropic: Introducing Claude Fable 5.2 and Claude Mythos 5.2](https://www.anthropic.com/claude-fable-and-mythos-5-2)
- [Claude Fable 5.2 model page (specs, pricing, model IDs, availability)](https://platform.claude.com/docs/en/models/fable-5-2/overview)
- [What's new in Claude Fable 5.2 (breaking changes, pricing, retention)](https://platform.claude.com/docs/en/models/fable-5-2/whats-new-fable-5-2)
- [Claude Platform pricing](https://platform.claude.com/docs/en/about-claude/pricing)
- [BenchLeader Index, data as of 21 December 2026](https://www.benchleader.com/models/claude-fable-5-2)
- [Poixe AI model list](https://api.poixe.com/v1/models), `https://backend.poixe.com/api/tool/price_v2` and [Poixe pricing](https://poixe.com/pricing) (queried 2026-12-22)
- [Claude Opus 5.6 API pricing](https://poixeai.github.io/blog/posts/en/claude-opus-5-6-api-pricing/) and [Claude Mythos API pricing](https://poixeai.github.io/blog/posts/en/claude-mythos-api-pricing/) on this blog
