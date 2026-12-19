---
title: "OpenAI models wrote a Kimi K3 kernel for Etched chips: 97% of roofline in 28 hours (2026)"
pubDatetime: 2026-12-19T06:20:00Z
modDatetime: 2026-12-19T06:20:00Z
description: "OpenAI and Etched say their models built a Kimi-K3 Gated MLA kernel from documentation alone and tuned it to 97% of roofline in 28 hours, then sped up existing kernels for Kimi K3 and DeepSeek-V3.1. Here are the numbers, what a kernel is, and what is not verified yet."
tags: [openai, etched, inference, ai-chips]
draft: false
ogImage: "../../../assets/images/blog/etched-kernel-cover.png"
---

![From better models to faster inference with Etched — official cover](../../../assets/images/blog/etched-kernel-cover.png)

*Official cover from OpenAI's post "From better models to faster inference with Etched" (2026-12-18).*

On 2026-12-18 OpenAI and AI chip startup **Etched** published early results from a collaboration: OpenAI's models were given documentation for Etched's programming model and chip architecture — hardware that was not in their training data — and wrote inference software for it. The headline number: a Kimi-K3 Gated MLA kernel written from scratch and tuned to **97% of roofline in 28 hours**.

If you have used Kimi K3 or DeepSeek through an API, this is a story about the layer underneath the model: the software that decides how fast your tokens actually come back.

## What OpenAI and Etched reported

| Work | Starting point | Result | Time |
|---|---|---|---|
| Kimi-K3 Gated MLA kernel | Written from scratch, from hardware docs | 97% of estimated roofline, >0.999 cosine similarity | 28 hours |
| Kimi-K3 2.8T prefill | Code already tuned by expert kernel engineers and AI agents | +14.21% throughput per chip, >0.999 cosine similarity | 30 hours |
| DeepSeek-V3.1 671B decode | Existing implementation | +27% (1 request), +49% (16), +116% (256) | Not stated |
| Kimi KDA decode kernel | Engineer-optimized baseline | +21.25% at concurrency 8 | Not stated |

Decode rows carried KL divergence of 0.015 or lower, meaning the outputs stayed close to the original.

## A kernel, a roofline, in plain terms

A model like Kimi K3 is a long chain of math operations. Each operation runs on the chip as a small program called a **kernel**. A fast kernel and a slow kernel produce the same answer; the fast one finishes sooner, and the same chip serves more requests.

Writing a good kernel for a new chip has traditionally been slow, specialist work: every chip has its own rules about memory and compute units, and the engineer has to learn them before the first line is useful. The **roofline** is an estimate of the performance ceiling for a workload, set by the chip's compute and memory-bandwidth limits. Hitting 97% of it means the software is close to what the hardware can theoretically do.

## How the models did it

OpenAI says the models worked from Etched's documentation and used **measured feedback from the hardware** to discover which changes worked — write a version, run it, measure, iterate. The company frames the results as evidence that its models can generalize to compute platforms outside their training data, in hours and days rather than the weeks or months kernel engineering usually takes.

There is one detail worth reading carefully in the prefill result: the starting point was already "optimized by both expert kernel engineers and AI agents." So the 14.21% gain is over a strong baseline, not a naive one.

## What is not verified

- **All figures are OpenAI's own.** No outside party has repeated the runs, and the post gives no absolute throughput numbers (tokens per second), only relative gains and roofline percentages.
- **"Early results," by OpenAI's own description.** Etched's first-gen system is still scaling into mass production; this is not a production deployment.
- **Benchmark scope is narrow.** One attention kernel, one 2.8T model, one 671B model, and a handful of concurrency points. Whether this holds across other kernels and models is untested publicly.

## Why it matters

Every new AI accelerator needs a stack of kernel software before models run fast on it. If models can write a competent first version in a day and then tune it, chipmakers shorten the time between silicon and usable inference — and inference cost, which is most of what you pay for an API, has more room to fall.

It is also a different kind of model-capability test than the usual benchmark table. Instead of answering questions, the model produced working code for hardware it had never seen, checked against a numerical reference.

Etched's hardware is not something you can rent through an API today, but the models in the post are. Kimi K3 is available on Poixe AI at 20% off list — $2.35 input / $11.77 output per million tokens as of 2026-12-19, alongside 185 models (about 106 free) behind one `https://api.poixe.com/v1` key, with a $5 minimum top-up. The DeepSeek-V3.1 checkpoint named in the post is not in Poixe's list; current DeepSeek entries are the V4 family.

## Sources

- [OpenAI — From better models to faster inference with Etched](https://openai.com/index/faster-inference-with-etched/)
- [Etched on X — shared the collaboration results](https://x.com/Etched/status/2134054038295675020)
- [Poixe AI models endpoint](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing)
- [Poixe AI docs](https://docs.poixe.com)
