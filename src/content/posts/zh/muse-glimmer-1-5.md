---
title: "Meta Muse Glimmer 1.5 发布：30B 开源编程模型，一张 24GB 显卡本地跑，muse-inference 三行命令起 OpenAI 兼容服务"
pubDatetime: 2026-12-18T22:12:00Z
modDatetime: 2026-12-18T22:12:00Z
description: "2026 年 12 月 18 日 Meta 发布 Muse Glimmer 1.5：30B 稠密多模态开源模型（Apache 2.0），DeepSWE v1.1 得 74.1（上一代 4.4），4-bit KV 缓存下 32GB 内存放得下 100 万 Token 上下文，配套 muse-inference 三行命令在 127.0.0.1:8000 起一个 OpenAI 兼容接口。"
tags: [meta, muse-glimmer, open-weights, local-llm, coding-agent]
draft: false
ogImage: "../../../assets/images/blog/muse-glimmer-1-5-cover.png"
---

![Meta Research 官方发布的 Muse Glimmer 1.5 封面图](../../../assets/images/blog/muse-glimmer-1-5-cover.png)

*Meta 官方发布的 Muse Glimmer 1.5 封面图（research.meta.ai，2026 年 12 月 18 日）。*

Meta 的本地模型线在 **2026 年 12 月 18 日** 迎来一次大升级。Muse Glimmer 1.5 是一个 300 亿参数的稠密（dense）多模态模型，Apache 2.0 协议开源，Meta 称它能在只有一张消费级显卡的 Mac 或 PC 上跑 Agent 编程任务。最能说明问题的是代际差距：在 Meta 自己公布的 DeepSWE v1.1 成绩里，Glimmer 1.5（xhigh）拿到 **74.1**，上一代 Muse Glimmer 1.0（high）只有 **4.4**，Qwen4-35B-A3B（xhigh）是 **63.0**。

这个提升足以改变「本地编程模型」的含义。权重已在 Hugging Face 和 dev.meta.ai 上放出（BF16 加两种量化版本），Meta 还同时开源了推理运行时 `muse-inference`，三行命令就能起一个 OpenAI 兼容的本地服务。

## 这次发了什么

| 项目 | 内容 |
|---|---|
| 模型 | Muse Glimmer 1.5，30B 稠密因果 Transformer + 感知编码器（模型卡标 ~29.6B 总参数） |
| 许可 | Apache 2.0 |
| 输入 | 文本、图片、视频；思考档位 `low` 到 `xhigh` |
| 上下文 | 模型卡标注 1M+ Token |
| 权重 | BF16 全精度，另有 INT4、NVFP4 量化和 DFlash-2 草稿模型 |
| 在哪下 | Hugging Face `meta-models/Muse-Glimmer-1.5-30B`、dev.meta.ai |
| 运行时 | `muse-inference`、llama.cpp、ExecuTorch；vLLM / SGLang 可做服务端部署，TorchTitan 可微调 |

Meta 说 Muse Glimmer 1.5 沿用 Glimmer 1.0 的架构（还是 30B），提升来自它推理过程更短、工具调用更少——同样的任务消耗的输出 Token 更少，效率是这么来的。

## 跑分

Meta 发布会的表格（Glimmer 1.5 取 xhigh，1.0 取 high），数字均为 Meta 官方公布：

| 基准 | Glimmer 1.5（xhigh） | Glimmer 1.0（high） | Qwen4-35B-A3B（xhigh） |
|---|---|---|---|
| DeepSWE v1.1 | 74.1 | 4.4 | 63.0 |
| FrontierCode-AA 2.0 | 26.2 | 1.3 | 16.1 |
| Agents' Last Exam v1.1 | 39.7 | 13.2 | 28.9 |
| AutomationBench-AA | 65.0 | 6.8 | 57.9 |
| AA-Briefcase v1.1（Elo） | 1,547 | 480 | 1,485 |
| OSWorld v2.1 | 32.1 | 1.9 | 17.2 |
| VideoMME v2 | 66.0 | 52.3 | 62.8 |
| HLE Diamond-AA | 24.7 | 9.1 | 11.1 |
| AA-Omniscience v1.1 | -5.9 | -32.0 | 2.0 |

