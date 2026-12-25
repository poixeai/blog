---
title: "DeepMind's MultiVerse benchmark: the best agent solves 70% of everyday app tasks, and 29.5% never ask the user"
pubDatetime: 2026-12-25T15:15:00Z
modDatetime: 2026-12-25T15:15:00Z
description: "MultiVerse puts 12 models through 796 tasks across 35 simulated services (Gmail, Slack, Stripe, GitHub) under five agent harnesses. GPT 6 Astra tops out at 70.0%, Kimi K3 leads open weights at 52.4%, and 29.5% of multi-turn attempts end without the agent ever asking the user. The numbers, the harness effect, and the catch about the test date."
tags: [deepmind, benchmark, agents, tool-use, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/deepmind-multiverse-benchmark-cover.png"
---

![MultiVerse Desktop sandbox: the GridwellMail, Reminders and Messages replicas](../../../assets/images/blog/deepmind-multiverse-benchmark-cover.png)

*MultiVerse's sandbox, frozen at a single state: a Gmail-style mailbox, reminders, a contacts/messages app and a calendar, all wired to one user profile (arXiv 2611.37957, Figure 1).*

A new Google DeepMind benchmark landed in the news cycle on **December 25, 2026**, and its headline is blunt: even the best model–harness pairing completes only **70.0%** of everyday, cross-app tasks. The paper, [MultiVerse](https://arxiv.org/abs/2611.37957) (posted November 27, 2026), is about the tasks people actually delegate — "email my husband to move tonight's dinner", "check the invoice before paying" — not coding puzzles.

## What MultiVerse actually runs

- **35 simulated services** and **809 tools** built from real API documentation: a Gmail replica (called GridwellMail in the sandbox), Google Calendar, Drive, Slack, WhatsApp, Zendesk, Salesforce, HubSpot, Stripe, Instagram, GitHub, Spotify. Everything is a self-contained sandbox, so every run starts from the same state.
- **796 tasks**: 396 validation (used for the public numbers) and 400 hidden test tasks kept for a model-submission leaderboard.
- **Four settings**: single-turn execution (ST), single-turn plus behavioural instructions (IF), multi-turn clarification (MT) where a deliberately reticent user simulator holds the missing detail, and MTIF which combines both.
- **12 models** (9 proprietary, 3 open-weight) × **5 harnesses** — a bare loop plus the end-user harnesses **Hermes, OpenCode, OpenHands and OpenClaw** — run three times each: 71,280 scored attempts, 320 model calls per attempt, high reasoning effort.
- Tasks are not small: a median of **148.5 candidate tools** across a median of six services, and the reference solution takes a median of **17 tool calls** across at least three tools and two services.

## The leaderboard: 70% is the ceiling

Bare-harness average across the four settings, three-run means:

| Model | Success | Model | Success |
|---|---|---|---|
| GPT 6 Astra | **70.0%** | Kimi K3 | 50.1% |
| Gemini 3.8 Flash | 67.3% | Claude Sonnet 5 | 43.9% |
| Claude Fable 5 | 67.1% | Claude Opus 4.6 | 38.3% |
| GPT 5.6 Sol | 57.8% | Gemini 3.1 Pro | 37.7% |
| GPT 5.4 | 55.7% | GLM 5.2 | 31.8% |
| Gemini 3.5 Flash | 53.4% | DeepSeek V4 Flash | 18.2% |

![MultiVerse Figure 3: success rates by model, harness and setting](../../../assets/images/blog/deepmind-multiverse-benchmark-2.png)

*Figure 3 from the paper: 12 models × 5 harnesses × 4 settings. The dark blue Average block is the table above (arXiv 2611.37957).*

The top single pairing is **GPT 6 Astra with a bare harness or with OpenHands, both 70.0%**; harness-averaged, Astra still leads at 68.2%. The best open-weight result is **Kimi K3 at 52.4% under OpenClaw** (50.1% bare) — a 17-point gap to the top. Note the flakiness: average success across all attempts is 49.2%, but only **32.9%** of tasks were solved in all three runs.

## Where the failures come from

- **Agents don't ask.** In the multi-turn setting, **29.5%** of attempts ended after a single agent turn with no user reply. Only **4.7%** of those succeeded, against **50.5%** when the agent got a reply. Consultation rates range from 47.7% (Gemini 3.5 Flash) to 96.2% (GPT 6 Astra).
- **Right outcome, wrong process.** In the instruction settings, **30.6%** of failed attempts passed every state and response check but broke a behavioural instruction; the worst categories are response format, when to ask for clarification, and avoiding redundant tool calls. DeepSeek V4 Flash had the highest violation rate in all nine categories; GPT 6 Astra the lowest on clarification (1.1%).
- **Harness matters less than you'd think — on average.** End-user harnesses land 0.05 points below the bare loop overall, though individual pairings swing hard: on multi-turn tasks OpenHands is 10.3 points *above* bare for Claude Sonnet 5 and 10.7 points *below* for Claude Opus 4.6. No harness is consistently best.

## The catch: read the run dates

The evaluations ran **August 25 to September 25, 2026**. That is why the model list still shows Gemini 3.1 Pro, Claude Opus 4.6 and GLM 5.2 rather than December's Claude Opus 5.6, Gemini 4 Neon or GLM 5.4. MultiVerse is a strong harness-robustness test and a decent explanation of why agents feel unreliable; it is not a ranking of today's models. The repo ([google-deepmind/MultiVerse](https://github.com/google-deepmind/MultiVerse), Apache-2.0, 50 stars on 2026-12-25) ships the tasks, the sandbox and the harness configs, so you can rerun it.

## If you want to rerun it yourself

Ten of the twelve benchmark models are on [Poixe AI](https://poixe.com/pricing)'s live list today — `gpt-6-astra`, `gemini-3.8-flash`, `claude-fable-5`, `gpt-5.6-sol`, `gpt-5.4`, `gemini-3.5-flash`, `kimi-k3`, `claude-sonnet-5`, `claude-opus-4-6` and `deepseek-v4-flash` (GLM 5.2 and Gemini 3.1 Pro are the two missing). One key covers all of them at 20% below list, from $5, over an OpenAI-compatible endpoint at `https://api.poixe.com/v1`; the open harnesses in the study (Hermes, OpenCode, OpenHands, OpenClaw) all accept a custom base URL. The useful experiment is cheap: fix the harness, swap the model, and see whether the 70% ceiling holds on your own tasks.

## Sources

- Yang et al., *MultiVerse: A Trustworthy Tool-Use Benchmark for Real-World Task Delegation under Harnesses*, arXiv:2611.37957 — abstract, Sections 4–5 and Figures 1, 3, 5: https://arxiv.org/abs/2611.37957
- Paper HTML (figures and tables used above): https://arxiv.org/html/2611.37957v1
- Code and harness configs: https://github.com/google-deepmind/MultiVerse (Apache-2.0; 50 stars, 8 forks via GitHub API on 2026-12-25) · project site: https://multiverse-benchmark.com
- The Decoder, "Even top AI agents still miss nearly a third of everyday tasks, new Google DeepMind benchmark finds" (December 25, 2026): https://the-decoder.com/even-top-ai-agents-still-miss-nearly-a-third-of-everyday-tasks-new-google-deepmind-benchmark-finds/
- Poixe AI pricing and live model list: https://poixe.com/pricing · `GET https://api.poixe.com/v1/models` → 188 ids on 2026-12-25
