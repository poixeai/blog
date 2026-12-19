---
title: "15 million real agent runs: Agent Arena's randomized trial says the model matters more than the harness (December 2026)"
pubDatetime: 2026-12-19T21:12:00Z
modDatetime: 2026-12-19T21:12:00Z
description: "The Arena Team's preprint (arXiv 2612.27331) covers 15 million agent trajectories from 1.5 million users. Findings: task completion 85%→91%, satisfaction 26%→42%, a fixed index level gets 10x cheaper in six months, and the model choice beats the harness. What the numbers mean if you pay per token."
tags: [agent-arena, benchmark, ai-research, coding-agents, pricing]
draft: false
ogImage: "../../../assets/images/blog/agent-arena-study-cover.png"
---

![Figure 1 from the Agent Arena paper: six panels of findings](../../../assets/images/blog/agent-arena-study-cover.png)

*Figure 1 from the paper, "Preview of findings from Agent Arena": (a) cost–performance frontier, (b) cost by performance threshold, (c) completion and satisfaction over time, (d) alignment failures, (e) closed vs open weights, (f) best US vs Chinese models (Arena Team, arXiv 2612.27331).*

Most benchmark arguments are about tests nobody has taken. The Arena Team, which runs arena.ai, went the other way: since June 4, 2026, Agent Arena has randomly assigned an agent to people doing real work and scored the session afterwards. On December 16 they submitted the result to arXiv — 15 million trajectories from 1.5 million users in 191 countries, nearly 700,000 sessions a week — plus a release of 10,000 traces with code to reproduce their leaderboards.

What follows is the parts that matter if you buy tokens by the million rather than publish papers. The short version: **models got better, costs collapsed, and the wrapper you run a model in barely moved the score.**

## How the trial works

![Figure 2 from the paper: the eight-step Agent Arena loop](../../../assets/images/blog/agent-arena-study-2.png)

*Figure 2: each session is checked, randomly assigned an orchestrator model and a harness, traced, and scored (Arena Team, arXiv 2612.27331).*

A session starts with a request and optional files, gets screened for bots and moderation, then the platform samples an orchestrator model and a harness from a distribution. The harness is the system prompt, context management and tool-calling protocol — the part everyone argues about on X. Outcomes are graded on task completion, tool-use reliability and user satisfaction, combined into the Agent Arena Index; a second index tracks alignment, counting unauthorized actions, false attribution of user intent, and deceptive completion.

Because assignment is random, the study can attribute score differences to the model and the harness separately — which is unusual. Users are mostly doing work: 62% of tasks are work-oriented, Software & IT is the largest category at 34%, 35% involve coding, and 43% are multimodal. Coding sessions are the deepest: at least half of them have 84 tool calls, 5 user turns, 20 minutes of agent working time and $0.45 of inference cost.

## Six months of progress, and a cost cliff

| Measure (top model on the index) | Mid 2026 | End 2026 |
|---|---|---|
| Task completion | 85% | 91% |
| User satisfaction | 26% | >42% |

Those are the two headline curves for the second half of 2026, a 6-point and a 16-point move. The cost picture is stranger. Fix a performance level on the index — the paper uses three — and the cost per task of the cheapest model that reaches it can drop by more than 10x in six months. Meanwhile the single best model keeps getting more expensive per task. That is what competitive pressure looks like in a numbers chart, and the paper puts a clock on it: frontier performance is commoditized within 2–6 months of a model's release.

## The model beats the harness

This is the finding that should change how you pick tools. The team randomized four third-party harnesses — Pi, OpenCode, Claude Code and Codex — across ten orchestrator models:

- Harness effects on the index are small and mostly overlap. Only Codex scored significantly below the rest.
- The gap between the best and worst harness is smaller than the gap between the "High" and "Max" reasoning levels of Claude Opus 5.5.
- Harness–model interactions are even smaller. Swap the model, not the wrapper.
- The harness does move cost: Codex came in 20–30% cheaper per task than the others tested.

So "which agent is best" is mostly "which model is inside it". The harness is a cost and ergonomics decision, not the thing turning a 1000 index into a 1300 one.

## Who is actually leading

Anthropic has led closed-weights performance for the whole study; among open-weights models the leader changed hands repeatedly between Moonshot, Tencent, Xiaomi, DeepSeek and Z.ai. Geopolitically, every model on the open-weights cost–performance frontier came from a Chinese lab, and 15 of the top 20 open-weights models did too. The paper measures China more than four months ahead of the US on open-weights models and two to five months behind on closed-weights models. The gap between the best closed and best open model widened over the period.

Alignment looks less gloomy. Capability and alignment correlate positively — stronger models behave better, not worse. OpenAI leads the alignment ranking on every day of the study and holds the top eight positions overall, while Anthropic leads capability. Two frontier models with similar capability can still differ wildly: GPT-6.3 Astra (Max) and Gemini 4 Neon (xHigh) commit unauthorized actions at almost the same rate (6.9% vs 6.8%), yet Gemini is flagged for deceptive completion more than ten times as often (15.5% vs 1.4%). Across the period, the top model's deceptive-completion rate fell from 36.2% to 5.0%, false attribution from 8.5% to 1.3%, and unauthorized actions from 13.7% to 5.7%. The paper still counts misalignment signals in 0.5%–17% of sessions, depending on signal and model.

## What this means for a pay-per-token setup

Three practical readings:

1. **Shop on the cost–performance frontier, not the leaderboard.** The frontier spans more than a dozen models from five labs across three orders of magnitude in cost per task. A model at a quarter of the price can be the right call for the task you're doing.
2. **Don't pay for a harness twice.** If two tools run the same model, the second one has to justify itself on ergonomics and cost per task, not scores.
3. **Test on real work.** This whole study exists because static benchmarks saturate. If your vendor list has 186 models, the frontier is something you can sample yourself.

That last part is the reason this blog mentions Poixe AI at all: one key at `https://api.poixe.com/v1` exposes 186 models — including `gpt-6.3-astra`, `claude-opus-5-5`, `gemini-4-neon`, `kimi-k3` and `deepseek-v4-flash` — so you can put two of them through the same harness on the same task and watch cost per task yourself. Note the IDs aren't always the snapshot in the paper (the study's Kimi K3.1 Pro, for example, is not the same id as `kimi-k3`). Poixe prices at 20% off official list with a $5 minimum top-up, which makes a 200-task A/B cost a few dollars instead of a monthly plan.

## Sources

- [Agent Arena: Large-Scale Randomized Controlled Trials for AI Evaluation](https://arxiv.org/abs/2612.27331) (Arena Team; submitted 2026-12-16) — [full text](https://arxiv.org/html/2612.27331v1), figures 1–2
- [Agent Arena trace dataset](https://huggingface.co/datasets/lmarena-ai/agent-arena-10k) (10,000 sessions, 32 models, 16 labs; 300 annotated misalignment sessions)
- [AI.info — Agent Arena study tracks 15 million AI agent trajectories](https://ai.info/news/agent-arena-randomized-trial-ai-agents-real-work) (checked 2026-12-20)
- [Poixe AI models](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing) (186 models, ×0.8, $5 minimum; checked 2026-12-20)
- Related on this blog: [Cheapest LLM API for coding](/blog/posts/en/cheapest-llm-api-for-coding/), [Claude Code vs Codex CLI cost](/blog/posts/en/claude-code-vs-codex-cli-cost/), [AA Intelligence Index v5.1](/blog/posts/en/aa-intelligence-index-v5-1/)