第三方评测在编程和 Agent 两项上和 Meta 一致，但世界知识是明显短板。[Artificial Analysis](https://artificialanalysis.ai/articles/meta-muse-glimmer-1-5) 给出的 Intelligence Index v5.1 得分为 **31**：40B 以下开源权重模型里最高，领先 Qwen4 35B A3B（24）7 分，也高过体积是它 30 倍的 Mistral Large 4（24），但仍落后于 Amazon Ergo（35）。AA-Omniscience 准确率从 28% 降到 21%，拒答率从 5% 升到 51%，幻觉率因此从 84% 降到 34%。它是编程和工具调用选手，不是百科。

## 本地怎么跑

30B 模型的瓶颈在显存，Meta 公布了两个量化版本的占用：

| 量化 | 适用硬件 | 权重 + 1M KV 缓存 | 官方标注的精度损失 |
|---|---|---|---|
| INT4 | Apple Silicon、Blackwell 之前的 NVIDIA、AMD / Intel 显卡、CPU | 约 22.1 GiB | 2.0% |
| NVFP4 | NVIDIA Blackwell 及以后（如 RTX 50 系） | 约 21.8 GiB | 1.3% |

两个数字都不含 2.5–3.5 GiB 的运行时缓冲。Meta 的注释是：24 GiB 显卡装得下 512K 上下文，把视觉编码器放 CPU 可以到 1M；开启 4-bit KV 缓存量化后，32 GB 内存就能放下 100 万 Token 上下文。官方硬件表里，Muse Glimmer 1.5 是和 Inkling 2 Mini、Qwen4-35B-A3B 一起，少数能在 24 GB 档位（RTX 4090、RX 7900 XTX、Arc Pro B60）打勾的模型。

![Hugging Face 上 meta-models/Muse-Glimmer-1.5-30B 模型页，显示 Apache 2.0 许可与 30B 参数](../../../assets/images/blog/muse-glimmer-1-5-2.png)

*Hugging Face 模型页，2026-12-19 截图：Apache 2.0、30B 参数、BF16 权重，侧栏挂着 2 个草稿模型和 6 个量化版本。*

最快的方式是用 Meta 自己的运行时。它用 `uv` 从 PyPI 安装，支持 macOS 26.2 以上的 Apple 芯片、Linux + NVIDIA（CUDA 13.2 驱动）或 AMD（ROCm 10.0），需要 Python 3.11 以上：

```bash
uv pip install muse-inference
muse-inference pull glimmer_1_5
muse-inference serve
```

`serve` 会监听 `http://127.0.0.1:8000`，提供不校验 Key 的 OpenAI 兼容接口，支持工具调用、图片输入和 `reasoning_effort`（`low` / `medium` / `high` / `xhigh`）。可以用任意 OpenAI 客户端连它，也可以在 `serve` 后面跟一个客户端名字，让它顺手把客户端拉起来指向本地服务——文档列了 `muse`、`pi`、`omp`、`hermes`、`opencode`、`open-webui`。常用参数：`--context`（上下文越大越吃内存）、`--concurrency`、`--port`，以及 `--kv-storage q4_gs32_zpf16`（全注意力层的 KV 缓存压到 4 bit，内存约为三分之一）。

## 可用性与价格

Meta 没有公布按 Token 计费的官方 API 价格。Artificial Analysis 注明，发布时 Meta 并未在自己的 API 上提供 Muse Glimmer 1.5，价格取决于第三方服务商；Meta 博客给出的入口是 dev.meta.ai 和 Hugging Face 下载。社区 GGUF 已经有了，Hugging Face 页面上也挂了一个聊天 UI Space（`townbox/glimmer-chat-ui`）。

不想自己部署的话，托管路线没变：像 [Poixe AI](https://poixe.com/pricing) 这样的中转，一把 Key 调 185 个模型（OpenAI 格式 `https://api.poixe.com/v1`，Anthropic Messages 为 `https://api.poixe.com`），官方价 8 折，$5 起充。截至 2026 年 12 月 19 日，它的模型列表里**没有** Muse Glimmer——目前想用它只能走本地。

## 谁该关注

- **笔记本 Agent / 离线写代码**：30B 稠密模型、24GB 显卡、1M 上下文，现在是一个现实的本地目标；`muse-inference serve opencode` 就能当成现成的 OpenAI 端点用。
- **对隐私敏感的仓库**：没有 Key、不联网、不按 Token 计费。
- **靠记忆答知识题**：别选它，AA-Omniscience 是它最差的一项，而且它被训练得更爱说「不知道」。
- **需要前沿推理**：云端模型仍然更强；可以让 Glimmer 做范围明确的修改、修 Bug、当子 Agent，大模型负责规划。

## 参考来源

- Meta Research：Muse Glimmer 1.5: Pushing the Frontier of Local Agentic Models，https://research.meta.ai/blog/muse-glimmer-1-5（2026-12-18，2026-12-19 访问）
- Meta Model API 文档：Run Muse Glimmer locally with Muse Inference，https://dev.meta.ai/docs/muse-glimmer/muse-inference（2026-12-19 访问）
- Hugging Face 模型卡 `meta-models/Muse-Glimmer-1.5-30B`：https://huggingface.co/meta-models/Muse-Glimmer-1.5-30B（2026-12-19 截图）
- Artificial Analysis：Meta's Muse Glimmer 1.5 scores 31 on the Artificial Analysis Intelligence Index v5.1，https://artificialanalysis.ai/articles/meta-muse-glimmer-1-5（2026-12-18，2026-12-19 访问）
- Poixe AI 价格与模型列表：https://poixe.com/pricing、https://api.poixe.com/v1/models（2026-12-19 核对）
