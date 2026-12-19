---
title: "Prime Intellect INTELLECT-4 解析：基于 DeepSeek V4 Flash 的 MIT 开源 284B Agent 模型，每百万 Token 多少钱（2026 年 12 月）"
pubDatetime: 2026-12-19T15:06:00Z
modDatetime: 2026-12-19T15:06:00Z
description: "Prime Intellect 于 2026-12-18 发布 INTELLECT-4：284B MoE（13B 激活）、1M 上下文，从 DeepSeek-V4-Flash-Base 后训练成原生 RLM。MIT 权重，OpenRouter 上 $0.10/$0.40 每百万 Token，还有免费版；附自部署要点与和 Poixe 上 DeepSeek V4 Flash 的价格对比。"
tags: [intellect-4, deepseek, model-release, open-weights]
draft: false
ogImage: "../../../assets/images/blog/intellect-4-cover.jpg"
---

![INTELLECT-4 官方封面](../../../assets/images/blog/intellect-4-cover.jpg)

*INTELLECT-4 发布封面。来源：Prime Intellect 官方博客，2026 年 12 月 18 日。*

Prime Intellect 在 2026 年 12 月 18 日发布了 **INTELLECT-4**：284B 参数的混合专家（MoE）模型，13B 激活参数，1M Token 上下文，是从 **DeepSeek-V4-Flash-Base** 后训练出来的，专攻长时程 Agent 任务。权重放在 Hugging Face 上，**MIT 许可**，整套训练工具链也一起开源。

对已经在为 DeepSeek V4 Flash 的 API 付费的人来说，这个基座选择最有意思：同一套架构，换一家重训，还附了一份公开的技术报告。

## 规格一览

| | |
|---|---|
| 架构 | MoE，DeepSeek-V4-Flash 同系 |
| 参数 | 总 284B，激活 13B |
| 上下文 | 1M Token |
| 模态 | 纯文本 |
| 推理档位 | `low`、`high`、`max`（默认） |
| 精度 | MXFP8（另有 BF16 版本） |
| 许可 | MIT |
| 配套 Harness | Prime Agent（原生 RLM） |
| 发布时间 | 2026-12-18 |

## "原生 RLM" 是什么意思

这里的 RLM 指 *recursive language model*（递归语言模型）。INTELLECT-4 被训练成在常驻内核里写 Python 来行动，而不只是输出对话：它从代码里调工具、压缩自己的上下文以便越过窗口继续干活、把子任务分给子 Agent。Prime Intellect 建议把它放进配套训练的 **Prime Agent** 里用。

不过你不一定非用那套 Harness。模型可以通过 OpenAI 兼容 API 调用，也能跑在 vLLM 上，但有一个关键点：它**没有 Jinja chat template**。Prompt 必须用 `renderers` 库渲染，vLLM 需要 `intellect4` 的 tokenizer 模式、reasoning parser 和 tool-call parser。

## 怎么训出来的

Prime Intellect 把整套后训练放在自家的 Model Factory 平台上跑：

- **RL：** 1,130 步，9.5 天，456 张 B200 GPU，超过 500 万次 rollout，峰值 2 万+ 并发；一次训练产出三档推理强度。
- **数据：** 自建多 Agent 流水线产出 520 万条 SFT 序列、约 21,400 个 RL 任务，覆盖软件工程、终端操作、企业知识工作和科学。
- **沙箱：** 每次 Agentic rollout 跑在自己的 microVM 里，峰值 6 万+ 个同时在跑；单次 rollout 最长可以持续 48 小时。

官方说 RL 期间 DeepSWE 的 max 档从 38.0% 涨到 56.6%，而 low 档最后超过起始的 max 分数，还少用 33% 的 Token。

## 跑分——以及 Harness 警告

![INTELLECT-4 平均跑分与理论推理成本的关系，三栏：总体、编程、知识工作](../../../assets/images/blog/intellect-4-2.png)

*INTELLECT-4（绿色）在"跑分—推理成本"前沿上的位置，对比另外五个模型。来源：Prime Intellect 模型卡。*

官方模型卡里的部分对比行：

| 基准 | INTELLECT-4 | DS-V4-Flash-0731 | GLM-5.3 Flash |
|---|---|---|---|
| DeepSWE 1.1 | 58.0 | 54.4 | **63.7** |
| SWE-sweep | **2.35** | 0.47 | 0.76 |
| Terminal-Bench 2.1 | 81.0 | **82.7** | **84.3** |
| AutomationBench | **74.5** | 65.3 | 70.0 |
| APEX-Agents 1.1 | **64.3** | 55.3 | 52.8 |
| HLE-Diamond（文本） | **68.3** | 63.9 | 42.9 |

