---
title: "Tencent's Hypa drives robots with Claude Code and Codex: five tools, 34.0% to 64.7% success, $1.28 to $0.52 a task"
pubDatetime: 2026-12-29T08:12:00Z
modDatetime: 2026-12-29T08:12:00Z
description: "Tencent Hunyuan published Hypa on December 28, 2026: keep Claude Code or Codex as the harness, add five robot tools (/spec, /status, /observe, /act, /finish), and post-train Hy4 into Hy4-Hypa. Average success on RoboDojo and RoboTwin 2.0 rose from 34.0% to 64.7% while cost per task fell from $1.28 to $0.52 — all in simulation, with no repository link yet."
tags: [ai-agents, robotics, tencent-hunyuan, claude-code, benchmark]
draft: false
ogImage: "../../../assets/images/blog/tencent-hypa-physical-agent-cover.png"
---

![Pareto chart of success rate against cost per task for nine models on RoboDojo and RoboTwin 2.0](../../../assets/images/blog/tencent-hypa-physical-agent-cover.png)

*Figure 1 from Tencent Hunyuan's Hypa technical blog: mean task success rate against mean token cost per task, averaged over RoboDojo and RoboTwin 2.0. Image: Tencent Hunyuan.*

On December 28, 2026, Tencent Hunyuan's Hypa Team published **Hypa (Hunyuan Physical Agent)**, a Robot-Use Agent that starts from a deliberately unglamorous premise: robots do not need a new brain. Keep the harness that Claude Code and Codex already run — the loop, the tool calls, the context handling, the error recovery — and connect it to a robot through five tool endpoints. The team then post-trained its Hy4 base model on robot trajectories to produce **Hy4-Hypa**, and reports average success on two tabletop benchmarks rising from 34.0% to 64.7%.

![The Hypa technical blog header: title, summary and the one-minute Hypa video thumbnail](../../../assets/images/blog/tencent-hypa-physical-agent-2.png)

*The Hypa blog page on December 29, 2026: "Hypa: 拓展物理世界智能体", with the 60-second overview video. Image: Tencent Hunyuan.*

## Why reuse a coding agent at all

The argument in the blog is that coding agents and computer-use agents already do the hard parts of robot work — reasoning, planning, tool use, long-horizon execution — and that "code" already connects language to digital systems, so it can connect digital systems to physical ones. Tencent splits the system into four layers: **Model**, **Harness**, **Embodiment** (the robot) and **Physical Scene**. The harness is left untouched; the only new surface is the tool layer.

## Five endpoints, no privileged information

| Endpoint | What it returns / does |
|---|---|
| `/spec` | Static description of the robot, fixed for the episode: number of arms, degrees of freedom, mounting pose, camera intrinsics and extrinsics, action types with units and ranges, state column layout, time and action budgets |
| `/status` | Live state: end-effector poses, joint angles, gripper opening, plus time and actions remaining |
| `/observe` | Camera images with intrinsics and extrinsics; depth maps in millimetres for back-projecting pixels to 3D |
| `/act` | Runs a batch of commands of one action type and returns the results; on error it stops the rest of the batch and hands the error back to the agent |
| `/finish` | The agent decides the episode is over — success, failure, or gave up |

