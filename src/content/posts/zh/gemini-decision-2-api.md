---
title: "Gemini Decision 2 发布：不写文字、只给概率的决策模型，输入 $0.10/百万、输出 $0"
pubDatetime: 2026-12-17T05:45:00Z
modDatetime: 2026-12-17T05:45:00Z
description: "Gemini Decision 2（2026-12-15 发布）一次调用给 1,000 个问题打分，输出 token 数为 0：$0.10/百万输入、262K 上下文、120–170ms 延迟，Decision Index 79 分。它是什么、多少钱、怎么调。"
tags: [gemini, model-release, decisions-api, ai-trends]
draft: false
ogImage: "../../../assets/images/blog/gemini-decision-2-cover.png"
---

![Gemini Decision 2 官方主视觉](../../../assets/images/blog/gemini-decision-2-cover.png)

*Google 为 Gemini Decision 2 发布的官方主视觉。来源：blog.google，2026-12-15。*

大多数模型发布会都在比谁写得更长、更好。**2026 年 12 月 15 日**发布的 Gemini Decision 2 反着来：它**一个文本 token 都不生成**，计费是**每百万输入 token $0.10、输出 $0**。你给它一段输入（文本、图片、音频、视频或 PDF）加一组带类型的问题，它返回每个问题的概率。

Google 说 Decisions API 上线一个月已经打分了**超过 300 亿次决策**，YouTube 用它判断内容质量信号，Google Shopping 用它挑报价。不管你打不打算调用它，这个设计思路值得看一眼：它押注的是「很多所谓的 LLM 工作，其实是穿了聊天外衣的分类」。

## 它到底返回什么

一次请求带一份共享输入，外加最多 **1,000 个互不相关的问题**。问题之间互不 attend，共享输入每次请求只计费一次：

| 问题类型 | 回答什么 | 返回什么 |
|---|---|---|
| `noul` | 是/否：某个陈述是否成立 | 0 到 1 的 `noul` 概率，加 `confidence` |
| `choice` | 从 2–255 个选项里选一个 | `choice`、`probabilities`、`confidence` |
| `score` | 按有序评分等级给输入打分 | `score`、`probabilities`、`legend`、`confidence` |

上下文是 **262,144 token**，Google 给的端到端 API 延迟是 **120–170 毫秒**。模型卡也写清楚了它不能做什么：不能生成文本、不能 function calling、没有结构化输出、没有 thinking、没有 batch、没有缓存、没有搜索接地。只能跑在 Google 托管 API 上。

![Google 发布的 Gemini Decision 2 基准对比表](../../../assets/images/blog/gemini-decision-2-table.webp)

*Google 发布的 Gemini Decision 2 对比表（除注明外为准确率）。来源：blog.google，2026-12-15。*

## 跑分和价格

在 Artificial Analysis 的 Decision Index 上，Gemini Decision 2 得 **79 分**，比第一代高 13 分、并列第一，中位数是 68。Google 自己的表里它领先 12 行中的 9 行，包括 MMMU-Pro（70.9%）、LongBench v2（64.0%）和 Video-MME（84.0%）；输掉的三行差距都很小：RewardBench 2（84.0 对 Liquid 的 85.5）、When2Call（91.8 对 92.9）、Amazon ESCI（61.6 对 Perplexity 的 62.8）。

各家公布的价格（每百万 token，按 MarkTechPost 综合厂商文档与 Artificial Analysis 的口径）：

| 模型 | 输入 / 百万 | 输出 / 百万 | 获取方式 | AA Decision Index |
|---|---|---|---|---|
| Gemini Decision 2 | $0.10 | $0 | 托管 API | 79 |
| GLiDE v1.3 | $0.04 | — | 托管 API | 79 |
| Liquid d1.3-ultra | $0.042 | — | 托管 API | 76 |
| Perplexity Decider v1.3 | $0.02 | — | API + 开放权重 | 70 |
| TypeSafe Jev 1.14 | $0.042 | — | 托管 API | 66 |

真正的坑在规模成本。Artificial Analysis 估算 Gemini Decision 2 每百万个基准任务约 **$341**，而中位数是 $137，因为每个任务要送进去更多输入 token。Perplexity、Liquid 这类厂商宣传的是每百万输入 $0.02–$0.042。如果你的负载大又重复，输入价最低并不等于账单最低。

## 怎么调用

Decisions API 在 Google AI Studio 里通过 `v1beta` SDK 可用，企业侧通过 Gemini for business 公测：

```python
from google import genai

client = genai.Client(http_options={"api_version": "v1beta"})
result = client.decisions.create(
    model="gemini-decision-2",
    input="The blue mug I ordered on Monday arrived cracked on Wednesday.",
    questions={
        "is_damaged": {
            "type": "noul",
            "instructions": "Did the item arrive damaged?",
        },
    },
)
answer = result.answers["is_damaged"]
print(f"P(yes)={answer.noul:.2f} confidence={answer.confidence:.2f}")
```

AI Studio 有免费层可以试原型，但 Google 说明免费层的数据可能被用于改进产品。迁移时有个细节值得重复：Decision 2 把 `noul` 概率铺到了完整的 0–1 区间，评分题也改用了带离散度的置信度，所以第一代的阈值通常要重新调，不能照抄。

## 聚合平台上有没有

Google 列出的首发集成包括 OpenRouter、LangChain、Vercel、LiteLLM、Pydantic AI、Pipecat、LiveKit 和 OpenCode。**12 月 17 日**查 Poixe AI 的模型列表（`/v1/models`，186 个模型），其中还没有 decision 系列，所以现在要调 Gemini Decision 2 得走 Google 官方 API。

如果你要的是写代码、对话、翻译这类文本生成，那本来就是 186 个模型的聚合目录的主场；同一个目录里还有 106 个带每日免费额度的模型，可以先跑通再按 8.0 折充值（$5 起充）。

## 一句话总结

- **Gemini Decision 2** 于 **2026 年 12 月 15 日**发布：多模态决策模型，按带类型的问题返回概率，不生成文字。
- 定价 **$0.10/百万输入 token、输出 $0**，262,144 token 共享上下文，单次最多 1,000 个问题。
- **Decision Index 79 分**（并列第一，中位数 68），端到端延迟 120–170 毫秒。
- 不能生成文本、不能调工具；每百万基准任务约 $341，不是「每任务最便宜」的决策模型——输入单价低，但送进去的 token 多。
- 截至 12 月 17 日不在 Poixe AI 的 186 个模型列表里，要试只能走 Google AI Studio / Decisions API。

## 参考来源

- Google：Gemini Decision 2, a frontier decision model（2026-12-15）：https://blog.google/innovation-and-ai/models-and-research/gemini-models/gemini-decision-2/
- Gemini Decision 2 模型页（上下文、能力、价格）：https://aistudio.google.com/docs/models/gemini-decision-2
- Gemini Decisions API 文档（问题类型、代码示例）：https://aistudio.google.com/docs/decisions-api
- Artificial Analysis Decision Index（每百万任务成本）：https://artificialanalysis.ai/decision-models/gemini-decision-2
- MarkTechPost 报道（基准、竞品对比表、迁移提示）：https://www.marktechpost.com/2026/12/16/google-gemini-decision-2-multimodal-decision-model/
- Poixe AI 模型列表（`/v1/models`，186 个，2026-12-17 核对）：https://api.poixe.com/v1/models
- Poixe AI 价格与免费模型：https://poixe.com/pricing · https://poixe.com/products/free
