---
title: "gpt-oss-120b API pricing: $0.12 in / $0.48 out per 1M tokens on Poixe (2026)"
pubDatetime: 2026-12-21T15:10:00Z
modDatetime: 2026-12-21T15:10:00Z
description: "gpt-oss-120b and gpt-oss-20b API pricing: $0.15/$0.60 and $0.10/$0.50 per 1M tokens list, or $0.12/$0.48 and $0.08/$0.40 on Poixe AI at 8.0 折. Model IDs, a working curl call, the reasoning-effort setting, and why the open-weight model is no longer the cheap seat in December 2026."
tags: [gpt-oss, openai, api-pricing, llm-api, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/gpt-oss-120b-api-pricing-cover.png"
---

![Hugging Face model page for openai/gpt-oss-120b showing 117B parameters and about 1.6 million downloads last month](../../../assets/images/blog/gpt-oss-120b-api-pricing-cover.png)

*Hugging Face model page for `openai/gpt-oss-120b`, captured 2026-12-21: 117B parameters, 5.1B active, Apache-2.0, 1.6M downloads in the last month.*

That is the short version of every "gpt oss api pricing" search: OpenAI's open-weight models are **free to download and not free to call**. On Poixe AI, **`gpt-oss-120b` lists at $0.15 input / $0.60 output per 1M tokens, which is $0.12 / $0.48 once the 8.0 折 discount is applied**, and **`gpt-5`-class models are actually cheaper** — more on that below.

![Figure 1 from the gpt-oss model card: gpt-oss-120b and gpt-oss-20b versus o3, o3-mini and o4-mini on AIME 2024, AIME 2025, GPQA Diamond, HLE and MMLU](../../../assets/images/blog/gpt-oss-120b-api-pricing-2.png)

*Figure 1 from the official gpt-oss model card (arXiv:2508.10925, August 5, 2025). gpt-oss-120b lands between o3-mini and o4-mini; gpt-oss-20b is competitive despite being 6× smaller.*

## What the two gpt-oss models are

| | gpt-oss-120b | gpt-oss-20b |
|---|---|---|
| Total / active parameters | 117B / 5.1B (MoE) | 21B / 3.6B (MoE) |
| Layers | 36 | 24 |
| Context | 128K | 128K |
| License | Apache 2.0 | Apache 2.0 |
| Runs on | one 80GB GPU (H100 / MI300X) | 16GB of memory |
| Reasoning efforts | low / medium / high | low / medium / high |
| Released | August 5, 2025 | August 5, 2025 |
| Knowledge cutoff | June 2024 | June 2024 |

Both are **text-only**, trained mostly on English STEM and coding data, and use OpenAI's `harmony` response format. The model card puts gpt-oss-120b at 96.6 on AIME 2024 (with tools), 80.1 on GPQA Diamond and 90.0 on MMLU — o4-mini territory, not 2026 frontier territory.

## gpt-oss API pricing per 1M tokens

Prices read from Poixe AI's price feed on **2026-12-21** (level 2000 = 0.8). The list column is the upstream list price, the Poixe column is what a top-up actually pays:

| Model ID | List in / out | Poixe AI in / out (8.0 折) | Cached input |
|---|---|---|---|
| `gpt-oss-120b` | $0.15 / $0.60 | **$0.12 / $0.48** | none listed |
| `gpt-oss-20b` | $0.10 / $0.50 | **$0.08 / $0.40** | none listed |

Worked examples at the discounted rate:

| Traffic | gpt-oss-120b | gpt-oss-20b |
|---|---|---|
| 1M input + 1M output | $0.60 | $0.48 |
| 10M input + 1M output | $1.68 | $1.20 |
| 100M input + 10M output | $16.80 | $12.00 |

Two things to notice. First, the price feed lists several upstream channels for the same model (`cerebras`, `groq`, `fireworks`, `together`, `nebius`, `novita`, plus `azure`, `openai`, `openrouter`, `cli2api`); the `default` route is the one in the table, and the mainstream GPU providers mostly carry the same $0.15/$0.60 list. Second, **the cached-input column is empty for gpt-oss** — there is no separate cache-hit rate to find, so a long system prompt is re-billed at the input rate on every turn.

## How to call it

`gpt-oss-120b` and `gpt-oss-20b` are both live model IDs on `GET https://api.poixe.com/v1/models` (186 IDs checked on 2026-12-21, about 106 of them free). The OpenAI-compatible route:

```bash
curl -s https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "gpt-oss-120b",
    "messages": [
      {"role": "system", "content": "Reasoning: high"},
      {"role": "user", "content": "Which is faster, a H100 or an MI300X, for a 117B MoE at batch 1?"}
    ]
  }'
```

Reasoning effort is set the way OpenAI's model card documents it — `"Reasoning: low"`, `"medium"` or `"high"` in the system message, not a separate API parameter. The same key works on `https://api.poixe.com/v1/responses`, and on the Anthropic Messages protocol at `https://api.poixe.com` (no `/v1`). Top-ups start at $5.

## Is the gpt-oss API free anywhere?

The weights are free (Apache 2.0), and the models are small enough for self-hosting: 120b fits in 80GB of VRAM, 20b in 16GB with OpenAI's MXFP4 quantization. The **hosted API is not free** — that is true on Poixe and on every other provider in the price feed. On Poixe the free pool is a separate set of roughly 106 of 186 models with daily caps; `gpt-oss-120b` and `gpt-oss-20b` carry no `:free` suffix in the live model list, so budget for the per-token price.

## The catch: in December 2026 gpt-oss is not the cheap option

Same feed, same day, default routes:

| Model | List in / out | Poixe in / out | Cache hit |
|---|---|---|---|
| `gpt-oss-120b` | $0.15 / $0.60 | $0.12 / $0.48 | — |
| `gpt-oss-20b` | $0.10 / $0.50 | $0.08 / $0.40 | — |
| `gpt-6-luna` | $0.10 / $0.50 | $0.08 / $0.40 | $0.008 |
| `gpt-5-nano` | $0.05 / $0.40 | $0.04 / $0.32 | $0.004 |
| `qwen3-32b` | $0.27 / $1.10 | $0.216 / $0.88 | — |
| `deepseek-flash` | $0.2985 / $1.194 | $0.239 / $0.955 | $0.005 |
| `gpt-4.1-mini` | $0.40 / $1.60 | $0.32 / $1.28 | $0.08 |

In December 2026 the reason to pick gpt-oss is no longer the bill: **GPT-6 Luna matches gpt-oss-20b's price and GPT-5 nano undercuts gpt-oss-120b while also offering a cache rate**. Pick gpt-oss when you need visible chain-of-thought, full fine-tuning control, on-prem or offline deployment, or a stable 128K-context workhorse you can also run yourself.

## Two small traps

- **Don't show the reasoning text to end users.** The model card says the full chain-of-thought is returned by design and is not intended for display; strip `<|channel|>analysis` blocks before rendering.
- **Don't hit a bare vLLM server without harmony.** Self-hosted gpt-oss needs the harmony chat template from Transformers or `openai-harmony`; a provider-relay call handles this for you.

## Sources

- OpenAI — Introducing gpt-oss (August 5, 2025): https://openai.com/index/introducing-gpt-oss/
- OpenAI — gpt-oss-120b & gpt-oss-20b Model Card, arXiv:2508.10925: https://arxiv.org/abs/2508.10925
- Hugging Face — openai/gpt-oss-120b model card (reasoning levels, harmony format, hardware): https://huggingface.co/openai/gpt-oss-120b
- Poixe AI — model list and `price_v2` snapshot queried 2026-12-21: https://api.poixe.com/v1/models , https://backend.poixe.com/api/tool/price_v2
- Poixe AI — pricing, top-up and base URL docs: https://poixe.com/pricing , https://docs.poixe.com/en/api-reference/introduction/model-naming
