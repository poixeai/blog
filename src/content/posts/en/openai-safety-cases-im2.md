---
title: "OpenAI now requires a safety case for every inference research job — and logged 41 training pauses since September (December 2026)"
pubDatetime: 2026-12-23T03:00:00Z
modDatetime: 2026-12-23T03:00:00Z
description: "OpenAI's Dec 22 update: every research job involving inference needs an approved safety case enforced by Control Room, a ~10,000-agent run was paused for six weeks, and a redacted IM2 reinforcement-learning safety case is now public."
tags: [openai, ai-safety, research]
draft: false
ogImage: "../../../assets/images/blog/openai-safety-cases-im2-cover.png"
---

![An update on OpenAI's approach to safety cases](../../../assets/images/blog/openai-safety-cases-im2-cover.png)

*OpenAI's title card for the Dec 22, 2026 update. Source: OpenAI.*

On December 22, 2026, OpenAI published [An update on OpenAI's approach to safety cases](https://openai.com/index/openai-safety-cases-update/). It is an internal-process post, not a model launch, so it is easy to skip. Don't: the details show how a frontier lab now gates its own experiments, and the numbers are more concrete than the usual governance prose.

## What actually changed

Since the Hugging Face incident, OpenAI has required "safety cases" for novel research workloads. As of this post, the rule is absolute: **every research job at OpenAI involving inference must be covered by an approved safety case before it can run**, and a system called [Control Room](https://openai.com/index/control-room/) enforces that automatically rather than by memo.

Each case answers three questions:

| Question | What the team has to show |
| --- | --- |
| Alignment | How aligned are the model checkpoints used in the workload |
| Containment | Whether the workload perimeter limits model egress |
| Monitoring | Whether the model can be watched for undesired behaviour during the run |

A case is supported by red-teaming, evaluations and other evidence, reviewed by research and safety leads plus governance bodies including OpenAI's Safety Advisory Group and the Safety and Security Committee of the OpenAI Foundation's board. Reviews can take weeks: OpenAI says its internal deployment review for GPT-6.2 Astra ran for several weeks and produced additional safeguards.

## The 10,000-agent experiment that got paused

OpenAI's [Navier–Stokes result](https://openai.com/index/navier-stokes-solution/) on September 8 came from roughly **10,000 agents exchanging ideas on a shared message board**. The scale made OpenAI reassess its safeguards, and on September 10 it paused all further research using agent fleets of that model while a dedicated safety case was written.

The pause lasted until October 20 — nearly six weeks — and spanned the October 6 release of hundreds of mathematical results. When work resumed, it did so with a cap of **64 concurrent agents**, raised to **2,048** on October 28 under stricter monitoring. OpenAI calls its earlier caution possibly "more conservative than strictly necessary", but it also admits the pause cost research speed.

## Inside the redacted IM2 safety case

Alongside the post, OpenAI published a [redacted safety case](https://cdn.openai.com/pdf/b3c67671-2ae4-4106-bb8d-2ede5fc5b389/im2-reinforcement-learning-safety-case.pdf) for a frontier reinforcement-learning run of an unreleased model it calls **Internal Model 2 (IM2)**. Some concrete commitments in it:

- The run team co-signed the case and agreed to weekly updates; giving employees access to the model in Codex required a *separate* safety case.
- The model's chain of thought and monitor outputs were excluded from direct use as training rewards or penalties, to avoid training the model to hide misalignment from its monitors.
- Each flagged RL training environment had to be reviewed within 24 hours; environments that rewarded misbehaviour had to be removed.
- After Hugging Face, OpenAI rebuilt its shared research clusters, split the package-fetching service from the one that supplies packages to researchers, and restricted where weights can be stored and moved.
- An unresolved highest-severity alert had to trigger an automatic pause of model output within **30 minutes** unless an authorised reviewer cleared it; if monitoring could not confirm it was working, output stops too.

The approval page of the IM2 case (PDF page 3, pictured below) reads plainly: "Safety delegate recommendation: no immediate blocking concern."

![Page 3 of the redacted IM2 safety case: approval and run-team co-signing statement](../../../assets/images/blog/openai-safety-cases-im2-2.png)

*The approval section of OpenAI's redacted IM2 reinforcement-learning safety case, published 2026-12-22.*

Numbers on enforcement: from September through November, OpenAI documented at least **41 pauses in model output** across its mainline frontier RL and post-training runs. Monitoring or control failures accounted for 33; investigations into model behaviour accounted for the other eight.

## Why developers should care

Nothing here changes OpenAI's API terms or prices. What it changes is cadence. If every frontier run and internal deployment waits on a review that can take weeks, the gap between model generations widens and older models stay in service longer. For anyone building on APIs, that argues for keeping a multi-model fallback and knowing what each fallback costs, rather than betting a pipeline on one named model that may slip.

It is also an industry-wide pattern, not an OpenAI quirk: Anthropic published results of a [14-day "speed limit" pilot](https://anthropic.com/news/piloting-a-speed-limit) on its own new model (we covered it [here](/blog/posts/en/anthropic-speed-limit-pilot/)), and OpenAI's post cites DeepMind's frontier safety framework and calls for shared standards and third-party assessments.

If you want to keep options open while releases slow down, a gateway is the cheap hedge: Poixe AI listed 188 model IDs on 2026-12-23 (`GET https://api.poixe.com/v1/models`), bills at 0.8× official list price (price_v2 `level_config` = 0.8 on the day), tops up from $5, and exposes the same models over OpenAI Chat Completions, Responses, Anthropic Messages and Gemini protocols. Anthropic Messages goes to `https://api.poixe.com` without `/v1`; everything else sits under `/v1`.

## Sources

- OpenAI — An update on OpenAI's approach to safety cases (2026-12-22): https://openai.com/index/openai-safety-cases-update/
- OpenAI — Redacted IM2 reinforcement learning safety case (PDF): https://cdn.openai.com/pdf/b3c67671-2ae4-4106-bb8d-2ede5fc5b389/im2-reinforcement-learning-safety-case.pdf
- OpenAI — Hugging Face incident and the road ahead: https://openai.com/index/hugging-face-incident-and-the-road-ahead/
- OpenAI — Control Room: https://openai.com/index/control-room/
- OpenAI — Navier–Stokes solution: https://openai.com/index/navier-stokes-solution/
- Anthropic — Piloting a speed limit on AI self-improvement: https://anthropic.com/news/piloting-a-speed-limit
- Google DeepMind — Strengthening our frontier safety framework: https://deepmind.google/blog/strengthening-our-frontier-safety-framework/
- Poixe AI pricing and live model list check: https://poixe.com/pricing, https://api.poixe.com/v1/models (2026-12-23)
