---
title: "Mistral Vibe's new harness: Mistral 5 Nano 31.3 to 41.7, Flash 43.1 to 47.5 — and Nano costs 20% more per task"
pubDatetime: 2026-12-25T06:40:00Z
modDatetime: 2026-12-25T06:40:00Z
description: "Mistral replaced the harness behind its Vibe coding agent on 24 December 2026, a week after Mistral 5. On Artificial Analysis' Coding Agent Index v2.1, Mistral 5 Nano goes from 31.3 to 41.7 and Flash from 43.1 to 47.5 with the same weights. The catch: Nano now burns 32% more tokens and costs 20% more per task, and the baseline run is from October."
tags: [mistral, mistral-vibe, coding-agent, benchmarks]
draft: false
ogImage: "../../../assets/images/blog/mistral-vibe-harness-cover.jpg"
---

![Artificial Analysis Coding Agent Index chart posted by Mistral AI on 24 December 2026](../../../assets/images/blog/mistral-vibe-harness-cover.jpg)

*The chart Mistral attached to its 24 December post, on Artificial Analysis' Coding Agent Index v2.1: Mistral Vibe with Mistral 5 Flash 43 → 47, Mistral 5 Nano 31 → 42.*

One week after launching Mistral 5, Mistral said on 24 December that it had "a better harness for Vibe" — the software that wraps the model, feeds it context, runs its tools and decides when to stop. Nothing changed in the weights. On Artificial Analysis' Coding Agent Index v2.1, **Mistral 5 Nano goes from 31.3 to 41.7** and **Mistral 5 Flash from 43.1 to 47.5**, at maximum reasoning effort.

That is the headline. The interesting parts are the cost per task and the date on the baseline run.

## What the independent runs show

Artificial Analysis had already measured both models through Vibe. Comparing its archived leaderboard from 23 December with the live page on 25 December gives the full picture, per task:

| Mistral Vibe, Max effort | 5 Nano (old) | 5 Nano (new) | 5 Flash (old) | 5 Flash (new) |
|---|---|---|---|---|
| Coding Agent Index v2.1 | 31.3 | 41.7 | 43.1 | 47.5 |
| API cost per task | $0.35 | $0.42 | $0.67 | $0.63 |
| Agent wall time | 33.8 min | 26.5 min | 30.3 min | 24.5 min |
| Steps | 119 | 132 | 111 | 105 |
| Total tokens | 17.6M | 23.2M | 17.4M | 17.2M |
| Output tokens | 187.4k | 110.7k | 130.1k | 90.0k |

So Nano's ten-point gain is not free: it takes 32% more tokens and costs 20% more per task, while finishing in 21% less wall time and writing 41% fewer output tokens. Flash is the opposite case — a higher score for about 5% less money and six minutes less time.

The index is an equal-weight average of three benchmarks: FrontierCode-AA 2.0 (132 tasks, built by Cognition and implemented by Artificial Analysis), Terminal-Bench 4.1 (66 tasks, Laude Institute) and SWE-Atlas-QnA-AA (124 tasks, Scale AI with grading adjusted by Artificial Analysis). Three attempts per task, 322 tasks in total.

| Sub-score | 5 Nano (old → new) | 5 Flash (old → new) |
|---|---|---|
| Terminal-Bench 4.1 | 26.3 → 40.4 | 47.0 → 53.0 |
| SWE-Atlas-QnA-AA | 48.4 → 61.6 | 57.5 → 62.9 |
| FrontierCode-AA 2.0 | 19.2 → 23.0 | 24.7 → 26.4 |

Almost all of Nano's gain sits in terminal work and repository Q&A (+14.1 and +13.2 points); on FrontierCode, the only benchmark scored against whether a maintainer would merge the patch, it moves 3.8 points.

## Where 47.5 and 41.7 sit

Both models are still mid-table. Same index, same "best effort" setting, from the live leaderboard on 25 December:

