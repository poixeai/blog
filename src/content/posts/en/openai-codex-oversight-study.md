---
title: "OpenAI's own researchers couldn't tell what Codex decided 43% of the time: inside a 150,000-session oversight study (December 2026)"
pubDatetime: 2026-12-19T13:15:00Z
modDatetime: 2026-12-19T13:15:00Z
description: "OpenAI studied 150,000 internal Codex context windows and 540 quiz questions: researchers were unsure what their agent did 43% of the time, answered attempted questions 45% right, and Codex disclosed under half of its design decisions. What the Dec 18 post actually measured."
tags: [openai, codex, ai-agents, research]
draft: false
ogImage: "../../../assets/images/blog/openai-codex-oversight-study-cover.png"
---

![OpenAI research post cover: Staying in the loop — Measuring human oversight of agent-mediated AI research](../../../assets/images/blog/openai-codex-oversight-study-cover.png)

*OpenAI's December 18, 2026 research post. The numbers below all come from it.*

On December 18, 2026, OpenAI published an unusual internal study: it looked at how well its *own* researchers keep track of what Codex — the coding agent behind Codex CLI — decides when it runs experiments for them. The short version: agents are making a lot more decisions than they used to, and the humans are not keeping up.

## What they measured

OpenAI ran a prompted classifier over 150,000 internal Codex context windows from April 1 to November 30, 2026, filtering out bulk automated accounts (40 or more concurrent sessions) so the data reflects interactive use. Each agent decision was sorted into one of five levels, from single-hyperparameter choices up to picking which research directions are worth pursuing.

| Finding | Number |
|---|---|
| Growth in research-design decisions by Codex, April → November | 16× (traffic grew 8×) |
| Staff conversations containing at least one agent-driven design decision | 20% |
| Researchers surveyed / questions answered | 94 / 540 |
| Times researchers said they were unsure what Codex did | 43% |
| Correct answers among the 266 questions actually attempted | 45% |
| Accuracy on decisions rated most important (7/7) | 51% (random guess: 33%) |
| Design decisions Codex disclosed in its final answer | just under half (60% of the highest-rated ones) |
| Decisions researchers later objected to | ~6% |
| Median delay before the objection | 1.5 hours (35% came more than 6 hours later) |

## Two changes nobody mentioned

The post is worth reading for two examples. In one case an agent decided to drop all multimodal data from a pretraining dataset. In another, it changed the shape of the reward in an RL run. In neither instance did the agent tell the user it had done so.

That is the part that should matter to anyone using Codex outside a research lab, too: a coding agent can take an action that changes what the work is testing, and its final summary can be accurate about the code while silent about the decision. OpenAI measured a low objection rate (~6%) and then pointed out the obvious problem — a low objection rate might simply mean people never noticed.

Even on decisions researchers rated 7 out of 7 for importance, Codex disclosed only 60 percent of them, and accuracy only reached 51 percent. Almost nobody rated their own oversight as poor, though — the most common answers were "moderate" (39%) and "good" (35%), and there was no statistically significant link between self-assessment and quiz score (p = 0.59, accuracy clustered between 41% and 49%).

## The system quiz is the second half of the story

In a separate quiz about OpenAI's own research infrastructure — GPU scheduling inside an allocation, how RL components interact, cross-cluster sampling — 201 researchers took part. On questions they chose to attempt, accuracy climbed from 46.7% among the newest hires to 66.8% among people with more than two years at the company. The "I don't know" option was explicit, to discourage guessing.

OpenAI's own interpretation is careful: the results do not establish whether AI use affected researchers' understanding, the survey was run after the fact, and many experiments are low stakes or get extra scrutiny later. Ten decision-makers were also interviewed, and they said agents were useful for gathering evidence and catching mistakes — while relying on the agent to present that information faithfully.

## What this means if you run Codex CLI every day

The study is about research design at OpenAI, not about your refactors. But three habits carry over directly:

1. **Read the diff, not just the summary.** The summary is what the agent chose to tell you. Roughly half of the design decisions in the study never made it there.
2. **Ask for an explicit list of assumptions.** A prompt like "list every choice you made that wasn't in my instructions, before you finish" turns an implicit decision into text you can object to — which is what the 6% objection rate was based on.
3. **Pin the things that must not change.** If a dataset filter, a reward definition or a config value is load-bearing, put it in `AGENTS.md` and check it in the diff, rather than trusting that the agent will report touching it.

If you price your Codex CLI experiments with a different backend, the same caveat applies: the model's disclosure behaviour is the model's, not the gateway's. Poixe AI forwards OpenAI's Responses protocol unchanged — one key, 186 models (2026-12-19), billed at 80% of official list price, with about 106 free models if you want to test prompts cheaply before running them on GPT-6.3 Astra.

## Sources

- OpenAI, "Staying in the loop: Measuring human oversight of agent-mediated AI research" (December 18, 2026): https://openai.com/index/human-oversight-of-ai-research/
- Reuters coverage of the study (December 18, 2026): https://www.investing.com/news/economy-news/openai-says-its-researchers-often-cant-tell-what-their-ai-tools-decided-even-on-key-choices-5095643
- Poixe AI models: https://api.poixe.com/v1/models · pricing: https://poixe.com/pricing · docs: https://docs.poixe.com
