---
title: "GPT-6.2 Sol API pricing: $2/$10 per million, $4.28 per Modal-Bench task, and 20% off on Poixe (December 2026)"
pubDatetime: 2026-12-22T21:10:00Z
modDatetime: 2026-12-22T21:10:00Z
description: "GPT-6.2 Sol API price: $2.00 input, $0.10 cached input, $10.00 output per 1M tokens, 1.05M context, 128K max output. Above 272K input tokens the whole request jumps to $4/$15. Cost per task, the model IDs you can mix up, and Poixe AI's 8折 price ($1.60/$8.00)."
tags: [openai, gpt-6-2-sol, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/gpt-6-2-sol-api-pricing-cover.png"
---

![GPT-6.2 Sol model page on OpenAI's developer docs](../../../assets/images/blog/gpt-6-2-sol-api-pricing-cover.png)

*OpenAI's official model page for GPT-6.2 Sol, `gpt-6.2-sol`. Captured 2026-12-23.*

GPT-6.2 Sol is the model OpenAI calls its "go-to model for everyday work, from coding to powering agents at scale" — model ID `gpt-6.2-sol`, 1,050,000-token context, **$2.00 input / $10.00 output per million tokens**. It also became the landing spot for ChatGPT and Codex users on December 23, when GPT-5.6 Sol was retired there.

So the two questions that fill Google's autocomplete are simple: what does it cost per token, and what does one task cost in practice? Short answers: **$2/$10, or $1.60/$8.00 on Poixe AI at the current 8 折 platform discount**, and roughly **$4.28 per task** in Modal's public agent benchmark.

## GPT-6.2 Sol official pricing (per 1M tokens)

| Item | Price | Note |
|---|---:|---|
| Input (≤272K prompt) | $2.00 | text and image input |
| Cached input | $0.10 | 5% of input |
| Cache write, 30-minute retention | $2.50 | 1.25x input |
| Cache write, 12-hour retention | $5.00 | 2.5x input |
| Output | $10.00 | reasoning tokens bill here |
| Long-context input (>272K prompt) | $4.00 | 2x, applied to the whole request |
| Long-context cached input | $0.20 | 2x |
| Long-context output (>272K prompt) | $15.00 | 1.5x, applied to the whole request |

The speed and service tiers are separate rows on OpenAI's pricing page:

| Tier | Input | Output | Cached input |
|---|---:|---:|---:|
| Batch | $1.00 | $5.00 | $0.05 |
| Standard | $2.00 | $10.00 | $0.10 |
| Fast (was Priority) | $4.00 | $20.00 | $0.20 |
| Ultrafast | $6.00 | $30.00 | $0.30 |

Ultrafast's 3x rate is promotional through February 28, 2027; from March 1 it costs 6x Standard. GPT-6.2 Sol also gets the discounted background completion windows that OpenAI lists for the GPT-6 family: 30% off for the 2-hour window and 40% off for the 8-hour window on eligible background requests. Batch only — these models do not support Flex.

![OpenAI pricing page, Flagship models table with the gpt-6.2-sol row](../../../assets/images/blog/gpt-6-2-sol-api-pricing-2.png)

*OpenAI's pricing page, Standard / Short context view, 2026-12-23: `gpt-6.2-sol` at $2.00 input, $10.00 output, $0.10 cached input.*

## What it costs on Poixe AI

Poixe AI's billing is "official price first, then the platform discount". The current platform discount is 8 折 (20% off), so every figure above scales by 0.8:

| Item | OpenAI | Poixe (8 折) |
|---|---:|---:|
| Input | $2.00 | $1.60 |
| Cached input | $0.10 | $0.08 |
| Cache write 30m | $2.50 | $2.00 |
| Cache write 12h | $5.00 | $4.00 |
| Output | $10.00 | $8.00 |
| Long-context input (>272K) | $4.00 | $3.20 |
| Long-context output (>272K) | $15.00 | $12.00 |

`gpt-6.2-sol` is live in Poixe's `/v1/models` list (188 model IDs on 2026-12-23), and the price snapshot from `backend.poixe.com/api/tool/price_v2` on the same day shows input 2 / cache 0.1 / cache_write 2.5 / cache_write_12h 5 / output 10 with the 0.8 multiplier — the discounted numbers above. Poixe's own docs note that topped-up balances lock in the discount at top-up time, and the platform can adjust it at your next top-up.

## What one task actually costs

Per-token math is only useful once you plug in real token counts. Three typical coding-agent requests, priced at official Standard rates and at Poixe's 8 折:

| Workload | Tokens | Official | Poixe |
|---|---|---:|---:|
| One cached coding turn | 100K in (80K cached) + 3K out | $0.078 | $0.0624 |
| Whole-repo read that crosses 272K | 300K in + 5K out | $1.275 | $1.02 |
| Long agent run | 1M in + 10K out | $4.15 | $3.32 |

The last row lands right next to the only publicly measured number we have: Modal's agent benchmark (Modal-Bench) reports **GPT-6.2 Sol at 83.6 ± 6.6 with a cost of $4.28 per task** over 15 minutes, using the Codex harness at medium reasoning effort. That is the number to quote when someone asks "what does GPT-6.2 Sol cost per task": it is 2.25x cheaper per task than GPT-6 Astra ($9.64, score 74.7) and cheaper than GPT-6.1 Sol ($4.93, score 77.4) while scoring higher. Note that GPT-6.3 Astra, at 2.5x the token price, still came out cheaper per task on that board ($3.75) because it finished in 8 minutes at low effort — per-token price and per-task cost are not the same ranking.

## How to call it

Model ID: `gpt-6.2-sol` (no alias needed, no date suffix). Supported endpoints on OpenAI: `v1/chat/completions` and `v1/responses`, plus Batch; no fine-tuning. On Poixe, base URL `https://api.poixe.com/v1`:

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "gpt-6.2-sol",
    "messages": [{"role": "user", "content": "Summarize this changelog in 3 bullets: ..."}],
    "max_tokens": 500
  }'
```

Limits to respect: 1,050,000 context window, 922,000 max input tokens, 128,000 max output tokens, knowledge cutoff June 1, 2026, text and image input, reasoning tokens supported. In the Responses API it supports hosted tools like web search, file search, code interpreter, computer use, MCP and tool search.

## Four things that go wrong

**1. The 272K cliff is retroactive.** OpenAI's pricing page spells it out: above 272,000 input tokens, Long rates apply to *all* input and output tokens in that request. The 300K + 5K request above bills $1.275 instead of $0.65 at short rates — you pay double for the first 272K too, not just the overflow.

**2. `reasoning effort: none` is rejected.** The model page says the API refuses requests that set reasoning effort to `none`. Scripts that "turn thinking off" for other models will hard-error here.

**3. The IDs are a minefield.** Poixe's list carries `gpt-6-sol`, `gpt-6.1-sol`, `gpt-6.2-sol` and `gpt-5.6-sol` side by side, all at $2/$10 input/output. The cached-input rate is not identical (older `gpt-6-sol` is $0.20, 6.1 and 6.2 are $0.10), and a config pinned to "the cheapest GPT-6 Sol" can quietly run last quarter's model.

**4. Fast and Ultrafast are multipliers, not defaults.** Fast doubles everything; Ultrafast triples it until February 28, 2027 and then jumps to 6x. On a 1M-token run that is the difference between $4 and $15.

## FAQ in one line each

- **Is GPT-6.2 Sol free?** No. There is no free tier for it on OpenAI's API, and it is not one of the free models on Poixe — the $2/$10 (or $1.60/$8.00) rate applies.
- **Is it the same price as GPT-5.6 Sol?** No. GPT-5.6 Sol is $5/$30; GPT-6.2 Sol is $2/$10, 2.5x cheaper on input and 3x on output.
- **Does it replace GPT-5.6 Sol in ChatGPT/Codex?** Yes for those surfaces from December 23, 2026 — affected threads switch to `gpt-6.2-sol`. The API does not automatically retire `gpt-5.6-sol`, which is still in Poixe's model list.
- **Can I use it with Claude Code or Codex CLI?** Only through an OpenAI-compatible endpoint; both tools accept a custom base URL, so `https://api.poixe.com/v1` plus the model ID works.

## Sources

- [OpenAI API docs — GPT-6.2 Sol model page](https://developers.openai.com/api/docs/models/gpt-6.2-sol) (pricing, context limits, endpoints, rate limits; read 2026-12-23)
- [OpenAI API docs — Pricing](https://developers.openai.com/api/docs/pricing) (Standard/Fast/Ultrafast/Batch tables, 272K long-context note, background discounts)
- [Modal-Bench leaderboard](https://modal.com/benchmark) (GPT-6.2 Sol: score 83.6 ± 6.6, cost $4.28, 15m, read 2026-12-23)
- [Poixe AI pricing](https://poixe.com/pricing) and [Poixe Docs — 模型价格](https://docs.poixe.com/cn/docs/models-pricing/pricing) (platform discount, billing order)
- [Poixe API model list](https://api.poixe.com/v1/models) and `backend.poixe.com/api/tool/price_v2` (snapshot 2026-12-23)
- [OpenAI model release notes](https://learn.chatgpt.com/docs/changelog) (GPT-5.6 Sol retirement in ChatGPT/Codex, effective 2026-12-23)
