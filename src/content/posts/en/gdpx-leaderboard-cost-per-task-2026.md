---
title: "GDPx leaderboard, December 2026: Claude Opus 5.6 tops at 33.7%, GPT-6.3 Astra costs $118 a task, DeepSeek costs $1.32"
pubDatetime: 2026-12-22T18:10:00Z
modDatetime: 2026-12-22T18:10:00Z
description: "SemiAnalysis's GDPx v1.0 leaderboard (11 domains, 206 tasks) puts Claude Opus 5.6 first at 33.7% and DeepSeek V4.1 Flash 1214 as the best open-weight model at 6.5%. The gap on score is 27 points; the gap on cost per task is 89x — $48.36 for Opus, $118 for GPT-6.3 Astra, $1.32 for DeepSeek. Full table, points per dollar, and what each model costs on Poixe AI at 8.0 折."
tags: [gdpx, benchmarks, agentic, claude, deepseek, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/gdpx-leaderboard-cost-per-task-2026-cover.png"
---

![GDPx v1.0 leaderboard by SemiAnalysis: Claude Opus 5.6 33.7% at $48.36 a task, GPT 6.3 Astra 29.3% at $118, DeepSeek 4.1 Flash 1214 6.5% at $1.32](../../../assets/images/blog/gdpx-leaderboard-cost-per-task-2026-cover.png)

*Screenshot: gdpx.semianalysis.com leaderboard, captured 22 December 2026 (UTC). Cost column is average dollars per task at list API prices.*

SemiAnalysis's **GDPx v1.0** is a different kind of leaderboard. Instead of SWE-bench boxes, it hands each model 206 tasks drawn from 14 specialist data partners across 11 domains — software engineering, chip design, quantitative trading, materials science, alignment and others — and scores the average of three attempts, with each domain weighted equally.

The page (read 23 December 2026) has a cost column next to the score, and that column is where the story is. The top model scores 33.7% and costs **$48.36 per task**. The third scores 29.3% and costs **$118**. The best open-weight model scores 6.5% and costs **$1.32**.

## The leaderboard

| # | Model | GDPx score | $ / task | Output tokens / task |
|---|---|---|---|---|
| 1 | Claude Opus 5.6 | **33.7%** | $48.36 | 657K |
| 2 | GPT-Ada | 33.6% | no public price | — |
| 3 | GPT 6.3 Astra | 29.3% | **$118** | 542K |
| 4 | Claude Sonnet 5.6 | 22.1% | $28.27 | 676K |
| 5 | Claude Fable 5.2 | 16.4% | $88.15 | 1.23M |
| 6 | Claude Opus 5.5 | 11.9% | $51.87 | 549K |
| 7 | GPT 6.2 Sol | 11.5% | $9.22 | 201K |
| 8 | Gemini 4 Neon | 10.1% | $29.04 | 644K |
| 10 | Claude Sonnet 5.5 | 8.2% | $45.27 | 967K |
| 11 | Qwen 4 Max | 7.4% | $11.72 | 342K |
| 12 | DeepSeek 4.1 Flash 1214 | 6.5% | **$1.32** | 505K |
| 13 | Kimi K3.1 Pro | 6.3% | $19.83 | 139K |
| 14 | DeepSeek 4.1 Flash 1017 | 5.4% | $0.94 | 246K |
| 15 | GPT-6 Luna | 5.1% | $0.92 | 438K |

Rank 9, Meta's Muse Wonder Full, also has no public API price, so it sits outside the cost chart. GPT-Ada is OpenAI's invitation-only Voyager model; there is nothing to buy.

![GDPx social card: the benchmark name and tagline, "Measuring frontier model capabilities across the most valuable domains"](../../../assets/images/blog/gdpx-leaderboard-cost-per-task-2026-2.png)

*GDPx official OG image (gdpx.semianalysis.com).*

## What a point costs

Divide score by cost and the ordering flips completely:

| Model | Points per $1 | $ per point |
|---|---|---|
| GPT-6 Luna | 5.54 | $0.18 |
| DeepSeek 4.1 Flash 1214 | 4.92 | $0.20 |
| GPT 6.2 Sol | 1.25 | $0.80 |
| Claude Sonnet 5.6 | 0.78 | $1.28 |
| Claude Opus 5.6 | 0.70 | $1.44 |
| Gemini 4 Neon | 0.35 | $2.88 |
| Kimi K3.1 Pro | 0.32 | $3.15 |
| GPT 6.3 Astra | 0.25 | $4.03 |
| Claude Fable 5.2 | 0.19 | $5.38 |

GPT-6.3 Astra is 4.2x the price of Sonnet 5.6 per task for 7.2 points more, which is $4.03 per point against $1.28. Opus 5.6 is the one line where the premium buys something: the highest score on the board for less than a third of Astra's cost. Fable 5.2 is the worst trade on the page — 16.4 points at $88.15.

## Open weights: a tie on score, 15x on cost

DeepSeek 4.1 Flash 1214 (6.5%) and Kimi K3.1 Pro (6.3%) are 0.2 points apart, and SemiAnalysis's post put the price gap at about 15x ($1.32 vs $19.83). DeepSeek's own 1017 build is still on the Pareto line at $0.94, and GPT-6 Luna undercuts both at $0.92 for 5.1%. The open-weight corner of this benchmark is no longer a quality story; it is a price story.

## Read it with the caveats

- **Harnesses differ.** GDPx runs each model in its native harness where one exists and falls back to OpenCode otherwise. DeepSeek's 1214 run used Claude Code's harness and Kimi used Kimi Code, both at max reasoning — so part of the score is the scaffold, not the weights.
- **No error bars on the page.** 0.2 points between #12 and #13 is not shown to be significant, and SemiAnalysis did not claim it was.
- **Cost is tokens only.** The $118 for Astra is 542K output tokens plus input at list price. It does not include the subscription or harness you actually run it in.
- **Domain weighting is flat.** A model that is excellent in software engineering and zero in law scores the same as the reverse. If you care about one domain, open the domain view rather than the average.

## Which of these are on Poixe

Poixe AI carries six of the priced models above, at 8.0 折 on the official list price (per-million-token input / output, read 23 December 2026):

| Model ID on Poixe | List price | At 8.0 折 | GDPx score |
|---|---|---|---|
| `claude-opus-5-6` | $4 / $20 | $3.20 / $16.00 | 33.7% |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 | 29.3% |
| `claude-sonnet-5-6` | $2 / $10 | $1.60 / $8.00 | 22.1% |
| `gpt-6.2-sol` | $2 / $10 | $1.60 / $8.00 | 11.5% |
| `gemini-4-neon` | $3 / $15 | $2.40 / $12.00 | 10.1% |
| `deepseek-flash` | $0.30 / $1.19 | $0.24 / $0.96 | 6.5% |

Kimi K3.1 Pro and Qwen 4 Max were not in `/v1/models` on 23 December. Poixe's API is OpenAI-compatible at `https://api.poixe.com/v1`, Anthropic Messages at `https://api.poixe.com` (no `/v1`), $5 minimum top-up, and a 120-second request timeout — a full GDPx task at 500K output tokens will not fit in one call, so it is an agent loop either way.

## Sources

- GDPx v1.0 leaderboard (score, $/task, output tokens; read 23 Dec 2026): https://gdpx.semianalysis.com/
- SemiAnalysis, GDPx methodology: https://newsletter.semianalysis.com/p/gdpx-measuring-frontier-model-capabilities
- SemiAnalysis on X, 19 Dec 2026: DeepSeek 1214 at 6.5% and $1.32/task vs Kimi K3.1 Pro at 6.3% and $19.83 (quoted by FourWeekMBA, 19 Dec 2026)
- Poixe AI price and model-list snapshot (23 Dec 2026): https://poixe.com/pricing · https://docs.poixe.com · https://api.poixe.com/v1/models
