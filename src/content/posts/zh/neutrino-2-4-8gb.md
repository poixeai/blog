---
title: "Neutrino-2：26.4B 推理模型压到 4.8GB，无风扇 M5 MacBook Air 跑到 102 tok/s，九项基准保住 98.8%"
pubDatetime: 2026-12-24T23:15:00Z
modDatetime: 2026-12-24T23:15:00Z
description: "Fermion Research 把 Thinking Machines Lab 的 Inkling-2-Mini 压缩 10.87 倍到 4.8GB，九项基准平均分保住 98.8%。哪里赢了、哪里掉了、本地怎么跑，一篇说清。"
tags: [local-llm, open-weights, reasoning-models, quantization]
draft: false
ogImage: "../../../assets/images/blog/neutrino-2-4-8gb-cover.jpg"
---

![Neutrino-2 封面：一块大金属体缩成一小块发光晶体](../../../assets/images/blog/neutrino-2-4-8gb-cover.jpg)

*26.4B 的模型，一路缩到第三档。图片来源：Fermion Research。*

一个 264 亿参数的推理模型塞进 4.8GB，还在无风扇的 MacBook Air 上跑出 102 tok/s——听起来像写错了小数点。Fermion Research 在 2026 年 12 月 23 日把 **Neutrino-2** 放上 Hugging Face，而且附了完整的九项基准表，这一点比大多数「压缩发布」都实在。

## Neutrino-2 到底是什么

Neutrino-2 是 Thinking Machines Lab **Inkling-2-Mini** 的压缩版。后者是一个 26.4B 参数的**循环架构**（looped）推理模型：中间的层会重复跑几遍，用深度换参数。Fermion 说它把权重从 52.14GB（16-bit）压小 **10.87 倍**、从官方发布版 19.53GB 压小 **4.07 倍**，最后落在 **4.80GB**（Apple 芯片版 4.84GB）。

最硬的一句话是保留率：9 项基准、11,689 条 prompt，Neutrino-2 平均 **86.97%**，原版 **88.01%**，保住 **98.8%**；9 项里有 4 项追平或反超。

| 基准 | Neutrino-2（4.80GB） | Inkling-2-Mini（19.53GB） | 保留率 |
|---|---:|---:|---:|
| MATH-500 | 98.40% | 98.40% | 100.0% |
| GSM8K | 96.36% | 96.44% | 99.9% |
| HumanEval+ | 93.29% | 92.68% | 100.7% |
| MGSM（11 种语言） | 89.78% | 89.38% | 100.4% |
| IFEval（prompt-strict） | 89.65% | 92.98% | 96.4% |
| MMLU-Pro | 82.20% | 84.05% | 97.8% |
| GPQA-Diamond | 78.79% | 85.61% | 92.0% |
| BFCL（工具调用） | 78.06% | 76.13% | 102.5% |
| MBPP+ | 76.19% | 76.46% | 99.6% |
| **平均** | **86.97%** | **88.01%** | **98.8%** |

这是厂商自己跑的结果，不是第三方复核，但表格细到能看出点有用的东西：数学和代码几乎不受压缩影响，而 **GPQA-Diamond 掉了 6.8 个点**、MMLU-Pro 掉 1.9。要拿它做研究生水平的科学问答，掉的就是这一块。

## 真实机器上的速度和内存

演示数据来自一台无风扇、16GB 内存的 M5 MacBook Air：

- **持续 102.1 tok/s**（挂 131MB 的投机解码头），瞬时能冲 150 tok/s，数学题 80.5 tok/s
- **纯 CPU 关掉 GPU 也有 17.3 tok/s**
- **131,072 上下文只占 6.3GB 内存**：Fermion-KV 的 compact 模式 KV 缓存只要 0.85GB，FP16 缓存要 4.48GB——同一台笔记本直接顶爆
- **单张 H100 到 2,073 tok/s**（batch 288）

