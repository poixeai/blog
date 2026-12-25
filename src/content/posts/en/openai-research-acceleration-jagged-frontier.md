---
title: "OpenAI's research acceleration update: 7 unpublished models, ECI +22 points in 2026, $2,400 a day per researcher"
pubDatetime: 2026-12-25T04:45:00Z
modDatetime: 2026-12-25T04:45:00Z
description: "OpenAI updated its research acceleration report on December 23, 2026: the internal OpenAI ECI now includes seven previously unpublished models, the top score rose about 22 points in 2026, and agents finish 46% of 2–4 hour tasks unaided. The numbers, the caveats, and where the frontier is still jagged."
tags: [openai, ai-research, benchmarks, agents]
draft: false
ogImage: "../../../assets/images/blog/openai-research-acceleration-cover.jpg"
---

![OpenAI: Research acceleration: The jagged frontier — official cover](../../../assets/images/blog/openai-research-acceleration-cover.jpg)

*Cover: OpenAI's official card for "Research acceleration: The jagged frontier", first published 2026-11-18 and updated 2026-12-23.*

OpenAI published "Research acceleration: The jagged frontier" on November 18, 2026, its second public report on how much of its own AI research its models now do. Two days before Christmas, on December 23, it slipped an interim update onto the same page: **seven previously unpublished internal models** were added to its capability index, and the top score on that index rose **about 9 points in 2025 and a further 22 points in 2026**.

That is the headline. The rest of the update is a set of usage numbers that say something more awkward: researchers are spending less on agents per day than they were in October, while burning slightly more tokens.

## The three numbers that changed on December 23

| Metric | November 18 report | December 23 update |
|---|---|---|
| OpenAI ECI input | 20 public OpenAI models + 28 other models | adds 7 unpublished internal models and latest public releases |
| Top OECI score | frontier trend of +16.4 points/year since Aug 2025 | +~9 points in 2025, then +22 points in 2026 |
| Experiments per active experimenter | 1.68× the 2025 baseline (4 weeks to Oct 18) | 2.83× the 2025 baseline (4 weeks to Nov 22) |
| Median daily API-equivalent usage | $1,500/day in September | $2,400/day in October; then −44% by Nov 24 |

The index, called OpenAI ECI (OECI), is an internal version of Epoch AI's Epoch Capabilities Index: same idea, but scored on a mix of public and OpenAI-only benchmarks. OpenAI's original method measured a frontier slope of 16.4 points per year since August 2025 against the 14 points per year Epoch reported since late 2024.

## The spend number went down, and that's the interesting part

Per-researcher usage in October: median **$2,400 a day**, 90th percentile **$23,000 a day**, up 62% and 105% from $1,500 and $11,000 in September, all valued at API list prices.

Then the update says that from **October 18 to November 24**, median daily usage valued at API list prices **fell 44%** while median blended token usage **rose 3%**. OpenAI attributes the drop to more efficient models and is explicit that these figures are neither OpenAI's internal costs nor what customers spend.

Two other ratios from the original report, both worth keeping straight:

- By September, the API-equivalent value of agentic use inside OpenAI's research org was about **twice** its non-equity compensation (equity, 70–80% of researcher pay, is excluded).
- Internal deployment — internal Codex, ChatGPT and API — is still only **2% of total research compute**.

Agent wall-clock time has grown alongside: from 0.5 to **5.7 agent workdays per researcher per day**, an 11× jump (one agent workday = eight hours of agent runtime). Pretraining and posttraining teams average roughly eight workdays per researcher per calendar day; scaling and infrastructure about four. By mid-October, more than two-thirds of measured researchers averaged a daily peak of at least four concurrent agents, and more than 10% at least sixteen.

## Where the frontier is jagged

Estimated success without human intervention, by how long the task would take a person:

| Task length (human estimate) | March 2026 | October 2026 |
|---|---|---|
| 2–4 hours | 23% | 46% |
| 4–8 hours | 13% | 35% |

And broken down by task, for August 1 – October 18, 2026:

| Task | Success without human intervention |
|---|---|
| Monitoring training runs / runs for issues | 79% |
| Answering technical questions | 72% |
| Communicate (category) | 69% |
| Analyze (category) | 58% |
| Build (category) | 43% |
| Launching training runs | 35% |
| Building eval / RL / agent environments | 29% |
| Writing code for inference and serving stacks | 25% |

So the same agent that watches a training run at 79% gets 25% on inference and serving code. OpenAI's own reading: while performance is that uneven, the weak categories become the bottleneck for overall uplift.

## What researchers say they would trade

A survey of 101 research staff in late August–early September asked what they would give up to keep frontier coding agents for three months. Median answers: **40% of team headcount**, or in a separate question **30% of team compute** — and **50% of team compute** if the same question were asked in January 2027. Respondents also said that without coding agents, their team would need a median of three months to produce work equal to their last month's output.

A second survey in late October put it bluntly: **27 of 28** respondents picked or leaned toward OpenAI's latest internal model over a mid-career human research engineer plus a 2024 model such as o1-preview. The remaining respondent declined the framing and said they would pick GPT-6 Astra over the human-assisted option.

On where ideas come from, the answers were less dramatic than the index: for the GPT-6 Astra and GPT-6.2 Astra releases, posttraining and safety monitoring researchers said people came up with every idea they named and models helped implement them. Pretraining researchers said the same for GPT-6 Astra; for GPT-6.2 Astra they described developing ideas in conversation with Codex, with one crediting Codex for key insights.

## What the report itself admits

- These are **estimates**, and methods were revised: the December charts and the November publication do not match for earlier dates.
- Usage metrics cover **interactive use only** and exclude inference for automated research fleets, which was still lower than interactive token usage through late November.
- OpenAI says it is deliberately holding back its newest, most powerful models in research "in proportion to our confidence in their safeguards", which moderates the growth in these charts.
- Researchers quoted in the report list what agents are bad at: "poor taste" in research ideas, AI slop PRs, rabbit-holes on unnecessary steps, invalid analysis assumptions.
- **Safety & Alignment** had the largest absolute increase of any research area, documented workweeks up **77%** from January to September, with a measurable inflection after the July 2026 Hugging Face incident.
- The conclusion says the historical trends "may not be predictive", and that publishing RSI indicators "should not be read as an intention to pursue full RSI".

## Why this matters if you pay per token

The report's most useful lesson is its accounting convention. Every usage figure is **valued at API list prices** — a bookkeeping number, not an invoice. The same convention is worth applying to your own bill: list price, discount, and actual spend are three different columns.

For reference, Poixe AI's `/v1/models` listed 188 model IDs on December 25, billed at 0.8× list price with a $5 minimum top-up — so the report's $2,400-a-day median would read about $1,920 at that rate. The interesting part is not the multiplier, but that OpenAI's own data shows spend falling while usage rises: efficiency, not volume, is what moves the cost line.

## Sources

- OpenAI, "Research acceleration: The jagged frontier" (published 2026-11-18, interim update 2026-12-23): https://openai.com/index/research-acceleration-jagged-frontier/
- OpenAI, OpenAI ECI methodology and Epoch Capabilities Index comparison, same page (accessed 2026-12-25)
- Poixe AI, `GET https://api.poixe.com/v1/models` → 188 model IDs (2026-12-25)
