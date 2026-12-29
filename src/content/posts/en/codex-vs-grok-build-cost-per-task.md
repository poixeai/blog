---
title: "Codex vs Grok Build cost per task: same GPT-6 Luna, same token price, $0.19 vs $0.28"
pubDatetime: 2026-12-29T02:20:00Z
modDatetime: 2026-12-29T02:20:00Z
description: "Artificial Analysis ran GPT-6 Luna (Max) through 15 coding agent harnesses on 322 tasks. On the same model at the same per-token price, Codex costs $0.19 per task and Grok Build $0.28 — a 47% gap that comes from turns and tool calls, not token rates. Here are the numbers, what Tokedex measures, and what the same tasks cost on Poixe AI."
tags: [codex, grok-build, api-pricing, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/codex-vs-grok-build-cost-per-task-cover.jpg"
---

![Artificial Analysis chart: Coding Agent Index vs cost per task by harness, GPT-6 Luna (Max)](../../../assets/images/blog/codex-vs-grok-build-cost-per-task-cover.jpg)

*Artificial Analysis's official chart for the same model, GPT-6 Luna (Max), across 15 coding agent harnesses. The dotted line is the Pareto frontier. Image: Artificial Analysis, posted 2026-12-28.*

If you pick a coding agent by looking at the token price, every harness costs the same — the price belongs to the model, not to the tool around it. Artificial Analysis put numbers to the other half of the bill on **December 28, 2026**, when it published a Coding Agent Index example alongside its new open-source router, Tokedex.

Same model, same 322 software engineering tasks, same per-token price. **GPT-6 Luna (Max) scores 26 in Codex and 25 in Grok Build — and costs $0.19 per task in Codex against $0.28 in Grok Build.**

## The numbers AA published

| Metric (GPT-6 Luna, max effort) | Codex | Grok Build | Ratio |
| --- | --- | --- | --- |
| Coding Agent Index score | 26 | 25 | ~same |
| Cost per task | $0.19 | $0.28 | 1.47x |
| Turns per task | 89 | 195 | 2.19x |
| Tool calls per task | 88 | 207 | 2.35x |
| Tokens per task | 10.1M | 13.6M | 1.35x |
| Cache hit rate | 96% | 96% | same |

Artificial Analysis described the gap as **1.4x** and pinned it on usage volume: Grok Build takes 2.2x the turns, uses 1.3x the input tokens and 1.6x the output tokens. Cache hit rates are level at 96%, so caching does not explain the difference. (Dividing their two dollar figures gives 1.47x; the "1.4x" is their rounding.)

## Why more turns cost more even at 96% cache

An agent re-sends its context every turn: system prompt, tool definitions, files, earlier output. A task that takes 195 turns reads that working set roughly twice as often as one that finishes in 89. Even when 96% of the input hits the cache, cached input is not free — on GPT-6 Luna it costs $0.01 per million tokens against $0.10 for fresh input, and the per-turn output is billed at $0.50 per million.

So the harness does not change the price per token, it changes **how many tokens a task consumes**. AA's chart shows the same pattern across all 15 harnesses: the spread on the vertical axis is a few index points, and the spread on the horizontal axis (cost, log scale) is close to 10x.

![Tokedex landing page: an open-source token router by Artificial Analysis](../../../assets/images/blog/codex-vs-grok-build-cost-per-task-2.png)

*The Tokedex docs home page, captured 2026-12-29. The gateway runs with `npx @tokedex/cli gateway run` and accepts OpenAI and Anthropic clients. Image: Artificial Analysis.*

## What Tokedex is

Tokedex is Artificial Analysis's own **open-source LLM gateway and router**: MIT licensed, TypeScript, self-hosted as a container or via `npx @tokedex/cli gateway run`, with an SDK that wraps the OpenAI and Anthropic SDKs. On GitHub (`ArtificialAnalysis/Tokedex`) it was at **350 stars, 17 forks, 3 open issues** when checked on 2026-12-29; docs are at v0.1.13.

The feature that produces the comparison above is observability with **hard budgets**: for each session it records model, provider, requests, tool calls, tokens, latency and cost, and if you set a budget in US dollars it refuses new requests once the budget is spent. The repo description lists Claude Code, Codex and custom agents as targets, plus routing on AA benchmarks and failover.

## What 100 tasks cost, and what they cost on Poixe

At AA's published per-task figures, 100 tasks on GPT-6 Luna (max) is **$19 in Codex** and **$28 in Grok Build**. Poixe AI bills the same model at 80% of list price (Poixe's "8.0 折" platform rate): `gpt-6-luna` is listed at $0.10 input / $0.01 cached input / $0.50 output per million tokens, and bills at **$0.08 / $0.008 / $0.40** on Poixe. If your workload matches AA's, the Poixe-equivalent numbers are about **$0.15 and $0.22 per task**, or $15 vs $22 per 100 tasks.

Two caveats on that translation. First, the 80% list-price rate applies to every token in the request, so it scales AA's dollar figures directly — but your harness, model tier and task mix are not AA's task set. Second, a hosted gateway gives you one key and one bill across 188 models; it does not tell you how many turns your Claude Code session burned. That is what Tokedex is for, and you have to point the agent at it (or log `usage` from responses yourself) to see it.

## What the benchmark does not tell you

- **It is one model, at max effort, with harness defaults.** GPT-6 Luna is a cheap tier; on a mid-tier model the same task will burn more dollars in both columns.
- **The 322 tasks are three benchmarks:** 132 FrontierCode-AA 2.0 tasks, 66 Terminal-Bench 4.1 tasks and 124 SWE-Atlas-QnA-AA tasks, equally weighted in Coding Agent Index v2.1.
- **A one-point score gap is one point.** 26 versus 25 is not a reason to pick a harness on quality; the cost gap is 47%.
- **List price is not your bill.** If your agent runs on a flat subscription, the per-token math above does not describe what you pay this month.

## Bottom line

On the same model, Codex finished AA's 322 tasks for 47% less than Grok Build, with a 96% cache hit rate on both sides. Before you switch models to save money, measure turns per task — the harness you already run may be the cheaper switch.

## Sources

- [Artificial Analysis on X: Tokedex and the GPT-6 Luna harness comparison](https://x.com/ArtificialAnlys/status/2137444847242117145) (2026-12-28; 270 likes, 46,213 views at capture 2026-12-29)
- [Tokedex docs and landing page](https://tokedex.artificialanalysis.ai/) (v0.1.13, read 2026-12-29)
- [ArtificialAnalysis/Tokedex on GitHub](https://github.com/ArtificialAnalysis/Tokedex) (MIT, 350 stars, 17 forks, 3 open issues on 2026-12-29)
- [Artificial Analysis Coding Agent Benchmarks (index v2.1, 322 tasks, methodology)](https://artificialanalysis.ai/agents/coding-agents) (read 2026-12-29)
- Poixe AI pricing: `https://backend.poixe.com/api/tool/price_v2` and `https://api.poixe.com/v1/models` (188 models, queried 2026-12-29)
- [Poixe AI pricing page](https://poixe.com/pricing)
