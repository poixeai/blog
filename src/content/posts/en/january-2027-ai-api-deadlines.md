---
title: "January 2027 AI API deadlines: nine dates that change your bill or break an endpoint"
pubDatetime: 2026-12-25T16:20:00Z
modDatetime: 2026-12-25T16:20:00Z
description: "Between January 1 and January 30, 2027: Gemini 3.8 Flash and 3.6 Flash double in price, gpt-4o and gpt-4.1 shut down on January 14, gpt-realtime and gpt-audio retire on January 20, Claude Opus 4.5 retires on January 22, Gemini TTS previews end January 30, and Gemini 4 cache writes cost 1.25x from January 12. All nine dates, the replacements, and the per-token bill at 8.0 折."
tags: [api-pricing, api-deprecation, openai, google, anthropic]
draft: false
ogImage: "../../../assets/images/blog/january-2027-ai-api-deadlines-cover.png"
---

![Anthropic's Model deprecations page: claude-opus-4-5-20251101 is Deprecated since November 23, 2026 with a tentative retirement date of January 22, 2027](../../../assets/images/blog/january-2027-ai-api-deadlines-cover.png)

Nine dates in the first 30 days of 2027. One doubles the price of Google's new Flash line, three shut down OpenAI audio and TTS models, two end free stuff you may be using right now, and two are hard retirements where requests simply start failing. Dates below are copied from each vendor's own page without timezone conversion — check the day boundary yourself if you run close to midnight.

## The calendar

| Date (2027) | What happens | IDs affected | Replacement |
|---|---|---|---|
| **Jan 1** | Gemini 3.8 Flash and 3.6 Flash double: Standard $0.75/$3.75 → **$1.50/$7.50**; cache $0.075 → $0.15; cache storage $0.50 → $1.00 per 1M tokens/hour; Batch $0.375/$1.875 → $0.75/$3.75 | `gemini-3.8-flash`, `gemini-3.6-flash` | none — AI Studio free tier still lists "Free of charge" |
| **Jan 1** | Gemini 3.8 Flash TTS doubles: text $0.50 → $1.00, audio $9.00 → $18.00 per 1M ($0.00225 → $0.0045 per 10s audio) | `gemini-3.8-flash-tts` | none |
| **Jan 3** | Devin's "Free with ChatGPT" promo can no longer be redeemed ($200 credit, 30 days) | Devin Free accounts | — |
| **Jan 3, 4 p.m. PT** | Claude's 2x holiday usage ends (subscriptions only; the API never counted) | Pro/Max/Ultra/Team | — |
| **Jan 6** | OpenAI TTS shutdown | `tts-1`, `tts-1-hd`, `gpt-4o-mini-tts` | `gpt-realtime-2.1-mini` |
| **Jan 11** | EU data residency + `service_tier: fast` or `priority` ends for GPT-5.2/5.4 family | `gpt-5.2`, `gpt-5.4`, `gpt-5.4-mini` (EU residency) | Same models on Standard, or the GPT-6.2 family |
| **Jan 12** | Cache writes on all Gemini 4 models cost **1.25x** base input; in exchange caching gets a default 5-minute TTL for the 0.05x read discount, opt-out available | `gemini-4-carbon`, `gemini-4-neon`, `gemini-4-hydrogen` | opt out of cache writes ahead of time |
| **Jan 14** | GPT-4o and GPT-4.1 family shutdown | `gpt-4o`, `gpt-4o-mini`, `gpt-4.1`, `gpt-4.1-mini` + dated snapshots | `gpt-6-luna` |
| **Jan 20** | Legacy audio and realtime shutdown | `gpt-realtime`, `gpt-audio`, `gpt-4o-audio`, `gpt-4o-realtime` + minis, `gpt-4o-mini-transcribe-2025-03-20` | `gpt-realtime-2.1`, `gpt-audio-1.5`, `gpt-realtime-2.1-mini` |
| **Jan 22** | Claude Opus 4.5 retired — requests start returning 404 `not_found_error` | `claude-opus-4-5-20251101` | `claude-opus-5-6` or `claude-opus-5-5` |
| **Jan 30** | Gemini TTS previews shutdown | `gemini-3.1-flash-tts-preview`, `gemini-2.5-flash-preview-tts`, `gemini-2.5-pro-preview-tts` | `gemini-3.8-flash-tts` or `gemini-3.8-flash-lite-tts` |

## What each one does to a bill

**Gemini 3.8 Flash, January 1.** Work it out: 50M input + 10M output is $37.50 + $37.50 = **$75/month** at today's $0.75/$3.75. From January 1 it is $75 + $75 = **$150**. Batch users pay the same doubling ($0.375/$1.875 → $0.75/$3.75), and cache storage doubles too. If you cache a lot, note the storage line: $0.50 → $1.00 per million tokens per hour is a bigger deal than the token price for long-lived contexts.

![Google's Gemini API pricing page, Gemini 3.8 Flash TTS section: $0.50 text and $9.00 audio through December 31, 2026, $1.00 and $18.00 starting January 1, 2027](../../../assets/images/blog/january-2027-ai-api-deadlines-2.png)

**gpt-4o → gpt-6-luna, January 14.** This is the rare shutdown where the migration is a discount. OpenAI's own price list has gpt-6-luna at **$0.10/$0.50** per million, cached input $0.01, against $2.50/$10 for gpt-4o — 25x cheaper on input. On a relay at 8.0 折 that is $0.08/$0.40 against $2.00/$8.00.

**Claude Opus 4.5, January 22.** Opus 5.6 and 5.5 list at $4/$20, below the $5/$25 Opus 4.5 used to cost. At 8.0 折: $3.20/$16.00.

| Model | Official per 1M in/out | Poixe at 8.0 折 |
|---|---|---|
| `gpt-4o` (retires Jan 14) | $2.50 / $10.00 | $2.00 / $8.00 |
| `gpt-6-luna` (replacement) | $0.10 / $0.50 | $0.08 / $0.40 |
| `claude-opus-4-5-20251101` (retires Jan 22) | $5.00 / $25.00 | $4.00 / $20.00 |
| `claude-opus-5-6` | $4.00 / $20.00 | $3.20 / $16.00 |
| `gemini-3.8-flash` (through Dec 31) | $0.75 / $3.75 | $0.60 / $3.00 |
| `gemini-3.6-flash` | $0.75 / $3.75 → $1.50 / $7.50 | $1.20 / $6.00 (already listed at the post-increase price) |

That last row is worth a second look. On December 26 Google's pricing page still shows 3.6 Flash at $0.75 through December 31, but Poixe's live price table already lists `gemini-3.6-flash` at $1.50/$7.50 while `gemini-3.8-flash` is still at $0.75/$3.75. Price syncs land early or late depending on the vendor path — budget from the table, not from the announcement.

## Which of these you can still call on Poixe

Poixe's model list returned **188 ids** on December 26, 2026. Among the affected IDs:

- **Text models still carried**: `gpt-4o`, `gpt-4o-mini`, `gpt-4.1`, `gpt-4.1-mini`, all their dated snapshots, and `claude-opus-4-5-20251101` / `claude-opus-4-5`. The upstream retirement dates apply to them too — being listed on a relay does not extend a model's life once the vendor shuts the endpoint down.
- **Not carried at all**: there is no `tts`, `audio` or `realtime` ID in the 188-model list (grepped, zero matches), and no `gemini-3.8-flash-tts`. So the January 6, 20 and 30 audio deadlines don't touch Poixe callers — they only matter if you also hold a direct OpenAI or Google AI Studio key.
- **Replacements that are already there**: `gpt-6-luna`, `claude-opus-5-6`, `claude-opus-5-5`, `gemini-3.8-flash`, `gemini-3.6-flash`.

## A ten-minute checklist before New Year

1. **Grep your model strings.** `gpt-4o-2024-`, `gpt-4.1-2025-04-14`, `claude-opus-4-5` and `tts-1` are the ones with 2027 shutdown dates. Move dated snapshots first — they have the same shutdown date as the base model.
2. **Ask the API, not the blog.** OpenAI's model list returns a `shutdown_date` field per model; Anthropic's deprecations page states the 404 behaviour up front. Poll both on January 2, when any last-minute changes will already be published.
3. **Decide on Gemini caching before January 12.** 1.25x on cache writes with a default 5-minute TTL for the 0.05x read rate is a real change for agent loops that rewrite context every turn. Cache writes can be opted out of ahead of time.
4. **If you run GPT-5.2/5.4 with EU residency and `service_tier: fast`,** the tier is gone on January 11: stay on Standard or move to the GPT-6.2 family.
5. **Use the free stuff before it expires.** Claude's 2x usage (not the API) and Devin's ChatGPT credit both end January 3.

## Sources

- OpenAI Developers, Deprecations — Upcoming deprecations table and feature deprecations (read 2026-12-26): https://developers.openai.com/api/docs/deprecations
- OpenAI API pricing (gpt-6-luna $0.10/$0.50, gpt-6.2-sol $2.00/$10.00): https://developers.openai.com/api/docs/pricing
- Google Gemini API pricing — Gemini 3.8 Flash, Gemini 3.6 Flash, Gemini 3.8 Flash TTS, caching changes (read 2026-12-26): https://ai.google.dev/gemini-api/docs/pricing
- Anthropic Claude Platform Docs, Model deprecations — claude-opus-4-5-20251101 deprecated November 23, 2026, retirement January 22, 2027: https://platform.claude.com/docs/en/about-claude/model-deprecations
- Claude Support, Holiday 2026 usage promotion (December 21 – January 3, 4 p.m. PT; API excluded): https://support.claude.com/en/articles/19096155-holiday-2026-usage-promotion
- Devin Docs, Use your ChatGPT plan in Devin (redeem by January 3, 2027): https://docs.devin.ai/admin/billing/chatgpt
- Poixe AI live model list (188 ids, 2026-12-26) and price table: https://api.poixe.com/v1/models · https://backend.poixe.com/api/tool/price_v2 · https://poixe.com/pricing