在它自己那套六模型评测里的均值：总体 54.3%、编程 43.2%、知识工作 62.0%，排第一。

引用这些数字之前先看脚注：INTELLECT-4 是在它的**原生 RLM harness** 里评的，其它模型用的是各自的生产级 harness——GLM-5.3 Flash 用 Claude Code，V4-Flash-0731 用 DeepSeek Harness，Inkling 2 和 Beam 1.0 用 Pi。不同 harness 对 Agent 分数影响很大，所以诚实的结论是"同尺寸级别里很有竞争力"，而不是"打赢了 GLM-5.3 Flash"。

## 价格与调用方式

| 渠道 | 模型 ID | 每百万 Token 价格（输入 / 输出） |
|---|---|---|
| Prime Inference（OpenAI 兼容） | `PrimeIntellect/INTELLECT-4` | 见 [Prime Inference 文档](https://docs.primeintellect.ai/inference/overview) |
| OpenRouter | `prime-intellect/intellect-4` | **$0.10 / $0.40**，缓存读取 $0.01 |
| OpenRouter（免费档） | `prime-intellect/intellect-4:free` | $0 |
| 自部署 | `PrimeIntellect/INTELLECT-4` | 显卡 + 电费 |

2026-12-19 按 OpenRouter 的 models API 核对，上下文 1,048,576 Token。OpenRouter 上还有一个免费变体，是试模型最省钱的方式；免费档的限流会变，用之前看下页面。

Prime Inference 走 Chat Completions 协议。模型卡示例里会设 `reasoning_effort`（`low`、`high`、`max`），模型 ID 是 `PrimeIntellect/INTELLECT-4`，端点为 `https://api.pinference.ai/api/v1/chat/completions`。

自己部署的话，模型卡给的 vLLM 配方需要张量并行 4、FP8 KV 缓存，以及 `intellect4` 的 tokenizer / reasoning / tool-call 模式——而且目前得装 nightly 版 vLLM（官方说 vLLM 0.37.0 会支持，但还没发布）。推荐采样参数是 temperature 1.0、top-p 0.95。

## 和 Poixe 上的 DeepSeek V4 Flash 比一比

截至 2026-12-19，Poixe AI 的 `/v1/models` 里还没有 INTELLECT-4（186 个 ID 逐个核对过）。它的基座 DeepSeek V4 Flash / V4.1 Flash-1214 有，ID 是 `deepseek-flash` 和 `deepseek-v4-flash`：

| 每百万 Token | DeepSeek 官方 API | Poixe（×0.8，2026-12-19 核对） |
|---|---|---|
| 空闲时段 输入 / 输出 | $0.15 / $0.60 | $0.12 / $0.48 |
| 高峰时段 输入 / 输出 | $0.30 / $1.20 | $0.24 / $0.96 |

Poixe 按厂商价目表统一打 8 折，$5 起充，覆盖 186 个模型、约 106 个免费。两者其实不是一个东西：INTELLECT-4 是 RLM 后训练版，OpenRouter 上 $0.10/$0.40（还有免费档）；DeepSeek 基座那一家在 Poixe 上走一个聚合 Key，享 8 折，不用一家家注册。如果本来就在一个网关里调多个模型，先算混合账再决定要不要拆 Key。

## 参考来源

- [Prime Intellect — INTELLECT-4 博客](https://www.primeintellect.ai/blog/intellect-4)（发布日期、训练细节、评测说明；2026-12-19 核对）
- [Hugging Face 模型卡 — PrimeIntellect/INTELLECT-4](https://huggingface.co/PrimeIntellect/INTELLECT-4)（规格、跑分表、harness 脚注、vLLM 与 renderers 说明、MIT 许可）
- [OpenRouter — prime-intellect/intellect-4](https://openrouter.ai/prime-intellect/intellect-4) 与 [免费版](https://openrouter.ai/prime-intellect/intellect-4:free)（价格与上下文取自 OpenRouter models API；2026-12-19 核对）
- [Prime Inference 文档](https://docs.primeintellect.ai/inference/overview)
- 本站相关：[DeepSeek-V4.1-Flash-1214 API 解读](/blog/posts/zh/deepseek-v4-1-flash-1214-api/)、[Poixe 价格页](https://poixe.com/pricing)（DeepSeek 官方高峰/空闲价、8 折；2026-12-19 核对）
