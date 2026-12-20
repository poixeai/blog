---
title: "Gemini 4 Neon API pricing: $3/$15 list, $2.40/$12 on Poixe (2026)"
pubDatetime: 2026-12-20T09:15:00Z
modDatetime: 2026-12-20T09:15:00Z
description: "Gemini 4 Neon (gemini-4-neon) costs $3 per 1M input and $15 per 1M output tokens on Google's paid tier, with no free tier and implicit-only caching. Through Poixe the same model ID bills at official price × 0.8 — $2.40 / $12.00 — on one key with 186 models. Full tier table, worked examples and curl."
tags: [gemini, google, pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/gemini-4-neon-api-pricing-cover.png"
---

![Gemini 4 Neon neon sign (Google)](../../../assets/images/blog/gemini-4-neon-api-pricing-cover.png)

*Google's launch art for Gemini 4 Neon, announced November 18, 2026 (blog.google).*

Gemini 4 Neon (`gemini-4-neon`) is the middle model of Google's Gemini 4 family. Announced on November 18, 2026, it sits between Gemini Hydrogen and Gemini Carbon, defaults to `high` thinking, and accepts an `xhigh` level — one of only two Gemini 4 models that do. Google prices it at **$3 per million input tokens and $15 per million output tokens**, paid tier only. Here is the complete price sheet, what each tier means, what a request actually costs, and what the same model ID bills on Poixe.

## Gemini 4 Neon price on Google's list

| Tier | Input / 1M | Cached input / 1M | Output / 1M |
|---|---|---|---|
| Standard | $3.00 | $0.15 | $15.00 |
| Batch | $1.50 | $0.075 | $7.50 |
| Flex | $1.50 | $0.075 | $7.50 |
| Priority | $5.40 | $0.27 | $27.00 |
| Contributor (invite-only) | $1.50 | $0.075 | $7.50 |

Three details matter more than the headline number:

- **Output includes thinking tokens.** Neon defaults to `high` thinking, so a "cheap" output can be two or three times the visible answer. Lower the thinking level before cutting `max_output_tokens`.
- **No free tier.** Google lists "Not available" on every free-tier row. Neon is paid-only on the Gemini API, and consumer access is through Google AI Pro / Ultra.
- **Implicit caching only.** Cache hits cost $0.15 per 1M tokens (95% off), but explicit `cachedContents` is not supported, so there is no cache storage fee to budget either.

Batch and Flex are half of Standard; Priority is 1.8×; the Contributor tier is invite-only at 50% off and lets Google train on your prompts.

![Google's pricing page for Gemini Neon](../../../assets/images/blog/gemini-4-neon-api-pricing-2.png)

*Google's pricing page for Gemini Neon, captured 2026-12-20: $3.00 in, $15.00 out, $0.15 cached input, free tier "Not available".*

## What Gemini 4 Neon costs on Poixe: $2.40 in, $12.00 out

Poixe's billing doc describes a three-step charge: compute the official cost from the provider's list price, apply the platform discount, then deduct from your USD balance. On 2026-12-20 the platform discount for paid models is **8.0折 (× 0.8)**, so:

| Item | Google list | Poixe (× 0.8) |
|---|---|---|
| Input / 1M | $3.00 | **$2.40** |
| Cached input / 1M | $0.15 | **$0.12** |
| Output / 1M | $15.00 | **$12.00** |

Poixe's price API lists one standard row for `gemini-4-neon`. Batch, Flex and Priority are Google-direct options; the row Poixe exposes on 2026-12-20 is the Standard rate. Top-ups start at $5, and the same key reaches 186 models — the `/v1/models` snapshot on 2026-12-20 returned 186 IDs.

Compared with its neighbours in the same family:

| Model | Google list in / out | Poixe in / out | Google free tier |
|---|---|---|---|
| Gemini 4 Carbon | $4 / $20 | $3.20 / $16.00 | No |
| Gemini 4 Neon | $3 / $15 | $2.40 / $12.00 | No |
| Gemini Helium | $1.50 / $7.50 | $1.20 / $6.00 | Free of charge |
| Gemini 4 Hydrogen | $1.50 / $7.50 | $1.20 / $6.00 | Free of charge |

Neon is exactly 25% cheaper per token than Carbon on both input and output, and twice the price of Helium.

## What a request actually costs

Worked example, 1M new input tokens plus 200K output tokens, no cache:

- Google list: $3.00 + 0.2 × $15.00 = **$6.00**
- Poixe: $2.40 + 0.2 × $12.00 = **$4.80**

Same request with the 1M input served from the implicit cache:

- Google list: $0.15 + 0.2 × $15.00 = **$3.15**
- Poixe: $0.12 + 0.2 × $12.00 = **$2.52**

Remember that the 200K output includes thinking tokens, so a high-thinking request with a long reasoning trace costs more than this example.

## Is Gemini 4 Neon free anywhere?

No. Google's pricing page marks every free-tier cell for Neon as "Not available", and Google's note adds that every token processed is billed, including thinking tokens and internal tool instructions when grounding is on. Poixe's free page advertises a large free catalogue (the site says 57%+ of models are free; the same day's `/v1/models` list has 186 IDs), but Neon is a paid row there too — the 8折 price is the discount, not a free quota.

## How to call gemini-4-neon on Poixe

Poixe speaks four text protocols on one host, with no protocol translation. The native Gemini route is the Gemini Content protocol:

```bash
curl "https://api.poixe.com/v1beta/models/gemini-4-neon:generateContent" \
  -H "x-goog-api-key: $POIXE_API_KEY" \
  -H 'Content-Type: application/json' \
  -X POST \
  -d '{"contents":[{"parts":[{"text":"Summarise batch pricing in two sentences."}]}]}'
```

The same model ID also works through the OpenAI-compatible endpoint at `https://api.poixe.com/v1/chat/completions` if your client only knows that shape. Neon defaults to `high` thinking and accepts `low`, `medium`, `high`, `xhigh`; thinking tokens are billed as output and reported separately in usage.

## Specs worth knowing before you switch

- **Context:** one unified 1,048,576-token window shared by input, thinking and output. Synchronous output caps at 65,536 tokens; longer runs need `background` or client-side continuation ("long decode").
- **Inputs:** text, image, video, audio, PDF and Office documents. Output is text only — no image generation, no audio generation, no Live API.
- **Features:** code execution, function calling, structured outputs, search and Maps grounding, computer use, file search; no explicit context caching.
- **Google's own numbers:** Artificial Analysis Intelligence Index 61 at `xhigh` (#3 overall, per Google), Vals Index #2 at 70.9%, and a claimed 32% lower cost per task than Carbon at the default `high` setting.
- **Migration:** same request schema as the other Gemini 4 models; changing the model ID is the whole switch.

## Sources

- [Introducing Gemini 4 Neon](https://blog.google/innovation-and-ai/models-and-research/gemini-models/introducing-gemini-4-neon/) — Google, November 18, 2026
- [Gemini API pricing — Gemini Neon](https://ai.google.dev/gemini-api/docs/pricing#gemini-4-neon) — checked 2026-12-20
- [Gemini 4 Neon model page](https://ai.google.dev/gemini-api/docs/models/gemini-4-neon) and [What's new in Gemini Neon](https://ai.google.dev/gemini-api/docs/whats-new-gemini-4-neon) — checked 2026-12-20
- [Poixe Docs — Model Pricing](https://docs.poixe.com/en/docs/models-pricing/pricing) and [Google Gemini Content protocol](https://docs.poixe.com/en/api-reference/text-api/google-gemini-content/overview)
- Poixe live checks on 2026-12-20: `GET https://api.poixe.com/v1/models` → 186 ids; price API row `gemini/default/gemini-4-neon` = 3 / 0.15 / 15 with discount 0.8
