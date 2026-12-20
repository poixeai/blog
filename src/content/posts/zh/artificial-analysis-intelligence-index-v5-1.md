---
title: "Artificial Analysis 智能指数 v5.1：换掉物理题后普遍掉 3 分，Claude Fable 5.2 仍第一，单任务成本差 360 倍（2026）"
pubDatetime: 2026-12-20T10:40:00Z
modDatetime: 2026-12-20T10:40:00Z
description: "2026 年 12 月 18 日 Artificial Analysis 发布 Intelligence Index v5.1：用 FrontierPhysics 替换 CritPt v2，模型平均掉约 3 分，Claude Fable 5.2（max）62 分领先 GPT-6.3 Astra（max）61 分，单任务成本从 $0.09 到 $32.63。附完整分数表、成本表，以及这些模型在 Poixe 官方价 8 折后的价格。"
tags: [benchmark, artificial-analysis, claude, gpt, 价格]
draft: false
ogImage: "../../../assets/images/blog/artificial-analysis-intelligence-index-v5-1-cover.jpg"
---

![Artificial Analysis 智能指数 v5.1 封面](../../../assets/images/blog/artificial-analysis-intelligence-index-v5-1-cover.jpg)

*Artificial Analysis 于 2026 年 12 月 18 日发布的 Intelligence Index v5.1 官方封面图。*

Artificial Analysis 在 2026 年 12 月 18 日发布了 **Intelligence Index v5.1**。模型一个没换，换的是考题：原来 CritPt v2 的 Hard Subset 被退役，换成 **FrontierPhysics**——一个来自 BenchFlow、54 道题的 Agent 物理研究测试。结果所有模型的分数平均掉了约 3 分，前三名顺序没变。下面是要点、新榜单，以及跑一个任务到底花多少钱。

![Intelligence Index v5.1 柱状图](../../../assets/images/blog/artificial-analysis-intelligence-index-v5-1-2.png)

*v5.1 发布页的柱状图：Claude Fable 5.2（max）62、GPT-6.3 Astra（max）61、Gemini 4 Neon（xhigh）59。截自 Artificial Analysis 发布文章（2026-12-20）。*

## v5.1 改了什么

指数仍然是 9 个评测、4 个等权大类（各 25%），权重一克没动。变的是其中 3 个评测，合计占 20%：

| 改动 | 内容 | 权重 |
|---|---|---|
| CritPt v2（Hard Subset）→ FrontierPhysics | 9 个物理领域、54 道由物理学家出的私有题；Agent 要查文献、跑模拟或分析，最后交一份手稿；每题跑 3 次 | 10% |
| AutomationBench-AA 1.0.6 → 1.5 | Zapier 的 100 道加硬私有题，每题跑 3 次 | 5% |
| GDP.pdf → v1.1 | 改成 Agent 模式：模型直接在原 PDF 上干活，判分也由 Agent 裁判按新标准打分 | 5% |

## 为什么所有分数都掉了

这不是小修小补。旧题 CritPt v2（Hard Subset）最高分是 **77%**；FrontierPhysics 的最高分只有 **35.2%**，由 GPT-6.3 Astra（max）拿到，Claude Fable 5.2（max）是 32.9%。在同样占 10% 的位置塞进一张难得多的卷子，加权平均自然整体下移——不是模型变笨了。

头部模型里跌得最明显的是 Gemini 4 Carbon（high）：**从 60 掉到 55**，因为它在 CritPt v2 拿了 69%，在 FrontierPhysics 只有 12.7%。

## v5.1 榜单

| 排名 | 模型（思考档位） | 智能指数 |
|---|---|---|
| 1 | Claude Fable 5.2（max） | **62** |
| 2 | GPT-6.3 Astra（max） | **61** |
| 3 | Gemini 4 Neon（xhigh） | **59** |
| 4= | Claude Opus 5.5（max） | 55 |
| 4= | Gemini 4 Carbon（high） | 55 |
| 6 | GPT-6.2 Sol（max） | 54 |

开源权重里最高的是 **Kimi K3.1 Pro**，43 分（商用受限），和榜首差距从 18 分拉大到 19 分；**DeepSeek V4.1 Flash 1214（max）** 38 分，是可宽松许可开源模型里最高的；之后是 Mistral 5 Flash（max）37、Amazon Ergo 35。开源模型差距最大的就是 FrontierPhysics：Kimi K3.1 Pro 只有 5.0%，Astra 是 35.2%。

