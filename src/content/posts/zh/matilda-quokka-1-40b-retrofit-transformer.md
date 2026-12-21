---
title: "Matilda Quokka 1：40B 开源模型，用两个 Qwen 27B 拼出来，中间只加一层 Relay（2026）"
pubDatetime: 2026-12-21T12:00:00Z
modDatetime: 2026-12-21T12:00:00Z
description: "墨尔本 Maincode 发布 Matilda Quokka 1：从前一个 Qwen 27B 取前半层、从另一个取后半层，中间用一层新拟合的 Relay 拼成 96 层 40B 模型。基础模型只花约 8,800 GPU 小时，Apache 2.0 开源，自测 24 项基准平均 88.1。它的原理、数字，以及值得留意的坑。"
tags: [open-weights, model-release, qwen, transformer-architecture, benchmarks]
draft: false
ogImage: "../../../assets/images/blog/matilda-quokka-1-40b-retrofit-transformer-cover.png"
---

![Maincode 的研究发布页：标题 Introducing Matilda Quokka 1，黄色卡片上写着 88.1，13 个开源模型里最高](../../../assets/images/blog/matilda-quokka-1-40b-retrofit-transformer-cover.png)

*Maincode 研究发布页，2026-12-21 截图。模型 Apache-2.0 许可，权重已放到 Hugging Face。*

大多数开源大模型都是从随机权重预训练出来，再靠加算力往上堆。墨尔本实验室 **Maincode** 发布的 **Matilda Quokka 1** 反着来：取一个预训练好的 Qwen 27B 模型的前半部分层，再取另一个的后半部分层，中间用一层新拟合的小线性层——他们叫它 **Relay**——接起来。Maincode 的研究发布页（No. 014，2026 年 12 月）把这种做法叫 **retrofit transformer**（翻新式 Transformer）。成品是一个 96 层、40B 的稠密模型，权重以 Apache 2.0 协议开放在 Hugging Face。

## 两个模型进去，一个模型出来

翻新式 Transformer 从已经训练过的层出发，所以拼出来的大网络一开始就接近一个能用的模型，而不是接近随机噪声。Quokka 的规格：

| 项目 | 数值 |
|---|---|
| 参数量 | 语言模型 39.10B + 图像塔 0.46B |
| 层数 | 96 层，前后两部分之间夹 1 层 Relay |
| 隐藏维度 | 5,120 |
| 层排布 | 24 ×（3 ×（Gated DeltaNet → FFN）→ 1 ×（Gated Attention → FFN）） |
| 上下文长度 | 262,144 token |
| 词表 | 248,320（补齐后） |
| 权重体积 | bfloat16，79.2 GB（语言模型 78.3 GB + 图像塔 0.9 GB） |
| 图像塔 | 27 层 ViT，16×16 patch，每 2×2 个 patch 合成一个 token |

Maincode 在发布页里没有点名那两个源模型，只说来自两个 Qwen 开源 27B 模型；模型卡还说明，图像塔就是提供前半层那个模型的视觉编码器。

训练分四步：先闭式拟合 Relay（只做完这一步，拼出来的模型在留出文本上就已经接近源模型水平），再做继续预训练（midtraining），然后用在验证过的推理轨迹上做监督微调，最后做强化学习——奖励来自可校验的结果，包括沙箱里的多轮编程任务。提升最大的是最后一步：24 项基准平均分从微调后的 83.0 涨到强化学习后的 88.1。

## 算力账

基础模型在 Maincode 自己的 AMD Instinct MI355X 集群上花了约 **8,800 GPU 小时**，大约八天。他们估算，同样这个 39.1B 架构如果从随机权重预训练，在同一批硬件上需要 210 万到 510 万 GPU 小时，也就是 **240 到 580 倍**。推理时，多出来的深度让每 token 计算量约为 27B 模型的 **1.48 倍**。

