---
title: "ARC-AGI-3D results: the best agent solves 45.8% of 3D tasks vs 88.1% for humans, and only 4 of 240 emergencies (December 2026)"
pubDatetime: 2026-12-19T16:20:00Z
modDatetime: 2026-12-19T16:20:00Z
description: "ARC-AGI-3D benchmark explained: 48 tasks in 12 simulated 3D scenes, 10 agent configurations, GPT-6 Astra vs Claude Opus 5.5 vs DeepSeek V4.1-Flash. The best setup (VISTA + Astra) solves 45.8% vs 88.1% for humans, scaffolding moves a model 28 points, and emergencies are solved 4 times in 240."
tags: [benchmark, agents, agent-harness, deepseek]
draft: false
ogImage: "../../../assets/images/blog/arc-agi-3d-cover.jpg"
---

![ARC-AGI-3D overview: 12 scenes, four levels, dual-track execution and the High-Level leaderboard (Figure 1 from the paper)](../../../assets/images/blog/arc-agi-3d-cover.jpg)

*Figure 1 from the ARC-AGI-3D paper (arXiv:2612.28817, December 2026). The right-hand leaderboard is the paper's own summary; the numbers below follow Table 2.*

A new benchmark called **ARC-AGI-3D** asks agents to do chores in simulated 3D rooms — reshelve library books, restock a clinic cart, mop a water leak — starting from an abstract one-line goal. Its first public results are a useful cold shower: the strongest agent system finishes 45.8% of tasks, a group of 20 humans finishes 88.1%, and timed emergencies are solved 4 times out of 240.

First, a name warning. This is **not** the ARC Prize Foundation's ARC-AGI-3 (the turn-based grid-game benchmark). ARC-AGI-3D comes from a different group — InfRec (Cardinal AI Lab) with the University of Chinese Academy of Sciences, Xidian University, UC Berkeley, NUS, CUHK-Shenzhen, SJTU and others — and is posted as arXiv:2612.28817 (cs.RO, submitted 17 December 2026).

## What the benchmark actually tests

The paper describes 12 interactive 3D scenes in five domains (industry and logistics, commercial and public services, domestic life, healthcare and labs, outdoor and sports), each with 48 task families across four levels:

- **L1** direct execution, **L2** scene-specific rules you must discover, **L3** longer coupled workflows needing planning and memory, **L4** a timed emergency dropped into L2.
- Every task pairs a **standard** prompt with an **abstract** prompt under identical starts and scoring predicates, giving 96 variants. Human annotators rate the abstract version as 66.49% implicit on average — details are omitted, not just reworded.
- The **High-Level track** gives an agent two camera views and a handful of actions (move, turn, interact) under a 100-unit energy budget: walking costs 1 unit per metre, blocking drains 2 per second, invalid interactions cost 5. Limits are 150 decisions, 1,800 s of game time, 14,400 s of wall time.
- The **Native track** exposes base, joint, gripper and sensor commands for five simulated robots under MuJoCo 4.1.0. Its tasks are verified solvable (48/48) by replay, but no autonomous model is scored on it yet.

## The scoreboard

Ten configurations ran 96 independent variants each, plus 24 transfer targets; the human reference is 20 volunteers doing 48 tasks each, first attempt.

| Configuration | Backbone | Independent (96) | Overall (120) |
|---|---|---|---|
| VISTA | GPT-6 Astra | 44 (45.8%) | 56 (46.7%) |
| Codex CLI | GPT-6 Astra | 39 (40.6%) | 46 (38.3%) |
| Claude Code | Claude Opus 5.5 | 24 (25.0%) | 30 (25.0%) |
| Continual Harness | GPT-6 Astra | 23 (24.0%) | 24 (20.0%) |
| Stateless H0 | GPT-6 Astra | 17 (17.7%) | 20 (16.7%) |
| Stateless H0 | Claude Fable 5.1 | 15 (15.6%) | 16 (13.3%) |
| Stateless H0 | Claude Opus 5.5 | 10 (10.4%) | 10 (8.3%) |
| Stateless H0 | DeepSeek V4.1-Flash | 3 (3.1%) | 3 (2.5%) |
| Stateless H0 | Qwen3.5-27B | 1 (1.0%) | 1 (0.8%) |
| Stateless H0 | Qwen3.6-27B | 0 (0.0%) | 0 (0.0%) |
| Humans (20 volunteers) | — | 846/960 (88.1%) | — |

## The scaffolding moves more than the model

The most striking result is not which model won. It is how much the harness around the same model changes the score.

On GPT-6 Astra, a stateless prompt scores 17.7%. Codex CLI reaches 40.6%. VISTA — a structured visual-memory harness — reaches 45.8%. Claude Code lifts Claude Opus 5.5 from 10.4% to 25.0%. Continual Harness, which adapts skills and subagents online, only gets 24.0% on Astra and shows negative transfer on L3.

That comparison is not free: VISTA spends roughly 4.3× more tokens per episode than the stateless Astra baseline, and each configuration runs with its own prompts, tools, memory and budget. The authors say so plainly — these are end-to-end system scores, not pure model scores.

Difficulty scales brutally. Across all ten configurations, the best result on independent L3 workflows is 8/24 (33.3%), and the best on L4 emergencies is 1/24 (4.2%).

