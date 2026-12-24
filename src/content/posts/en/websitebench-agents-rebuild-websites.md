---
title: "WebsiteBench: AI agents rebuild full-stack sites at 7.3%–26.1%, and Claude Opus 5.5 costs $305 a task (December 2026)"
pubDatetime: 2026-12-25T03:15:00Z
modDatetime: 2026-12-25T03:15:00Z
description: "WebsiteBench (arXiv:2612.39766) gives eight agents 16 hours and browser-only access to rebuild 70 full-stack websites, graded by 46,916 hidden tests. Claude Opus 5.5 leads at 26.1% but passes only 21.8% of interactive workflows and costs $305.1 a site; GPT-6.1 Sol reaches 20.2% for $35.8. Full table, three failure modes, and the same workload priced at 0.8x list."
tags: [benchmark, ai-agents, claude, pricing]
draft: false
ogImage: "../../../assets/images/blog/websitebench-agents-rebuild-websites-cover.png"
---

![WebsiteBench leaderboard, table view: eight models, overall scores, cost per task](../../../assets/images/blog/websitebench-agents-rebuild-websites-cover.png)

*Screenshot: website-bench.com leaderboard, captured 2026-12-25.*

The question WebsiteBench asks is the one every scraper and every "clone this app" prompt avoids: can an agent rebuild a working full-stack website by clicking through it in a browser, with no source code? The paper (arXiv:2612.39766, submitted December 23) puts a number on it. Across 70 expert-built websites and 46,916 hidden tests, eight frontier models pass between 7.3% and 26.1% of the suite. The best model, Claude Opus 5.5, misses nearly three quarters of the tests — and costs $305 per site while doing it.

## How the benchmark is set up

Each task hands an agent one live reference website, a 16-hour budget and browser access plus permitted media only — no HTML, API, JS or CSS. The agent explores, then ships an offline replica that has to match appearance and behaviour, including state that survives restarts, with no evaluator feedback during the build.

![WebsiteBench pipeline: observe the reference site through the browser, build an offline clone, then grade it](../../../assets/images/blog/websitebench-agents-rebuild-websites-2.png)

*Figure 1 of the paper: the three stages — observation, exploration and implementation, evaluation.*

Grading runs 46,916 hidden tests in three tiers: Request (single page responses, T1), Browser (multi-step interactions and cross-page state, T2) and System (boot and restart behaviour, T3). Scoring is all-or-nothing per checkpoint: a function only counts if every visual checkpoint passes too.

## The leaderboard

| Model | Overall | Request | Browser | System | Cost/task | Tokens | Turns |
|---|---|---|---|---|---|---|---|
| Claude Opus 5.5 | 26.1% | 71.2% | 21.8% | 35.7% | $305.1 | 1,095.6M | 2,234.8 |
| GPT-6.1 Sol | 20.2% | 59.7% | 15.9% | 31.8% | $35.8 | 136.5M | 1,023.1 |
| Claude Opus 5 | 17.1% | 58.8% | 12.9% | 28.8% | $202.0 | 352.6M | 807.8 |
| GLM-5.3-Flash | 14.7% | 42.6% | 11.4% | 26.2% | $4.9 | 154.2M | 565.2 |
| DeepSeek-V4.1-Flash | 13.5% | 39.9% | 9.8% | 29.7% | $4.6 | 133.1M | 583.3 |
| Grok 4.6 | 12.1% | 39.3% | 8.3% | 29.5% | $75.0 | 37.1M | 396.5 |
| Kimi K3 | 10.6% | 41.0% | 6.8% | 25.6% | $36.1 | 83.7M | 574.1 |
| Qwen3.8-Max | 7.3% | 28.7% | 4.1% | 22.8% | $9.6 | 30.3M | 253.5 |

*Table 2 of the paper. Cost and tokens are means per task; token counts include input and output.*

## Pages copy fine, logic does not

The gap between tiers is the whole story. Request pass rates climb 42.5 points from Qwen3.8-Max to Opus 5.5 (28.7% → 71.2%); Browser pass rates climb only 17.7 points (4.1% → 21.8%). Stronger models widen the gap instead of closing it, from 24.6 to 49.4 points. Browser tests are 84.8% of the hidden suite (39,765 of 46,916), so overall rank is identical to Browser rank for all eight models. A model that can lay out a page is still a long way from one that can re-implement a booking flow.