模型卡里那份对手名单狠得值得点个赞：27B 模型用 FP16 缓存已经塞不进 16GB 笔记本，24B 的 Q4 版直接 OOM。Neutrino-2 的意义不是打赢前沿模型，是让一个推理模型**跑得起来**。

![Hugging Face 上的 FermionResearch/Neutrino-2 模型卡](../../../assets/images/blog/neutrino-2-4-8gb-2.png)

*模型卡首屏：4.80GB、M5 Air 上 102.1 tok/s、九项基准表。图片来源：huggingface.co/FermionResearch/Neutrino-2（截至 2026-12-25 有 253 个赞、802 次下载）。*

## 怎么跑

```bash
pip install -U fermion-research
fermion doctor
fermion chat neutrino-2
fermion serve neutrino-2      # 在 127.0.0.1:8000/v1 起 OpenAI 兼容接口
```

硬件要求写得挺具体：Apple 芯片 + macOS 26 以上，或者 Turing 之后的 NVIDIA GPU（T4、RTX 20–50 系、A100、L4、H100）且显存 8GB 起。配合 Fermion-KV 的 4-bit 缓存，8GB 显卡能容 32K 上下文，16GB 以上才能吃满 131K。

第一次 `fermion` 会自动下载单个 `.weights` 文件并校验 SHA-256。本地 API 支持 `reasoning_effort`（`none` / `low` / `medium` / `high`）、`max_tokens`、`thinking_budget`、`enable_thinking` 四个参数；默认 `medium` 思考档、回复上限 16,384 token、上下文 32K（可升 65K / 131K）。

## 它哪里不行

- **许可证不是 Apache**。权重走 **Fermion Community License 1.1**：研究、教育、个人免费；年收入低于 100 万美元且融资低于 100 万美元的组织注册后免费，更大的组织要买商业授权。`fermion` CLI 和 Collider Agent 是 Apache-2.0，但那只是工具，不是权重。
- **它是中等模型的压缩版，不是前沿模型**。19.53GB 的原版本身就是个小推理模型；保住它的 98.8%，意味着你得到一个能塞进薄笔记本的机器，而不是一个能取代云端 API 的模型。
- **Fermion-KV 目前是编译好的二进制**，官方说完整源码以后开源。
- **投机解码头在上下文超过 32,768 token 后会让位**，所以 102 tok/s 是 32K 上下文下的数字，不是 131K 的。
- **Apple 芯片要 macOS 26 以上**，老 Mac 直接没戏。

## 本地模型和 API 不是二选一

`fermion serve` 开的就是 OpenAI 兼容端点 `http://127.0.0.1:8000/v1`，也就是说把 Codex CLI、OpenCode、Cline 的 `base_url` 指过去就能跑，等于本地模型变了个后端。合理的分工很无聊但管用：草稿、仓库摘要、跑测试、以及任何不该离开本机的东西放本地；重活和大模型交给托管网关。Poixe AI 上所有模型按官方价 0.8 结算、$5 起充，端点同样 OpenAI 兼容——在 `127.0.0.1:8000/v1` 和 `https://api.poixe.com/v1` 之间换一行 `base_url`，其余配置不用动。

Neutrino-2 真正的贡献比「基准打赢了」更朴素：一台无风扇笔记本上跑得出可读速度的 26B 推理模型，而且把数字摊开到你能看清自己到底换掉了哪种能力。

## 参考来源

- Fermion Research，Neutrino-2 模型卡：https://huggingface.co/FermionResearch/Neutrino-2
- Fermion Research，Neutrino-2 发布文章：https://www.fermionresearch.com/research/neutrino-2/
- 基座模型 Thinking Machines Lab Inkling-2-Mini：https://huggingface.co/thinkingmachines/Inkling-2-Mini
- Fermion Collider Agent（Apache-2.0）：https://github.com/fermionresearch/collider
- Poixe AI 价格与文档：https://poixe.com/pricing · https://docs.poixe.com
