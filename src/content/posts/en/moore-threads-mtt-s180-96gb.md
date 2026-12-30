---
title: "Moore Threads MTT S180: 96GB of VRAM in a consumer GPU, price still not announced"
pubDatetime: 2026-12-30T04:26:00Z
modDatetime: 2026-12-30T04:26:00Z
description: "Moore Threads launched the MTT S180 at MDC 2026: 96GB VRAM, 920 GB/s, 57.6 TFLOPS rendering and 920 TFLOPS dense AI compute, with llama.cpp and vLLM support and hardware ray tracing. No price, no power figure — and DeepSeek-V4-Flash still needs system RAM. Specs, vendor claims and the AI-company filing."
tags: [moore-threads, gpu, local-llm, hardware, china-ai]
draft: false
ogImage: "../../../assets/images/blog/moore-threads-mtt-s180-96gb-cover.jpg"
---

![MTT S180 on the MDC 2026 stage: "全功能显卡 天生强大", three-fan card rendered behind the speaker](../../../assets/images/blog/moore-threads-mtt-s180-96gb-cover.jpg)

*MDC 2026 stage, 2026-12-29: Moore Threads MTT S180. Photo: IT之家 (www.ithome.com).*

Moore Threads used its MUSA Developer Conference (MDC 2026) in Beijing on December 29 to launch the **MTT S180**, a consumer "full-function" GPU with **96GB of VRAM** — six times the 16GB on the company's previous flagship gaming card, the MTT S80 from November 2022. Every spec number in the launch deck is aimed at one sentence: a model that does not fit on a 24GB or 32GB card should fit here.

The price was not announced. Neither were board power, clock speeds or the process node.

## The spec sheet

| Item | MTT S180 |
|---|---|
| VRAM | 96GB, 920 GB/s |
| Rendering compute | 57.6 TFLOPS |
| Dense AI compute | 920 TFLOPS |
| Precision | FP4 to FP64 |
| Graphics APIs | DirectX 12 Ultimate + DXR 1.1, Vulkan 1.4, OpenGL 4.6, OpenGL ES 3.2 |
| Ray tracing | Hardware accelerated; MTAGR upscaling and frame generation |
| Inference runtimes | llama.cpp, vLLM (company statement) |
| Cooling / build | Vapor chamber + multi-heatpipe cooler, aluminium frame, ~3 slots |
| Display outputs | 1× HDMI, 3× DisplayPort |
| Price | Not announced |

![MTT S180 spec slide from MDC 2026: 57.6 TFLOPS render, 920 TFLOPS dense AI, 96GB VRAM, 920 GB/s bandwidth, DX12 Ultimate and DXR 1.1, Vulkan 1.4](../../../assets/images/blog/moore-threads-mtt-s180-96gb-2.jpg)

*The slide itself, captured at the keynote. Photo: IT之家.*

For a size reference inside NVIDIA's own lineup, the only consumer-adjacent card with 96GB is the workstation RTX PRO 6000 Blackwell, which 爱范儿 (ifanr) puts at close to 80,000 yuan in China. That is the comparison Moore Threads is inviting without naming a price.

## 96GB does not fit DeepSeek-V4-Flash

The obvious target workload is a very large moE model running locally. Founder Zhang Jianzhong picked DeepSeek-V4-Flash as the example — and immediately ran into arithmetic the marketing slide skips. The model has **284 billion total parameters**; even at 4-bit quantization the weights take about **142GB**, which does not fit in 96GB. He said running it on an S180 requires borrowing part of the system RAM.

That is the honest bound of the card: 96GB covers a 4-bit model of roughly 40–45B parameters comfortably, or a quantized mixture-of-experts model with offload, not a 284B flagship at full speed. The launch benchmarks were run on "specific on-device inference tasks", not on the whole model.

## The "7×" claim, split in two

Moore Threads' headline number — up to **7×** the local inference performance of an overseas flagship — compares against a card it refers to only as "5X80". 爱范儿 reported the two halves separately: up to **7× on input processing (prefill)** and up to **2.2× on token generation (decode)**. Prefill is compute-bound, decode is memory-bandwidth-bound; a 920 GB/s card wins the first much more easily than the second.

All of these are vendor-run numbers. No third-party review, no published harness, and no price to divide by yet. Chinese hardware reviewers were already pointing this out in the IT之家 comment thread under the launch post — the reasonable read is "wait for benchmarks and a price tag".

## What else shipped at MDC 2026

- **MTT S6000** — new flagship training/inference GPU, 3× the AI compute of the MTT S5000, 1.8× the memory, 2.7× the bandwidth. Sixteen of them go into the 2.3TB SGX6000H server; 256 into the liquid-cooled C256 supernode; the KUAE 3.0 cluster plan scales to 100,000 GPUs.
- **MTT T1000** — 192GB inference card, 32 of them per C32 supernode.
- **MTT X500** — 192GB professional workstation card for CAD/CAE/BIM and on-prem inference.
- **Two prebuilt machines** — MTT Gaming Monster (gaming PC) and Token Studio (a workstation that ships with open models preinstalled, pitched as "Token Free").

## The part the announcement filing says

Moore Threads is listed on the STAR Market (688795), so the launch came with a mandatory disclosure. Filing 2026-048 says the products are still "in customer technical engagement and order discussion", have **not yet generated revenue**, and that the 100,000-GPU cluster plan has not been commercially validated. JD.com said on stage it is testing the S6000 and plans a 100,000-GPU build with Moore Threads next year.

For buyers, the gaps are price, power draw and drivers. Those have been the weak spot of every Chinese GPU generation so far, and nothing in Wednesday's deck answered them.

## If you just need a big model today

Buying 96GB of VRAM is one way to run a large model; paying per token is the other. On the Poixe AI gateway the same DeepSeek-V4-Flash and 187 other models (188 listed on `/v1/models` on 2026-12-30) are available through one OpenAI-compatible endpoint, with 8折 pricing on the price page and credit starting at $5. Check the current model list at [api.poixe.com/v1/models](https://api.poixe.com/v1/models) or the [pricing page](https://poixe.com/pricing) — and if you are planning a local box instead, wait for an S180 price and a reviewer's benchmark before budgeting.

## Sources

- [Moore Threads filing 2026-048 (cninfo, 2026-12-29)](http://static.cninfo.com.cn/finalpage/2026-12-29/1225752532.PDF) — official company disclosure (product stages, no revenue yet)
- [IT之家: 96GB 超大显存！摩尔线程 MTT S180 全功能显卡发布](https://m.ithome.com/html/1048936.htm) — launch specs, stage photos
- [IT之家: 摩尔线程 MTT S180 实物展出：约三槽宽度，4 路显示输出](https://m.ithome.com/html/1049012.htm)
- [爱范儿: 96GB 显存！摩尔线程发布新游戏显卡，但瞄准的还是 AI](https://www.ifanr.com/1705261) — 7× prefill / 2.2× decode split, DeepSeek-V4-Flash memory math, RTX PRO 6000 price reference
- [SEMI 大半导体产业网: 摩尔线程重磅发布 10 余款新一代智算产品](https://www.semi.org.cn/news_details.html?id=10630) — S6000/T1000/X500 lineup
- [Poixe AI models endpoint](https://api.poixe.com/v1/models) — model count checked 2026-12-30
