---
title: "Artificial Analysis Intelligence Index v5.1: all scores fell ~3 points, Claude Fable 5.2 still leads (December 2026)"
pubDatetime: 2026-12-20T10:40:00Z
modDatetime: 2026-12-20T10:40:00Z
description: "On December 18, 2026 Artificial Analysis replaced CritPt v2 with FrontierPhysics in its Intelligence Index. Average scores dropped ~3 points, Claude Fable 5.2 (max) leads at 62 ahead of GPT-6.3 Astra (max) at 61, and cost per task ranges from $0.09 to $32.63. Full table, plus the same models at official price × 0.8 on Poixe."
tags: [benchmark, artificial-analysis, claude, gpt, pricing]
draft: false
ogImage: "../../../assets/images/blog/artificial-analysis-intelligence-index-v5-1-cover.jpg"
---

![Artificial Analysis Intelligence Index v5.1 cover](../../../assets/images/blog/artificial-analysis-intelligence-index-v5-1-cover.jpg)

*Official cover for Intelligence Index v5.1, published by Artificial Analysis on December 18, 2026.*

Artificial Analysis shipped Intelligence Index **v5.1** on December 18, 2026. Nothing about the models changed — a benchmark did. The hard physics subset of CritPt v2 was retired and replaced by **FrontierPhysics**, a 54-task agentic physics-research test from BenchFlow, and every model's score slid by roughly three points on average. The top three kept their order. Here is what changed, the new table, and what a task actually costs.

![Intelligence Index v5.1 bar chart](../../../assets/images/blog/artificial-analysis-intelligence-index-v5-1-2.png)

*The v5.1 launch chart: Claude Fable 5.2 (max) 62, GPT-6.3 Astra (max) 61, Gemini 4 Neon (xhigh) 59. Screenshot of the Artificial Analysis launch article, 2026-12-20.*

## What changed in v5.1

The index still has nine evaluations across four equally weighted categories (25% each), and the weights did not move. Three tests changed, together 20% of the score:

| Change | What it is | Weight |
|---|---|---|
| CritPt v2 (Hard Subset) → FrontierPhysics | 54 private tasks across 9 physics domains, written by physicists; the agent reviews literature, runs simulations and submits a manuscript; 3 runs per task | 10% |
| AutomationBench-AA 1.0.6 → 1.5 | 100 hardened private tasks from Zapier, each run three times | 5% |
| GDP.pdf → v1.1 | Now agentic: models work on the original PDF and agentic judges grade each attempt | 5% |

## Why every score went down

The swap is not a cosmetic one. On the old CritPt v2 (Hard Subset) the best model scored **77%**; on FrontierPhysics the best score is **35.2%**, set by GPT-6.3 Astra (max), with Claude Fable 5.2 (max) at 32.9%. Put a harder paper in the same 10% slot and every weighted average falls — the models did not get worse.

Gemini 4 Carbon (high) shows it most plainly among the leaders: it went from **60 to 55**, because it scored 69% on CritPt v2 but 12.7% on FrontierPhysics.

## The v5.1 table

| Rank | Model (effort) | Intelligence Index |
|---|---|---|
| 1 | Claude Fable 5.2 (max) | **62** |
| 2 | GPT-6.3 Astra (max) | **61** |
| 3 | Gemini 4 Neon (xhigh) | **59** |
| 4= | Claude Opus 5.5 (max) | 55 |
| 4= | Gemini 4 Carbon (high) | 55 |
| 6 | GPT-6.2 Sol (max) | 54 |

Leading open weights: **Kimi K3.1 Pro** at 43 (commercial use restricted), now 19 points behind the leader instead of 18; **DeepSeek V4.1 Flash 1214 (max)** at 38 is the top permissively licensed model; Mistral 5 Flash (max) 37; Amazon Ergo 35. The open-weights gap is widest on FrontierPhysics: Kimi K3.1 Pro scores 5.0% against Astra's 35.2%.

On the upgraded tests, Gemini 4 Neon (xhigh) tops AutomationBench-AA 1.5 at 89.3%, and Kimi K3.1 Pro tops GDP.pdf v1.1 at 50.6% all-pass.

