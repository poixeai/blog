---
title: "MiniMax M4 API pricing: $0.80 in / $3.10 out, and it just topped Fireworks' open-weight index (December 2026)"
pubDatetime: 2026-12-19T12:10:00Z
modDatetime: 2026-12-19T12:10:00Z
description: "MiniMax M4 is now on Fireworks serverless at $0.80/$3.10 per million tokens and ranks first among open-weight models on Fireworks' Specialized Intelligence Index. Official pricing, benchmark numbers, and what it costs through a relay."
tags: [minimax, model-release, pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/minimax-m4-fireworks-pricing-cover.webp"
---

![MiniMax M4 key art from the official MiniMax blog](../../../assets/images/blog/minimax-m4-fireworks-pricing-cover.webp)

*MiniMax M4 key art from the official announcement (minimax.io, 2026-12-04).*

MiniMax's flagship M4 landed on Fireworks' serverless tiers on December 16, and the numbers are unusually good for an open-weight model: first among open-weight models on Fireworks' Specialized Intelligence Index, sixth of 29 overall, and the cheapest model per task in the top ten. Chinese outlets picked the story up on December 18; if you're deciding whether to switch a workflow over, here's the pricing and benchmark picture in one place.

## What MiniMax M4 actually is

From MiniMax's own release blog (published December 4):

| Spec | Value |
|---|---|
| Total parameters | 2.74 trillion |
| Active parameters per token | 66 billion |
| Architecture | Natively multimodal sparse MoE |
| Context window | 1 million tokens |
| Attention | MSA2 (MiniMax Sparse Attention 2) in all 68 attention layers |
| Availability | MiniMax platform API, Fireworks serverless (Standard + Priority) |

M4 also leans on **MFlashKV**, a system that parks most of the KV cache on NVMe SSDs instead of HBM. MiniMax published the KV-cache engineering details separately on December 7; for API users the practical takeaway is only that long-context sessions are supposed to get cheaper to serve, not that you need to care about the storage layer.

The model accepts images and tool calls out of the box — Fireworks lists function calling and image input as supported, with no fine-tuning or embeddings.

## Benchmark numbers (Fireworks SII, 2026-12-16)

Fireworks' Specialized Intelligence Index is built from benchmark tasks written by industry partners, and these are the four professional-work results published alongside the launch:

| Benchmark | M4 score | Rank | Cost per task | Comparison |
|---|---|---|---|---|
| LAB: Contracts | 13.3% all-pass (90.3% criteria) | 2nd of 21 | $1.95 | Gemini 4 Carbon 14.0%; Grok 4.7 13.0% at $5.01 |
| τ³-Banking | 53.8 | 6th of 27 | $0.16 | GPT-6.3 Astra 53.6 at $1.62 |
| CorporateBench | 76.2 | 6th of 18 | $0.37 | Within 1.4 pts of Gemini 3.8 Flash at $1.18 |
| RedlineBench | 55.4 | 2nd of 16 | $0.82 | GPT-6 Astra max reasoning 62.8 at $9.26 |

Read the cost column carefully: M4 usually isn't first on the board — it lands within a point or two of the leaders at roughly a tenth of their cost per attempt. On τ³-Banking it sits 0.2 points behind GPT-6.3 Astra for $0.16 versus $1.62.

## What M4 costs

MiniMax's official pricing page and the Fireworks tiers line up, with one wrinkle to watch:

| Tier | Input /M | Cached input /M | Output /M |
|---|---|---|---|
| MiniMax official · M4 | $0.80 | $0.05 | $3.10 |
| MiniMax official · M4 Highspeed | $1.60 | $0.10 | $6.20 |
| US hosting by partners · M4 | $1.20 | $0.075 | $4.65 |
| Fireworks serverless · Standard | $0.80 | $0.05 | $3.10 |
| Fireworks serverless · Priority | $1.20 | $0.075 | $4.65 |

So the cheap tier is $0.80 in, $3.10 out on both MiniMax's own API and Fireworks Standard. The $1.20/$4.65 combination is the priority/US-hosted version — same model, higher price for faster or local-to-US serving. Highspeed runs 2–3× faster output at double the per-token price.

![MiniMax M4 launch banner on the Fireworks blog](../../../assets/images/blog/minimax-m4-fireworks-pricing-2.png)

*Fireworks announced M4 as one of the first inference platforms to serve it (Fireworks blog, 2026-12-16).*

## How to call it

On Fireworks, both Standard and Priority serverless tiers expose the full 1M-token context with image input and tool use, and the API is OpenAI-compatible, so an existing client only needs a new base URL and model name:

```bash
curl https://api.fireworks.ai/inference/v1/chat/completions \
  -H "Authorization: Bearer $FIREWORKS_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"fireworks/minimax-m4","messages":[{"role":"user","content":"hi"}]}'
```

## Not on Poixe yet — what to use meanwhile

Poixe AI's `/v1/models` on 2026-12-19 listed 186 IDs and none of them were MiniMax, so M4 isn't available through a Poixe key today. If you need a professional-work model this week and want the same benchmark field at 80% of official list price, these are the comparable options that are live:

| Model ID | Poixe price (in / out) | Why it's the stand-in |
|---|---|---|
| `gemini-4-carbon` | $3.20 / $16.00 | Tops LAB: Contracts at 14.0%, ahead of M4 |
| `gpt-6.3-astra` | $6.40 / $32.00 | τ³-Banking 53.6, effectively tied with M4 |
| `gemini-3.8-flash` | $0.60 / $3.00 | 1.4 points behind M4 on CorporateBench, a third of the price |
| `grok-4.7` | $1.60 / $4.80 | LAB: Contracts 13.0% on the same task |
| `deepseek-v4-flash` | free tier | Free tier for tries that don't need frontier scores |

When M4 does show up on Poixe it will use the same OpenAI-compatible endpoint (`https://api.poixe.com/v1`), so it's worth checking the list every so often:

```bash
curl https://api.poixe.com/v1/models | grep -i minimax
```

## Sources

- MiniMax M4 release blog (2026-12-04): https://www.minimax.io/blog/m4
- MiniMax API pricing overview: https://platform.minimax.io/docs/pricing/overview
- Fireworks blog, MiniMax M4 (2026-12-16): https://fireworks.ai/blog/minimax-m4-fireworks
- Fireworks model page: https://fireworks.ai/models/fireworks/minimax-m4
- MiniMax MFlashKV blog (2026-12-07): https://www.minimax.io/blog/mflashkv-open
- Poixe AI models: https://api.poixe.com/v1/models · pricing: https://poixe.com/pricing
