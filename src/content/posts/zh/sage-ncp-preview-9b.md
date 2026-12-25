---
title: "上海 AI Lab 开源 Sage-NCP-Preview-9B：预测四个 Token 的「概念」而不是下一个词，8.9B 稠密、256K 上下文、Apache-2.0，以及它输给 Qwen3.5-9B 的地方（2026）"
pubDatetime: 2026-12-25T05:08:00Z
modDatetime: 2026-12-25T05:08:00Z
description: "Sage-NCP-Preview-9B 是上海人工智能实验室（InternLM）Next Concept Prediction 路线的第一次放权重：8.9B 稠密、262,144 Token 上下文、Apache-2.0，四个有说明的 checkpoint（含一个专门写 Blender 脚本的）。Base 版解码比 Qwen3.5-9B-Base 快 2.60 倍、代码打平，但数学和知识落后——以及三个部署坑（LMDeploy 才顺、vLLM PR 还没合并、本地服务默认只有 8K 会话）。"
tags: [open-weights, shanghai-ai-lab, model-architecture, local-inference]
draft: false
ogImage: "../../../assets/images/blog/sage-ncp-preview-9b-cover.png"
---

![Hugging Face 上的 internlm/Sage-NCP-Preview-9B-Instruct 模型页](../../../assets/images/blog/sage-ncp-preview-9b-cover.png)

*Hugging Face 上的 `internlm/Sage-NCP-Preview-9B-Instruct`，2026-12-25 截图：Apache-2.0、BF16 权重 9B 参数、暂无托管推理服务商。*

多数语言模型把全部算力花在预测下一个 Token 上。Sage-NCP-Preview-9B 同时预测下一个 Token，和一个覆盖「后面四个 Token」的压缩概念（concept）表示。上海人工智能实验室的 InternLM 团队在 12 月 22–23 日把权重传上 Hugging Face，12 月 24 日国内媒体报道了这次发布——距离讲清这套架构的技术报告（arXiv 2609.10715）过了大约三个月。

对一个新架构来说，这次发布算是很好读的：Apache-2.0 的权重和随附代码、一张 1480×852 的全架构图，以及一份把输掉的几行也列出来的评测表。下面说清它到底是什么。

## Next Concept Prediction 在做什么

NCP 把一个标准解码器拆成三段，让中间那段的计算粒度从单个 Token 变成四个 Token 一组：

- **Token 编码器**（8 层）把 Token 变成隐藏状态，每四个隐藏状态平均成一个「概念」。
- **概念预测器**（16 层）用当前概念估计**接下来四个 Token** 的概念。它用 32 个码本、每个码本 128 个 128 维向量，每个码本一个头打分，再把 32 个加权和拼成一个 4,096 维的概念向量。
- **Token 解码器**（8 层）用预测出的概念，逐个生成这四个 Token。

省下来的算力在中间这段。对 4,096 Token 的 prompt，16 层概念预测器每层只处理 1,024 个位置，比 Token 级的一层少 75%；编码器和解码器仍然逐 Token 处理。每组 4 层是 3 层 Gated DeltaNet 加 1 层 MLA（Multi-head Latent Attention），并用可学习的残差连接把编码器和预测器的状态送进解码器。

![模型仓库里的 NCP 架构图](../../../assets/images/blog/sage-ncp-preview-9b-2.png)

*Hugging Face 仓库里的官方架构图：16 个 Token 隐藏状态压成 4 个概念，16 层预测器通过 32 个码本估计下一个概念，解码器每个概念输出 4 个 Token。*

公开的配置是一个 8.90B 参数的稠密模型：隐藏维 4,096、FFN 12,288、词表 248,320 行；上下文 262,144 Token，靠 YaRN 从 8,192 做 32 倍外推。因为是自定义架构（`model_type: sage_ncp`、`SageNCPForCausalLM`），加载时必须开 `trust_remote_code`。

## 「2.60 倍」到底是谁的成绩

README 里的速度数字要完整引用：**Base** checkpoint 的解码速度是 Qwen3.5-9B-Base 的 **2.60 倍**，在一台 H200 上、16 个并发请求各 192K 输入 Token 的压测里，峰值显存 **42.8 GiB**。同一句话里有两个限定：这是 Base 不是 Instruct，而且团队自己说明这个压测「放宽了两个基座模型的运行时限制」。Instruct 的 tokens/s 没有单独公布，所以 2.60 倍应该当作架构数据点来看，而不是对「你真正常聊的那个 checkpoint」的承诺。

## 评测：代码打平，数学和知识落后

README 给了 Instruct 的 21 项评测，对标六个小模型。下表只取和 Qwen3.5-9B 的对比（Instruct 开启 thinking 评测）：

