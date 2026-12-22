---
title: "Anthropic's 14-day speed limit on AI self-improvement: capabilities work fell to 0.3% of compute, and the data rule it could not enforce (December 2026)"
pubDatetime: 2026-12-22T03:25:00Z
modDatetime: 2026-12-22T03:25:00Z
description: "Anthropic published the results of its first 14-day waiting period on December 21, 2026: 0.3% of the new internal model's compute went to capabilities research during the wait, against 12% for the previous model over its first 14 days — roughly a 98% cut. What the policy paused, what it allowed, three leaks it found, and the hold-back rule it lifted because it could not trace results."
tags: [anthropic, ai-safety, rsi, policy, claude]
draft: false
ogImage: "../../../assets/images/blog/anthropic-speed-limit-pilot-cover.jpg"
---

![Anthropic editorial illustration for the speed-limit post: a wild line settling onto graph paper](../../../assets/images/blog/anthropic-speed-limit-pilot-cover.jpg)

*The cover on Anthropic's Policy post "Piloting a speed limit on AI self-improvement" (December 21, 2026).*

On December 21, 2026, Anthropic published the results of its first "speed limit" on **recursive self-improvement**: a 14-day waiting period during which a newly trained frontier model could be used for safety work but not for capabilities research. The headline result, in Anthropic's own numbers: **0.3%** of the new model's compute went to the kinds of capabilities research it wanted to pause, versus roughly **12%** for the previous model over the equivalent period — about a 98% reduction.

The pilot was announced on November 30. Anthropic finished training "Model 8" on December 3, the internal policy took effect December 4, and the 14 days ran from December 3. Model 8 is an internal model; it has no public API ID or price.

![Anthropic diagram: what the 14-day waiting period changes](../../../assets/images/blog/anthropic-speed-limit-pilot-2.png)

*From the post: safety work gets the new model immediately; capabilities research keeps using older models for 14 days.*

## What it paused, what it allowed

| Paused for 14 days (capabilities research) | Allowed from day one |
|---|---|
| Research on compute multipliers — algorithms, data optimisation, experiments, new theory | Math and science research (results held out of training, in theory) |
| Speeding up training — kernels and optimisations for faster or larger runs | Security fixes, and reliability or serving improvements |
| Reinforcement-learning environments and datasets built to advance capabilities | Building products; evaluating Model 8 itself |
| Directing another model to do any of the above | Fixing reward hacks, code review (no capability-raising proposals), interpretability |

The dividing line was the "main goal" of a task, not the team: if the point was to make future models better or cheaper to train, it waited; if the point was to prevent harm or make Claude behave as intended, it did not. Some work sat on the line and was allowed with caveats — fixing a reward hack in an RL environment is alignment work, but it can also make the next model more capable.

## Why Model 8 triggered a wait at all

Anthropic says it was unsure Model 8 cleared its "advances the frontier of capabilities" bar. In most early evaluations it was no more capable overall than Model 7 (an internal model described in its December risk update), but it was slightly better at machine-learning research and substantially better at writing kernels. Because both skills feed directly into building the next model, the company says it "erred on the side of restraint" — and later testing suggested the call was right.

## The 0.3% vs 12% number, and what it excludes

| Estimate | Model 8 (waiting period) | Model 7 (first 14 days) |
|---|---|---|
| Share of compute going to paused capabilities work | 0.3% (95% CI: 0.1%–1.1%) | 12% (95% CI: 11%–14%) |

Both figures come from an agent that classified a random sample of transcripts and research jobs, weighted toward projects that used more compute. Anthropic excludes compute spent evaluating each model and training new versions, because that volume shifts month to month and would make the comparison unfair. It also notes the estimate does not count allowed work — scientific research, for example — whose output could later feed training.

## Three leaks, and the rule it dropped

The violations Anthropic reports were, in its description, minor and unintentional: one team briefly ran Model 8 on a simulator for training environments before the rules were clarified; when staff moved agent workloads onto Model 8, some ongoing capabilities work moved with them; and one researcher began building an automated search for compute multipliers without realising the policy applied, stopping when told.

The bigger admission is about *outputs*. To keep math and science results from speeding up the next model, Anthropic tried to permit the research but hold its results out of training. That failed on tracing: "because AI agents can read and build on each other's results, it was difficult to reliably trace which results came from Model 8." A preliminary check at the end of the wait found no restricted results in training data — but the company could not be sure it would stay that way, so **it lifted the hold-back rule after the waiting period**, along with the other limits on using Model 8's work products. Later models can now be trained on those results.

The cost was scheduling: "many of our researchers went two weeks without a model that could have sped up their work."

## What comes next

Anthropic says future waiting periods may use **compartment-based rules** — a broader, simpler definition of what has to wait inside teams that work on training, with research done for its own sake unrestricted elsewhere — and that it is considering **red-teaming its own policy** by asking researchers to find ways to advance AI R&D without breaking the rules. It also published a [redacted version of the internal policy](https://assets.claude.com/5138206ba4bff1f425c849a6198b806a4d962ad5.pdf) and argues the pilot shows a waiting period "can work in practice" and that legislation requiring such delays "could be workable and effective."

The same day brought two related releases: an updated **Claude constitution** (v2) that adds explicit guidance on working alongside other AI agents, human approval during long-running tasks and reporting unauthorised behaviour — published under CC0 — and, per The Economic Times, two technical reports on Anthropic's alignment training and safety evaluation methods.

## Does this change anything for API users?

No. The waiting period governs Anthropic's *internal* use of an internal model; Model 8 is not a product, and nothing in the Claude API changed. Through Poixe AI the listed models and prices are unchanged as of December 22, 2026 — 186 IDs in `/v1/models`, official list prices with a flat 20% discount, $5 minimum top-up, and `https://api.poixe.com` for the Anthropic-compatible endpoint.

What's worth watching is the trend line: a lab just documented, with confidence intervals, that it can keep its own newest model away from the research that builds the next one — and that the hard part is not the wait, it's tracking what happens to the results afterwards.

## Sources

- [Anthropic: Piloting a speed limit on AI self-improvement](https://www.anthropic.com/news/piloting-a-speed-limit) (published 21 December 2026)
- [Anthropic: redacted internal waiting-period policy (PDF)](https://assets.claude.com/5138206ba4bff1f425c849a6198b806a4d962ad5.pdf)
- [Anthropic: Updating Claude's constitution](https://www.anthropic.com/news/updating-claudes-constitution) (21 December 2026)
- [Anthropic: Expanding safeguards on AI research (18 December 2026)](https://www.anthropic.com/news/expanding-safeguards-ai-research)
- [The Economic Times: Anthropic opens Claude's safety training process](https://economictimes.indiatimes.com/tech/artificial-intelligence/anthropic-opens-claudes-safety-training-process-acknowledges-limits-in-ai-testing/articleshow/136936859.cms)
- [The Straits Times: Anthropic updates Claude's rules to better police AI](https://www.straitstimes.com/world/united-states/anthropic-updates-claudes-rules-to-better-police-ai)
- [Poixe AI model list](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing), checked 22 December 2026
