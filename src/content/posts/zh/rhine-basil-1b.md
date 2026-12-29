---
title: "巴塞尔 Basil 1B：只用 890 亿 token 训出来的扩散语言模型，单卡 H200 跑到 1,185 token/s"
pubDatetime: 2026-12-29T11:10:00Z
modDatetime: 2026-12-29T11:10:00Z
description: "Basil 1B 是巴塞尔大学 Rhine AI Lab 从零训练的 10 亿参数块扩散推理模型，890 亿 token、1,500 H200 小时，在 GSM8K/MATH-500/MBPP/HumanEval 上与 Gemma-3-1B 打平，推理最高 1,459 tok/s——但新题 LiveCodeBench 只有 8%。"
tags: [open-weights, diffusion-lm, small-models, benchmarks, huggingface]
draft: false
ogImage: "../../../assets/images/blog/rhine-basil-1b-cover.png"
---

![Basil 1B 官网：Reasoning first. Most data-efficient. Rhine AI Lab, University of Basel](../../../assets/images/blog/rhine-basil-1b-cover.png)

*Basil 1B 发布页：890 亿训练 token、四项基准平均 51%、单卡 H200 1,185 tok/s（截图时间 2026-12-29）。*

这个月又出了一个小开源模型，但 Basil 1B 不是微调。它是**巴塞尔大学 Rhine AI Lab 从零训练的 10 亿参数扩散语言模型（diffusion LM）**，12 月 29 日外媒又集中报了一轮。值得看的地方在于：它打的是扩散模型一直进不了生产的那一刀——推理慢、不稳，而训练预算小得离谱。

## 它是什么

- **结构**：looped block uniform-state 扩散语言模型，`block_size=32`，14 层物理 DiT，第 2–6 层循环复用 4 次。一次前向共 29 个 block：2 块前奏 + 5 块核心最多复用 4 次 + 7 块尾声。
- **参数**：10.0 亿（BF16 下 1,000,251,680，约 2 GB 权重文件）；去掉非绑定 embedding 和输出头是 7.318 亿。
- **训练**：全程从零，没有继承任何预训练权重——**890 亿 token**，预训练 + 微调约 **1,500 H200 GPU 小时**（含约 400 小时 RL 共约 1,900 小时），总算力约 2.0–2.1 × 10²¹ FLOPs。
- **许可**：Apache 2.0。Hugging Face 两个检查点（`Rhine-AI/basil-1b`、`basil-1b-tsd`），推理代码在 GitHub（`Rhine-AI-Lab/basil`）。

核心卖点：同样四项任务上跟 Gemma-3-1B、LLaDA-8B 打平，训练 token 少**至少 22 倍**。带头人 Ilija Bogunovic 对校方说，他们「是从零造 Basil，而不是改一个现成模型」——想知道数据选得对的时候，很小的算力能走多远。

## 数据

![Basil 1B 基准卡片：GSM8K 71.6%、MATH-500 47.6%、MBPP 37.0%、HumanEval 42.7%，右侧是训练 token 与准确率的散点图](../../../assets/images/blog/rhine-basil-1b-2.png)

*推荐 FP8 设置下 2,483 题平均 49.71%；散点图里 Basil 在 890 亿训练 token，Gemma-3-1B 和 LLaDA-8B 都在 1.7 万亿以上（截图时间 2026-12-29）。*

| 设置 | 四项平均 | 速度（1× H200, bs=1） |
| --- | --- | --- |
| 推荐（FP8, gated_of） | 49.71% | 1,185 tok/s |
| 投机解码（BF16） | 49.97% | 749 tok/s |
| 最高准确率（BF16 prefix_eb） | 50.93% | 903 tok/s |
| 最快（FP8 TSD, self_of） | 47.10% | 1,459 tok/s |

