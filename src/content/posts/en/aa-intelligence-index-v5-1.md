---
title: "Artificial Analysis Intelligence Index v5.1: the new top 10, the open-weights gap and cost per task (December 2026)"
pubDatetime: 2026-12-19T03:20:00Z
modDatetime: 2026-12-19T03:20:00Z
description: "Artificial Analysis published Intelligence Index v5.1 on December 18, 2026. Claude Fable 5.2 and GPT-6.3 Astra still lead, Kimi K3.1 Pro leads open weights at 43, scores fell ~3 points after FrontierPhysics replaced CritPt, and cost per task now separates the models more than the score does."
tags: [benchmarks, artificial-analysis, llm-models, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/aa-intelligence-index-v5-1-cover.jpg"
---

![Artificial Analysis Intelligence Index v5.1 cover](../../../assets/images/blog/aa-intelligence-index-v5-1-cover.jpg)

*Artificial Analysis Intelligence Index v5.1 cover image (2026-12-18).*

Artificial Analysis refreshed its flagship leaderboard on **December 18, 2026**. The headline: the podium is unchanged, the scores are lower, and the distance between the best closed models and the best open-weights model grew by a point. If you pick models by benchmark ranking, here is what actually changed in v5.1 and what each model costs to run a task.

![Artificial Analysis Intelligence Index v5.1 article and chart](../../../assets/images/blog/aa-intelligence-index-v5-1-2.png)

*The v5.1 results section (captured 2026-12-19): bar chart, the six headline models and the changelog.*

## What changed in v5.1

The index still weighs four categories at 25% each, but the evaluations inside them were updated:

| Category (25% each) | Evaluations | Weight |
|---|---|---|
| Knowledge Work | AA-Briefcase 15%, AutomationBench-AA 1.5 5%, GDP.pdf v1.1 5% | 25% |
| Coding | FrontierCode-AA 2.0 15%, Terminal-Bench 4.1 10% | 25% |
| Science | Terminal-Bench-Science 15%, FrontierPhysics 10% | 25% |
| General | AA-Omniscience v1.1 accuracy 10% + non-hallucination 5%, HLE-Diamond 10% | 25% |

Two evaluations were upgraded (AutomationBench-AA 1.5, GDP.pdf v1.1) and one was replaced: **CritPt v2 (Hard Subset) is out, FrontierPhysics is in**. That single swap is why average scores dropped by roughly 3 points — the best FrontierPhysics score is 35.2%, versus 77% on CritPt v2. Gemini 4 Carbon (high) took the biggest hit among the top 10, falling from 60 to 55 because it scored 12.7% on FrontierPhysics after 69% on CritPt.

## The new top 10

v5.1 uses 9 evaluations and produces one number per model:

| Rank | Model | v5.1 score |
|---|---|---|
| 1 | Claude Fable 5.2 (max) | 62 |
| 2 | GPT-6.3 Astra (max) | 61 |
| 3 | Gemini 4 Neon (xhigh) | 59 |
| 4= | Claude Opus 5.5 (max) | 55 |
| 4= | Gemini 4 Carbon (high) | 55 |
| 6 | GPT-6.2 Sol (max) | 54 |
| 7 | Claude Sonnet 5 (max) | 52 |
| 8 | Gemini 4 Flash (max) | 50 |

The ordering of the top three matches v5.0.2 — Claude Fable 5.2 leads GPT-6.3 Astra by a single point, and Gemini 4 Neon is two points behind. Notably, four of the eight listed models are run at `max` reasoning effort, which is the slowest and most expensive setting; the default configurations most apps use score lower.

## Open weights: Kimi leads, the gap widens

| Open-weights model | Score | Gap to No. 1 |
|---|---|---|
| Kimi K3.1 Pro | 43 | 19 points (18 in v5.0.2) |
| DeepSeek V4.1 Flash 1214 (max) | 38 | 24 points |
| Mistral 5 Flash (max) | 37 | 25 points |
| Amazon Ergo | 35 | 27 points |

Kimi K3.1 Pro remains the best open-weights model, but the 19-point gap to Claude Fable 5.2 is one point wider than the 18-point gap in v5.0.2. On GDP.pdf v1.1, Kimi K3.1 Pro actually leads all models at 50.6% all-pass, ahead of Muse Wonder Full (max) at 50.0%, Mistral 5 Flash (max) at 47.8% and GPT-6.3 Astra (max) at 47.6% — so open weights are still competitive on document-heavy knowledge work, just not on the composite.

## Cost per task: where the real spread is

Artificial Analysis also plots intelligence against **cost per task**. Four labs sit on the Pareto frontier; OpenAI holds 7 of the 10 frontier points across GPT-6.2 Sol and GPT-6.3 Astra runs. The five named points show how wide the price range is for a single point of score:

| Model | Score | Cost per task |
|---|---|---|
| Claude Fable 5.2 (max) | 62 | $32.63 |
| GPT-6.3 Astra (max) | 61 | $8.06 |
| Gemini 4 Neon (xhigh) | 59 | $7.52 |
| GPT-6.2 Sol (max) | 54 | $1.14 |
| Muse Ember 1.1 (max) | 37 | $0.09 |

A point of score costs anywhere from a few cents to several dollars depending on the model, which is why "best benchmark" and "best value" are different questions.

## What it costs on one API key

If you want to try these models without opening accounts with four labs, Poixe AI serves them behind one OpenAI-compatible endpoint (`https://api.poixe.com/v1`, Anthropic Messages at `https://api.poixe.com` without `/v1`). The platform lists 185 models, about 106 of them free, charges 8 折 (20% off) official list prices and starts at $5. Here are the v5.1 models it carries and their per-million-token rates on 2026-12-19:

| Model ID | Input (8 折) | Output (8 折) | v5.1 score |
|---|---|---|---|
| `claude-fable-5-2` | $6.40 | $32.00 | 62 |
| `gpt-6-3-astra` | $6.40 | $32.00 | 61 |
| `gemini-4-neon` | $2.40 | $12.00 | 59 |
| `claude-opus-5-5` | $3.20 | $16.00 | 55 |
| `gpt-6-2-sol` | $1.60 | $8.00 | 54 |
| `gemini-4-hydrogen` | $1.20 | $6.00 | 50 |
| `kimi-k3` | $2.35 | $11.77 | — |
| `deepseek-v4-flash` | $0.24 | $0.96 | 38 |

Three models in the v5.1 tables — Gemini 4 Carbon, Mistral 5 Flash and Amazon Ergo — are not in the model list as of December 19, and the open-weights leader is listed as older `kimi-k3` rather than K3.1 Pro. For most reading and coding workloads, `gpt-6-2-sol` (54 at $1.60/$8.00) or `gemini-4-hydrogen` (50 at $1.20/$6.00) captures most of the top-model score at a fraction of the `max`-effort price. If you only need a cheap daily driver, `deepseek-v4-flash` at $0.24 input is the same model AA scored 38 in its max setting.

## Sources

- Artificial Analysis, Announcing Artificial Analysis Intelligence Index v5.1 (December 18, 2026) — https://artificialanalysis.ai/articles/artificial-analysis-intelligence-index-v5-1
- Artificial Analysis Intelligence Index leaderboard — https://artificialanalysis.ai/evaluations/artificial-analysis-intelligence-index
- Artificial Analysis, Intelligence Benchmarking methodology — https://artificialanalysis.ai/methodology/intelligence-benchmarking
- Poixe AI model list — https://api.poixe.com/v1/models
- Poixe AI pricing — https://poixe.com/pricing
- Poixe AI docs, base URL — https://docs.poixe.com/en/api-reference/introduction/base-url
