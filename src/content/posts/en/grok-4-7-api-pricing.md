---
title: "Grok 4.7 API pricing: $2/$6 per 1M tokens, 500K context, and 20% off on a relay (2026)"
pubDatetime: 2026-12-17T11:05:00Z
modDatetime: 2026-12-17T11:05:00Z
description: "Grok 4.7 costs $2.00 input / $0.50 cached input / $6.00 output per million tokens under 200K prompt tokens, and double that from 200K. Full official price table for Grok 4.7, 4.6, 4.5 and 4.3, what they cost at 8.0 折 through Poixe AI, plus the base URL and a working request."
tags: [grok, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/grok-4-7-api-pricing-cover.png"
---

![xAI Grok API pricing page showing grok-4.7, grok-4.6, grok-4.5 and grok-4.3 short and long context prices](../../../assets/images/blog/grok-4-7-api-pricing-cover.png)

*Screenshot: the Grok API pricing page (docs.x.ai/developers/pricing), captured 2026-12-17.*

Grok 4.7 is xAI's current flagship on the Grok API — the same model it ships as the default coding model in Grok Build and in Cursor. For prompts under 200,000 tokens it costs **$2.00 per million input tokens, $0.50 per million cached input tokens and $6.00 per million output tokens**. That is cheap for a frontier-tier model, but three things change the bill: the 200K long-context cliff, long-context rates that apply to *every* token in the request, and server-side tool fees.

Here is the official table as read on **December 17, 2026**, what the same models cost through Poixe AI at 8.0 折 (20% off), and the exact configuration to call them.

## Grok 4.7 API pricing: official rates per 1M tokens

| Model | Context | Input | Cached input | Output | Input ≥200K prompt | Output ≥200K prompt |
|---|---|---|---|---|---|---|
| `grok-4.7` | 500K | $2.00 | $0.50 | $6.00 | $4.00 | $12.00 |
| `grok-4.6` | 500K | $2.00 | $0.50 | $6.00 | $4.00 | $12.00 |
| `grok-4.5` | 500K | $2.00 | $0.30 | $6.00 | $4.00 | $12.00 |
| `grok-4.3` | 1M | $1.25 | $0.20 | $2.50 | $2.50 | $5.00 |

Four rules sit under that table:

- **The 200K cliff is all-or-nothing.** Once a request's prompt reaches 200,000 tokens, *every* token in that request is billed at the long-context rate — not just the tokens above the line. Cached input doubles too ($0.50 → $1.00 on 4.7).
- **Batch API is 20% off** on all four models, applied to input, output, cached and reasoning tokens. Most batch jobs finish within 24 hours and batch traffic does not count against rate limits.
- **Priority processing is 2x** standard rates on text requests, and the **US regional endpoint adds 10%**. **Grok 4.7 Fast** (2x standard, 1.5x above 200K) is *not* on the public API — it is billed through Cursor and Grok Build plans.
- **Server-side tools are billed per call on top of tokens**: web search $5 per 1,000 calls, X search $5 per 1,000 posts (and $10 per 1,000 profiles), code execution $5 per 1,000 calls, collections search $2.50 per 1,000 calls.

## What the same Grok models cost on Poixe AI (8.0 折)

Poixe AI bills in two steps: compute the vendor's official cost from the token counts, then apply the platform discount. The rate currently shown on the pricing page is **8.0 折**, so the effective price is official × 0.8:

| Model ID | Official in / out | Poixe AI in / out | Poixe cached input |
|---|---|---|---|
| `grok-4.7` | $2.00 / $6.00 | $1.60 / $4.80 | $0.40 |
| `grok-4.6` | $2.00 / $6.00 | $1.60 / $4.80 | $0.40 |
| `grok-4.5` | $2.00 / $6.00 | $1.60 / $4.80 | $0.24 |
| `grok-4.3` | $1.25 / $2.50 | $1.00 / $2.00 | $0.16 |
| `grok-4.7` (prompt ≥200K) | $4.00 / $12.00 | $3.20 / $9.60 | $0.80 |

Two worked examples, using the short-context grok-4.7 rates:

- One request with **100K input + 10K output**: official $0.20 + $0.06 = **$0.26**; on Poixe **$0.208**.
- A month at **1M input + 200K output**: official $2.00 + $1.20 = **$3.20**; on Poixe **$2.56**.

The model list at `https://api.poixe.com/v1/models` returned **186 models** on December 17, 2026, including `grok-4.7`, `grok-4.6`, `grok-4.5`, `grok-4.3` and the older grok-3 / grok-4 IDs. The minimum top-up is **$5**, balances are in USD, and requests time out at 120 seconds.

![Grok 4.7 model documentation page showing a 500,000 token context window, text and image input, function calling and structured outputs](../../../assets/images/blog/grok-4-7-api-pricing-2.png)

*Screenshot: the Grok 4.7 model page — 500,000-token context, text and image input, function calling and structured outputs (captured 2026-12-17).*

## Base URL and a working request

The Grok API speaks the OpenAI protocol, and its official base URL is `https://api.x.ai/v1`. A Python call with the OpenAI SDK:

```python
from openai import OpenAI

client = OpenAI(
    api_key="YOUR_KEY",
    base_url="https://api.poixe.com/v1",   # official: https://api.x.ai/v1
)

resp = client.chat.completions.create(
    model="grok-4.7",
    messages=[{"role": "user", "content": "Refactor this function and explain the bug."}],
)
print(resp.choices[0].message.content)
```

Swapping between the two is a one-line change to `base_url` and the key. A raw curl check:

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"grok-4.7","messages":[{"role":"user","content":"hi"}]}'
```

One naming trap: on Anthropic-protocol clients (Claude Code and anything pointed at `/v1/messages`), the base URL carries **no `/v1`** suffix. Grok is not one of those clients — it is Chat Completions / Responses, so the `/v1` stays.

## What grok-4.7 actually supports

- **500,000-token context**, text and image input, text output, no text output limit.
- **Reasoning effort** from `low` to `xhigh` (`medium`, `high` is the default), plus function calling and structured outputs.
- **Batch API** supported; on the Responses API, `grok-4.7` always returns `reasoning.encrypted_content` even when you do not ask for it.
- **Rate limits** start at 150 requests/second and 50M tokens/minute at Tier 0, rising with cumulative spend ($50 / $250 / $1,000 / $5,000 tiers).

## When a cheaper Grok is the better buy

Grok 4.7 is priced identically to Grok 4.6, so there is rarely a reason to stay on 4.6. The two genuine alternatives are cheaper for a reason:

- **`grok-4.3`** is $1.25 / $2.50 with a 1M context — output at less than half the price of 4.7 (Poixe $1.00 / $2.00). Good for classification, extraction and high-volume chat where you do not need the frontier model.
- **`grok-4.5`** has the cheapest cached input in the family, $0.30 vs $0.50 (Poixe $0.24). If your agent re-reads the same long system prompt thousands of times, the cache rate matters more than the sticker price.

If you are outside the US and the blocker is a foreign card or an xAI console signup, an OpenAI-compatible relay removes the payment step: top up once in USD (from $5), keep the model ID `grok-4.7`, and only the base URL changes. Prices move when vendors ship — this is a December 17, 2026 snapshot; check the row on [poixe.com/pricing](https://poixe.com/pricing) before budgeting.

## Sources

- Grok API pricing: https://docs.x.ai/developers/pricing (checked 2026-12-17)
- Grok 4.7 model page (context, capabilities, regions): https://docs.x.ai/developers/models/grok-4.7
- Grok API quickstart (base URL `https://api.x.ai/v1`): https://docs.x.ai/developers/quickstart
- Grok release notes: https://docs.x.ai/developers/release-notes
- Poixe AI billing docs (official cost × platform discount): https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe AI pricing page: https://poixe.com/pricing
- Poixe AI model list: https://api.poixe.com/v1/models (186 models, checked 2026-12-17)
- Poixe AI base URL and timeout: https://docs.poixe.com/en/api-reference/introduction/base-url
