---
title: "ProgramBench Pro: Claude Sonnet 5.5 wins at 69.1% for $580 an app, GPT-6.1 Sol gets 64.6% for $38 (December 2026)"
pubDatetime: 2026-12-27T07:05:00Z
modDatetime: 2026-12-27T07:05:00Z
description: "Einsia AI's ProgramBench Pro gave 11 coding agents eight hours to rebuild 37 real applications with the source code hidden. Claude Sonnet 5.5 (max) leads at 69.1 but costs a mean $580.1 per app, while GPT-6.1 Sol (max) scores 64.6 at $38.0 — both at the same $2/$10 list price. Full leaderboard, subagent ablation and the cost maths."
tags: [programbench, coding-agents, benchmarks, claude, openai]
draft: false
ogImage: "../../../assets/images/blog/programbench-pro-cost-per-app-cover.jpg"
---

![ProgramBench Pro official cover: 37 real-world applications, 5 categories, 3,756 hidden test episodes, 8h per task, best score 69.1 by Claude Sonnet 5.5](../../../assets/images/blog/programbench-pro-cost-per-app-cover.jpg)

*Official card from lab.einsia.ai/programbench-pro: 37 apps, five categories, 3,756 hidden episodes, eight hours per task, best score 69.1.*

A new benchmark from Einsia AI and university collaborators asks a blunter question than SWE-bench style tests: hand a coding agent a running application with the source hidden, give it eight hours, and see whether it can rebuild the thing from scratch. **ProgramBench Pro** (`arXiv:2612.33947`, posted December 21, 2026; code and trajectories released December 23) ran 11 frontier models in 21 model–effort configurations, 777 evaluation runs, over 37 mature open-source apps — Gitea, Joplin, Zotero, Audacity, lazygit and friends, together 670,251 GitHub stars.

The headline: no configuration reaches 70.

## The leaderboard

Episode pass rate (%), best configurations:

| # | Model (effort) | Overall | Full-stack web | Desktop media | Terminal TUI |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | Claude Sonnet 5.5 (max) | **69.1** | 84.9 | 48.3 | 84.7 |
| 2 | GPT-6 Astra (max) | 67.4 | 69.6 | 52.6 | 86.6 |
| 3 | Claude Opus 5.5 (max) | 67.2 | 70.9 | 47.3 | 80.6 |
| 4 | GPT-6.1 Sol (max) | 64.6 | 65.6 | 48.5 | 83.8 |
| 5 | Kimi K3.1 Pro (max) | 34.0 | 35.0 | 21.7 | 59.6 |
| 6 | GPT-6 Luna (max) | 22.0 | 26.6 | 11.7 | 39.1 |
| 7 | DeepSeek-V4.1-Flash-1017 (max) | 21.9 | 33.3 | 12.5 | 29.6 |
| 8 | HY4 (max) | 19.9 | 17.0 | 6.1 | 40.9 |
| 9 | Doubao-Seed-Evolving-1105 (high) | 17.2 | 25.3 | 5.2 | 26.4 |
| 10 | Qwen3.8 Max (xhigh) | 15.9 | 22.5 | 5.7 | 29.3 |
| 11 | GLM 5.3 Flash (max) | 13.6 | 28.8 | 3.2 | 15.9 |

Seven of eleven models stay below 35 even at their best setting. Effort matters as much as model choice: Claude Sonnet 5.5 runs 35.1 (low) → 57.6 (high) → 69.1 (max), and GPT-6 Astra 49.7 → 62.1 → 67.4. GPT-family models were run inside Codex CLI, everything else inside Claude Code.

![ProgramBench Pro framework: reference software with hidden source, a coding agent that interacts and observes, then rebuilds from scratch; episodes pass only if frontend and backend checkpoints both pass](../../../assets/images/blog/programbench-pro-cost-per-app-2.webp)

*The setup: black-box access to the reference app, eight hours to re-implement it, and an episode counts only when every frontend and backend checkpoint passes.*

## Same list price, 15× the bill