两个升级后的单项：AutomationBench-AA 1.5 由 Gemini 4 Neon（xhigh）以 89.3% 领跑；GDP.pdf v1.1 由 Kimi K3.1 Pro 以 50.6% 全通过率拿下第一。

## 分数不等于账单：单任务 $0.09 到 $32.63

Artificial Analysis 同时公布「每个指数任务的加权平均成本」，按输入、缓存、推理、输出 Token 的单价折算：

| 模型 | 分数 | 单任务成本（官方价） | 同价 × 0.8 |
|---|---|---|---|
| Claude Fable 5.2（max） | 62 | $32.63 | $26.10 |
| GPT-6.3 Astra（max） | 61 | $8.06 | $6.45 |
| Gemini 4 Neon（xhigh） | 59 | $7.52 | $6.02 |
| Claude Fable 5.2（medium） | 54 | $4.61 | $3.69 |
| GPT-6.2 Sol（max） | 54 | $1.14 | $0.91 |
| Muse Ember 1.1（max） | 37 | $0.09 | — |
| GLM-5.4（max） | 37 | $6.62 | — |

表里最便宜和最贵的任务差了大约 **360 倍**。Fable 5.2（max）和 Astra（max）是 62 分和 61 分，但 Astra 每个任务便宜 75%。同样是 37 分，Muse Ember 1.1 和 GLM-5.4 的价格差了 70 多倍。右边一列是把官方价成本直接乘 0.8——这是 Poixe 在官方价上打的平台折扣，只有在 Token 结构不变时才成比例。

## 这些模型在 Poixe 上多少钱

Poixe 计费三步：按官方价算费用 → 乘平台折扣 → 从美元余额扣除。2026-12-20 的折扣是 8.0 折（× 0.8），当天 `/v1/models` 列表有 186 个 id：

| 模型 id | 官方价 输入 / 输出（每百万） | Poixe 输入 / 输出（每百万） |
|---|---|---|
| `claude-fable-5-2` | $8 / $40 | $6.40 / $32.00 |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 |
| `gemini-4-neon` | $3 / $15 | $2.40 / $12.00 |
| `claude-opus-5-5` | $4 / $20 | $3.20 / $16.00 |
| `gemini-4-carbon` | $4 / $20 | $3.20 / $16.00 |
| `gpt-6.2-sol` | $2 / $10 | $1.60 / $8.00 |
| `deepseek-v4-flash` | $0.2985 / $1.194 | $0.24 / $0.96 |

AA 表格里有几个模型当天不在这个列表里：有 `kimi-k3` 但没有 Kimi K3.1 Pro，也没有 Mistral 5 Flash、Muse Ember 1.1、Amazon Ergo 和 GLM-5.4。充值 $5 起。

## 看到版本号别直接对比

厂商宣传里引用的 v5.0.2 分数，不能和这页的 v5.1 数字混着比：指数两个月里改过好几次（v5.0、v5.0.1、v5.0.2、v5.1），每次重建都会重置可比性。在同一版 v5.1 里，更有用的问题是 AA 自己画在同一张图上的两件事：每块钱买多少分，以及你要用的那个单项它考得怎么样。

## 参考来源

- [Announcing Artificial Analysis Intelligence Index v5.1](https://artificialanalysis.ai/articles/artificial-analysis-intelligence-index-v5-1) — Artificial Analysis，2026-12-18
- [Intelligence Benchmarking 方法论](https://artificialanalysis.ai/methodology/intelligence-benchmarking) 与 [FrontierPhysics 评测页](https://artificialanalysis.ai/evaluations/frontierphysics)
- [Poixe 文档 — 模型价格](https://docs.poixe.com/cn/docs/models-pricing/pricing)（三步计费与 8.0 折）
- Poixe 实测（2026-12-20）：`GET https://api.poixe.com/v1/models` 返回 186 个 id；价格接口 `claude/default/claude-fable-5-2` 8 / 0.2 / 40、`chatgpt/default/gpt-6.3-astra` 8 / 0.4 / 40、`gemini/default/gemini-4-neon` 3 / 0.15 / 15、`claude/default/claude-opus-5-5` 4 / 0.2 / 20、`gemini/default/gemini-4-carbon` 4 / 0.2 / 20、`chatgpt/default/gpt-6.2-sol` 2 / 0.1 / 10、`deepseek/default/deepseek-v4-flash` 0.2985 / 0.006 / 1.194，折扣均为 0.8
