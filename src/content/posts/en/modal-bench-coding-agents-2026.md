---
title: "Modal-Bench coding agent benchmark: Claude Fable 5.2 tops 30 agents, Gemini 4 Neon matches it for a third of the cost"
pubDatetime: 2026-12-22T17:05:00Z
modDatetime: 2026-12-22T17:05:00Z
description: "Modal's Modal-Bench ran 30 coding agents through 16 live cloud tasks. Claude Fable 5.2 scored 91.7 at $29.28 and 156 minutes; Gemini 4 Neon scored 91.3 at $8.89 and 48 minutes; GPT-6.3 Astra hit 84.0 in 8 minutes for $3.75. Open-weight GLM-5.4 and MiniMax M4 land in the top tier. Plus what each of those models costs per token on Poixe AI at 8.0 折."
tags: [modal-bench, coding-agents, benchmarks, claude-code, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/modal-bench-coding-agents-2026-cover.jpg"
---

![Modal-Bench 官方封面：Modal 云平台上的编程 Agent 基准](../../../assets/images/blog/modal-bench-coding-agents-2026-cover.jpg)

*Modal 官方封图（modal.com/benchmark）。*

On **21 December 2026**, Modal published [Modal-Bench](https://modal.com/benchmark), a benchmark that does not stop at unit tests: each coding agent gets a task based on a real Modal customer workload, builds it, deploys it, and the grader then calls the live service and scores correctness, latency, throughput, reliability and cost. Sixteen tasks, four product areas (inference, sandboxes, training, batch jobs), 28 agents in the launch blog post and 30 on the leaderboard two days later.

The interesting part is not who won. It is that the top of the board is a three-way tie on score and an 8x gap on money.

## What the score actually weighs

From the leaderboard's method section (read 23 December 2026): correctness 48%, speed 28%, cost 21%, reliability 3%. Tasks include things like serving several fine-tuned voice models for a call centre with targets for single-call latency, burst latency, streaming speed, recovery after a killed container, and the price of GPUs kept warm while the service is idle.

Each agent ran five trials per task (two for Claude Fable 5.1 and Gemini 4 Argon, which were superseded quickly), always at the provider's **default thinking effort**, inside Modal Sandboxes via Harbor. Agents are grouped into tiers with Scott-Knott ESD, so agents in one tier are not statistically distinguishable. The 16 tasks and verifiers are open-sourced on [GitHub](https://github.com/modal-projects/modal-bench); reference solutions and transcripts are not published.

## The top ten

![Modal-Bench 榜单前 8 名：Fable 5.2 91.7 分、$29.28、156 分钟，Gemini 4 Neon 91.3 分、$8.89、48 分钟](../../../assets/images/blog/modal-bench-coding-agents-2026-2.png)

*modal.com/benchmark 截图（2026-12-23）。前八行分数都在 84 分以上，成本差了 8 倍。*

| # | Agent (harness · effort) | Score | Dev cost | Wall time |
|---|---|---|---|---|
| 1 | Claude Fable 5.2 (Claude Code · high) | **91.7 ±5.0** | **$29.28** | 156m |
| 2 | Gemini 4 Neon (Cursor CLI · high) | 91.3 ±3.8 | $8.89 | 48m |
| 3 | Gemini 4 Hydrogen (Cursor CLI · high) | 88.5 ±3.0 | $5.87 | 37m |
| 4 | Gemini Helium (Devin · high) | 88.5 ±3.6 | $5.76 | 31m |
| 5 | Claude Opus 5.5 (Claude Code · medium) | 87.9 ±6.6 | $12.90 | 77m |
| 6 | Gemini 4 Carbon (Cursor CLI · medium) | 87.3 ±5.5 | $13.27 | 69m |
| 7 | Gemini 4 Argon (Cursor CLI · medium) | 85.6 ±7.4 | $11.25 | 64m |
| 8 | GPT-6.3 Astra (Codex · low) | 84.0 ±7.4 | $3.75 | 8m |
| 9 | Claude Fable 5.1 (Claude Code · high) | 83.7 ±8.6 | $15.44 | 63m |
| 10 | GPT-6.2 Sol (Codex · medium) | 83.6 ±6.6 | $4.28 | 15m |

Read the error bars: 0.4 points between #1 and #2 is inside a ±3.8 interval, so on score they are tied. On cost they are not — $29.28 vs $8.89, and 156 minutes vs 48. That is the same result Modal's blog leads with, and it is the more useful number for anyone paying per token.

## Open-weight models are no longer the cheap corner

GLM-5.4 finished at **83.0 for $43.69 and 212 minutes** — the most expensive run on the board, and 12x the cost of GPT-6.3 Astra for 1 point less. MiniMax M4 scored 82.6 at $23.36 and 197 minutes; Kimi K3 71.9 at $14.72; DeepSeek V4.1 Flash 71.7 at $21.74; Qwen 3.8 2.4T 67.4 at $15.41. Modal's own reading: GLM-5.4 bought its jump from GLM-5.3's 72.1 by working longer, while Kimi K3.1 Pro went the other way — 71.5 in 32 minutes and $6.59 versus Kimi K3's 71.9 in 85 minutes and $14.72.

So "open weights" bought parity on quality, not on cost. The cheap line on this board is a low effort setting: GPT-6.3 Astra at `low` scored 84.0 in 8 minutes for $3.75.

## What those models cost per token on Poixe

One caveat before the table: the benchmark's **dev cost is agent tokens plus Modal compute**, so a per-token discount only moves part of it. With that said, here is the 23 December 2026 list price for each model on the board that Poixe AI carries, against its 8.0 折 price:

| Model ID on Poixe | Official list (in / out per 1M) | Poixe at 8.0 折 | Score |
|---|---|---|---|
| `claude-fable-5-2` | $8 / $40 | $6.40 / $32.00 | 91.7 |
| `gemini-4-neon` | $3 / $15 | $2.40 / $12.00 | 91.3 |
| `gemini-4-hydrogen` | $1.50 / $7.50 | $1.20 / $6.00 | 88.5 |
| `gemini-helium` | $1.50 / $7.50 | $1.20 / $6.00 | 88.5 |
| `claude-opus-5-5` | $4 / $20 | $3.20 / $16.00 | 87.9 |
| `gemini-4-carbon` | $4 / $20 | $3.20 / $16.00 | 87.3 |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 | 84.0 |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 | 74.5 |
| `kimi-k3` | $2.94 / $14.71 | $2.35 / $11.77 | 71.9 |

The odd one out is **Gemini 4 Hydrogen**: 88.5 points at $1.20 / $6.00 on Poixe, half the per-token price of the 91.3-point Neon. GLM-5.4, MiniMax M4 and Kimi K3.1 Pro were not in Poixe's `/v1/models` list on 23 December, so if you want those you are buying elsewhere.

Poixe's API is OpenAI-compatible at `https://api.poixe.com/v1` and Anthropic Messages at `https://api.poixe.com` (no `/v1`), with a $5 minimum top-up.

## Caveats worth keeping

- The 16 tasks are Modal-shaped. The authors say the underlying skills "may generalize", not that they do.
- Everything ran at default thinking effort; scores at higher effort are unknown.
- Fable 5.1 and Gemini 4 Argon ran twice per task, not five times, so their error bars are wider.
- The leaderboard moves. The launch post says 28 agents with a top tier spanning 83.0–91.7; two days later the page says 30 agents and its top five read 91.7, 91.3, 88.5, 88.5, 87.9. Quote it with a date.

## Sources

- Modal, "Modal-Bench: measuring coding agent performance on production cloud workloads" (21 Dec 2026): https://modal.com/blog/modal-bench-measuring-coding-agent-performance-on-production-cloud-workloads
- Modal-Bench leaderboard (30 agents, tier method, verifier weights), read 23 Dec 2026: https://modal.com/benchmark
- Modal-Bench tasks and verifiers (open source): https://github.com/modal-projects/modal-bench
- Poixe AI pricing and model list (price/ID snapshot 23 Dec 2026): https://poixe.com/pricing · https://docs.poixe.com · https://api.poixe.com/v1/models