The System tier is the one place the ranking reshuffles: scores only span 12.9 points (22.8%–35.7%), and DeepSeek-V4.1-Flash (29.7%) and Grok 4.6 (29.5%) both beat Claude Opus 5 (28.8%) and GLM-5.3-Flash (26.2%). Shipping something that boots is a different skill from shipping something that behaves.

## Three ways the agents lose

- **Underexploration.** Important behaviour is never discovered, so it is never rebuilt.
- **Failure to implement what they saw.** Agents fail to reproduce 89.7% of the stateful workflows they explored — 85.3% for Opus 5.5, 88.6% for GPT-6.1 Sol, 94.6% for Grok 4.6 despite its high exploration rate.
- **Quitting early.** Median wall-clock time ranges 0.99–10.36 hours, 68.1%–100% of runs end themselves, and six of eight models stop below 5 hours out of a 16-hour budget.

The most actionable result is the small side experiment: on 18 sites, handing Grok 4.6 a human exploration trace lifted the unweighted site mean from 2.8% to 9.8%, mostly by turning failing runs into launchable candidates. In this benchmark a few hours of human clicking bought more than 3x — the kind of gain a team would normally hope to get from a bigger model.

## What this workload costs at 0.8x list

Six of the eight models are listed on Poixe. The benchmark's own mean cost per task is billed at list prices, so the same token mix at Poixe's 0.8x rate is straightforward — the same discount applies to cache reads:

| Model | Benchmark cost/task | Poixe rate ($/M in / cache / out) | At 0.8x | 70-site run |
|---|---|---|---|---|
| Claude Opus 5.5 | $305.1 | $4 / $0.2 / $20 | $244.1 | ~$17,086 |
| GPT-6.1 Sol | $35.8 | $2 / $0.1 / $10 | $28.6 | ~$2,005 |
| Claude Opus 5 | $202.0 | $5 / $0.5 / $25 | $161.6 | ~$11,312 |
| Grok 4.6 | $75.0 | $2 / $0.5 / $6 | $60.0 | ~$4,200 |
| Kimi K3 | $36.1 | $2.94 / $0.29 / $14.71 | $28.9 | ~$2,022 |
| GLM-5.3-Flash | $4.9 | not listed | — | — |
| DeepSeek-V4.1-Flash | $4.6 | not listed | — | — |
| Qwen3.8-Max | $9.6 | not listed | — | — |

*Estimated by scaling the published mean cost by 0.8, which assumes the same input/output/cache mix; the paper does not publish that split. GLM, DeepSeek V4.1 Flash and Qwen3.8 Max are not in Poixe's 188-ID model list as of 2026-12-25.*

Read that table as a ratio, not a bill. GPT-6.1 Sol scores 20.2% for about one ninth of Opus 5.5's cost; DeepSeek-V4.1-Flash scores 13.5% for 1.5% of it, on 133M tokens. If an agent has to click through a site 583 times, token price matters more than the last four benchmark points. For anyone building the tool rather than benchmarking it, the cheap tier plus a human trace looks like the better buy today.

## On Poixe

The six listed models are available under their benchmark names — `claude-opus-5-5`, `claude-opus-5`, `gpt-6.1-sol`, `grok-4.6`, `kimi-k3` — through `https://api.poixe.com/v1` (OpenAI-compatible) or `https://api.poixe.com` for Anthropic Messages (no `/v1`). Claude Sonnet 5.6 at $1.60/$8.00 per million is the cheaper way to try the same agent loop before committing an Opus budget. Top-ups start at $5, and prices are 20% below Anthropic, OpenAI and xAI list.

## Sources

- arxiv.org/abs/2612.39766 (WebsiteBench, submitted 2026-12-23) and arxiv.org/html/2612.39766v1 (Table 2, trajectory analysis)
- website-bench.com (leaderboard and task description, 2026-12-25)
- github.com/TIGER-AI-Lab/WebsiteBench (1,201 stars, Apache-2.0, 2026-12-25)
- huggingface.co/papers/2612.39766
- api.poixe.com/v1/models and backend.poixe.com/api/tool/price_v2 (2026-12-25)
