---
title: "Accounting AI benchmark 2026: Claude Opus 5.6 wins at 92.1% for $0.65 a task, Gemini 4 Argon gets 91.1% for $0.11"
pubDatetime: 2026-12-25T05:30:00Z
modDatetime: 2026-12-25T05:30:00Z
description: "DualEntry's 2026 Accounting AI Benchmark runs 38 models on 101 accounting tasks, three runs each. Claude Opus 5.6 takes first at 92.1% ($0.6506 per task). Gemini 4 Argon matches 91.1% for $0.1147, GLM-5.3 Flash hits 88.1% for $0.0064. Full top-10 table, scoring rules, the cost math on Poixe AI, and what the ranking hides."
tags: [ai-benchmarks, claude-opus-5-6, gemini-4-neon, accounting, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/dualentry-accounting-ai-benchmark-cover.png"
---

![DualEntry Accounting AI Benchmark: accuracy vs cost per full benchmark run](../../../assets/images/blog/dualentry-accounting-ai-benchmark-cover.png)

*Screenshot: dualentry.com/benchmark (Accuracy vs. cost), captured 2026-12-25. Log scale on the x-axis, so the Claude cluster on the right is further away than it looks.*

Anthropic's Claude Opus 5.6 took first place on the DualEntry Accounting AI Benchmark on December 24, 2026, scoring 92.1% on 101 accounting tasks. It is a real lead — 1.0 point over Gemini 4 Neon and Gemini 4 Argon at 91.1%, and 9.9 points over its own predecessor. It is also a lead that costs 5.7 times more per task than the model it beats.

That trade-off is the useful part of the benchmark. Here is the full picture: what the test measures, the top-10 table, and the arithmetic nobody put in the press release.

## What the benchmark actually runs

DualEntry Labs (a US accounting-automation vendor) built 101 synthetic cases spread across eight areas of accounting, then ran every model three times from an identical, freshly restored test company with the same tools, instructions and evaluation settings. A case counts as passed if the model passed it in at least two of the three runs.

| Area | Tasks | Example case |
|---|---|---|
| Transaction Classification | 13 | Which account a $450 Staples payment belongs to |
| Journal Entries | 13 | Amortize a $12,000 annual insurance premium for January |
| Accounts Payable | 13 | Draft a $2,400 vendor bill for marketing brochures |
| Accounts Receivable | 12 | Create a $5,500 invoice for managed IT services |
| Bank Reconciliation | 12 | Bank $8,200, GL $9,700, deposit in transit $1,500 |
| Financial Reporting | 13 | Operating income from revenue, rent, salary, depreciation |
| Month-End Close | 12 | Adjust the allowance for doubtful accounts |
| Accounting Knowledge | 13 | GAAP multiple-choice (FIFO vs LIFO) |

Grading is deterministic and rule-based: 44 structured responses are checked field by field, 29 numeric answers within fixed tolerances (0.5% relative where applicable), 15 classifications and 13 multiple-choice. A score of 0.8 or higher passes a structured or numeric case; multiple-choice is binary. No model grades another model's answer. Difficulty is split 37 easy / 36 medium / 28 hard, and results run against benchmark version 1.0 (October 2026).

## Leaderboard: accuracy, consistency, cost per task

| Model | Accuracy | Consistency | $ / task | Seconds / task |
|---|---|---|---|---|
| Claude Opus 5.6 | 92.1% | 91.1% | $0.6506 | 9.9 |
| Gemini 4 Neon | 91.1% | 85.1% | $0.1741 | 24.3 |
| Gemini 4 Argon | 91.1% | 86.1% | $0.1147 | 18.4 |
| Gemini 4 Carbon | 88.1% | 80.2% | $0.0814 | 38.3 |
| GLM-5.3 Flash | 88.1% | 76.2% | $0.0064 | 56.9 |
| Grok 4.7 | 88.1% | 74.3% | $0.1277 | 34.3 |
| Claude Sonnet 5.6 | 87.1% | 83.2% | $0.3304 | 8.4 |
| DeepSeek V4.1 Flash 1214 | 87.1% | 79.2% | $0.0034 | 14.6 |
| Qwen3.8 Flash | 87.1% | 76.2% | $0.0079 | 22.9 |
| Kimi K3.1 Pro | 86.1% | 73.3% | $0.0794 | 125.6 |

![DualEntry Accounting AI Benchmark leaderboard](../../../assets/images/blog/dualentry-accounting-ai-benchmark-2.png)

*Screenshot: dualentry.com/benchmark (leaderboard), captured 2026-12-25. The top 19 rows of the public table.*

Consistency is the share of cases a model passed in all three runs. Opus 5.6 passed 92 of 101 every time (91.1%), the best on the board and ahead of Gemini 4 Argon's 86.1%. It also finished all 303 evaluations with no execution error, averaged 9.9 seconds per task — third fastest, behind Claude Sonnet 5.6 (8.4s) and GPT-6.2 Astra (8.6s) — and scored perfectly in three of the eight areas.

## The gap is 0.8 points. The bill is 5.7×.

Multiply the page's per-task cost by the 101 cases and the ranking looks different:

| | Accuracy | One 101-task pass | Three runs |
|---|---|---|---|
| Claude Opus 5.6 | 92.1% | ~$65.71 | ~$197.15 |
| Gemini 4 Argon | 91.1% | ~$11.58 | ~$34.74 |
| GLM-5.3 Flash | 88.1% | ~$0.65 | ~$1.94 |
| DeepSeek V4.1 Flash 1214 | 87.1% | ~$0.34 | ~$1.03 |

Opus 5.6 costs 5.7× Gemini 4 Argon and 101× GLM-5.3 Flash. The jump from Opus 5.5 to 5.6 is expensive too: accuracy goes 82.2% → 92.1%, cost per task goes $0.4519 → $0.6506 (+44%). On the hard subset (28 cases), Opus 5.6 scored 89.3% (25 of 28), level with Gemini 4 Carbon and Claude Sonnet 5.6, against 71.4% for GPT-6.3 Astra — so the expensive model's advantage is not just on easy lookups.

There is a subtlety in the table that is more interesting than the top line: at 88.1%, GLM-5.3 Flash sits 4 points behind Opus 5.6 for roughly one hundredth of the price, and two open-weight DeepSeek models land at 87.1% and 84.2% for fractions of a cent per task. For high-volume classification work — the boring 80% of bookkeeping — the frontier model is not the rational default.

## What the same work costs through Poixe AI

Poixe AI lists 188 model IDs (checked 2026-12-25) and bills official list prices at 20% off. Those two tables do not overlap completely: Gemini 4 Argon, GLM-5.3 Flash, GLM-5.4, DeepSeek V4.1 Flash, Qwen3.8 Flash, Kimi K3.1 Pro, MiniMax M4, Mistral Large 4, Muse and Amazon Ergo are not in the `/v1/models` list. What is there:

| Model on Poixe | Poixe price per 1M (in / cache / out) | Est. $/task at the same token usage |
|---|---|---|
| claude-opus-5-6 | $3.20 / $0.16 / $16.00 | ~$0.52 |
| claude-sonnet-5-6 | $1.60 / $0.08 / $8.00 | ~$0.26 |
| claude-opus-5-5 | $3.20 / $0.16 / $16.00 | ~$0.36 |
| gemini-4-neon | $2.40 / $0.12 / $12.00 | ~$0.14 |
| gemini-4-carbon | $3.20 / $0.16 / $16.00 | ~$0.065 |
| grok-4.7 | $1.60 / $0.40 / $4.80 | ~$0.10 |
| gpt-6.2-sol | $1.60 / $0.08 / $8.00 | ~$0.07 |
| kimi-k3 | $2.35 / $0.23 / $11.77 | ~$0.066 |
| claude-haiku-5-5 | $0.08 / $0.008 / $0.40 | ~$0.008 |

The estimate is a straight 20% discount on DualEntry's per-task figure, assuming identical token usage. It will not match a real invoice: caching, retries and longer tool loops move the number, and the benchmark fixes the tools and prompt.

## What the leaderboard doesn't tell you

- **It is the vendor's own benchmark.** DualEntry sells AI accounting software. The scoring rules are published and the grading is deterministic, which is better than most vendor benchmarks, but no third party has replicated the 92.1%.
- **One task is about one point.** A 101-case suite gives 12–13 cases per area. The 0.8-point gap between first and third place is less than a single case; the methodology page says smaller gaps are compared with paired bootstrap rather than treated as meaningful.
- **The count does not match.** The press release says "39 leading AI models tested"; the live leaderboard renders 38 rows.
- **"Pass" is a threshold, not perfection.** A 0.8 score clears the bar; on numeric cases it means the value fell inside a 0.5% tolerance. The benchmark itself warns that a pass "should not be read as proof that every accounting detail in the response was perfect".
- **It scores a configuration, not the model.** Prompts, tools and settings are part of the result. Change any of them and the ranking can move.
- **Area-level variance is wide.** Accounts Receivable ranged from 33.3% to 91.7% across models, and Gemini 3.8 Flash was the only model with a perfect Journal Entries score. Overall accuracy hides which half of your workflow is actually broken.

## How to use it

If you are wiring a model into accounting or ERP automation, treat the table as a menu of two tiers. Send classification, extraction and reconciliation matching to a cheap model and escalate only the cases it fails a validation rule on; keep a frontier model for the ambiguous journal entries and period-end adjustments. Track per-area accuracy, not the headline score, and log consistency — an agent that passes one run out of three is a retry storm waiting to happen. The benchmark's own constraint applies: everything runs against a test company, and no model posts to real books.

## Sources

- DualEntry Labs, The 2026 Accounting AI Benchmark (leaderboard data, area/task breakdown, scoring rules, methodology): https://www.dualentry.com/benchmark (2026-12-25)
- Business Wire / Yahoo Finance, "Anthropic's Claude Opus 5.6 Takes First Place on the DualEntry Accounting AI Benchmark" (December 24, 2026): https://finance.yahoo.com/technology/ai/articles/anthropic-claude-opus-5-6-091100971.html
- Poixe AI model list, checked 2026-12-25 (188 IDs): https://api.poixe.com/v1/models
- Poixe AI prices (list prices and the 0.8 level factor): https://backend.poixe.com/api/tool/price_v2 and https://poixe.com/pricing
