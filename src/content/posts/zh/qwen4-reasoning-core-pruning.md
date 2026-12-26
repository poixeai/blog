---
title: "Qwen4-35B 剪掉 97% MoE 神经元：2.96B「推理核心」还能做逻辑题，但团队自己的严格测试 0/69（2026）"
pubDatetime: 2026-12-26T15:14:00Z
modDatetime: 2026-12-26T15:14:00Z
description: "Cale 团队不重新训练，从 Qwen4-35B-A3B 里删掉约 97% 的 MoE 神经元，剩下 2.96B 的「推理核心」——忘掉了各国首都，却还能证逻辑矛盾、拼 CSV 表。两份模型卡也写清了它做不到什么。"
tags: [qwen, open-source, local-llm, model-compression]
draft: false
ogImage: "../../../assets/images/blog/qwen4-reasoning-core-pruning-cover.png"
---

![Hugging Face 上 2.96B Qwen4-35B-A3B 推理核心的模型卡](../../../assets/images/blog/qwen4-reasoning-core-pruning-cover.png)

*Hugging Face，`parkingsoman/Qwen4-35B-A3B-3B-Reasoning-Core-BF16`，2026-12-26 截图：2.961B 参数、5.65 GB，以及 Known Limits 里那行 `0/69`。*

12 月 21 日，一位叫 [shonu 的开发者（@shonuudle）在 X 上发帖](https://x.com/shonuudle/status/2135200646123209096) 说，开源本地 AI 运行时 Cale 的团队从阿里 **Qwen4-35B-A3B** 里剪掉了约 **97% 的混合专家（MoE）神经元**，用数学方法重新调整剩余权重，而不是重新训练。The Decoder 在 12 月 26 日[报道了这事](https://the-decoder.com/researchers-strip-97-of-neurons-from-alibabas-qwen-model-and-find-its-reasoning-core-still-intact/)：剩下大约 29.9 亿参数，零微调，模型忘掉了各国首都这类事实知识，但保留了一部分推理能力。

这个说法很容易当标题，但不好判断真假。Hugging Face 上的两份模型卡把细节写得很实在。

## 到底剪掉了什么

Qwen4-35B-A3B 是 35B 参数的 MoE：大部分显存花在按 token 激活一部分的路由专家神经元上。Cale 团队挑出「真正帮助思考」的一小部分，删掉其余，再把留下的权重重新拟合——模型卡把方法写成「zero-SGD geometric pruning + additive recovery Hessian OBS」，全程没有梯度训练。

第一版原型的模型卡给出：

- **2.961B 参数**，纯 BF16，单个 5.65 GB 的 `.safetensors`，36 层
- 父模型那张 **20.5B 的 n-gram PLE 查表被整个去掉**
- Apple M5 Metal：**26.2 tok/s**（3 个 agent 一起跑 59.0 tok/s），峰值内存 6.04 GB

## 两版原型放在一起

| | 2.96B（BF16） | 5.9B（MLX） |
|---|---|---|
| 规模 | 2.961B，36 层 | 5.90B 活跃参数，打包稀疏 MoE |
| 磁盘 / 内存 | 单个 5.65 GB 文件 | 下载约 22.7 GB（12.8 GB PLE 走 mmap），常驻约 9.9 GB |
| 速度 | M5 上 26.2 tok/s | 冷加载约 1.1–1.9 s，M5 Max 上 52–60 tok/s |
| 团队自测 | 严格编码/逻辑测试 `0/69` | `9/12`（V1–V12，独立评测 11/12）、`3/6`（未见过的 X1–X6）、`11/18`（三轴） |
| 事实泄露 | 0/13 | 0/6 |
| 状态 | 已归档的早期原型 | 当前早期原型，模型卡自认「肯定还有 bug」 |

2.96B 的模型卡对自己的短板异常坦白：**Known Limits 写着「0/69 on strict trace_study coding/logic battery」**。真打算拿它干活的人，最该看的就是这个 `0/69`。更新的 5.9B 版本在团队自己的 12 道逻辑任务里过了 9 道、6 道没见过的留出题过了 3 道，但卡片同时警告：遇到不熟悉的提示词、冷知识和长 `<think>` 链「仍然经常循环」，而且「不是最终模型」。

![Hugging Face 上 5.9B MLX 版推理核心的模型卡](../../../assets/images/blog/qwen4-reasoning-core-pruning-2.png)

*更新的 5.9B MLX 模型卡：V1–V12 过 9/12，同时提醒这是个会循环的早期原型。*

## 还剩下什么能力

按团队自己分享的测试，这个小核心能证明逻辑矛盾、把 CSV 表格拼起来、用计算器纠正自己的算术。它还变得更愿意说「我不知道」，而不是硬编答案——这是丢掉事实记忆的副作用。The Decoder 举了一个很能说明问题的失败案例：在多步网页搜索任务里，模型往计算器里敲的是 **「127 Celsius」**，而不是 **「127 - 68」**。文章还说 GitHub 上那份代码「还需要清理一下」。

## 为什么「推理核心」这个概念有人买账

如果一个大 MoE 里大部分是包着推理引擎的百科全书，那把百科全书剥掉、留下引擎，就能塞进笔记本里跑。这就是这个赌注。Cale 的大仓库本身是 Mac/Windows/Linux 上的本地运行时，同时提供 Google Gemma 3n 的小尺寸版本，剪枝研究就挂在旁边。**2026-12-26 通过 GitHub API 查到该仓库 555 star、71 fork**，关注点显然在本地模型上。

要说实话的是样本量：这些测试都是团队自己的，发帖里没有标准公开 benchmark 分数，两份模型卡也都标注自己是早期原型。把「3B 模型能像 35B 一样推理」当成一个待验证的方向，而不是结论。

## 现在能通过 API 调用吗

不能。两张 Hugging Face 模型卡都写着「this model isn't deployed by any Inference Provider」，它们是从 `Qwen/Qwen4-35B-A3B` 继承 Apache 2.0 权重的研究原型。如果想现在就用 API 调 Qwen 系模型，Poixe AI 的 188 个模型 ID（2026-12-26 查询）里有 Qwen3 家族（`qwen3-235b-a22b`、`qwen3-32b`、`qwen3-30b-a3b` 等），官方价 8 折、$5 起充、base URL `https://api.poixe.com/v1`。Qwen4-35B-A3B 的推理核心是本地研究实验，不是托管端点。

手头有 16 GB 的 Apple Silicon 机器、又不介意折腾的话，5.9B 的卡片说低配也能跑。否则就先看着：砍掉 97% 神经元还能留下推理能力，本身是条有用的证据——说明模型里有多少是知识、多少是程序；而那个 `0/69` 提醒你，光有程序还不算产品。

## 参考来源

- Cale 开发者在 X 的帖子（2026-12-21）：https://x.com/shonuudle/status/2135200646123209096
- The Decoder（2026-12-26）：https://the-decoder.com/researchers-strip-97-of-neurons-from-alibabas-qwen-model-and-find-its-reasoning-core-still-intact/
- GitHub，ParkingSoman/Cale_Experimentation：https://github.com/ParkingSoman/Cale_Experimentation（2026-12-26 经 GitHub API 查 555 star / 71 fork）
- Hugging Face，2.96B Reasoning Core BF16：https://huggingface.co/parkingsoman/Qwen4-35B-A3B-3B-Reasoning-Core-BF16
- Hugging Face，5.9B Reasoning Core MLX：https://huggingface.co/parkingsoman/Qwen4-35B-A3B-5.9B-Reasoning-Core-MLX
- Poixe 模型列表与价格：https://api.poixe.com/v1/models · https://poixe.com/pricing
