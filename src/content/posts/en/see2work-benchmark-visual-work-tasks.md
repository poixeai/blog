---
title: "AI agents finished at most 14 of 120 real desk tasks: inside the See2Work benchmark (December 2026)"
pubDatetime: 2026-12-26T06:25:00Z
modDatetime: 2026-12-26T06:25:00Z
description: "See2Work, posted to arXiv on December 23, 2026, gives agents 120 professional tasks across nine domains and grades only the finished deliverable. The best configuration, Opus 5.5 with Claude Code, passed 68.9% of rubric criteria but satisfied every requirement on just 14 of 120 tasks. Full table, error breakdown, judging caveats, and which of these models Poixe AI lists."
tags: [benchmarks, ai-agents, see2work, claude-code]
draft: false
ogImage: "../../../assets/images/blog/see2work-benchmark-visual-work-tasks-cover.png"
---

![See2Work overview: a wheel of 120 tasks across nine occupational domains, example task cards with video inputs, the supporting materials, and the professional deliverables agents must produce](../../../assets/images/blog/see2work-benchmark-visual-work-tasks-cover.png)

*Figure 1 from the See2Work paper: 120 tasks, nine occupational domains, source material in images and video, deliverables as PDF, spreadsheets, slides, 3D scenes, HTML apps and audio. Image: arXiv:2612.39200.*