Two rules matter. The model gets everything the robot itself can observe, and **nothing** privileged: no ground-truth object poses, no task-completion signal. It has to judge success from camera images, which is what makes the same protocol portable across robots. The harness supports a normal **Tool Mode** and a **Code Mode** where the model writes and runs code that chains several tool calls in one turn (borrowed from Anthropic's Programmatic Tool Calling). Most of the numbers reported were collected in Code Mode, because image-heavy turns get expensive.

## How the benchmark was run

All models used the same five-tool interface: **RoboDojo** (54 tasks × 3 layouts = 162 scenes, 400-turn cap) and **RoboTwin 2.0 C2R** (50 tasks × 2 seeds = 100 scenes, 300-turn cap), with a 512k-token context, at most 50 images, a six-hour limit per scene and pass@1 scoring. GPT-6.3 Astra ran on Codex, Claude Fable 5.2 on Claude Code, and Gemini 4 Neon on AGY; every other model was tested on both Codex and Claude Code, keeping the better harness per benchmark.

Hy4-Hypa was trained on 300k general agent trajectories (coding, workplace tasks, computer use) plus 100k robot trajectories reconstructed from real-robot and UMI demonstrations. Any training task sharing an action–asset pair or a scene with a test task was excluded.

## The result that gets quoted

| Metric | Hy4 | Hy4-Hypa |
|---|---|---|
| Mean success, RoboDojo + RoboTwin 2.0 | 34.0% | **64.7%** |
| Mean tokens per scene | 14.03M | **4.76M** (−66%) |
| Mean cost per task | $1.28 | **$0.52** (−59%) |
| Median turns (32 RoboDojo scenes both solved via Codex) | 66 | **18** |
| Median time on those scenes | 23.7 min | **11.9 min** |
| RoboCasa365 zero-shot (50 atomic + 50 composite) | 23% | **46%** |

The lesson in the blog's own words: more, more varied and automatically verifiable environments did most of the work. The pipeline, **AutoRoboTask**, builds simulation tasks in two directions — a taxonomy-driven forward path (organise → compose → scale) and a reverse path that reconstructs a scene from a demonstration (imitate → reconstruct → explore) — packages them in the Harbor format, and gates each one on physical feasibility, goal alignment and reliable scoring.

## What a task costs, and what it costs at 80% off

The Pareto chart (cover image) is the honest part: Hy4-Hypa is the cheapest point, not the best one.

| Model | Success (avg of the two benchmarks) | Cost per task |
|---|---|---|
| Hy4-Hypa | 64.7% | $0.52 |
| DeepSeek V4.1 Flash 1214 | 58.4% | $0.61 |
| Hy4 | 34.0% | $1.28 |
| Qwen4-Max | 32.3% | $1.86 |
| Kimi K3.1 Pro | 42.9% | $3.19 |
| Gemini 4 Neon | 78.9% | $3.41 |
| GPT-6.3 Astra | 82.4% | $6.76 |
| GLM-5.4 | 42.6% | $8.98 |
| Claude Fable 5.2 | 88.4% | $66.87 |

Those costs are token spend during evaluation, so applying Poixe's 8 折 list price to the same token mix puts Claude Fable 5.2 at roughly $53.50 a task, GPT-6.3 Astra at $5.41, Gemini 4 Neon at $2.73 and DeepSeek V4.1 Flash 1214 at $0.49 — a 20% cut on the same trajectory, not a different ranking. On Poixe (2026-12-29) those model IDs are `claude-fable-5-2`, `gpt-6.3-astra`, `gemini-4-neon` and `deepseek-v4-flash`.

## The ablations are the practical part

- Removing depth maps alone costs at most 25% success. Removing **camera calibration** is what hurts: Kimi, Hy4 and Hy4 Flash drop 48.1%–86.8% when calibration and depth both go. GPT-6.2 Astra keeps its success rate but its median time doubles, 14.9 → 30.2 minutes.
- Extra 3D geometry tools (point clouds, fitting, triangulation) change results by −10.4% to +7.9%: no free lunch, and more tool-calling errors on Hy4 Flash.
- Dropping the wrist camera costs GPT-6.2 Astra and Kimi under 2%, and Hy4 actually gained 5.3% — but Hy4 Flash relies on it to know when it is done.
- Hiding the robot description barely affects Astra or Kimi; Hy4-series models lose about 30% success and need about 30% more requests.

Strip away calibration, depth and the code sandbox and the gap between Hy4-Hypa and DeepSeek V4.1 Flash grows from 5.5 to 16.1 points; 31 scenes were solved only by Hy4-Hypa. GPT-6.3 Astra still clears 90% in all three settings, but its turns climb 80.6 → 107.1 → 122.6 and its time 35.0 → 56.4 → 70.3 minutes.

## The catches

- **Simulation only.** Every number is from RoboDojo, RoboTwin 2.0 and RoboCasa365; the team says real-robot validation is next.
- **No repository link.** The blog says Tencent "aims to give the community a minimal, open-source framework" and that the RUA runtime carries no privileged information, but the page links no code, weights or license (checked 2026-12-29).
- **Self-reported.** No independent replication exists yet, and the harness is not neutral in practice: most runs used Code Mode.
- **The architecture diagram lists robot platforms** (AIRBOT Dual, FrankaDroid, R1Pro, Franka Panda), but the blog never says which arms produced the scores.

Hy4 and Hy4-Hypa are not in Poixe's model list (188 IDs on 2026-12-29), so you cannot call them. You can, however, run the harness this experiment is built on: Claude Code takes an Anthropic-compatible endpoint at `https://api.poixe.com` (no `/v1`), Codex takes `https://api.poixe.com/v1`, and prices are 8 折 off list with a $5 minimum top-up.

## Sources

- Tencent Hunyuan, "Hypa: 拓展物理世界智能体", 2026-12-28: https://hy.tencent.com/research/hypa (English: https://hy.tencent.ai/research/hypa?langVersion=en)
- Poixe model list, `https://api.poixe.com/v1/models` (188 IDs) and price sheet `https://backend.poixe.com/api/tool/price_v2`, both retrieved 2026-12-29
- Poixe pricing and top-up details: https://poixe.com/pricing and https://docs.poixe.com/en
- MLQ.ai news summary noting the blog's missing repository link: https://mlq.ai/news/tencents-hypa-runs-robots-through-claude-code-and-codex-agent-tools/