## Score is not the bill: $0.09 to $32.63 per task

Artificial Analysis also publishes a weighted average cost per index task, built from input, cache, reasoning and answer token prices:

| Model | Score | Cost per task (list) | Same × 0.8 |
|---|---|---|---|
| Claude Fable 5.2 (max) | 62 | $32.63 | $26.10 |
| GPT-6.3 Astra (max) | 61 | $8.06 | $6.45 |
| Gemini 4 Neon (xhigh) | 59 | $7.52 | $6.02 |
| Claude Fable 5.2 (medium) | 54 | $4.61 | $3.69 |
| GPT-6.2 Sol (max) | 54 | $1.14 | $0.91 |
| Muse Ember 1.1 (max) | 37 | $0.09 | — |
| GLM-5.4 (max) | 37 | $6.62 | — |

The spread between the cheapest and the most expensive task in that table is about **360×**. Fable 5.2 (max) and Astra (max) score 62 and 61, but Astra costs 75% less per task. And two models at 37 points — Muse Ember 1.1 and GLM-5.4 — differ by more than 70× in price. The right-hand column is the same list cost multiplied by 0.8, which is the platform discount Poixe applies to official list prices; it scales proportionally only if the token mix is unchanged.

## What these models cost on Poixe

Poixe bills in three steps: official list cost → platform discount → deduct from the USD balance. On 2026-12-20 the discount is 8.0折 (× 0.8), and its `/v1/models` list contained 186 ids:

| Model id | List in / out (1M) | Poixe in / out (1M) |
|---|---|---|
| `claude-fable-5-2` | $8 / $40 | $6.40 / $32.00 |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 |
| `gemini-4-neon` | $3 / $15 | $2.40 / $12.00 |
| `claude-opus-5-5` | $4 / $20 | $3.20 / $16.00 |
| `gemini-4-carbon` | $4 / $20 | $3.20 / $16.00 |
| `gpt-6.2-sol` | $2 / $10 | $1.60 / $8.00 |
| `deepseek-v4-flash` | $0.2985 / $1.194 | $0.24 / $0.96 |

Several models in the AA table are not in that snapshot: it lists `kimi-k3` but not Kimi K3.1 Pro, and no Mistral 5 Flash, Muse Ember 1.1, Amazon Ergo or GLM-5.4. Top-ups start at $5.

## How to read version jumps

Do not compare a v5.0.2 score quoted by a vendor with a v5.1 number on this page: the index has been rebuilt several times (v5.0, v5.0.1, v5.0.2, v5.1 in two months), and each rebuild resets the comparison. Within v5.1, the useful questions are the ones Artificial Analysis puts on the same chart: score per dollar, and how the model does on the specific test that matters to you.

## Sources

- [Announcing Artificial Analysis Intelligence Index v5.1](https://artificialanalysis.ai/articles/artificial-analysis-intelligence-index-v5-1) — Artificial Analysis, December 18, 2026
- [Intelligence Benchmarking methodology](https://artificialanalysis.ai/methodology/intelligence-benchmarking) and [FrontierPhysics evaluation page](https://artificialanalysis.ai/evaluations/frontierphysics)
- [Poixe Docs — Model Pricing](https://docs.poixe.com/en/docs/models-pricing/pricing) — three-step billing and 8.0折 discount
- Poixe live checks on 2026-12-20: `GET https://api.poixe.com/v1/models` → 186 ids; price API rows `claude/default/claude-fable-5-2` 8 / 0.2 / 40, `chatgpt/default/gpt-6.3-astra` 8 / 0.4 / 40, `gemini/default/gemini-4-neon` 3 / 0.15 / 15, `claude/default/claude-opus-5-5` 4 / 0.2 / 20, `gemini/default/gemini-4-carbon` 4 / 0.2 / 20, `chatgpt/default/gpt-6.2-sol` 2 / 0.1 / 10, `deepseek/default/deepseek-v4-flash` 0.2985 / 0.006 / 1.194, all with discount 0.8
