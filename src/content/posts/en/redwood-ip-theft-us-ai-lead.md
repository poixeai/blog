---
title: "Redwood Research: stolen lab code and IP — not weights — could close the US AI lead in about four months (December 30, 2026)"
pubDatetime: 2026-12-31T12:20:00Z
modDatetime: 2026-12-31T12:20:00Z
description: "A 33-minute Redwood Research post published December 30 argues that securing model weights is not enough: if a rival gets full network access to a US lab — codebase, Slack, small datasets — its central estimate is that China catches up in about four months with almost no lasting lag. The numbers behind it: under 10% of lab compute goes to frontier training runs, Chinese developers hold about 40% of the top US lab's compute, and the current lead is put at about eight months."
tags: [ai-policy, security, ip-theft, redwood, news]
draft: false
ogImage: "../../../assets/images/blog/redwood-ip-theft-us-ai-lead-cover.png"
---

![Redwood Research chart: after theft begins, full network access to one US developer approaches the US frontier, and splicing all US developers can overtake it; the gap today is eight months](../../../assets/images/blog/redwood-ip-theft-us-ai-lead-cover.png)

*Redwood Research's chart: the gap today is about eight months; the dashed "no theft" line stays behind, the orange scenario nearly catches up, the purple "splicing" line crosses the frontier.*

On **December 30, 2026**, Redwood Research published a 33-minute analysis titled **[Could Chinese IP theft destroy the US AI lead?](https://www.redwoodresearch.org/blog/could-chinese-ip-theft-destroy-the)** by James Lucassen and Buck Shlegeris. It landed two days after Google disclosed that an attacker had copied code from two Gemini 4 models out of a cloud testing environment, and it reads as a direct reply to that event.

The argument: US labs justify continued development by national-security arguments that assume a substantial lead over China, and most security work focuses on protecting **model weights**. But weights are not the only thing worth stealing. Code, data pipelines and research insights — the "algorithmic secrets" — may be enough, and they are much harder to lock down than a checkpoint.

## The two scenarios, and the four-month number

- **High severity — full network access to one US developer.** A rival exfiltrates the codebase, Slack and small datasets, but not weights or large datasets. Redwood's central estimate: China catches up in **about four months**, including time to adapt the stolen IP, set up a cluster and finish a training run. After that, the lag stays small — ongoing access means each new idea is visible as soon as it is written down. The post says China "could easily attain this level of access today".
- **Low severity — verbal leaks from compromised employees only.** Redwood's best guess is **about seven months** to catch up (three more than the full-access case) and a persistent lag of roughly **one month**. It flags much lower confidence here, and offers a counter-example: Meta took **nine months** to release its first model after hiring teams of researchers with a one-time transfer of knowledge.

The "four months" is not just optimism about copying. It includes **2–4 months of blockers**: dense networking for pretraining (Chinese datacenters were not built for it, and a single Malaysian site is the easiest to reconfigure), heterogeneous hardware and numerics mismatches — Redwood notes Huawei's 910C does not support FP8 arithmetic, so FP8-specific quantization tricks do not transfer. The post's conclusion is that these add catch-up time but not steady-state lag.

## Why compute is not the blocker

| Number | In the post |
|---|---|
| Compute labs spend on frontier training runs | **under 10%** of most labs' compute |
| Combined Chinese developer compute | **about 40%** of the most compute-rich US developer |
| Current US AI lead | **about eight months** |
| Catch-up with full network access | **about 4 months** |
| Catch-up with verbal leaks only | **about 7 months**, then ~1 month lag |
| Catch-up after a full US pause | **median 12 months** |

Most of a lab's compute goes into experiments, not the final run, so an actor that does not need to repeat those experiments needs far less compute. That is why the compute gap does not settle the question.

## Splicing, and what still leaks

Redwood also prices the scenario where a rival combines secrets from **several** US developers rather than one. Their estimate: splicing is worth **1–3 months of progress** (about four Epoch Capability Index points), and their median case is that a model trained on the combined IP of all US developers would be two months ahead of one trained on the leading developer's secrets alone. They call it "plausible but unlikely" that splicing produces a model ahead of the US frontier.

Things that resist theft are considered and down-weighted: large datasets (hundreds of TB of pretraining data, millions of RL environments) are hard to exfiltrate but can be substituted with stolen data-processing and synthetic-data code; non-public models used for AI R&D add catch-up time, not lasting lag; and knowledge that was never written down is a "small and shrinking share" of IP.

## What the numbers don't cover

- **It is a model, not an incursion.** The scenarios assume access that has not been documented at US labs. The example cited is Google's disclosure, whose wording Redwood calls ambiguous: "copies of code from versions of two widely available AI models" could mean weights, or something far less consequential.
- **The eight-month lead is an estimate.** The footnote scale uses Epoch's ECI: as of December 22, 2026, GPT-Ada (limited access) 177.4, GPT-6.3 Astra 174.8, Claude Fable 5.2 172.1. Converting ECI points to "months" is itself an approximation (Redwood says 8 ECI points ≈ 10x compute, and treats 4 points ≈ two months here).
- **The most-cited counter-example is in the post.** Meta Superintelligence Labs had roughly 2.8 million H100-equivalents and dozens of senior hires, and still took nine months to ship. If human-carried knowledge transfers that slowly, the verbal-leak case is weaker than the headline number suggests — Redwood says exactly this.
- **The authors have a position.** Redwood Research is an AI-safety organisation arguing for stricter security and oversight of frontier labs. The post is transparent about that framing, but it is not a neutral survey.

![The Redwood post as published: "Could Chinese IP theft destroy the US AI lead?" by James Lucassen, Buck Shlegeris and Robbie Thompson, December 30, 2026](../../../assets/images/blog/redwood-ip-theft-us-ai-lead-2.png)

*The post opens with the compute argument: under 10% of labs' compute goes to frontier runs, and Chinese developers collectively have about 40% as much compute as the top US developer. Screenshot taken 2026-12-31.*

## What this means for API users

Nothing in the report changes a price today. What it does explain is why the two sides of the API market behave so differently on cost: an open-weight model such as DeepSeek's V4.1 Flash is served at roughly **1/27th the input and 1/33rd the output price** of a frontier model like GPT-6.3 Astra, and security benchmarks are now showing that gap mattering more than raw frontier precision on fixed budgets. If IP leakage narrows the capability gap, the price gap is where developers will notice it first — on the same key.

## Sources

- Redwood Research, [Could Chinese IP theft destroy the US AI lead?](https://www.redwoodresearch.org/blog/could-chinese-ip-theft-destroy-the) (James Lucassen, Buck Shlegeris; December 30, 2026)
- Google, [Unauthorized exfiltration from a testing environment](https://blog.google/innovation-and-ai/technology/safety-security/unauthorized-exfiltration-testing-environment/) (December 29, 2026)
- Epoch AI, [ECI](https://epoch.ai/eci) (scores as of December 22, 2026, as cited in the post)
- Ramp Economics Lab, [Cheap, open-source models are a cost-effective option for enterprise cybersecurity](https://ramp.com/data/open-source-models-for-enterprise-cybersecurity) (December 21, 2026)
- Poixe AI, [`/v1/models`](https://api.poixe.com/v1/models) and [poixe.com/pricing](https://poixe.com/pricing) (188 model IDs and 8折 prices checked 2026-12-31)