| Agent (best effort) | Index v2.1 | Cost per task |
|---|---|---|
| Antigravity CLI – Gemini 4 Neon (Xhigh) | 58.8 | $6.86 |
| Claude Code – Claude Sonnet 5.6 (Max) | 57.3 | $3.93 |
| Codex – GPT-6.3 Astra (Max) | 55.3 | $6.20 |
| GitHub Copilot – MAI Code 2.1 (Max) | 53.5 | $0.52 |
| **Mistral Vibe – Mistral 5 Flash (Max)** | **47.5** | **$0.63** |
| **Mistral Vibe – Mistral 5 Nano (Max)** | **41.7** | **$0.42** |

Mistral's pitch for the Mistral 5 family is efficiency, and on that axis the update helps: Nano at 41.7 for $0.42 is within 1.4 points of Flash's old 43.1, at 37% less per task. But the cheapest point near it is not Mistral's — GitHub Copilot's MAI Code 2.1 (Max) scores 53.5 at $0.52 per task on the same index. Scores and costs are Artificial Analysis' pay-per-token estimates, not subscription prices.

## What actually changed is unclear — including the baseline

Artificial Analysis labels every run with the harness build it used. The "before" runs are `2.26.0-ml5-5-0-nano-max-r13` and `2.26.0-ml5-5-0-flash-max-r13`; the "after" runs are `3.2.7-w5rc1-nano-max` and `3.2.7-w5rc1-flash-max`. Public Vibe releases v2.26.0 and v3.2.7 date from **6 October** and **18 December** — so the comparison spans about eleven weeks of harness work, not just the 24 December change. If you already run a 3.2.x build, expect a smaller step.

Two more things worth knowing before quoting these numbers:

- **Mistral didn't say what changed.** The post gives the before and after scores and a chart, nothing about what was changed in the harness. There is no changelog entry tying the new scores to a specific release. Vibe's public releases v3.2.8 (22 December) and v3.2.9 (23 December) ship fixes and features, not a harness redesign announcement.
- **Only Nano and Flash were re-run.** Mistral Vibe with Mistral Large 4 (High) sits at 40.6 in both snapshots, still labelled `3.0.0-v14`.

## Should you update?

Vibe is open source under Apache 2.0 at [github.com/mistralai/mistral-vibe](https://github.com/mistralai/mistral-vibe) — 5,754 stars, 114 releases and v3.2.9 as the latest, as of 25 December 2026. `vibe update` upgrades in place, and the harness is what these scores measure, so there is no reason to stay on an old build. Treat the 10.4-point jump for Nano as likely rather than guaranteed: the run labels are internal snapshots, and Artificial Analysis publishes no margin of error.

If you want to try the harness with a model Mistral doesn't sell, Vibe also takes any OpenAI-compatible provider in `config.toml` — see the companion post on [running Vibe CLI against Poixe AI](/blog/posts/en/mistral-vibe-poixe-api/). Note that Poixe does not list Mistral 5 Nano or Flash yet (188 models on `api.poixe.com/v1/models`, checked 25 December 2026), so running Mistral's own models means Mistral's API or another reseller.

## Sources

- [Mistral AI on X, 24 December 2026](https://x.com/MistralAI/status/2136113685974421903) — "Nano: 31 → 42. Flash: 43 → 47. Scores on the Artificial Analysis Coding Agent Index"
- [Artificial Analysis — Coding Agent Benchmarks](https://artificialanalysis.ai/agents/coding-agents) — live leaderboard (25 December 2026): index, cost, tokens, steps, run labels
- [Artificial Analysis — Coding Agent Benchmarks, archived 23 December 2026](https://web.archive.org/web/20261223010211/https://artificialanalysis.ai/agents/coding-agents) — pre-update figures and run labels
- [Artificial Analysis — coding agents methodology](https://artificialanalysis.ai/methodology/coding-agents-benchmarking) — 322 tasks, three attempts each, equal benchmark weights
- [github.com/mistralai/mistral-vibe](https://github.com/mistralai/mistral-vibe) — Apache-2.0, releases v3.2.7 / v3.2.8 / v3.2.9 and the CHANGELOG (read 25 December 2026)
- Poixe AI: [model list](https://api.poixe.com/v1/models) · [pricing](https://poixe.com/pricing)
- Related on this blog: [Mistral 5 Nano and Flash arrive as open-weight previews](/blog/posts/en/mistral-5-nano-flash-preview/)
