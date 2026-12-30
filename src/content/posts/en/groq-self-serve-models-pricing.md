---
title: "Groq pricing in December 2026: Llama is \"Contact Sales\", GPT-OSS is $0.33/$0.71, and four models still have a published rate"
pubDatetime: 2026-12-30T10:25:00Z
modDatetime: 2026-12-30T10:25:00Z
description: "Groq's Supported Models page on December 30, 2026: llama-3.1-8b-instant and llama-3.3-70b-versatile are marked Enterprise with \"Contact Sales\", leaving gpt-oss-120b at $0.33/$0.71 and gpt-20b at $0.17/$0.36, plus two Whisper rates. Same weights on OpenRouter and Poixe, and what a month costs at each."
tags: [groq, gpt-oss, api-pricing, llm-api]
draft: false
ogImage: "../../../assets/images/blog/groq-self-serve-models-cover.png"
---

![Groq Docs: Supported Models table, GPT OSS 120B $0.33 input / $0.71 output](../../../assets/images/blog/groq-self-serve-models-cover.png)

*Groq's Supported Models page, captured 2026-12-30. Both Llama rows read "Contact Sales"; GPT-OSS 120B and 20B are the only text models left with a per-token price.*

Groq's price list has been shrinking for a quarter. In October, Llama 3.3 70B moved behind enterprise pricing; on December 1 the two GPT-OSS models got their rates raised. On December 30, 2026, the Supported Models page lists six rows under Production Models — and two of them, `llama-3.1-8b-instant` and `llama-3.3-70b-versatile`, now show "Contact Sales" in both the price and rate-limit columns.

## What still has a published price

| Model | Speed | Price per 1M tokens | Developer-plan limits | Context / max output |
|---|---|---|---|---|
| `openai/gpt-oss-120b` | 500 t/s | $0.33 in / $0.71 out | 250K TPM, 1K RPM | 131,072 / 65,536 |
| `openai/gpt-oss-20b` | 1,000 t/s | $0.17 in / $0.36 out | 250K TPM, 1K RPM | 131,072 / 65,536 |
| `whisper-large-v3` | — | $0.111 per hour | 200K ASH, 300 RPM | 100 MB file |
| `whisper-large-v3-turbo` | — | $0.04 per hour | 400K ASH, 400 RPM | 100 MB file |

Llama 3.1 8B (560 t/s) and Llama 3.3 70B (280 t/s) remain in the table with their speeds and context windows, but price and rate limits both read "Contact Sales" and each carries an Enterprise badge.

There is also a Preview section that does quote rates: `qwen/qwen3.8-27b` at $0.80 in / $4.00 out (450 t/s, 131,072 context, 16,384 max completion), `openai/gpt-oss-safeguard-20b` at $0.17/$0.36, two Llama Prompt Guard models at $0.03 and $0.04 per 1M, and the Orpheus TTS voices billed per million characters ($40 Arabic, $22 English). Preview models, per Groq's own note, "should not be used in production environments."

## The December 1 increase, in numbers

Groq does not publish a price history, so the "before" column comes from apicostcalc's December 30 check, which compares today's page to the rate it had recorded:

| Model | Before Dec 1 | After Dec 1 | Change |
|---|---|---|---|
| gpt-oss-120b | $0.15 / $0.60 | $0.33 / $0.71 | +120% input, +18% output |
| gpt-oss-20b | $0.075 / $0.30 | $0.17 / $0.36 | +127% input, +20% output |

The input side is where the damage is. For agent loops that resend a long system prompt every turn, input is the line that dominates the invoice.

## Same weights, other hosts

GPT-OSS is an open-weight checkpoint, so the identical model is served elsewhere. Pulling the other two catalogs on the same day:

| Host | gpt-oss-120b in / out | gpt-oss-20b in / out |
|---|---|---|
| Groq | $0.33 / $0.71 | $0.17 / $0.36 |
| OpenRouter (`openai/gpt-oss-120b`) | $0.09 / $0.36 | $0.03 / $0.13 |
| OpenRouter `:batch` | $0.0296 / $0.136 | $0.024 / $0.112 |
| Poixe AI (list → at 8.0 折) | $0.15 / $0.60 → **$0.12 / $0.48** | $0.10 / $0.50 → **$0.08 / $0.40** |

OpenRouter's numbers are straight from its `/api/v1/models` JSON on December 30. Poixe's come from its public price feed (`backend.poixe.com/api/tool/price_v2`), where both models carry the same list price and a 0.8 multiplier on every label — including the label named `groq`, which still shows the pre-December list price of $0.15/$0.60.

Credit where it's due: apicostcalc's December 30 post puts Together AI and Fireworks at Groq's old $0.15/$0.60 and DeepInfra at $0.05/$0.45; its OpenRouter figure ($0.04/$0.17) does not match what OpenRouter's API returned to us today, so the table above uses the API numbers. Its Llama 3.3 70B withdrawal story matches what the Groq page shows now: no self-serve price.

## What a month looks like

Three workloads, gpt-oss-120b, list prices only, no cache hits:

| Workload | Groq | OpenRouter | OpenRouter batch | Poixe (8 折) |
|---|---|---|---|---|
| 30M in + 3M out | $12.03 | $3.78 | $1.30 | $5.04 |
| 300M in + 10M out | $106.10 | $30.60 | $10.24 | $40.80 |
| 10M in + 20M out | $17.50 | $8.10 | $3.02 | $10.80 |

For an output-heavy job the gap narrows to about 2x; for an input-heavy one it's 3.5x.

## What the premium actually buys

Speed, and a predictable rate limit. 500 tokens/second for a 120B-class model is not something the other hosts advertise, and 250K TPM / 1K RPM on the developer plan is published. If you are streaming into a voice agent or a live coding assistant, that is a real product feature. If nobody is watching the tokens arrive, you are paying 2–3.5x for headroom you never see.

Groq is OpenAI-compatible, so switching is a base URL and a model string:

```python
from openai import OpenAI
client = OpenAI(api_key="GROQ_API_KEY", base_url="https://api.groq.com/openai/v1")
r = client.chat.completions.create(model="openai/gpt-oss-120b", messages=[{"role": "user", "content": "hi"}])
```

`GET https://api.groq.com/openai/v1/models` lists what your key can use — worth calling before you trust any table, including this one.

## Sources

- Groq Docs, [Supported Models](https://console.groq.com/docs/models) (read 2026-12-30) — prices, speeds, rate limits, context and completion limits
- [apicostcalc, "Groq's Own Dec 1 Price Hike Made It the Priciest Self-Serve GPT-OSS-120B Host"](https://apicostcalc.com/blog/groq-gpt-oss-price-hike-no-longer-cheapest.html) (2026-12-30) — pre-December rates, Together/Fireworks/DeepInfra figures
- OpenRouter, `GET https://openrouter.ai/api/v1/models` (2026-12-30)
- Poixe AI, `GET https://backend.poixe.com/api/tool/price_v2` and `GET https://api.poixe.com/v1/models` (2026-12-30); [pricing docs](https://docs.poixe.com/en/docs/models-pricing/pricing)
