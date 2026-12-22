---
title: "Claude Opus 5.6 API pricing: $4/$20 per million, 1M context, a 30-day retention rule and an $8/$40 fast mode (December 2026)"
pubDatetime: 2026-12-22T05:00:00Z
modDatetime: 2026-12-22T05:00:00Z
description: "Claude Opus 5.6 launched on 21 December 2026 at the same list price as Opus 5.5: $4 per million input, $20 per million output, $0.20 cache reads, 1M context and 128K output. Fast mode doubles that to $8/$40 on Google Cloud, Batch halves it to $2/$10, and a new 30-day data-retention requirement returns a 400 error for some zero-retention orgs. Price table, eight breaking changes, and Poixe AI's 8.0 折 status (186 models, Opus 5.6 not listed yet on 22 December)."
tags: [claude, claude-opus-5-6, api-pricing, anthropic, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/claude-opus-5-6-api-pricing-cover.png"
---

![Claude Opus 5.6 model page on Claude Platform docs showing 1M context, $4/$20 pricing and the 30-day data retention note](../../../assets/images/blog/claude-opus-5-6-api-pricing-cover.png)

*Claude Opus 5.6 model page on platform.claude.com, captured 2026-12-22: 1M-token context, 128K max output, $4 input / $20 output, with the 30-day data-retention requirement in the intro.*

Anthropic shipped **Claude Opus 5.6** and Claude Sonnet 5.6 on **December 21, 2026**. If you are searching for **Claude Opus 5.6 API pricing**, the short answer: it is the same as Opus 5.5 — **$4 per million input tokens and $20 per million output tokens**, with a 1M-token context window and 128K max output. The model ID is `claude-opus-5-6`, and the price lists say it does not retire before December 21, 2027.

The parts that will surprise you are not the token price. They are a retention requirement that returns a 400 error, a fast mode that costs double, and eight behavior changes that break Opus 5.5 code.

## Claude Opus 5.6 price table (official, 2026-12-22)

All figures come from the Claude Opus 5.6 model page and the Claude Platform price list, read on 2026-12-22.

| Line item | Price per 1M tokens |
|---|---|
| Input | **$4.00** |
| Output | **$20.00** |
| 5-minute cache write | $5.00 |
| 1-hour cache write | $8.00 |
| Cache read | $0.20 (5% of input) |
| Batch API (50% off) | $2.00 / $10.00 |
| Fast mode (up to 2.5x output tokens/sec) | $8.00 / $40.00 |

Two sanity checks from the official docs: a 1M-input + 1M-output job lists at **$24**, and Anthropic's own worked example — a one-hour coding session with 50,000 input and 15,000 output tokens — costs **$0.50** on Opus 5.6.

## Fast mode and Batch: the two exceptions to $4/$20

- **Fast mode** is 2x the base rate: $8 input and $40 output per million tokens, across the full context window (including requests above 200k tokens). For Opus 5.6 those prices apply on **Claude Models on Google Cloud (Anthropic managed)** only, and fast mode does not work with the Batch API. Prompt-caching and data-residency multipliers stack on top.
- **Batch** is 50% off: $2/$10 per million tokens, asynchronous.
- Both are still priced on top of a 1M-token context window; long-context coding agents hit the input side far more often than the output side.

## What Poixe AI charges for Claude today

Poixe AI bills every listed model at the vendor's official USD price times **0.8** (the `level_config` `2000: 0.8` column), tops up from **$5**, and exposes an Anthropic-compatible endpoint at `https://api.poixe.com` (no `/v1`).

As of **2026-12-22**, `GET https://api.poixe.com/v1/models` returns **186 model IDs** and neither `claude-opus-5-6` nor `claude-sonnet-5-6` is in that list or in the price table yet. The generation you can call right now, with the 8.0 折 price applied:

| Model ID on Poixe | Official list (in / out) | Poixe at 8.0 折 | Cache read (Poixe) |
|---|---|---|---|
| `claude-opus-5-5` | $4 / $20 | **$3.20 / $16.00** | $0.16 |
| `claude-sonnet-5-5` | $2 / $10 | **$1.60 / $8.00** | $0.16 |
| `claude-fable-5-2` | $8 / $40 | **$6.40 / $32.00** | $0.16 |
| `claude-haiku-5-5` | $0.10 / $0.50 | **$0.08 / $0.40** | $0.008 |

If Opus 5.6 lands on Poixe at the same 8.0 折 it would be **$3.20 / $16.00** per million — a straight swap of the model ID. Check `/v1/models` before you point an agent at it; new models show up on relays later than on Anthropic's own API.

## Eight things in Opus 5.6 that break Opus 5.5 code

The "What's new in Claude Opus 5.6" page lists eight breaking changes. These bite harder behind a relay, because clients and gateways still assume the 5.5 behavior.

![Claude Opus 5.6 What's new page listing eight breaking changes, led by the 30-day data retention requirement](../../../assets/images/blog/claude-opus-5-6-api-pricing-2.png)

*The "What's new in Claude Opus 5.6" page, captured 2026-12-22: eight breaking changes, starting with the 30-day retention rule.*

1. **30-day data retention is required** unless your organization is eligible for zero data retention. On the Claude API a non-qualifying request returns a **400**; on Google Cloud (Google managed) it returns a **403** until you turn on data sharing. Opus 5.5 has no such rule — check before you migrate a ZDR org.
2. **Editing earlier turns returns an error by default.** Sending a thinking block back after changing the system prompt, tools or earlier messages fails with a "bound to a different conversation" 400. An omitted empty thinking block or a changed MCP tool list can trip it too.
3. **Structured outputs can stop without matching your schema** — the response ends with the `schema_enforcement_failed` stop reason (Bedrock returns an error instead). Check it before parsing JSON.
4. **Most nonstandard schema keywords return 400**, including `nullable`, even though Opus 5.5 accepted them.
5. **Computer use on Bedrock needs the newer toolset**: `computer_20251124` returns 400; move to `computer_toolset_20260801`.
6. **Some MCP server names are rejected**, e.g. `localhost:8080`, because of the colon. Short ASCII names (letters, digits, hyphens, underscores) are fine.
7. **Fast mode requests can error** if fast mode is not available for that request; check availability before switching.
8. **Extended batch output is gone.** The `output-300k-2026-03-24` beta header has no effect, so batch requests above the standard limit error out.

## Behavior changes that quietly move the bill

- **Effort levels look the same but are not.** Opus 5.5 and 5.6 share five effort levels; the same label does not mean the same amount of thinking. The default is `medium` on both — pin `effort` explicitly and re-test.
- **Thinking summaries arrive after the reasoning ends**, not during it. A streaming UI that shows nothing looks hung; the API sends an empty `thinking_delta` about once a second, so reset client idle timeouts on any event.
- **Thinking blocks don't travel.** Opus 5.6 blocks are dropped from requests to other models and only work in the account that produced them; Opus 5.5 blocks carried over to several models.
- **It may read more and write less.** With search tools the docs warn it reads more than the task needs (watch input cost), writes more concisely, and often starts calling tools before stating a plan. Compaction summaries get longer, and context editing no longer warns before clearing old tool results.
- **The API injects a speed note into the system prompt.** You are not billed for that text, but it counts toward the context window and it cannot be turned off.

Refusals also changed: expect more declines in biology, frontier-LLM development and cryptanalysis research categories. Server-side fallback can retry a refused request on `claude-opus-5-5` in beta.

## Calling Claude on Poixe right now

OpenAI-compatible:

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"claude-opus-5-5","messages":[{"role":"user","content":"Planning an API migration."}]}'
```

Anthropic Messages / Claude Code (base URL **without** `/v1`):

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=$POIXE_API_KEY
claude --model claude-opus-5-5
```

The 30-day retention rule is the one to read twice: it is a contract constraint, not a bug, and no relay can waive it. For ZDR work, stay on `claude-opus-5-5` until Anthropic says your org qualifies for Opus 5.6.

## Sources

- [Anthropic announcement: Introducing Claude Opus 5.6 and Claude Sonnet 5.6](https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6)
- [Claude Opus 5.6 model page (pricing, specs, retention requirement)](https://platform.claude.com/docs/en/models/opus-5-6/overview)
- [What's new in Claude Opus 5.6 (breaking changes)](https://platform.claude.com/docs/en/models/opus-5-6/whats-new-opus-5-6)
- [Claude Platform pricing: fast mode and batch rates](https://platform.claude.com/docs/en/about-claude/pricing)
- [Poixe AI model list](https://api.poixe.com/v1/models) and `https://backend.poixe.com/api/tool/price_v2` (both queried 2026-12-22), [Poixe pricing](https://poixe.com/pricing)