这大概是整件事最值得看的地方：如果拼两个预训练好的半成品这么便宜，"把模型做大"就不再只是堆算力的问题，而成了架构问题。

## 数字怎么样——以及是谁的数字

下面全部来自 Maincode 自己的测试框架：13 个开源模型同一套 prompt，temperature 1.0、top-p 0.95、top-k 20，开启思考，最多 64,000 输出 token，严格答案抽取，不用 LLM 裁判。

![Maincode 的基准排行卡片：Matilda Quokka 1 以 88.1 排在 24 项基准平均分第一，Qwen3.8-27B 以 87.1 紧随其后](../../../assets/images/blog/matilda-quokka-1-40b-retrofit-transformer-2.png)

*Maincode 的排行卡片，2026-12-21 从研究页截取，分数是厂商自测。*

| 维度 | Quokka | 该维度第一 |
|---|---|---|
| 24 项基准平均 | **88.1**（第 1） | — |
| 数学（5 项） | **93.8**（第 1） | — |
| 代码与工具（5 项） | **90.7**（第 1） | — |
| 推理（2 项） | **86.7**（第 1） | — |
| 科学与通识（5 项） | 82.1（第 2） | Qwen3.5-397B 84.2 |
| 指令与长上下文（4 项） | 86.9（第 2） | Qwen3.5-397B 87.2 |
| 专业领域（3 项） | 87.0（第 3） | Qwen3.8-27B 87.5 |

Agent 任务上，对照三个模型：Terminal-Bench 2.1 在 30 万输出 token 预算下 **71.2%**（4 个里第 1，Qwen4-35B-A3B 70.0%），SWE-bench Verified **73.8%**（第 1，Qwen4-35B-A3B 72.6%），IFBench 80.3%（第 1），SWE-bench Pro 62.9%（第 2，落后于 Qwen4-35B-A3B 的 75.2%）。总分最接近的对手是 Qwen3.8-27B 的 87.1；Maincode 给出的说法是领先 1.0 分，95% 自助法区间为 0.5 到 1.5 分。

## 这些坑要注意

- **自家框架、自家数字。** 方法的技术报告还写着"即将发布"。在那之前 88.1 只是厂商表格，而且对手模型是他们自己重跑的，不是直接引用对手卡上的分数。
- **不是标准架构。** 在 Transformers 里加载要 `trust_remote_code=True`，vLLM、SGLang、llama.cpp 也要装 Maincode 的插件，原版引擎载不进去。
- **哪里会输。** 模型卡自己列了：HumanEval+、LegalBench、LongBench v2、MATH-500、MedQA、SciBench 低于 Qwen3.8-27B 和 Qwen3.6-27B；科学、专业、长上下文三个平均低于 Qwen3.8-27B。
- **长上下文只是"配得下"，不是"验过"。** 配置接受 262,144 位置，但评测都在 prompt 加 64,000 输出 token 以内。
- **话多、也重。** 思考默认开启（可按请求关掉），`reasoning_effort` 可选 `low`、`medium`、`xhigh`，思考模式下回答很长。79 GB 的 bf16 权重加 1.48 倍的每 token 计算量，开销是真的。

获取方式：Hugging Face 上 `Maincode/Matilda-Quokka-1-40B`（Apache 2.0；模型卡 2026-12-21 显示上月下载 2,694 次），模型树里已有 15 个社区量化版本和 2 个微调版本。想在本地跑一个 40B 开源模型的话，这是一个值得在自己任务上实测的选项——只是深度带来的成本要算进去。

## 参考来源

- Maincode 研究发布页《Introducing Matilda Quokka 1》（No. 014，2026 年 12 月）：https://maincode.com/research/matilda-quokka
- Hugging Face 模型卡：https://huggingface.co/Maincode/Matilda-Quokka-1-40B
- Maincode 关于开源权重的说明：https://maincode.com/news/why-were-getting-right-behind-open-weights
- Poixe AI 价格与文档：https://poixe.com/pricing ，https://docs.poixe.com
