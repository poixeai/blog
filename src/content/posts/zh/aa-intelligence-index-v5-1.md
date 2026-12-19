---
title: "Artificial Analysis 智能指数 v5.1 解读：前十名、开源模型差距与每个任务的真实成本（2026 年 12 月）"
pubDatetime: 2026-12-19T03:20:00Z
modDatetime: 2026-12-19T03:20:00Z
description: "Artificial Analysis 于 2026-12-18 发布 Intelligence Index v5.1：Claude Fable 5.2 和 GPT-6.3 Astra 继续领跑，Kimi K3.1 Pro 仍是开源第一（43 分）；FrontierPhysics 替换 CritPt 后平均分掉约 3 分，而单任务成本从 $0.09 到 $32.63，差距比分数更大。"
tags: [benchmarks, artificial-analysis, llm-models, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/aa-intelligence-index-v5-1-cover.jpg"
---

![Artificial Analysis 智能指数 v5.1 封面](../../../assets/images/blog/aa-intelligence-index-v5-1-cover.jpg)

*Artificial Analysis Intelligence Index v5.1 官方封面（2026-12-18）。*

2026 年 12 月 18 日，Artificial Analysis 更新了它的旗舰榜单。结论：前三名顺序没变，分数整体变低了，开源第一和榜首的差距还多了一分。如果你是按榜单挑模型的，下面是 v5.1 到底改了什么，以及每个模型跑一个任务要花多少钱。

![Artificial Analysis Intelligence Index v5.1 文章与柱状图](../../../assets/images/blog/aa-intelligence-index-v5-1-2.png)

*v5.1 结果页（2026-12-19 截取）：柱状图、六条要点与改动日志。*

## v5.1 改了什么

指数还是四大类各占 25%，但里面的评测更新了：

| 类别（各 25%） | 评测项 | 权重 |
|---|---|---|
| Knowledge Work | AA-Briefcase 15%、AutomationBench-AA 1.5 5%、GDP.pdf v1.1 5% | 25% |
| Coding | FrontierCode-AA 2.0 15%、Terminal-Bench 4.1 10% | 25% |
| Science | Terminal-Bench-Science 15%、FrontierPhysics 10% | 25% |
| General | AA-Omniscience v1.1 准确率 10% + 不幻觉 5%、HLE-Diamond 10% | 25% |

两项评测升级（AutomationBench-AA 1.5、GDP.pdf v1.1），一项被替换：**CritPt v2（Hard Subset）下线，换成 FrontierPhysics**。平均分掉约 3 分就是因为这一项——FrontierPhysics 的最高分只有 35.2%，而 CritPt v2 是 77%。前十名里 Gemini 4 Carbon (high) 掉得最多，从 60 降到 55，因为它在 FrontierPhysics 只拿了 12.7%，此前 CritPt 是 69%。

## 新前十名

v5.1 用 9 项评测合成一个分数：

| 排名 | 模型 | v5.1 分数 |
|---|---|---|
| 1 | Claude Fable 5.2 (max) | 62 |
| 2 | GPT-6.3 Astra (max) | 61 |
| 3 | Gemini 4 Neon (xhigh) | 59 |
| 4= | Claude Opus 5.5 (max) | 55 |
| 4= | Gemini 4 Carbon (high) | 55 |
| 6 | GPT-6.2 Sol (max) | 54 |
| 7 | Claude Sonnet 5 (max) | 52 |
| 8 | Gemini 4 Flash (max) | 50 |

前三名顺序和 v5.0.2 一致：Claude Fable 5.2 领先 GPT-6.3 Astra 一分，Gemini 4 Neon 落后两分。要注意上面 8 个模型里有 4 个跑的是 `max` 思考档，是最慢也最贵的配置，日常应用默认档位的分数会更低。

## 开源权重：Kimi 继续第一，差距拉大

| 开源模型 | 分数 | 与第一名的差距 |
|---|---|---|
| Kimi K3.1 Pro | 43 | 19 分（v5.0.2 是 18 分） |
| DeepSeek V4.1 Flash 1214 (max) | 38 | 24 分 |
| Mistral 5 Flash (max) | 37 | 25 分 |
| Amazon Ergo | 35 | 27 分 |

Kimi K3.1 Pro 仍是最强开源模型，但和 Claude Fable 5.2 的差距从 18 分变成 19 分。有意思的是，在 GDP.pdf v1.1 单项上 Kimi K3.1 Pro 以 50.6% all-pass 排全场第一，后面是 Muse Wonder Full (max) 50.0%、Mistral 5 Flash (max) 47.8%、GPT-6.3 Astra (max) 47.6%——说明开源模型在文档类知识工作上已经很有竞争力，只是在综合指数上还差一截。

## 每个任务的成本：差距比分数大得多

Artificial Analysis 还画了「智能 vs 单任务成本」的帕累托前沿。四个实验室上榜，其中 OpenAI 凭 GPT-6.2 Sol 和 GPT-6.3 Astra 的多个配置占了 10 个前沿点里的 7 个。官方列出的 5 个点很能说明问题：

| 模型 | 分数 | 单任务成本 |
|---|---|---|
| Claude Fable 5.2 (max) | 62 | $32.63 |
| GPT-6.3 Astra (max) | 61 | $8.06 |
| Gemini 4 Neon (xhigh) | 59 | $7.52 |
| GPT-6.2 Sol (max) | 54 | $1.14 |
| Muse Ember 1.1 (max) | 37 | $0.09 |

同样一分，贵的模型要花几美元，便宜的几美分就够。所以「榜单第一」和「性价比第一」根本是两个问题。

## 一个 Key 跑这些模型要多少钱

不想为四家厂商各开一个账号的话，Poixe AI 把它们放在同一个 OpenAI 兼容端点后面（`https://api.poixe.com/v1`，Anthropic Messages 用 `https://api.poixe.com`，不带 `/v1`）。平台目前 185 个模型、约 106 个免费，官方价 8 折，$5 起充。下表是 2026-12-19 平台上有的 v5.1 模型按 8 折后的每百万 Token 价格：

| 模型 ID | 输入（8 折） | 输出（8 折） | v5.1 分数 |
|---|---|---|---|
| `claude-fable-5-2` | $6.40 | $32.00 | 62 |
| `gpt-6-3-astra` | $6.40 | $32.00 | 61 |
| `gemini-4-neon` | $2.40 | $12.00 | 59 |
| `claude-opus-5-5` | $3.20 | $16.00 | 55 |
| `gpt-6-2-sol` | $1.60 | $8.00 | 54 |
| `gemini-4-hydrogen` | $1.20 | $6.00 | 50 |
| `kimi-k3` | $2.35 | $11.77 | — |
| `deepseek-v4-flash` | $0.24 | $0.96 | 38 |

v5.1 表里的 Gemini 4 Carbon、Mistral 5 Flash、Amazon Ergo 在 12 月 19 日的模型列表里还没有，开源第一的 K3.1 Pro 也尚未上架，平台上只有较早的 `kimi-k3`。多数读写和代码任务，用 `gpt-6-2-sol`（54 分，$1.60/$8.00）或 `gemini-4-hydrogen`（50 分，$1.20/$6.00）就能拿到接近顶级的分数，价格只有 `max` 档的零头；只求便宜好用，`deepseek-v4-flash` 输入 $0.24，就是 AA 在 max 档测出 38 分的那款。

## 参考来源

- Artificial Analysis，Announcing Artificial Analysis Intelligence Index v5.1（2026-12-18）— https://artificialanalysis.ai/articles/artificial-analysis-intelligence-index-v5-1
- Artificial Analysis Intelligence Index 榜单 — https://artificialanalysis.ai/evaluations/artificial-analysis-intelligence-index
- Artificial Analysis 评测方法 — https://artificialanalysis.ai/methodology/intelligence-benchmarking
- Poixe AI 模型列表 — https://api.poixe.com/v1/models
- Poixe AI 定价页 — https://poixe.com/pricing
- Poixe AI 文档，接口地址 — https://docs.poixe.com/cn/api-reference/introduction/base-url
