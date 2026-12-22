---
title: "Best coding model, December 2026: four leaderboards, four different winners — and a 90x cost spread"
pubDatetime: 2026-12-22T19:20:00Z
modDatetime: 2026-12-22T19:20:00Z
description: "Terminal-Bench 4.1 puts Claude Opus 5.6 at 70.3% — but Vals AI's independent re-run puts GPT-6.3 Astra first at 71.72%. FrontierCode 2.0 picks Opus 5.6 (57.6%), Modal-Bench picks Fable 5.2 (91.7%), GDPx picks Opus 5.6 (33.7%) at $48.36 a task against $1.32 for DeepSeek. Same month, same models: here is what changes between boards, plus the Poixe AI 8.0 折 price for every model on them."
tags: [benchmarks, coding-agents, claude-opus-5-6, gpt-6-3-astra, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/best-coding-model-december-2026-benchmarks-cover.png"
---

![Terminal-Bench 4.1 official leaderboard: Copilot Fusion 71.2%, Opus 5.6 70.3%, Sonnet 5.6 69.4%, GPT-6.3 Astra 68.2%, with token and cost columns](../../../assets/images/blog/best-coding-model-december-2026-benchmarks-cover.png)

*Screenshot: tbench.ai, Terminal-Bench 4.1 leaderboard (all effort levels), captured 23 December 2026. Cost is the total to run all 66 tasks.*

Ask "which model codes best right now" in December 2026 and you get five answers, because five public leaderboards are measuring five different things — and two of them have already changed their minds about the top spot this week. Claude Opus 5.6 (released 21 December) leads Terminal-Bench 4.1 as run by the Terminal-Bench team, leads FrontierCode 2.0 and leads GDPx. GPT-6.3 Astra leads the same Terminal-Bench 4.1 tasks when Vals AI runs them with its own harness. Fable 5.2 wins Modal-Bench. A GitHub Copilot router wins the official Terminal-Bench table outright.

## Five boards, five winners

| Leaderboard (owner) | #1 | Score | Cost per task reported | What it actually measures |
|---|---|---:|---:|---|
| Terminal-Bench 4.1 (terminalbench.ai) | Copilot Fusion (router); best single model Opus 5.6 | 71.2% / 70.3% | $2.0k / $3.7k for the whole 66-task run | 66 containerised terminal tasks, 8-hour limit |
| Terminal-Bench 4.1 (Vals AI, independent) | GPT-6.3 Astra | 71.72% | $5.53 | same task set, one shared harness (Mini-SWE-agent) |
| FrontierCode 2.0 (Cognition) | Claude Opus 5.6 | 57.6% | $3.12 | real repo changes judged on mergeability |
| GDPx (SemiAnalysis) | Claude Opus 5.6 | 33.7% | $48.36 | 206 tasks across 11 professional domains |
| Modal-Bench (Modal) | Claude Fable 5.2 | 91.7% | $29.28 | 16 infrastructure tasks (inference, sandboxes, training) |

Opus 5.6 takes three of the five boards; Astra takes the independent one; Fable 5.2 takes Modal's; and the only thing that beats Opus 5.6 on the official Terminal-Bench table is a router that hands each prompt to whichever underlying model tests better.

## The same eight models, side by side

![Vals AI Terminal-Bench 4.1 page: GPT-6.3 Astra ranks first with 71.72% in Mini-SWE-agent, ahead of Claude Opus 5.6 at 67.17% and Fable 5.2 at 66.16%](../../../assets/images/blog/best-coding-model-december-2026-benchmarks-2.png)

*Screenshot: vals.ai/benchmarks/terminal-bench-4-1, updated 21 December 2026. Vals re-ran every frontier model in one harness instead of each vendor's own agent.*

Every cell is the published score with the board's own reported cost per task (or per full run, where the board reports a total):

| Model | TB 4.1 official (agent) | Vals TB 4.1 (indep.) | FrontierCode 2.0 | GDPx | Modal-Bench |
|---|---|---|---|---|---|
| Opus 5.6 | 70.3% · $3.7k (Claude Code) | 67.17% · $2.56 | 57.6% · $3.12 | 33.7% · $48.36 | — |
| Sonnet 5.6 | 69.4% · $1.7k (Claude Code) | 62.63% · $1.85 | 52.1% · $1.61 | 22.1% · $28.27 | — |
| GPT-6.3 Astra | 68.2% · $1.7k (Codex) | 71.72% · $5.53 | — | 29.3% · $118 | 84.0% · $3.75 |
| Fable 5.2 | 65.8% · $16.5k (Claude Code) | 66.16% · $14.56 | 50.2% · $17.73 | 16.4% · $88.15 | 91.7% · $29.28 |
| Gemini 4 Neon | 61.2% · $1.9k (Antigravity CLI) | 63.64% · $6.42 | 46.2% · $4.38* | 10.1% · $29.04 | 91.3% · $8.89 |
| Gemini Helium | 60.6% · $0.7k (Antigravity CLI) | 46.97% · $1.27 | — | — | 88.5% · $5.76 |
| GPT-6.2 Sol | 61.5% · $0.3k (Codex) | 58.08% · $1.13 | — | 11.5% · $9.22 | 83.6% · $4.28 |
| Kimi K3.1 Pro | 59.7% · $1.1k (Claude Code) | 64.14% · $4.57 | — | 6.3% · $19.83 | — |

\*Gemini 4 Neon's FrontierCode row comes from Cognition's November regrade as tabulated by LLM Leaderboard; the other FrontierCode rows are read directly from cognition.com/frontiercode.

## Why the rankings flip

**The harness is worth 3–4 points.** On the official Terminal-Bench 4.1 board, Anthropic models run inside Claude Code, OpenAI models inside Codex, Google models inside Antigravity CLI. Vals AI ignores the vendor agents and runs every model in one minimal harness (Mini-SWE-agent). Swap the harness and the top two trade places: Opus 5.6 goes 70.3% → 67.17%, Astra goes 68.2% → 71.72%. Neither number is wrong; they answer "how well does the vendor's product do" versus "how good is the model".

**Effort settings move scores almost as much.** The rows above are max/xhigh effort. Anthropic's own sheets list Opus 5.6 at 67.2% on Terminal-Bench 4.1 at high effort and 73.0% at max with a 10-trial mean — a wider gap than between most models.

**The task mix selects the winner.** Modal-Bench is 16 tasks about inference servers, sandboxes and training runs; Fable 5.2 wins it at 91.7%, while GPT-6.3 Astra gets 84.0% for $3.75 a task instead of $29.28. GDPx spreads 206 tasks over 11 knowledge-work domains, where a single sandbox-ops specialist no longer dominates.

**"Cost per task" is not a price list.** GDPx bills Astra at $118 and Opus 5.6 at $48.36 per task; Modal-Bench bills the same Astra at $3.75. Different token budgets, retries and harnesses. DeepSeek 4.1 Flash 1214 lands at $1.32 per GDPx task for 6.5% — 35x cheaper than Opus 5.6 for about a fifth of the score.

## Poixe AI prices for the models on the boards (8.0 折)

Poixe AI resells at 8.0 折 of official list price (you pay 80%), from the public `price_v2` feed and `/v1/models` on 23 December 2026 (188 model IDs, $5 minimum top-up, 120-second request timeout):

| Poixe model ID | Official in / out | Poixe in / out | Poixe cached input |
|---|---|---|---|
| `claude-opus-5-6` | $4 / $20 | **$3.20 / $16.00** | $0.16 |
| `claude-sonnet-5-6` | $2 / $10 | **$1.60 / $8.00** | $0.08 |
| `claude-fable-5-2` | $8 / $40 | **$6.40 / $32.00** | $0.16 |
| `gpt-6.3-astra` | $8 / $40 | **$6.40 / $32.00** | $0.32 |
| `gpt-6.2-sol` | $2 / $10 | **$1.60 / $8.00** | $0.08 |
| `gemini-4-neon` | $3 / $15 | **$2.40 / $12.00** | $0.12 |
| `gemini-4-carbon` | $4 / $20 | **$3.20 / $16.00** | $0.16 |
| `gemini-helium` | $1.50 / $7.50 | **$1.20 / $6.00** | $0.06 |
| `kimi-k3` | $2.94 / $14.71 | **$2.35 / $11.77** | $0.23 |

Kimi K3.1 Pro scores on two boards but is not in Poixe's `/v1/models` list — only `kimi-k3` is; the `kimi-k3.1-pro` ID will need checking before you point a script at it.

## What we'd pick, by workload

- **Merge-ready code and UI work:** Opus 5.6. It tops Terminal-Bench (official), FrontierCode and GDPx. Sonnet 5.6 is within 1–5 points on the coding boards at half the price and is the better default for volume.
- **Terminal and infra automation, cost-sensitive:** GPT-6.3 Astra. First on the independent Terminal-Bench run, 84.0% on Modal-Bench at $3.75 a task, and it burns about a third of Opus 5.6's tokens on the official board (1.5B vs 4.3B).
- **Cheap high-volume work:** GPT-6.2 Sol at $2/$10 (61.5% Terminal-Bench for $0.3k total) or Gemini Helium at $1.50/$7.50 if the task fits its 60% range.
- **Long-horizon agent loops that only touch infrastructure:** Fable 5.2 has the highest Modal-Bench score, but at $8/$40 and 4–5x the per-task cost of everything nearby. Hard to justify outside a narrow harness.

## The caveats worth reading before quoting these numbers

Every board here is run by a company selling something adjacent: Modal sells sandboxes, Cognition sells Devin, SemiAnalysis sells research, Vals AI sells evaluations, and the Terminal-Bench team builds Harbor. None of the five is a neutral referee. Terminal-Bench 4.1 also regraded saved 4.0 runs rather than executing fresh ones, and vendors supply their best effort setting while independent runs often use defaults. Treat any single board as one measurement, not the truth.

## Sources

- Terminal-Bench 4.1 leaderboard (read 23 Dec 2026): https://www.tbench.ai/?efforts=all&version=4.1 · dataset: https://hub.harborframework.com/orgs/terminal-bench/datasets/terminal-bench
- Vals AI, Terminal-Bench 4.1, updated 21 Dec 2026: https://www.vals.ai/benchmarks/terminal-bench-4-1
- Cognition, FrontierCode 2.0 leaderboard: https://cognition.com/frontiercode · Claude 5.6 availability note: https://devin.ai/blog/claude-opus-5-6-sonnet-5-6
- SemiAnalysis, GDPx leaderboard: https://gdpx.semianalysis.com
- Modal, Modal-Bench: https://modal.com/benchmark
- Gemini 4 Neon FrontierCode figure (aggregator): https://llmleaderboard.com/guides/claude-5-6-vs-gpt-6-3-astra
- Poixe AI model list, pricing feed and docs (snapshot 23 Dec 2026): https://api.poixe.com/v1/models · https://backend.poixe.com/api/tool/price_v2 · https://poixe.com/pricing · https://docs.poixe.com
