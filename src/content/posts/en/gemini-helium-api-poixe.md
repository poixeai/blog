---
title: "Gemini Helium API on Poixe AI: model ID, 20% off pricing, and a curl example (December 2026)"
pubDatetime: 2026-12-19T08:40:00Z
modDatetime: 2026-12-19T08:40:00Z
description: "Poixe AI added Gemini Helium (model ID gemini-helium) on December 19, 2026. Here is what it costs: list $1.50/$7.50 per million input/output tokens, 20% off on Poixe = $1.20/$6.00, cache reads $0.06. Includes a working OpenAI-compatible curl request, the Gemini native endpoint, thinking levels, and the migration gotchas."
tags: [gemini-helium, poixe, api-gateway, google-gemini, openai-compatible]
draft: false
ogImage: "../../../assets/images/blog/gemini-helium-cost-cover.jpg"
---

![Gemini Helium launch key art](../../../assets/images/blog/gemini-helium-cost-cover.jpg)

*Gemini Helium, released by Google on December 18, 2026 and added to Poixe AI on December 19.*

**[Poixe AI](https://poixe.com/pricing) added `gemini-helium` on December 19, 2026** — one day after Google released the model. If you want to try it without opening a Google Cloud project, here is everything needed: the model ID, the real price after Poixe's discount, and a request that works today.

## Model ID and price

- **Model ID:** `gemini-helium`
- **Google list price:** $1.50 / million input tokens, $7.50 / million output tokens (thinking tokens are billed as output), $0.075 / million cached input tokens
- **Poixe price (20% off list):** **$1.20 / million input, $6.00 / million output, $0.06 / million cached input**
- **Top-up:** $5 minimum; the same key reaches 186 models (checked 2026-12-19)

The model replaced Gemini 4 Hydrogen at the same list price. The pitch is not a lower per-token price — it is fewer output tokens: Google says at the default thinking level (HIGH) it matches Hydrogen's top intelligence score while using over 40% fewer output tokens, and an independent six-task test also found Helium used 12% fewer output tokens at `low` (but 39% more at default). As always, measure cost per task on your own prompts.

## Call it with an OpenAI-compatible request

```
POST https://api.poixe.com/v1/chat/completions
Authorization: Bearer $POIXE_API_KEY
Content-Type: application/json
```

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "gemini-helium",
    "messages": [
      {"role": "system", "content": "Answer in one short sentence."},
      {"role": "user", "content": "What is Gemini Helium?"}
    ]
  }'
```

A smoke test with this request on December 19, 2026 returned HTTP 200, with the response reporting `model: gemini-helium`. The same base URL (`https://api.poixe.com/v1`) works for any OpenAI SDK by setting `base_url` and your Poixe key.

## Or use the Gemini native protocol

If you need Gemini-specific fields such as `thinkingConfig` / `thinkingLevel`, call the Gemini Content endpoint documented by Poixe:

```bash
curl "https://api.poixe.com/v1beta/models/gemini-helium:generateContent" \
  -H "x-goog-api-key: $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -X POST \
  -d '{"contents":[{"parts":[{"text":"你好"}]}]}'
```

Anthropic-compatible clients use `https://api.poixe.com` (without `/v1`) as the base URL. Check the [Poixe docs](https://docs.poixe.com) for the exact parameter mapping your SDK needs.

## Things to know before migrating

- **Five thinking levels** on Helium: `MINIMAL` (API only), `LOW`, `MEDIUM`, `HIGH` (default), `XHIGH`. The old `thinking_budget` parameter returns **HTTP 400** on Helium — switch to `thinking_level`.
- **Caching is implicit only** (minimum 4,096 tokens, 95% read discount). Put stable system prompts and context first; explicit caching is not supported.
- **No `eu` region** on Helium — Google's docs point EU workloads to `gemini-4-hydrogen` or `gemini-4-neon`.
- **Long outputs:** more than 65,536 output tokens needs `google-genai` ≥ 2.34.0 on the native SDK.
- **PDFs:** Helium sends page images only by default and does not extract the hidden text layer unless you ask for it.
- **Timing:** Gemini 3.8 Flash is still at introductory pricing ($0.75 / $3.75 per million) through December 31, 2026, and doubles to $1.50 / $7.50 on January 1, 2027 — the same as Helium.

## Sources

- Poixe AI model list, checked 2026-12-19 (model `gemini-helium` present): https://api.poixe.com/v1/models
- Poixe AI pricing: https://poixe.com/pricing
- Poixe docs, Google Gemini Content protocol: https://docs.poixe.com/cn/api-reference/text-api/google-gemini-content/overview
- Google Cloud, "Developer's guide to Gemini Helium": https://docs.cloud.google.com/gemini/platform/models/guides/gemini-helium
- Google AI Studio, Gemini 3.8 Flash promotional pricing: https://ai.google.dev/gemini-api/docs/models/gemini-3.8-flash
