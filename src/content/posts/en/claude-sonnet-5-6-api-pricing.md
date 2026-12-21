---
title: "Claude Sonnet 5.6 API pricing: $2/$10 per million, 1M context, and nine breaking changes waiting for 5.5 code (December 2026)"
pubDatetime: 2026-12-21T20:05:00Z
modDatetime: 2026-12-21T20:05:00Z
description: "Anthropic released Claude Sonnet 5.6 and Claude Opus 5.6 on 21 December 2026. Sonnet 5.6 keeps the $2/$10 per million list price with a 1M context, cache reads at $0.10 and 50% batch discount, but changes thinking, effort and structured-output behavior in ways that break 5.5 code. Here is the price table, the nine breaking changes, and where Poixe AI stands (186 models, 8.0 折; 5.6 not listed yet on 22 December)."
tags: [claude, claude-sonnet-5-6, api-pricing, anthropic, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/claude-sonnet-5-6-api-pricing-cover.jpg"
---

![Anthropic's official announcement cover for Claude Opus 5.6 and Claude Sonnet 5.6](../../../assets/images/blog/claude-sonnet-5-6-api-pricing-cover.jpg)

*Anthropic's official announcement image for Claude Opus 5.6 and Claude Sonnet 5.6, released 21 December 2026.*

If you are searching for **Claude Sonnet 5.6 API pricing**, the short answer: it costs the same as Sonnet 5.5 — **$2 per million input tokens and $10 per million output tokens**, with a 1M-token context window and a 128K output limit. Anthropic shipped Claude Sonnet 5.6 and Claude Opus 5.6 on **December 21, 2026**. The price did not move; the behavior did, and that is where the bill or the 400 errors come from.

## Claude Sonnet 5.6 and Opus 5.6 price table

Prices below come from the model pages on `platform.claude.com` (captured 2026-12-22). Cache read is 5% of the input price for the 5.5/5.6 family.

| Model | Input / output (per MTok) | 5m cache write | 1h cache write | Cache read | Context / max output |
|---|---|---|---|---|---|
| `claude-sonnet-5-6` | **$2 / $10** | $2.50 | $4 | $0.10 | 1M / 128K |
| `claude-opus-5-6` | **$4 / $20** | $5 | $8 | $0.20 | 1M / 128K |
| `claude-fable-5-2` | $8 / $40 | per price list | per price list | 2.5% of input | 1M / 128K |
| `claude-haiku-5-5` | from $0.10 / $0.50 | per price list | per price list | 10% of input | 1M / 128K |

The **Batch API** takes 50% off input and output on both new models. Sonnet 5.6 is listed as "Active (latest)", released December 21, 2026, with retirement not sooner than December 21, 2027; knowledge cutoff is October 2026. Opus 5.6 adds one rule that is not about price: it **requires 30-day data retention** unless your organization is eligible for zero data retention — a request from a ZDR org that does not qualify returns a 400 error. On Google Cloud only, Opus 5.6 also has a "fast mode" at premium pricing via `speed: "fast"`.

## What Poixe AI charges today (5.6 not listed yet)

Poixe AI bills every model on its list at the official price times **0.8** (`level_config` is `2000: 0.8` in its price table), tops up from **$5**, and exposes an Anthropic-compatible endpoint at `https://api.poixe.com` (no `/v1`).

As of **2026-12-22**, `GET https://api.poixe.com/v1/models` returns **186 model IDs** and neither `claude-sonnet-5-6` nor `claude-opus-5-6` is among them, nor in the price table. The previous generation is what you can call right now:

| Model on Poixe | Official list (in / out) | Poixe base | Poixe at 8.0 折 | Cache (Poixe) |
|---|---|---|---|---|
| `claude-sonnet-5-5` | $2 / $10 | $2.00 / $10.00 | **$1.60 / $8.00** | $0.16 |
| `claude-opus-5-5` | $4 / $20 | $4.00 / $20.00 | **$3.20 / $16.00** | $0.16 |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.10 / $0.50 | **$0.08 / $0.40** | $0.008 |
| `claude-fable-5-2` | $8 / $40 | $8.00 / $40.00 | **$6.40 / $32.00** | $0.16 |

So an ID that costs $2/$10 on Anthropic's own API costs **$1.60/$8.00** through Poixe while 5.6 is still rolling out to relays. Model availability changes daily — check `/v1/models` before pointing an agent at a new ID.

## Nine things in Sonnet 5.6 that break 5.5 code

The "What's new in Claude Sonnet 5.6" page lists nine breaking changes. They matter more on a relay than on Anthropic's API, because third-party clients and gateways often assume the older behavior.

1. **Thinking cannot be disabled.** `thinking: {"type": "between_tools"}` returns a 400: `"thinking.type.between_tools" is not supported for this model.` Omit `thinking` or send `{"type": "adaptive"}` and steer with `effort: "low"`.
2. **Responses can start with thinking blocks.** Thinking now counts toward `max_tokens`, and inter-tool progress updates come back empty by default.
3. **Editing earlier turns returns 400 by default.** Sending a thinking block back after changing the system prompt, tools, or earlier messages fails with a "bound to a different conversation" error. Dropping an empty thinking block can also trip it, and so can a changed MCP tool list.
4. **Structured outputs can stop without matching your schema.** The response ends with the new `schema_enforcement_failed` stop reason (Bedrock returns an error instead). Handle it before parsing JSON.
5. **Most nonstandard schema keywords return 400**, including `nullable`, even though 5.5 accepted them.
6. **Computer use needs the newer toolset.** The `computer_20251124` tool returns 400; move to `computer_toolset_20260801`.
7. **The advisor tool rejects Sonnet 5.5 as the advisor** with a 400; use a supported model such as Sonnet 5.6 itself.
8. **Some MCP server names return 400** — for example `localhost:8080`, because of the colon. Short ASCII names (letters, digits, hyphens, underscores) are fine.
9. **Extended batch output is gone.** The `output-300k-2026-03-24` beta header has no effect, so a batch request above the standard `max_tokens` limit errors out.

![Claude Platform docs page for Claude Sonnet 5.6 showing 1M context, $2/$10 pricing, cache prices and the compare-models table](../../../assets/images/blog/claude-sonnet-5-6-api-pricing-2.png)

*The Claude Sonnet 5.6 model page on platform.claude.com, captured 2026-12-22: 1M context, 128K max output, $2/$10, cache read $0.10, default effort `medium`.*

## Behavior changes that cost money

Three differences return no error but change what you pay:

- **Default effort dropped from `high` to `medium`.** Sonnet 5.5 defaulted to `high`; 5.6 defaults to `medium`. A level does not mean the same amount of thinking on each model, so pin `effort` explicitly and re-test.
- **Thinking summaries arrive after the reasoning ends.** With `display: "summarized"`, 5.5 streamed the summary while thinking; 5.6 returns it at the end. A streaming client that shows nothing during the wait looks hung — add a progress indicator instead of raising timeouts.
- **Thinking blocks carry over only to Opus 5.6.** Sonnet 5.6's blocks are dropped from requests to other models, and context editing no longer warns before clearing old tool results.

The API also injects a short note about the model's writing speed into the system prompt, so plans may omit timelines unless you ask for one.

## Calling a Claude model on Poixe right now

OpenAI-compatible:

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"claude-sonnet-5-5","messages":[{"role":"user","content":"Summarize this diff."}]}'
```

Anthropic Messages / Claude Code (base URL **without** `/v1`):

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=$POIXE_API_KEY
claude --model claude-sonnet-5-5
```

When `claude-sonnet-5-6` shows up in `/v1/models`, swapping the model ID is a one-line change — but run the migration checklist on your streaming UI, structured outputs, and MCP config first, because those are what break.

## Sources

- [Anthropic announcement: Introducing Claude Opus 5.6 and Claude Sonnet 5.6](https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6)
- [Claude Platform release notes, December 21, 2026](https://platform.claude.com/docs/en/release-notes/overview)
- [Claude Sonnet 5.6 model page (pricing, specs, availability)](https://platform.claude.com/docs/en/models/sonnet-5-6/overview)
- [What's new in Claude Sonnet 5.6 (breaking changes)](https://platform.claude.com/docs/en/models/sonnet-5-6/whats-new-sonnet-5-6)
- [Claude Opus 5.6 model page (pricing, retention requirement)](https://platform.claude.com/docs/en/models/opus-5-6/overview)
- [Poixe AI model list](https://api.poixe.com/v1/models) and `https://backend.poixe.com/api/tool/price_v2` (both queried 2026-12-22), [Poixe pricing](https://poixe.com/pricing)