推荐设置下单科成绩：**GSM8K 71.6%**（1,319 题）、**MATH-500 47.6%**、**MBPP 37.0%**、**HumanEval 42.7%**。batch size 64 连续批处理时，单卡 H200 吞吐能到 **13,460 tok/s**——一小时 4,850 万 token，不批处理是 427 万。

速度宣传要看口径。官网说 Basil 比它测过的所有扩散模型都快（DiffusionGemma-26B 1,171、LLaDA-2.1-mini 840、Uno-0.9B 519、Dream-7B 96 tok/s），也比**不带草稿模型的**自回归模型快（Qwen3-1.7B 422–505、Llama-3.2-1B 888）。但加草稿模型后 Llama-3.2-1B + EAGLE-3 是 1,924 tok/s、准确率 36.5%——那个速度下 Basil 赢的是准确率，不是绝对速度。

## 怎么跑

`--precision bf16` 任意现代 CUDA GPU 都能跑；`--precision fp8`（float8_e4m3fn 逐张量静态量化，`lm_head` 保持 BF16）要 Hopper 或 Blackwell（SM90+）。支持 think 模式（推理放在 `<think>` 块里，由 chat template 剥掉）和 no-think 模式（助手轮预填空块），工具调用走 ChatML 格式。

## 缺点：新写的代码还是不行

在 175 道新出的 LiveCodeBench v6 题、2,048 token 预算下，Basil 不开思考解题 **8.0%**，开思考 **7.4%**（Chip Dispatch，2026-12-29）。这是 1B 模型、890 亿 token 训练的正常结果：课本数学能打到 Gemma-3-1B 的水平，上周才出的题就顶不住。另外「省 22 倍数据」「打平 8B」这些措辞都来自实验室自己的评测——权重开源，数据效率你能自己复核，打平打不平得自己跑。

不过单卡 1,185 tok/s、Apache 2.0、自托管近乎零成本，仍然是个扎实的研究成果：瑞士第一个扩散推理模型，也是一次干净的消融——token 稀缺时，循环深度能换回来多少。

## 那 Poixe 这边

Poixe 没有扩散模型：2026-12-29 查 `https://api.poixe.com/v1/models` 的 **188 个模型 ID**，没有任何 Rhine AI Lab 的模型，而且 Poixe 只代理托管式对话模型，所以 Basil 只能自部署。如果你其实只是想要一个便宜的小模型处理数学和代码，同一张账单上 8 折（标价 × 0.8）能拿到这些：

| 模型 | 标价输入 /1M | 标价输出 /1M | 8 折后 |
| --- | --- | --- | --- |
| qwen3-8b | $0.08 | $0.27 | $0.064 / $0.216 |
| gpt-oss-20b | $0.10 | $0.50 | $0.08 / $0.40 |
| qwen3-30b-a3b | $0.10 | $0.41 | $0.08 / $0.328 |
| claude-haiku-5-5 | $0.10 | $0.50 | $0.08 / $0.40 |

算一下账：单卡 H200 跑 Basil 是 1,185 tok/s，一小时 427 万 token。除非卡是自己的，为了一个 1B 模型去租 GPU，大概率比直接调 API（qwen3-8b 8 折后输出 $0.216/1M）更贵——所以量产走 API，Basil 当可复现的研究项目更划算。

## 参考来源

- Basil 1B 发布页 — basil.rhinelab.ai（2026-12-29 查）
- arXiv:2612.37545《Basil 1B: Building a Reasoning Diffusion Language Model with Resource-Efficient Training》
- Hugging Face：Rhine-AI/basil-1b（apache-2.0，创建于 2026-12-08，3,720 次下载、76 赞，2026-12-29 查）
- GitHub：Rhine-AI-Lab/basil
- 巴塞尔大学新闻稿，2026-12-10
- Chip Dispatch《Basil 1B: Block Diffusion Model Matches 8B Reasoning at 1,419 tok/s》，2026-12-29
- Poixe AI：`/v1/models`（188 个 ID，2026-12-29）与 `price_v2` 价格档位