Ask an agent to "analyze this video and deliver the report" and it will usually produce something. Whether that something meets every requirement the client wrote down is a different question, and it is the question [See2Work](https://arxiv.org/abs/2612.39200) was built to measure. The paper went up on **December 23, 2026** (USTC, with co-authors from ByteDance, CUHK and other institutions), and its headline number is not flattering: the best of nine model-and-harness configurations fulfilled **every** rubric criterion on **14 of 120 tasks**.

## What the benchmark actually asks

- **120 tasks, nine occupational domains, 24 scenarios.** Media & Communication, Healthcare & Care, Software & Interaction, Architecture & Infrastructure, Business & Operations, Law & Public Safety, Education & Coaching, Science/Environment & Geography, and Product & Manufacturing.
- **Deliverables, not answers.** Documents, spreadsheets, presentations, audiovisual files, editable 3D projects, interactive applications. Each task comes with a "production skill" describing the workflow.
- **Visual evidence first.** Agents work from images and video plus workspace files; the evidence maps, task plans and rubrics stay outside the agent's reach.
- **Grading.** Required artifacts must exist, parse and render (documents yield inspectable pages, audio/video decode, apps load), and a validation failure on any required artifact scores the whole task **zero**. Content is then scored against positive and negative criteria, plus two independent agentic verification runs that test whether requested functionality actually works.
- **Run settings.** One run per model-task pair, a two-hour wall-clock cap and a 200-step cap, maximum context, default reasoning effort.

## The scoreboard

| Model (harness) | Rubric pass rate | Tasks fully passed | Poixe list price / 8.0 折 (in / out per 1M) |
| --- | --- | --- | --- |
| Opus 5.5 (Claude Code) | 68.9% | 14 of 120 (11.7%) | $4 / $20 → $3.20 / $16.00 |
| GPT-6-Astra (Codex CLI) | 66.7% | 12 (10.0%) | $10 / $50 → $8.00 / $40.00 |
| GPT-6.1-Sol (Codex CLI) | 62.8% | 9 (7.5%) | $2 / $10 → $1.60 / $8.00 |
| DeepSeek-V4.1-Flash (OpenCode) | 61.7% | 6 (5.0%) | not listed (nearest: deepseek-v4-flash $0.24 / $0.96) |
| Kimi K3 (OpenCode) | 54.0% | 7 (5.8%) | $2.94 / $14.71 → $2.35 / $11.77 |
| GLM-5.3-Flash (OpenCode) | 53.9% | 3 (2.5%) | not listed |
| Qwen-3.8-27B (OpenCode) | 53.2% | 4 (3.3%) | not listed (nearest: qwen3-32b) |
| Opus 4.8 (Claude Code) | 50.9% | 7 (5.8%) | $5 / $25 → $4.00 / $20.00 |
| Sonnet 5 (Claude Code) | 46.3% | 3 (2.5%) | $3 / $15 → $2.40 / $12.00 |

*Benchmark numbers: See2Work Table 2 (arXiv:2612.39200v1). Prices: Poixe `price_v2` and `/v1/models` queried December 26, 2026; six of the nine listed models are on Poixe, the other three are not.*

## Passing 69% of the rubric is not finishing the job

The spread on partial credit (46.3% to 68.9%) is pleasant. The second column is the story: even the best system left at least one requirement unmet on **106 of the 120 tasks**, and Opus 5.5's 2.2-point lead over GPT-6-Astra translates into exactly two more complete tasks. Opus 5.5 is best in six of the nine domains; GPT-6-Astra takes Media, Business and Product.

The two metrics also disagree about the ranking. DeepSeek-V4.1-Flash is fourth on rubric pass rate but completes only six tasks, while Kimi K3 and Opus 4.8 complete seven despite lower overall scores — passing many criteria across many tasks is not the same as closing a commission. The authors make that point directly: "passed criteria can be distributed across many tasks" without any single one being finished.

Their error analysis for two systems (GPT-6.1-Sol and Kimi K3) shows where it breaks: unsupported reasoning or conclusions is the largest recorded error category at **20.6%** and **28.8%**, followed by temporal or state reasoning errors at **14.9%** and **17.8%**. Readable output is not working output.

![See2Work construction pipeline in five stages: demand specification, workspace preparation, evidence grounding, task and rubric construction, quality screening, with an iterative refinement loop](../../../assets/images/blog/see2work-benchmark-visual-work-tasks-2.png)

*How the 120 tasks were built: demands → workspace → evidence map → rubric → human review. Image: arXiv:2612.39200.*

## Who graded it

Content judges are chosen by artifact type: Qwen-3.5-Omni-Plus scores audio, while GPT-6.1-Sol and Haiku 5.5 independently score everything else, and disagreements are adjudicated by GPT-6-Astra without seeing the earlier judges' trajectories. The two functional verification agents are GPT-6.1-Sol (Codex) and Haiku 5.5 (Claude Code). The two content judges agreed on **88.3%** of rubric decisions before adjudication.

Three caveats to carry into any argument about this benchmark:

1. **One run per task.** No variance estimate, so a 2-point gap (Opus 5.5 vs GPT-6-Astra, or DeepSeek vs Kimi K3 on completed tasks) is well inside noise. The authors say as much: loud differences are broad gaps, not close calls.
2. **The harness is part of the score.** The comparison unit is the full model-plus-harness configuration; Claude Code, Codex CLI and OpenCode have different tools and execution policies.
3. **Vendors are in the judge loop.** GPT, Claude, Qwen and Kimi models all served as judges or adjudicators. Agreement at 88.3% does not rule out shared bias.

## What it means if you actually run agents

Treat these agents as fast first drafts with good partial recall, and put the missing step back in: a requirement checklist the agent must close, plus an artifact check before it declares done. Every failed task in See2Work failed on a *stated* requirement, not on an unwritten one.

If you want to run a slice of it yourself, six of the nine benchmark models are on one key: `claude-opus-5-5`, `claude-opus-4-8`, `claude-sonnet-5`, `gpt-6-astra`, `gpt-6.1-sol` and `kimi-k3`. Claude Code takes `ANTHROPIC_BASE_URL=https://api.poixe.com`, while Codex CLI and OpenCode use `https://api.poixe.com/v1`; the platform dates its **188 model IDs** as of December 26, 2026 and charges 8.0 折, from $5. Watch the model-name mapping: `deepseek-v4.1-flash`, `qwen-3.8-27b` and `glm-5.3-flash` are not on Poixe's list — the 4th-place DeepSeek config in this paper is not `deepseek-v4-flash`.

## Sources

- [See2Work: Benchmarking Working Agents in Realistic Visual Workspaces — arXiv:2612.39200](https://arxiv.org/abs/2612.39200) — submitted December 23, 2026
- [See2Work HTML version, Table 2 and Table 3.3](https://arxiv.org/html/2612.39200) — rubric pass rate, all-pass counts, error composition, judging protocol, 88.3% pre-adjudication agreement
- [Poixe AI models endpoint](https://api.poixe.com/v1/models) — 188 IDs queried December 26, 2026
- [Poixe AI pricing](https://poixe.com/pricing), `price_v2` per-model list prices and 0.8 discount factor — December 26, 2026
- [Poixe Claude Code setup](https://docs.poixe.com/en/use-cases/code/claude-code) and [base URL overview](https://docs.poixe.com/en/api-reference/introduction/base-url)