This is the part that should change how you pick a coding model. On the gateway's own price sheet, **Claude Sonnet 5.5 and GPT-6.1 Sol cost exactly the same: $2 per million input and $10 per million output** — and on Poixe both are $1.60 / $8.00 after the 20% discount.

The bills are not the same. The authors report a mean model cost per task of **$580.1 for Sonnet 5.5 (max)** and **$38.0 for GPT-6.1 Sol (max)** — the lab's own wording is that the top score "costs 15× as much". Through Poixe's 20% discount the same token mix would be $464.1 versus $30.4. For the price of one top-scoring run you could buy about 15 Sol runs; the score difference is 4.5 points.

Same $8 an hour, same list price per token. The gap is how many tokens the agent decides to spend: Sonnet 5.5 at max effort runs longer, explores more and delegates more.

## Where the eight hours go

- **Delegation is the lead.** With subagents disabled, Sonnet 5.5 falls from 69.1 to 54.2 and Opus 5.5 from 67.2 to 60.3 at the same budget. Subagents add 7.6× the exploration actions and 8.3× the new checks.
- **Agents are bad at knowing the clock.** Without a recent clock reading they underestimate the time left by a median of 40.6 minutes, and **335 of 777 runs end with two or more hours unused**.
- **Self-grading is generous.** Agents' own tests pass 97.2% of the time; the same runs score 46.0 on the hidden episodes.
- **Desktop media is the wall.** Terminal tasks score 80.6–86.6, desktop audio/photo apps 47.3–52.6 — exact output can be diffed, a GUI has to be read off screenshots.

## What to be careful about

- **Missing models.** Opus 5.6, Sonnet 5.6 and GPT-6.3 Astra, all released December 21 or later, are not in the test. Don't read 69.1 as the current ceiling.
- **Costs are model cost only.** No harness, machine time or human grading; "mean model cost per task" in the authors' own accounting.
- **Here's the judge.** Frontend checkpoints are scored by an agentic verifier running **Kimi K3 (high)**; the authors report 92.8% agreement with human labels on 370 episodes and an oracle score of 98.4% for the reference apps. An adversarial prompt can exploit a judge — that 7.2% is the margin you should keep in mind.
- **Pass/fail is strict.** An episode needs every checkpoint to match, so scores are not comparable with partial-credit benchmarks.

## The takeaway if you pay per token

If you are choosing a coding agent for long autonomous jobs — the scenario this blog's own Claude Code and Codex CLI posts describe — the benchmark says the cheap-per-token model is not the cheap-per-job model, and vice versa. GPT-6.1 Sol at max effort gets 93.5% of the top score for 6.6% of the top bill. Sonnet 5.5 at max effort is worth it only where the last few points decide whether the app works at all — and a 15× cost multiplier is a conscious choice, not a default. Whichever you pick, switch effort down for routine tasks: Sonnet 5.5 (high) drops to 57.6 and loses $580-per-app economics.

The benchmark and its trajectories are open (`github.com/Einsia/ProgramBench-Pro`), so you can rerun a task on your own provider before trusting any of this.

## Sources

- ProgramBench Pro paper (arXiv:2612.33947, submitted 2026-12-21): https://arxiv.org/abs/2612.33947
- ProgramBench Pro leaderboard, app list and cost chart: https://lab.einsia.ai/programbench-pro/
- Einsia AI press release on the benchmark's open-source release (December 2026): https://www.prnewswire.com/news-releases/einsia-ai-open-sources-programbench-pro-to-evaluate-coding-agents-ability-to-build-real-world-software-from-scratch-302974304.html
- Anthropic pricing (Claude Sonnet 5.5: $2 / $10 per MTok): https://platform.claude.com/docs/en/about-claude/pricing
- OpenAI API pricing (gpt-6.1-sol: $2 / $10 per MTok): https://developers.openai.com/api/docs/pricing
- Poixe price API, checked 2026-12-27 (`claude-sonnet-5-5` and `gpt-6.1-sol` both list $2 / $10, 20% off at checkout): https://backend.poixe.com/api/tool/price_v2
