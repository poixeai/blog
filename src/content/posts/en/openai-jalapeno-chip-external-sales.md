---
title: "OpenAI reportedly plans to sell its Jalapeño inference chip to other companies: 13.4 PFLOP/s, 216 GiB HBM4, 700 W"
pubDatetime: 2026-12-29T09:45:00Z
modDatetime: 2026-12-29T09:45:00Z
description: "The Financial Times reported on 28 December 2026 that OpenAI is exploring selling Jalapeño, its Broadcom-built inference ASIC, to outside buyers ahead of a 2027 IPO. What is on the record (Hot Chips specs, first InferenceX results), what is not (price, buyers, a date), and whether it can move API prices."
tags: [openai, chips, broadcom, inference, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/openai-jalapeno-chip-external-sales-cover.png"
---

![OpenAI's Hot Chips 2026 slide 32: Jalapeño ASIC specifications — 13.4 PFLOP/s at mxfp4, 15.4 TB/s and 216 GiB memory, 700 W — next to the package floorplan showing six HBM4 stacks](../../../assets/images/blog/openai-jalapeno-chip-external-sales-cover.png)

*OpenAI's Jalapeño specification slide from Hot Chips 2026 (25 August 2026): 13.4 PFLOP/s at mxfp4×mxfp4, 216 GiB of HBM4 at 15.4 TB/s, 700 W, and a 2,048-chip system at 27 EFLOP/s. Image: OpenAI, Hot Chips 2026.*

On 28 December 2026 the Financial Times reported that OpenAI is exploring selling **Jalapeño** — the inference chip it built with Broadcom — to companies outside OpenAI, citing people familiar with the plan. There was no OpenAI announcement, no price, no buyer list, no ship date, and OpenAI declined to comment. That is the whole story as of 29 December, and it is worth separating from the part that is already on the record.

## What the FT reported, and what it did not

The report frames external chip sales as one of several 2027 revenue pillars before a public listing; OpenAI is reportedly targeting an IPO in the first half of 2027. Follow-up coverage is explicit about the gaps: 36Kr says there is no public data on external sales revenue, unit price, which chip generation would be sold, or who the buyers are, and that Microsoft — a name Broadcom CEO Hock Tan has mentioned — is a deployment partner, not an external buyer. Nothing has been signed, as far as anyone has said publicly.

Two numbers get quoted as motive, both third-party calculations rather than OpenAI disclosures: roughly **$13.5 billion** of cash burn in the last quarter, and a **$44 billion** revenue gap for 2027 (a ZeroHedge calculation, per Chip Dispatch). Broadcom's side is less speculative: quarterly AI revenue of **$22.3 billion**, up 245% year on year, with FY2027 AI semiconductor guidance raised to $125 billion.

## What is already on the record

OpenAI unveiled Jalapeño on **24 June 2026**, calling it its first "Intelligence Processor". The claims in that post: designed from scratch around LLM inference, developed from design to production in **nine months** with OpenAI's own models accelerating it, and the first step in a multi-generation platform with initial deployment by the end of 2026. Engineering samples were already running **GPT-5.3-Codex-Spark** at production target frequency and power.

The specs came at Hot Chips on **25 August 2026**:

| Jalapeño | Per ASIC | Per 2,048-chip system |
|---|---:|---:|
| Matrix compute (mxfp4 × mxfp4) | 13.4 PFLOP/s | 27 EFLOP/s |
| Memory | 216 GiB HBM4, 6 stacks | 432 TiB |
| Memory bandwidth | 15.4 TB/s | 32 PB/s |
| Power (rated) | 700 W | — |
| Scale-up network | 128 ASICs local @ 600 GB/s | 2,048 global @ 200 GB/s |

OpenAI puts the chip's rated power at 700 W but says measured sustained power stayed **at or below 550 W** on the published workloads — a number that matters, because the benchmark below charges every accelerator by its rated TDP.

![Throughput-per-kW frontier chart: Jalapeño STP vs GB300 MTP on DeepSeek R1 MXFP4, mixed tokens/s/kW against decode speed and against end-to-end latency](../../../assets/images/blog/openai-jalapeno-chip-external-sales-2.png)

*OpenAI's Hot Chips slide comparing Jalapeño STP against GB300 MTP on DeepSeek R1: the same throughput-per-kW frontier, at 700 W versus 1,400 W rated. These are OpenAI-run results. Image: OpenAI, Hot Chips 2026.*

## The numbers, and who ran them

OpenAI's "first results" post (25 August) is its own test, run on **InferenceX**, a public benchmark from SemiAnalysis, normalised by published package TDP. Jalapeño was compared with systems whose rating is 1.4 kW (GB300). Across GPT-OSS 120B, DeepSeek R1 and Kimi K2.5 1T, OpenAI reports **1.5–1.9× more work per watt at peak throughput** and **1.7–3.6× lower end-to-end latency**. Concretely, on DeepSeek R1: 19,641 versus 11,781 mixed tokens/s/kW, and 1.65 s versus 5.99 s end-to-end; the Hot Chips takeaways slide adds 2.1–4.1× interactivity and 8.6–104.3× perf/w at the previous best time-between-tokens.

These are vendor-run results on vendor-chosen operating points, three public models, with the power denominator normalised by rated TDP. Nobody has independently benchmarked Jalapeño at scale, and a 2027 buyer outside OpenAI would be buying exactly the architecture that was tuned for OpenAI's own traffic mix.

## Why the economics matter more than the silicon

Inference is where an API price comes from. If OpenAI runs its own chips at **1.5–1.9× the work per watt**, its cost per served token drops — and if the same chip is sold to third parties, it becomes a competitor to NVIDIA in servers rather than just a cost centre. That is the theory. The catch is timing: Broadcom's prototypes finished at the end of 2026, OpenAI's deployment framework with Broadcom covers **10 GW through 2029** (about **1.3 GW in 2027**, more than **5 GW in 2028**), and Chip Dispatch reports full mass production only in the **first half of 2028**. Whatever a third-party sale looks like, it is a 2027–2028 story, and OpenAI's own capacity comes first.

## What it means for your API bill today

Nothing changed on 29 December: OpenAI's list prices are the same, and Jalapeño is not a purchasable product. The dated changes to plan around are elsewhere — the 14 January 2027 shutdown of gpt-4o/gpt-4.1 and the 1 March 2027 jump in Ultrafast pricing for gpt-6.2-astra and 6.2-sol.

On Poixe AI the current snapshot (29 December 2026, 8.0 折 applied) is: **gpt-6.3-astra $6.40 in / $32.00 out**, **gpt-6.2-sol $1.60 / $8.00**, **gpt-6-luna $0.08 / $0.40** per million tokens, across 188 listed model IDs with a $5 minimum top-up. Cheaper inference upstream is how those numbers fall over time; a chip sale is not a price cut, and you should not budget for one.

## Sources

- OpenAI, "OpenAI and Broadcom unveil LLM-optimized inference chip", 24 June 2026: https://openai.com/index/openai-broadcom-jalapeno-inference-chip/
- OpenAI, "Jalapeño's first results show industry-leading speed and efficiency in AI inference", 25 August 2026: https://openai.com/index/jalapeno-first-results/
- OpenAI, "Jalapeño" Hot Chips 2026 slides (specifications, throughput-per-kW frontier, key takeaways), 25 August 2026: https://hc2026.hotchips.org/assets/program/conference/day2/OpenAI%20Jalapeno%20-%20V2%20Final%20-%20HotChips%20_26.pdf
- Chip Dispatch, "OpenAI plans to sell Jalapeño inference chips to third parties", 29 December 2026: https://chipdispatch.com/articles/openai-plans-to-sell-jalapeno-inference-chips-to-third-parties
- Daily AI Brief, "FT: OpenAI plans to sell its custom inference chips to other companies", 28 December 2026: https://dailyaibrief.com/news/openai-plans-sell-custom-chips-third-parties-ft-abXLjylk
- OpenAI API pricing and deprecations, retrieved 2026-12-29: https://developers.openai.com/api/docs/pricing , https://developers.openai.com/api/docs/deprecations
- Poixe AI price feed and model list, retrieved 2026-12-29: `https://backend.poixe.com/api/tool/price_v2`, `https://api.poixe.com/v1/models`
