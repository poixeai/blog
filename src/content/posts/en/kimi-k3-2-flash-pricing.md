---
title: "Kimi K3.2 Flash pricing: $0.30/$1.20 per million tokens, $0.006 cached input, and no API ID yet (December 2026)"
pubDatetime: 2026-12-22T03:15:00Z
modDatetime: 2026-12-22T03:15:00Z
description: "Kimi K3.2 Flash is Moonshot's first Flash model: 1M context, native image and video input, priced at $0.30 per million input and $1.20 per million output with cached input at $0.006. It runs in Kimi Code and the Kimi apps today; the API and open weights are promised 'in the coming weeks' — and the Kimi API Platform still has no kimi-k3.2-flash entry."
tags: [kimi, moonshot, api-pricing, model-launch, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/kimi-k3-2-flash-pricing-cover.webp"
---

![Kimi K3.2 Flash title card from Moonshot's launch post](../../../assets/images/blog/kimi-k3-2-flash-pricing-cover.webp)

*Moonshot's official launch card for Kimi K3.2 Flash (kimi.com blog, published 22 December 2026).*

Moonshot published **Kimi K3.2 Flash** on December 22, 2026 — its first "Flash" model, built smaller and aimed at speed and cost rather than at beating the flagship. The headline numbers: a 1M-token context, native image and video input, and an API price of **$0.30 per million input tokens and $1.20 per million output tokens**, with cached input at **$0.006** (Moonshot's own figure: 98% below uncached input).

One catch worth reading before you plan around it: **the API is not open yet.** Moonshot says API access and the open weights are coming "in the coming weeks", and the Kimi API Platform pricing page checked on 22 December still says `kimi-k3.2-flash` "isn't available on the Kimi API Platform yet".

## What Kimi K3.2 Flash costs

All prices are per 1M tokens, list price in USD, from the launch post and the pricing card it published:

| Item | Price per 1M tokens |
|---|---|
| Input (cache miss) | $0.30 |
| Output | $1.20 |
| Cached input | $0.006 |
| 5-minute cache write | $0.30 |
| 1-hour cache write | $0.60 |

The text of the post lists input, output and cached input; the two cache-write rows come from the pricing card published with it. The arithmetic that matters for agent work is the cache line: at $0.006, a 90%-cached 1M input bill drops from $0.30 to about $0.03.

## Cost per million vs. what you already run

Worked with the list prices, 1M input + 1M output per job:

| Model | Input / output per 1M | 1M in + 1M out | 1M in at 90% cached + 1M out |
|---|---|---|---|
| Kimi K3.2 Flash | $0.30 / $1.20 | $1.50 | $1.24 |
| Kimi K3.1 Pro | $2 / $10 | $12.00 | $10.38 (cache-hit $0.20) |
| DeepSeek-V4.1-Flash-1214 (peak) | $0.30 / $1.20 | $1.50 | — |
| DeepSeek-V4.1-Flash-1214 (off-peak) | $0.15 / $0.60 | $0.75 | — |

So Kimi priced its Flash tier at DeepSeek's *peak* rate, not its off-peak one — roughly 8× cheaper per job than Kimi's own K3.1 Pro. Moonshot is explicit that this is not a frontier model: K3.1 Pro "is still stronger on more demanding tasks," and "a performance gap remains between K3.2 Flash and other frontier models." The intended pattern is K3.1 Pro as orchestrator, Flash as the parallel executor for codebase exploration, testing and verification.

## Where you can run it on 22 December

| Surface | Status |
|---|---|
| Kimi.com and the Kimi app (iOS, Android, HarmonyOS) | Rolling out, up to 12 hours |
| Kimi Work desktop (Windows, macOS) | Rolling out |
| Kimi Code | Select Kimi K3.2 Flash with `/model` |
| Kimi API Platform | Not available — pricing page says to contact sales; no public model ID |
| Open weights | Promised "shortly", no date or licence |
| Poixe AI | Not listed: 186 IDs in `/v1/models`, none for K3.2 Flash |

Moonshot also says the model was "adapted and optimized" on several chips, including **Huawei Ascend 950DT** and **T-Head Zhenwu M890** — a detail that matters for anyone watching domestic accelerator supply, though it says nothing about which chips trained the model.

## The benchmark table, and what it does not say

![Kimi K3.2 Flash benchmark results table from the launch post](../../../assets/images/blog/kimi-k3-2-flash-pricing-2.webp)

*Kimi's own benchmark table from the launch post: 32 rows, all at "max" reasoning effort.*

The comparison table runs K3.2 Flash against DeepSeek-V4.1-Flash-1214, MiniMax M4, GPT 6.2 Sol and Claude Opus 5.5. The wins are in agentic and document work: **APEX-Agents 76.2** (Opus 5.5: 73.5), **AutomationBench-AA 76.0** (Opus 5.5: 64.7), **GDP.pdf v1.1 49.0** (GPT 6.2 Sol: 44.8). The losses are where you would expect a cheap model to lose: **Terminal-Bench 4.1 60.6** vs 66.4 for Opus 5.5, **SWE-marathon v1.2 48.3** vs 72.5.

Read it as vendor data: some rows are internal Kimi benchmarks, the coding runs used the Claude Code harness, and a few competitor scores are lifted from MiniMax's own blog. No independent reproduction exists yet.

## Moonshot's own list of sharp edges

- **Over-explaining.** Moonshot's words: "Sometimes you ask for a sentence and get an essay." Specify length in the prompt.
- **Overthinking at `Max`.** It recommends `Low` or `High` for everyday work and `Max` only for the hardest tasks.
- **Scope overreach.** The model "may occasionally explore files or directories outside the scope of a task" — set boundaries in the prompt or `AGENTS.md`, plus sandboxing, directory permissions or approval controls. Take this one literally if you let it run as an agent.

## While the API is closed: the Kimi models on Poixe today

Poixe AI's `/v1/models` returned 186 IDs on 22 December 2026, and `kimi-k3.2-flash` was not one of them. The Kimi models that are listed, with the flat 20% discount (×0.8) applied:

| Model ID | List in / out per 1M | Poixe in / out per 1M |
|---|---|---|
| kimi-k2.7-code | $0.96 / $3.97 | $0.77 / $3.18 |
| kimi-k2.7-code-highspeed | $1.91 / $7.94 | $1.53 / $6.35 |
| kimi-k2.6 | $0.96 / $3.97 | $0.77 / $3.18 |
| kimi-k2.5 | $0.59 / $3.09 | $0.47 / $2.47 |

Two migration traps: Moonshot plans to retire the **entire K2 series by the end of December 2026**, so the K2 IDs above are short-term stopgaps; and `kimi-k3` still appears in Poixe's model list even though Moonshot retired K3 in the app and Kimi Code on December 18. Poixe's Anthropic-compatible entry point is `https://api.poixe.com` (no `/v1`), OpenAI-compatible is `https://api.poixe.com/v1`, top-ups start at $5.

## FAQ

**Is Kimi K3.2 Flash free?** No free API tier was announced. The launch post lists paid rates only, and the API is not open yet.

**When can I call it?** Moonshot says "in the coming weeks" for both the API and open weights, with no date. Do not hardcode a model ID until it shows up: the pricing page on 22 December still had no API entry for it.

**What is the cached input price?** $0.006 per 1M tokens, 98% below the $0.30 cache-miss rate, with 5-minute cache writes at $0.30 and 1-hour writes at $0.60.

## Sources

- [Kimi blog: Meet Kimi K3.2 Flash, Our First Flash Model for Everyday Work](https://www.kimi.com/en/blog/kimi-k3-2-flash) (published 22 December 2026)
- [Kimi API Platform: Model Inference Pricing](https://platform.kimi.ai/docs/pricing/chat) (checked 22 December 2026: `kimi-k3.2-flash` not available yet)
- [Kimi API Platform: K2 series retirement notice](https://platform.kimi.ai/docs/pricing/chat)
- [Poixe AI model list](https://api.poixe.com/v1/models) (186 IDs) and [pricing](https://poixe.com/pricing), checked 22 December 2026
- [DeepSeek-V4.1-Flash-1214 peak/off-peak rates on Poixe blog](https://poixeai.github.io/blog/posts/en/deepseek-v4-1-flash-1214-api/)