## Emergencies are close to unsolved

L4 injects a timed event — a breaker trip, a freezer alarm, a stove fire — into an L2 task. Of 231 trials that reached an event, agents explicitly reported 60. Only 19 of the 231 events were resolved after onset (8.2%), and just three of those also finished the main task; a fourth L4 success prevented the event before it started.

Faster reporting does not mean faster fixing. With Astra, VISTA reports an event in 15.1 s versus 166.6 s for the stateless baseline, yet its immediate-handling rate is lower (55.6% vs 66.7%). Claude Code reports slower than Opus 5.5 with no tools (117.2 s vs 25.2 s) and acts immediately in only 16.7% of reported events.

## Abstract goals: exploration closes the gap, execution does not

Abstract prompts cut what agents say they plan to do in round one — DeepSeek loses 27.78 points of workflow coverage, Astra 26.74, Opus 5.5 16.99. By the end of an episode, visual exploration recovers most of it: Astra's coverage gap falls to 9.54 points and VISTA reaches 88.67% (standard) and 88.21% (abstract).

Physical completion still drops. VISTA goes from 25/48 on standard prompts to 19/48 on abstract ones, Codex CLI from 21/48 to 18/48, and humans from 91.3% to 85.0%. The authors read that as an execution loss in capable agents: saying the right sub-goal is not the same as carrying it out.

## What this does and doesn't prove

Read the paper's own limits before quoting the numbers:

- **One seed, one run.** The High-Level evaluation uses public seed 42 and one scored run per variant, because 1,200 full multimodal episodes are expensive. Private and multi-seed leaderboards are promised, not published.
- **Agents get more moves per turn.** Humans issue one action per decision; agents can submit up to five. The comparison is completion rate under each protocol, not speed.
- **Humans were first-attempt volunteers**, 20 of them, self-paced over a week, scored on their first completed attempt per task.
- **The authors used AI to build and analyze it.** The LLM usage statement credits OpenAI Codex for environment and evaluation code, testing, data analysis and drafting, and Google Gemini for simulator physics checks and technical text. Success is decided by fixed simulator predicates, not self-reports.
- **The Native track is a promise, not a score.** It shows the tasks are physically solvable; autonomous visuomotor evaluation is left as an open community track.

## If you want to run these agents yourself

The paper's Claude and GPT backbones are thin wrappers around a chat model plus a tool loop, which is exactly what Codex CLI, Claude Code and custom harnesses call. On Poixe AI the matching models are available under one key at 80% of list price (checked 2026-12-20; 186 models, ~106 free, $5 minimum top-up):

| Model in the paper | Poixe model ID | List (in / out per 1M) | Poixe (×0.8) |
|---|---|---|---|
| GPT-6 Astra | `gpt-6-astra` | $10.00 / $50.00 | $8.00 / $40.00 |
| GPT-6 Astra (newer snapshot) | `gpt-6.3-astra` | $8.00 / $40.00 | $6.40 / $32.00 |
| Claude Opus 5.5 | `claude-opus-5-5` | $4.00 / $20.00 | $3.20 / $16.00 |
| Claude Fable 5.1 | `claude-fable-5-1` | $10.00 / $50.00 | $8.00 / $40.00 |
| DeepSeek V4 Flash | `deepseek-v4-flash` | $0.2985 / $1.194 | $0.24 / $0.96 |

Two of the paper's models — DeepSeek V4.1-Flash and Qwen3.5-27B / Qwen3.6-27B — are not in Poixe's current list, and `deepseek-v4-flash` is a different checkpoint from V4.1-Flash, so treat the last row as the cheap local-testing option rather than a reproduction of the paper's 3.1%.

![ARC-AGI-3D's 12 scenes: cutaway views of the 12 simulated environments with human reference trajectories (Figure 10 in the appendix)](../../../assets/images/blog/arc-agi-3d-2.jpg)

*The 12 scenes, from an industrial park and a parcel station to a Chinese home kitchen and a tennis court (Figure 10, appendix).*

The takeaway for anyone building on top of these models: in this benchmark, the harness, the memory and the action budget matter at least as much as the model name — and "agentic" still means 4 out of 240 on the hard part.

## Sources

- [ARC-AGI-3D: Benchmarking Task Execution from Abstract Goals in Simulated 3D Environments](https://arxiv.org/abs/2612.28817) (arXiv:2612.28817v1, cs.RO, submitted 17 December 2026)
- [Paper HTML version](https://arxiv.org/html/2612.28817v1) (Table 2, Table 4, Sections 3–5, Appendix D.3; figures 1 and 10 used above)
- [Project page — InfRec / Cardinal AI Lab](https://www.cardinal-agi.com/benchmark/arc-agi-3d)
- [ARC Prize — ARC-AGI-3](https://arcprize.org/arc-agi/3) (the separate turn-based benchmark with the similar name)
- [Poixe AI models](https://api.poixe.com/v1/models) and [Poixe pricing](https://poixe.com/pricing) (186 models, ~106 free, ×0.8, $5 minimum; checked 2026-12-20)
- Related on this blog: [OpenAI's own researchers couldn't tell what Codex decided 43% of the time](/blog/posts/en/openai-codex-oversight-study/), [Cheapest LLM API for coding](/blog/posts/en/cheapest-llm-api-for-coding/)
