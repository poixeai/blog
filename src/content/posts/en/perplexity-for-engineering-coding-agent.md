---
title: "Perplexity for Engineering: a coding agent that runs tools on your own machines, at $10.92 a benchmark task"
pubDatetime: 2026-12-18T06:10:00Z
modDatetime: 2026-12-18T06:10:00Z
description: "Perplexity launched Perplexity for Engineering on December 17, 2026: a Mac app and CLI that switches frontier models mid-task, pairs a writer with a critic, and runs shell tools on your laptop or GPU server. It ties for first on the Artificial Analysis Coding Agent Index at 60 — at roughly 2.6x the API cost per task."
tags: [perplexity, coding-agent, benchmarks, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/perplexity-for-engineering-cover.png"
---

![Artificial Analysis Coding Agent Index v2.1 ranking and index vs cost per task](../../../assets/images/blog/perplexity-for-engineering-cover.png)

*Artificial Analysis Coding Agent Index v2.1, December 17, 2026: Perplexity CLI sits in the top two bars and in the expensive cluster of the cost scatter. Image: Artificial Analysis.*

Perplexity became a coding-agent vendor on December 17, 2026. The product is called **Perplexity for Engineering** — a Mac app plus a `perplexity` CLI for macOS and Linux, included with Pro, Max and Enterprise plans. The pitch is not a new model. It is the harness: one workspace that can call frontier models from different labs, switch between them mid-task, run two at once as writer and reviewer, and execute the shell and file tools on whichever machine you point it at.

## What actually shipped

| Piece | What it does |
|---|---|
| Mac app + CLI | Same agent in both; CLI is macOS and Linux, Windows and browser "coming soon" |
| Harness ("Code Mode") | Keeps task history, repo context and decisions in one place across model swaps |
| Model switching | Change provider between messages inside a task; status history stays |
| Writer + critic | Two models on one task, one writing code, one reviewing it |
| Connected Devices | Import your SSH config; run tools on a laptop, workstation or remote Linux/GPU box |
| Teammates | Persistent agents with standing assignments that keep working after the laptop closes |
| Remote monitoring | Follow sessions and review diffs from web, Slack, iOS, Android |

It also imports from Claude Code and Codex: chats become sessions, skills and slash commands become personal skills, remote MCP servers become a plugin. The gaps are worth reading before you migrate — per third-party documentation coverage, hooks, subagent definitions, settings files and local MCP servers do not come over, and the CLI reads `AGENTS.md` rather than `CLAUDE.md`. There is no VS Code extension either; you run `perplexity` in the integrated terminal.

## The benchmark: 60, from two models from two companies

Perplexity's headline number is **60.2 on the Artificial Analysis Coding Agent Index v2.1** (Artificial Analysis rounds it to 60). That ties GitHub Copilot Fusion (max) at 60 and puts it above Claude Code running Claude Opus 5.5 (max) at 58 and Gemini 4 Carbon (high) in Antigravity CLI at 55.

The configuration that got there is the interesting part: **Gemini 4 Carbon on high writes the code, Claude Opus 5.5 on max reviews it.** Neither model alone reaches 60 in its own provider's harness. On FrontierCode-AA 2.0 the pairing scores 46%, against 38% for Gemini 4 Carbon alone — behind only Claude Fable 5.2 in Claude Code (49%). It gets 68% on Terminal-Bench 4.1 and 67% on SWE-Atlas-QnA-AA, three points above Gemini alone on each.

## What the 60 costs

Artificial Analysis prices every agent at pay-per-token API rates, and that is where the review model shows up:

| Agent and model | Index | API cost per task |
|---|---|---|
| Perplexity CLI — Gemini 4 Carbon + Opus 5.5 critic | 60 | **$10.92** |
| GitHub Copilot Fusion (max) | 60 | $4.13 |
| Claude Code — Claude Opus 5.5 (max) | 58 | $12.61 |
| Antigravity CLI — Gemini 4 Carbon (high) | 55 | $9.75 |

The Opus 5.5 critic accounts for $2.79 of the $10.92. So doubling up on models buys five points over Gemini alone, and costs **about 2.6× the cheapest way to reach the same score**. The run is also slow: 58.7 minutes per task against a median of 38.5 minutes across agents.

Two caveats on those dollars. They are API-equivalent costs, not what a Perplexity subscriber pays: CLI sessions are Computer sessions and burn **Computer credits**, not Perplexity API credits. Check with `/usage` in a session or `perplexity computer usage` in the shell. Perplexity's billing help page was behind a bot check the day of launch; third-party coverage reports Max includes 10,000 credits a month, and that the CLI exits with code 9 when credits run out.

The counter-argument is Perplexity's own harness study, which has a real conflict of interest but is the only published data on the harness itself: on Terminal-Bench 4.1, its Computer harness landed within two percentage points of the provider's native harness on every model, at 21% lower API cost than Codex and 28% lower than Claude Code for Claude Opus 5.5 (56% pass rate at $3.04 per task, versus Claude Code's 55% at $4.31).

## What it means if you build on APIs

The launch is the clearest sign yet that in 2026 the gap between coding agents is mostly **harness plus routing**, not the model. Perplexity's top score comes from gluing a Google model and an Anthropic model together — the same direction as Copilot Fusion and Devin's multi-model setups. If you would rather assemble that yourself, the models are available individually: Claude Opus 5.5, Claude Fable 5.2 and the Gemini 4 family (`gemini-4-neon`, `gemini-4-hydrogen`, `gemini-4-argon`) are all on Poixe AI under one key, at 8.0 折 off official list prices, with a $5 minimum top-up and three protocols — so Claude Code, Codex CLI or a script of your own can reach the same endpoints without another subscription. You will not get Perplexity's Code Mode harness or its writer/critic orchestration; that is the thing they are now charging for.

## Sources

- Perplexity, "Introducing Perplexity for Engineering" (Dec 17, 2026): https://www.perplexity.ai/hub/blog/introducing-perplexity-for-engineering
- Artificial Analysis, "Perplexity CLI ties GitHub Copilot Fusion to lead the Coding Agent Index at 60": https://artificialanalysis.ai/articles/perplexity-cli-ties-github-copilot-fusion-to-lead-the-coding-agent-index
- Artificial Analysis Coding Agent Index: https://artificialanalysis.ai/agents/coding-agents
- Smarter Than Us, Perplexity CLI setup, billing and migration notes (Dec 18, 2026): https://smarterthanus.ai/perplexity-cli-coding-agent-index-cost-setup/
- SiliconANGLE launch coverage: https://siliconangle.com/2026/12/17/perplexity-moves-into-vibe-coding-with-its-rival-to-claude-code-and-cursor
- Poixe AI pricing and model list: https://poixe.com/pricing · https://api.poixe.com/v1/models (2026-12-18)
