---
title: "DeepSeek on Huawei cards: 98%+ tensor utilization and 95%+ MFU, from a researcher's year-end note (December 2026)"
pubDatetime: 2026-12-29T16:25:00Z
modDatetime: 2026-12-29T16:25:00Z
description: "A DeepSeek kernel engineer's year-end essay says the team pushed Huawei-card operators past 95% MFU and his Attention operator hit 98%+ tensor-unit utilization — the human side of the December 14 changelog entry that confirmed DeepSeek-V4.1-Flash-1214 was jointly trained on NVIDIA and Ascend 950DT GPUs. Plus the internal benchmark numbers and what DeepSeek has not disclosed."
tags: [deepseek, huawei, ascend, llm-api]
draft: false
ogImage: "../../../assets/images/blog/deepseek-huawei-ascend-mfu-cover.png"
---

![Phoenix Tech article page reporting a DeepSeek researcher's year-end note on Huawei cards](../../../assets/images/blog/deepseek-huawei-ascend-mfu-cover.png)

*Phoenix Tech's December 28, 2026 report on the essay, with the two bolded claims: 95%+ MFU on Huawei-card operators and 98%+ tensor-unit utilization on his Attention kernel. Screenshot by the author, 2026-12-30.*

On December 14, 2026, DeepSeek's API changelog quietly said its latest model was **jointly trained on NVIDIA and Ascend 950DT GPUs**. On December 27, a DeepSeek kernel engineer published a year-end essay that gave that sentence a number: **95%+ MFU** on Huawei cards, **98%+ tensor-unit utilization** on the Attention operator he wrote. This is what he claimed, what DeepSeek officially confirmed, and what is still missing.

## What the year-end note says

The essay — 《在这广袤的原野上，在这时代的浪潮中》, published on his personal WeChat account on the evening of December 27 — is by **Liu Shengyu (刘胜与)**, a Peking University Turing Class 2021 graduate who joined DeepSeek in April 2025 and works on kernel design and optimization. Phoenix Tech (凤凰网科技), Guancha and The Paper all reported it on December 28. He was already known for a September 14 essay,《我不得不把才华埋葬在昨天》, which passed 100,000 reads and topped Zhihu; he was the person responsible for DeepSeek V4.1's main Attention kernel.

| Claim in the essay | Figure | When |
| :--- | :--- | :--- |
| Tensor-unit utilization of his Huawei-platform Attention kernel | 98%+ | First half of 2026 |
| MFU the team reached on Huawei-card kernels ("many Huawei cards arrived this year") | 95%+ | During 2026 |
| End-to-end speedup from hand-written kernels in the summer | ~10% | Summer 2026 |
| One kernel, before AI took over | 1 day design, 1 day code, 0.5 day debug, 2–3 days tuning | Summer 2026 |

None of these numbers appear in a DeepSeek press release. They come from an individual engineer's essay, and MFU in particular depends on model shape, batch size and how you count. Treat them as self-reported, not audited.

## The official half: December 14

The part DeepSeek did publish is on its API changelog. The December 14 entry reads, verbatim:

> "DeepSeek V4.1 Flash was jointly trained on NVIDIA and Ascend 950DT GPUs and has been updated to the latest version DeepSeek-V4.1-Flash-1214. The new model is now live across Web, App & API. The API calling method and pricing remain unchanged — simply use `deepseek-flash` to access the latest model."

![DeepSeek API Change Log page showing the 2026-12-14 entry about NVIDIA and Ascend 950DT joint training](../../../assets/images/blog/deepseek-huawei-ascend-mfu-2.png)

*DeepSeek's own Change Log, captured 2026-12-30: the December 14 entry naming NVIDIA and Ascend 950DT.*

The same entry lists five public benchmarks and two *internal* ones. The public numbers, versus the 1017 build:

| Benchmark | V4.1-Flash-1214 | Change from 1017 |
| :--- | ---: | :--- |
| Terminal Bench 4.1 | 61.1 | 38.9 → 61.1 |
| Terminal Bench Science 0.1 | 46.5 | new |
| SWE-sweep | 13.1 | new |
| OSWorld V2.1 | 83.3* | 74.9 → 83.3 |
| THU-ResearchMath | 65.7 | private test set |

The two internal sets are the interesting ones for this story: **Internal-RSI-Infra-Bench** (distributed parallelism and communication, RL infrastructure, agent harness development, fault-tolerant storage, cluster troubleshooting) and **Internal-Ascend-Kernel-Bench**, which asks the model to write correct and fast kernels *for the Ascend 950DT card*. On Ascend-Kernel-Bench, reported resolution rates jump from **6.7%** (V4 Pro) to **50.0%** (V4.1-Flash-1017) to **65.3%** (V4.1-Flash-1214); on the RSI infra bench it is **48.1%**, with a reported **3.57×** speedup. Again: DeepSeek's own task sets, no public question bank or reproduction scripts, and the company has not disclosed the NVIDIA/Ascend split, training hours or cost.

## The "big sleep" argument

The second half of the essay is about what happens to kernel engineers when the model can write kernels. Liu's account: through the first half of 2026 he was still writing operators by hand; from the second half, AI took over peripheral work and then moved into core kernel design and writing. He now spends his time teaching DeepSeek models to do it — reviewing execution traces, making training data, refining skills, giving feedback — knowing it may make his own job pointless within months.

That is the backdrop to China's "big sleep theory" (大睡理论), the idea that you should rest your body and wait for a stronger model to solve today's problems. Liu calls that chronic suicide for his own case, because the work is part of the recursive loop: "if we don't do it now, the models of that time won't arrive." He predicts AI will keep reshaping industries in 2027, move into the physical world through embodied AI, and that recursive self-improvement will keep accelerating — "AI by the end of 2027 will be stronger than we can imagine." He also says he stays at DeepSeek because he wants capability gains to turn into real improvements in people's lives.

## What it changes for API users

On the billing side: **nothing yet**. DeepSeek said the API name (`deepseek-flash`) and pricing did not change on December 14; the legacy `deepseek-v4-flash` name is still routed to the 1214 build. Poixe lists `deepseek-v4-flash` at a list price of $0.2985 / $1.194 per million input/output (cache $0.00597), which at its 8.0折 comes to **$0.2388 / $0.9552** (cache $0.00478) — checked against `price_v2` on December 30, 2026. For comparison, DeepSeek's own off-peak rate is $0.15 / $0.60; the full spread across routes is in [DeepSeek V4.1 Flash API price](/blog/posts/en/deepseek-v4-1-flash-api-price/).

The longer-term read: if Huawei training capacity is genuinely in the loop for a production model, DeepSeek's iteration cadence depends less on export controls than it did a year ago. That is a supply story, not a price cut — the weights are MIT-licensed on Hugging Face, 1M context with 384K output, and the price has not moved since December 14.

## What we still do not know

- The NVIDIA/Ascend mix, cluster size, training duration and cost — DeepSeek did not disclose any of them.
- Whether the 95%+ MFU figure is for the full kernel library or selected operators; the essay does not say.
- Independent verification of either internal benchmark. The question bank and scripts are not public.
- Whether the July-to-December kernel work behind those MFU numbers will show up in the next model's price or latency.

## Sources

- [Phoenix Tech, "DeepSeek研究员再发文：今年来了很多华为卡…", 2026-12-28](https://i.ifeng.com/c/8zERpGhcLhN)
- [Guancha / China on China, "DeepSeek Researcher: Many Huawei Chips Arrived This Year", 2026-12-28](https://chinaonchina.com/article/deepseek-researcher-many-huawei-chips-arrived-this-year-big-sleep-is-like)
- [The Paper, "DeepSeek V4.1更新，通过英伟达和昇腾950DT联合训练", 2026-12-14](https://thepaper.cn/newsDetail_forward_34697704)
- [IT之家, "DeepSeek 携手华为开发评测集，昇腾效率暴涨 3.57 倍", 2026-12-15](https://ithome.com/1/041/933.htm)
- [DeepSeek API Change Log, 2026-12-14 entry](https://api-docs.deepseek.com/updates/), read 2026-12-30
- [Hugging Face: deepseek-ai/DeepSeek-V4.1-Flash-1214](https://huggingface.co/deepseek-ai/DeepSeek-V4.1-Flash-1214) — MIT license, 1M context
- `https://api.poixe.com/v1/models` and `https://backend.poixe.com/api/tool/price_v2`, read 2026-12-30
