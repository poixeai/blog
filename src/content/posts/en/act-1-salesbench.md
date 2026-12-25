---
title: "ACT-1: a GLM-5.3-Flash fine-tune tops SalesBench at $0.033 a task, 1/29th the cost of GPT-6.3 Astra (December 2026)"
pubDatetime: 2026-12-25T00:20:00Z
modDatetime: 2026-12-25T00:20:00Z
description: "Actively AI released ACT-1 on 24 December 2026, a sales-specialised model post-trained on GLM-5.3-Flash. It scores 58.04% on SalesBench, #1 of 30 models and 0.8 points above GPT-6.3 Astra, at about $0.033 per task. Here is the benchmark, the training recipe, and what it does not prove."
tags: [act-1, salesbench, fine-tuning, open-weights]
draft: false
ogImage: "../../../assets/images/blog/act-1-salesbench-cover.png"
---

![Actively Research's ACT-1 announcement, with the SalesBench score-versus-cost chart](../../../assets/images/blog/act-1-salesbench-cover.png)

*The ACT-1 research report's Figure 1: score versus list-price cost per task (log scale) across 275 tasks. Screenshot of research.actively.ai/act-1, 25 December 2026.*

A small, task-specific model took first place on a 30-model benchmark — against every GPT, Claude and Gemini model Actively AI cared to run — while costing about **$0.033 per task**. Its competitor in second place, GPT-6.3 Astra, costs roughly $0.96 per task on the same benchmark. That is the "1/29th" claim in Actively's announcement, and it is the most interesting number in sales AI this week.

## What ACT-1 is

Actively AI, a company that sells a sales copilot, published ACT-1 on **24 December 2026** (the research article is dated December 22 on the site; the press release went out on the 24th). ACT-1 is not a new base model. It is **GLM-5.3-Flash after three rounds of post-training**, tuned to three workflows: writing sales emails, reviewing deals, and producing sales artifacts such as discovery prep and executive briefs.

Actively published the measuring stick along with the model: **SalesBench**, built with Vals AI and Fireworks — 275 tasks across synthetic "deal rooms" (CRM records, email threads, call transcripts, Slack messages), graded by experienced sellers against rubrics.

| Model | SalesBench overall | Emails | Deal review | Artifacts | List cost / task |
|---|---|---|---|---|---|
| ACT-1 | 58.04% (#1 of 30) | 76.6% | 50.7% | 43.1% | ~$0.033 |
| GPT-6.3 Astra | #2, 0.8 pts behind | 78.5% | 50.0% | 38.7% | ~$0.96 |
| GPT-6.2 Sol | #4 | 77.0% | 45.3% | 35.3% | ~$0.16 |
| Claude Opus 5.5 | #7 | 40.2% | 61.8% | 49.9% | ~$2.10 |

Read the columns, not the headline. ACT-1 wins overall and on deal review and artifacts, but on **email writing three OpenAI models still beat it** — it is competitive, not dominant. Claude Opus 5.5 is better at deal reviews and artifacts and much worse at email. The leaderboard is jagged, which is rather the point of the paper.

## How they trained it

The recipe is unusually legible, and mostly about data rather than architecture: hundreds of sales experts graded model outputs, and the gaps became training environments built on Applied Compute's platform.

1. **Emails first, with GRPO.** Batch size 16, group size 16, no KL penalty. Email-score went from 22.7% to 75.1%. Average email length also fell from 289 words to 130 — shorter emails scored better, which is a lesson anyone prompting a sales model can use.
2. **Deals and artifacts next.** Deal review 36.2% → 50.9%, and executive briefs (never trained on directly) 31.3% → 38.9%. The authors call this the result they are most excited about: reasoning about a deal's org dynamics transfers to outputs that look nothing like a deal review.
3. **A style pass with on-policy self-distillation.** GRPO alone barely moved style rubrics because the base model failed them almost every time, leaving no learning signal. OPSD fixed the wording but ballooned reasoning: after deal training the model's reasoning tokens per email had nearly doubled (5,895 to 11,700), so they added a KL penalty against the pre-OPSD checkpoint to stop it drifting.

The claimed effect: ACT-1's emails contain AI-slop tells 72% less often than its base model — 26% of them, against 60% for Claude Opus 5.5 and 89% for Gemini 4 Neon, as scored by the same rubrics.

![Actively's side-by-side email comparison: ACT-1 scores 76.6% on SalesBench emails against 40.2% for Claude Opus 5.5](../../../assets/images/blog/act-1-salesbench-2.png)

*Actively's own before/after example from actively.ai/model (screenshot, 25 December 2026). The tag annotations are the company's, not an independent review.*

## The parts to be sceptical about

- **This is a vendor benchmark.** Actively sells the model and published the rubric; third parties have not reproduced the numbers yet. The 30-model field and the grading protocol are public, which helps.
- **"Cost per task" is estimated list-price inference, not a bill.** It depends on token counts, tool calls and cache behaviour in their harness. The same email-writing chart puts GPT-6.2 Sol at $0.16 and Claude Opus 5.5 at $1.77 for the same task, so numbers in the $1–2 range are plausible rather than surprising.
- **You cannot buy ACT-1 yet.** It is in design-partner testing; general availability is "in the coming weeks", and ACT-1.1 is already in training. There is no public API and no weights.
- **The base model is not on every gateway.** Checking `api.poixe.com/v1/models` on 25 December 2026 returns 188 model IDs and none of them is a GLM model; GLM-5.3-Flash or GLM-5.4 would have to come from Z.ai or another host.
- **Overall scores hide the variance.** Models that top one column land 24th in another; new frontier releases have even regressed on email writing (Opus 4.6 → 4.8 → 5) in SalesBench's data.

## What this means if you are paying for API tokens

If a mid-tier open model plus expert-graded RL can lead a benchmark at $0.03 a task, then most of the bill for repetitive, well-defined text work is the frontier premium, not the task. At Poixe AI, where models bill at **0.8× official list** from a $5 prepaid balance, the price anchor looks like this (checked 2026-12-25):

| Model ID | Official in / out | Poixe in / out |
|---|---|---|
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32 |
| `gpt-6.2-sol` | $2 / $10 | $1.60 / $8 |
| `claude-opus-5-5` | $4 / $20 | $3.20 / $16 |
| `deepseek-v4-flash` | $0.30 / $1.19 | $0.24 / $0.96 |

The practical takeaway is smaller than "frontier models are obsolete": it is that **one task family, benchmarked with expert rubrics, is a much better buying decision than one model for everything**. At the email task, GPT-6 Luna scores 64.0% at about $0.01 per task; a specialised post-train buys the last twelve points for another two cents. If your product sends cold emails at volume, that trade is worth measuring before you pay frontier rates. Poixe exposes OpenAI-compatible (`https://api.poixe.com/v1`), Anthropic (`https://api.poixe.com`, no `/v1`) and Gemini-native endpoints on the same key, so swapping a model ID is a config change.

## Sources

- Actively AI, Introducing ACT-1 (research report, scores, training stages, Figure 1): https://research.actively.ai/act-1
- Actively AI, Introducing SalesBench (275 tasks, methodology, cost-per-task notes): https://research.actively.ai/salesbench
- Actively AI, ACT-1 model page: https://www.actively.ai/model
- Actively AI press release, 24 December 2026: https://www.prnewswire.com/news-releases/actively-ai-releases-act-1-the-first-specialized-model-for-sales-and-customer-facing-work-that-outperforms-frontier-models-302974918.html
- Poixe AI `/v1/models` (188 IDs) and `price_v2` pricing levels, checked 2026-12-25: https://poixe.com/pricing · https://docs.poixe.com
