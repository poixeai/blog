---
title: "蚂蚁 Ling-3.3-flash 开源：MIT 许可、564B 参数、原生 100 万上下文，但模型卡自己那张表里藏着一个 23.9（2026）"
pubDatetime: 2026-12-25T16:10:00Z
modDatetime: 2026-12-25T16:10:00Z
description: "蚂蚁集团 inclusionAI 12 月 24 日在 Hugging Face 放出 Ling-3.3-flash：MIT 许可不设门槛，564B 总参数 / 25B 激活，文本图片视频输入，原生 1,048,576 token 上下文，自称 AA 智能指数 41 分。下面说清楚它到底发了什么、自家表格里 23.9 分的 FrontierCode 是怎么回事、跑起来要几张卡，以及今天真的能调到的 100 万上下文模型是哪些。"
tags: [open-weights, inclusionai, ling, long-context, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/ling-3-3-flash-open-weights-cover.png"
---

![inclusionAI/Ling-3.3-flash 的 Hugging Face 模型卡：115 个赞、564B 参数、License: mit，右侧 Inference Providers 写着 This model isn't deployed](../../../assets/images/blog/ling-3-3-flash-open-weights-cover.png)

蚂蚁集团的 inclusionAI 于 **2026 年 12 月 24 日**在 Hugging Face 发布 **Ling-3.3-flash**（仓库更新到 12 月 25 日），ModelScope 同步。**MIT 许可、不设门槛**，53 个 safetensors 分片、FP8 权重，光是下载量就是 566.7 GB。发稿前一天模型卡 115 个赞；截图右侧能看到，HF 自己的 Inference Providers 面板还写着「This model isn't deployed」。

模型卡的说法很简单：560B 总参数（架构表里写的是 **564B**）、**每 token 激活 25B**、文本 / 图片 / 视频输入、**原生 1,048,576 token 上下文**，在 Ling-3.2-flash 同参数量级上，自称 AA 智能指数 v5.1.1 拿 **41** 分，比上一代 30 分高 11 分。

## 这次到底发了什么

| 项目 | Ling-3.3-flash |
|---|---|
| 许可 | MIT，无需申请 |
| 权重 | FP8，53 个 safetensors，566.7 GB |
| 参数 | 总 564B / 激活 25B |
| 专家 | 512 路由专家里取 8 个 + 1 个共享，72 层 |
| 注意力 | 63 层 KDA 线性注意力 + 9 层 CSA |
| 输入 | 文本、图片、视频 → 文本 |
| 上下文 | 1,048,576 token |
| 思考模式 | 默认开启，单次请求可用 `chat_template_kwargs: {"enable_thinking": false}` 关掉 |

顺便一个对部署有用的细节：仓库里有个配套草稿模型 `Ling-3.3-flash-dspark`，SGLang 下做投机解码用。

## 模型卡主推的那些数字

下面都是 inclusionAI 自己报的，对比对象是 Ling-3.2-flash：

| 基准 | Ling-3.2-flash | Ling-3.3-flash |
|---|---:|---:|
| AA 智能指数 v5.1.1 | 30 | 41 |
| Terminal-Bench-Science 0.1 | 19.1 | 39.0 |
| HLE Diamond | 18.5 | 37.1 |
| AutomationBench-AA v1.5 | 64.4 | 78.7 |
| GDP.pdf（全部要求满足） | 24.8 | 38.0 |
| AA-Omniscience 准确率 | 31.8 | 34.0 |
| AA-Omniscience 幻觉率 | 34.7 | 20.8 |

![Ling-3.3-flash 模型卡里的 AA 智能指数对比柱状图：Ling 3.3 Flash 41 分，低于 Claude Opus 5.6 的 65、GPT-6.3 Astra 的 61、Kimi K3.1 Portal 的 43，高于 DeepSeek V4.1 Flash 的 40](../../../assets/images/blog/ling-3-3-flash-open-weights-2.png)

## 坑：同一张卡里的表格写着 23.9

往下翻到模型卡里的完整评测表，故事就没那么漂亮了。**FrontierCode-AA 2.0** 是那张表里唯一标注「由 Artificial Analysis 评测」的编程基准，Ling-3.3-flash 拿 **23.9**，是 9 个模型里最低的：

| FrontierCode-AA 2.0 | 分数 |
|---|---:|
| Claude Opus 5.5 (max) | 46.9 |
| GPT 6.2 Sol (max) | 44.4 |
| Gemini 4 Neon (xhigh) | 44.4 |
| MiniMax-M4 (max) | 32.9 |
| DeepSeek-V4.1-Flash-1214 (max) | 28.4 |
| GLM-5.4 (max) | 28.2 |
| Qwen4-Max (xhigh) | 26.5 |
| Kimi K3.1 Pro (max) | 25.5 |
| **Ling-3.3-flash** | **23.9** |

Terminal-Bench 4.1 也一样：Ling-3.3-flash 61.1，Kimi K3.1 Pro 69.2，Gemini 4 Neon 65.2。模型卡脚注还承认，有两个基准的题目被他们改过——SkillsBench 87 题改了 32 题，Toolathlon 108 题改了 28 题——好几项 agent 评测是在 Claude Code 里跑的，BrowseComp 还用了 Perplexity Search API。12 月 25 日第三方报道也指出，41 分当时还没上 Artificial Analysis 官网。

这不是说模型差：三周从 30 分到 41 分，作为开源模型确实能打。但 41 是实验室数字，而唯一被独立评测的那一行恰好最弱。

## 自己跑：瓶颈在卡不在代码

- **原生 100 万上下文**：SGLang cookbook 的配方是 `docker pull lmsysorg/sglang:ling-3.3-flash`，**8 张 141GB 级 GPU**（H200 / B200）搭配 `--tp-size 8`。
- **4×GB300** 也能跑，加 `--tp-size 4 --bf16-gemm-backend torch`；vLLM 配方写的是 8× H20-3e/H200，或 4 卡 Blackwell 节点（B300/GB300）。
- 想要更快的解码，加上 DSpark 草稿模型；`--reasoning-parser ling3 --tool-call-parser ling3` 会从 chat template 自动识别。

所以自部署是机房决策，不是笔记本决策。那 API 呢？

## 现在能从 API 调它吗？

基本不能。截至 **2026 年 12 月 26 日**：官方没有公布任何 API 价格，Hugging Face Inference Providers 显示未部署，OpenRouter 模型列表里有 `inclusionai/ling-3.2-flash`，没有 3.3（查了 OpenRouter 的 models API）。Poixe AI 的 `GET https://api.poixe.com/v1/models` 当天返回 188 个 id，里面没有 `ling` 开头的模型。

如果你要的其实只是「一个 key 能用 100 万上下文」：

| 模型 | 上下文 | 官方原价（每百万 token 输入/输出） | Poixe 8.0 折后 |
|---|---|---|---|
| `gemini-3.8-flash` | 输入 1,048,576 | $0.75 / $3.75 | $0.60 / $3.00 |
| `deepseek-flash`（V4.1 Flash-1214） | 1M | $0.30 / $1.20 | $0.24 / $0.955 |

提醒一个截止日：Gemini 3.8 Flash 官方价格 **2027 年 1 月 1 日翻倍**到 $1.50 / $7.50；而 DeepSeek V4.1 Flash-1214 恰好和 Ling-3.3-flash 同一个赛道——MIT、大上下文、价格零头，而且现在就能调。

## 结论

Ling-3.3-flash 是「25B 激活的 MoE 也能撑起 100 万上下文」目前最强的证据，也是这个月最典型的「头条分数跑在表格前面」的案例。手上有八张 H200，值得下载；想今天就在生产里用 100 万上下文，先用上面那张 API 表，等有人报出 Ling 的价格再说。

## 参考来源

- Hugging Face 模型卡 inclusionAI/Ling-3.3-flash（README 与评测表；仓库建于 2026-12-24、更新于 2026-12-25）：https://huggingface.co/inclusionAI/Ling-3.3-flash
- Hugging Face API 模型元数据（115 个赞、license mit、gated false、53 个 safetensors 分片；2026-12-26 查）：https://huggingface.co/api/models/inclusionAI/Ling-3.3-flash
- SGLang cookbook，Ling-3.3-flash 部署矩阵：https://docs.sglang.io/cookbook/autoregressive/InclusionAI/Ling-3.3-flash
- Google Gemini API 定价与模型限制（gemini-3.8-flash 输入 1,048,576 token；2027-01-01 价格）：https://ai.google.dev/gemini-api/docs/pricing
- DeepSeek API 定价页（上下文 1M）：https://api-docs.deepseek.com/quick_start/pricing
- Poixe AI 实时模型列表（188 个 id，2026-12-26）与价格表：https://api.poixe.com/v1/models · https://backend.poixe.com/api/tool/price_v2 · https://poixe.com/pricing
- OpenRouter models API（有 ling-3.2-flash，无 ling-3.3；2026-12-26 查）：https://openrouter.ai/api/v1/models
- iamag.it 报道（提到 41 分尚未出现在 Artificial Analysis 官网）：https://iamag.it/en/news/ling-3-3-flash-mit-weights-564b-benchmarks-csa