| 评测 | Sage-NCP-9B Instruct | Qwen3.5-9B |
|---|---:|---:|
| IFEval（strict） | 81.15 | 91.50 |
| IFBench（loose） | 65.33 | 64.50 |
| AIME 2024（avg@32） | 78.54 | 90.52 |
| AIME 2026（avg@32） | 76.88 | 86.98 |
| GSM8K（flexible EM） | 95.30 | 91.74 |
| MMLU-Redux | 87.60 | 91.10 |
| C-Eval | 78.68 | 88.20 |
| LiveCodeBench v6 | 66.07 | 65.60 |
| HumanEval+ | 85.98 | 90.24 |
| MBPP+ | 70.90 | 72.75 |
| BFCL v4（工具调用） | 66.29 | 66.10 |
| 代码均值（8 项） | 67.38 | 67.35 |
| 数学均值（6 项） | 81.62 | 86.56 |

实话实说：代码均值打到小数点后两位平手，工具调用赢 0.19 分，GSM8K 和 IFBench 是 Sage 赢；但指令跟随、AIME、MATH-500、MMLU-Redux、C-Eval 全是 Qwen3.5-9B 赢，有些还领先 10 分。而且 Instruct 完全没做强化学习——它是从 Base-Agentic 来的四个监督微调 checkpoint 做加权合并，FP32 合并后存 BF16。这是一个架构的 Preview，不是打磨完的 9B 模型。

## 怎么跑起来：LMDeploy 才是顺路

三条部署路径，三种摩擦程度：

- **Transformers**（Python 3.12、CUDA、`transformers==5.18.0` 加 `flash-linear-attention`）：要开 `trust_remote_code=True`，而且参考实现「每步解码都重算整个前缀」，README 让你保持 `use_cache=False` 并只发单条不带 padding 的 prompt。这是正确性演示，不是服务端。
- **LMDeploy**（锁定 commit `ac53d180`、PyTorch 2.10.0、一张 H200、权重约 18 GB）：官方推荐路线。`deploy/serve.sh` 会在 `127.0.0.1:23333` 起一个 OpenAI 兼容服务，**一次只服务一个对话**，默认每个会话 8,192 Token（可用 `SAGE_SESSION_LEN` 调到最高 262,144），自带 reasoning 与 tool call 解析。README 里有个坑：用工具调用时不要传请求级 `stop` 字段，显式 stop 字符串会把 `finish_reason` 从 `tool_calls` 改掉。
- **vLLM** 还没进正式版。Sage-NCP 支持在 vLLM PR #77392 的上游评审中，`feat/sage-ncp` 分支要求 Hopper（H100/H200 及更新）、CUDA 13.0 的预编译 wheel 和 `transformers==5.20.2`。

四个有说明的 checkpoint 对应四类用法：Base（8,192 上下文、纯文本）、Instruct（对话/数学/代码，262,144 上下文，默认不 thinking）、Agent（默认开 thinking）、Blender（生成 Blender 5.0 的 Python 脚本，关 thinking）。Hugging Face collection 里一共 18 个 checkpoint。

## 谁适合试

截至 2026-12-25，没有一家托管 API 上了 Sage-NCP——Poixe AI 的 `/v1/models` 188 个 ID 里没有它，Hugging Face 页面也显示没有推理服务商。想试就得本地权重配 Hopper 显卡，或者在 Transformers 里用 CPU 慢慢等。

如果你关心隐空间架构，或者想读一份把输掉的行也写出来的权重发布，值得花时间。如果你只是想找个数学这个月够强的小模型，那没必要换——Qwen3.5-9B 仍是标尺，这次发布有意思的地方在于：一个 9B 模型让三分之一的层以四分之一分辨率算，代码居然能贴到平手，这个对比本身就值得跑一次。

## 参考来源

- Sage-NCP-Preview-9B-Instruct 模型卡：https://huggingface.co/internlm/Sage-NCP-Preview-9B-Instruct
- Collection（Base / Instruct / Agent / Blender）：https://huggingface.co/collections/internlm/sage-ncp-preview-9b-6b2b82c737ef6b5d09c34811
- NCP-ArchPreview 技术报告，arXiv:2609.10715（2026-09-09）：https://arxiv.org/abs/2609.10715
- vLLM 支持 PR：https://github.com/vllm-project/vllm/pull/77392
- 中国证券报 2026-12-24 报道（发布时间与发布方）：https://jnzstatic.cs.com.cn/zzb/htmlInfo/141636.html
- Poixe AI 模型列表（188 个 ID，2026-12-25 核对）：https://api.poixe.com/v1/models
- Hugging Face API 元数据（createdAt / downloads / likes，四个仓库，2026-12-25 查询）
