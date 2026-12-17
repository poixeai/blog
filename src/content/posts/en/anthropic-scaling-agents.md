---
title: "Anthropic's 43,000 agents vs 5,300 employees: the scaling agents report in 12 numbers"
pubDatetime: 2026-12-17T16:15:00Z
modDatetime: 2026-12-17T16:15:00Z
description: "Anthropic Institute's Dec 15 report on eight months of internal agent teams: 43,000 agents vs 5,300 employees, 38% working in 100+ agent teams, and a team scaling factor between 0.38 and 0.91."
tags: [anthropic, ai-agents, research, claude]
draft: false
ogImage: "../../../assets/images/blog/anthropic-scaling-agents-cover.png"
---

![Anthropic Institute report 'Evidence from scaling agents at Anthropic' — the four summary findings, captured 2026-12-18](../../../assets/images/blog/anthropic-scaling-agents-cover.png)

*Anthropic Institute, "Evidence from scaling agents at Anthropic", published Dec 15, 2026. Captured 2026-12-18 (CST).*

On **December 15, 2026**, the Anthropic Institute published "Evidence from scaling agents at Anthropic" — eight months (March to October 2026) of data from how Anthropic itself runs Claude agents. It is not a product announcement. It is a measurement report, and a few of the numbers are striking even for people who already use coding agents daily.

## The headline numbers

Anthropic's most-used internal agent platform had **about 43,000 agents running at any one time in October 2026**, against **about 5,300 employees**. In August that agent figure was about 30,000. The median researcher on a research team peaked at **about 10 agents working at once per day** in October, up from about three in March; for the top 10% of employees the daily peak was at least 50, up from seven.

The shape of that work changed as well:

| Metric | March 2026 | October 2026 |
|---|---|---|
| Agents in teams of 10 or more | 1% | 72% |
| Agents in teams of 100 or more | 0% | 38% |
| Public company messages sent to or from an agent | 3% | 99.3% |
| Agent output tokens for work taking a person a workweek or more | 4% | ~70% |
| Successful person-involved sessions that were open-ended | 5% | 41% |
| Work volume, as multiple of March | 1× | ~195× |

By the report's estimate, the agents' October workload was about **195 times** March's — enough work in an afternoon to match the entire month of March (3.8 hours). It also notes the median coding agent starts work about **40 seconds** after launch and merged its first change about **three days** after starting, versus about **16 days** for the median new technical hire in 2025.

## Larger teams, quantified

The report's main idea is the **team scaling factor** (λ): how much faster a bigger team of agents reaches a given level of performance. At 0, adding agents does nothing; at 1, twice the agents are twice as fast.

- Across **14 internal tests**, the factor ranged from **0.38 to 0.91**, depending on how cleanly the task splits into independent pieces.
- Teams of 100 agents reached **50% of the final score about four times faster** than teams of 10, and **95% about ten times faster** — the latter on only about 1.14× as many output tokens, in a tenth of the time.
- Upgrading the model beat adding agents on one training-step test: a four-agent team on Claude Opus 4.8 managed a 1.08× speedup, Opus 5 about 1.4×, and Opus 5.5 about 2.2×. A single Opus 5.5 agent got about 1.9×.
- In a drug-design test with life sciences partners, a 100-agent team matched a 10-agent team's predicted antibody design quality in about half the time (factor ~0.3).
- In a microscope test, 16 agents observed in 10 minutes what four agents took 24 minutes to observe — but with only one microscope, going from 8 to 32 agents added just ~20% more observations. Hardware still caps the curve.

![Figure 3 from the report: share of working agents by team size, March to October 2026, with 100+ agent teams at 38% in October](../../../assets/images/blog/anthropic-scaling-agents-2.png)

*Figure 3 from the report: share of working agents by team size, March to October 2026. Captured 2026-12-18.*

## The funny failure mode is the honest part

The report is refreshingly willing to show the mess. One agent team needed a permission approval **61,435 times in a single day**: every simple command required its own script, version number, planning memo, practice run and follow-up report. The team had added 11 more agents just to process the paperwork and built its own release system.

It also cautions against reading message counts as productivity: "the volume of messages and new code almost certainly overstates how much more productive agents are." In a March–October sample, about 75% of agent-written code changes and 85% of human ones were still largely in place a month later. And oversight becomes the bottleneck: in May 2026, an engineer would need over 10 workweeks to read what their agents write in one workweek. By October, about a third of agents' output tokens went to agents checking themselves and each other, and in roughly two of every three sessions an agent corrected itself.

## What it means if you are paying the API bill

Two takeaways for teams running agents through an API key: work is moving from single chat turns to long-running, multi-agent sessions, and token volume — not request count — becomes the budget line. One 1,000-agent team Anthropic mentions formalizing a Fermat's Last Theorem proof in 30 hours is the extreme end; even a modest five-agent coding loop multiplies reads, tool output and self-checks.

If you are testing agent workflows, Poixe AI serves Claude, GPT, Gemini and DeepSeek models behind one key at the same base URL, `https://api.poixe.com/v1` (Anthropic Messages: `https://api.poixe.com`, no `/v1`), with 185 models listed on 18 December 2026, billing at vendor list price times the platform discount (the docs use 8.0 折, i.e. 20% off, as the example), and top-ups from $5. You can move a loop from `claude-opus-5-5` to `gpt-6.2-sol` by changing one string and compare the real cost per finished task, which is the comparison the report itself recommends.

## Sources

- Anthropic Institute, "Evidence from scaling agents at Anthropic" (Dec 15, 2026): https://www.anthropic.com/institute/scaling-agents
- Poixe AI model list: https://api.poixe.com/v1/models (read 2026-12-18 CST)
- Poixe AI docs: https://docs.poixe.com
- Poixe AI pricing: https://poixe.com/pricing
