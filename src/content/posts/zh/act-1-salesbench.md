---
title: "ACT-1 把 GLM-5.3-Flash 微调成销售专用模型：SalesBench 第一，单任务 $0.033，只有 GPT-6.3 Astra 的 1/29（2026）"
pubDatetime: 2026-12-25T00:20:00Z
modDatetime: 2026-12-25T00:20:00Z
description: "Actively AI 12 月 24 日发布 ACT-1：在 GLM-5.3-Flash 上做了三轮后训练，SalesBench 58.04% 排 30 个模型第一，比 GPT-6.3 Astra 高 0.8 分，成本约为其 1/29（约 $0.033/任务）。给出分数、训练配方，以及这套说法还不能证明什么。"
tags: [act-1, salesbench, fine-tuning, open-weights]
draft: false
ogImage: "../../../assets/images/blog/act-1-salesbench-cover.png"
---

![Actively Research 的 ACT-1 发布文章与 SalesBench 分数-成本图](../../../assets/images/blog/act-1-salesbench-cover.png)

*ACT-1 研究报告 Figure 1：275 个任务的得分 vs 官方价单任务成本（对数刻度）。2026-12-25 截图自 research.actively.ai/act-1。*

一个小而专的模型，在一个 30 个模型的排行榜上拿了第一——把 GPT、Claude、Gemini 全压了下去——单任务成本只有 **$0.033**。排第二的 GPT-6.3 Astra 在同一基准上大约 $0.96/任务。这就是 Actively 公告里"1/29"的出处，也是本周销售 AI 圈最值得看的一个数字。

## ACT-1 是什么

Actively AI 是一家卖销售 copilot 的公司，**2026 年 12 月 24 日**发布 ACT-1（研究文章页面标的日期是 12 月 22 日，新闻稿 24 日发出）。ACT-1 不是一个新基座，而是 **GLM-5.3-Flash 经过三轮后训练**，针对三类工作：写销售邮件、评审商机（deal review）、产出销售材料（discovery 准备、executive brief 等）。

Actively 把尺子和模型一起发了：**SalesBench**，与 Vals AI、Fireworks 合作，275 个任务，场景是合成的"deal room"（CRM 记录、邮件往来、通话转录、Slack 消息），由资深销售按 rubric 打分。

| 模型 | SalesBench 总分 | 邮件 | 商机评审 | 材料 | 官方价 / 任务 |
|---|---|---|---|---|---|
| ACT-1 | 58.04%（30 个中第 1） | 76.6% | 50.7% | 43.1% | 约 $0.033 |
| GPT-6.3 Astra | 第 2，落后 0.8 分 | 78.5% | 50.0% | 38.7% | 约 $0.96 |
| GPT-6.2 Sol | 第 4 | 77.0% | 45.3% | 35.3% | 约 $0.16 |
| Claude Opus 5.5 | 第 7 | 40.2% | 61.8% | 49.9% | 约 $2.10 |

要看每一列，而不是只看标题。ACT-1 总分、商机评审、材料三项第一，但**写邮件这项还有三个 OpenAI 模型比它强**；Claude Opus 5.5 在商机评审和材料上分数更高，写邮件差得多。排行榜是锯齿状的——这恰恰是这篇论文想说的事。

## 他们怎么训的

配方写得很透明，重点在数据而不是结构：数百名销售专家给模型输出打分，分数低的环节就变成训练环境（用 Applied Compute 的平台搭的）。

1. **先训邮件，用 GRPO。** batch 16、group 16、不加 KL 惩罚。邮件分从 22.7% 升到 75.1%。平均邮件长度同时从 289 词降到 130 词——更短的邮件得分更高，这是自己写 prompt 也能直接用的结论。
2. **再训商机和材料。** 商机评审 36.2% → 50.9%；从没专门训过的 executive brief 也从 31.3% 升到 38.9%。作者说这是他们最兴奋的发现：关于组织博弈的推理能力，能迁移到长相完全不同的输出上。
3. **最后用 on-policy self-distillation 修风格。** 光靠 GRPO 几乎推不动风格项——基座模型在这几条 rubric 上几乎次次失败，组内方差太小没有梯度信号。OPSD 修好了措辞，但把推理拉长了：训完商机后，写一封邮件的推理 token 几乎翻倍（5,895 → 11,700），所以他们在 OPSD 里加了对前一个 checkpoint 的 KL 惩罚，防止模型越飘越远。

按同一套 rubric 打分，他们声称 ACT-1 邮件的"AI 味"标记率比基座低 72%，只有 26% 的邮件带这类痕迹，而 Claude Opus 5.5 是 60%、Gemini 4 Neon 是 89%。

![Actively 官网的邮件前后对比：ACT-1 在 SalesBench 邮件项 76.6%，Claude Opus 5.5 为 40.2%](../../../assets/images/blog/act-1-salesbench-2.png)

*Actively 官网 actively.ai/model 自己的 before/after 示例（2026-12-25 截图）。上面的标注是厂商做的，不是第三方评审。*

## 该保留怀疑的部分

- **这是厂商自评的基准。** Actively 在卖这个模型，rubric 也是它发的；目前没有第三方复现。30 个模型的名单和打分方式公开，这点算加分。
- **"单任务成本"是估算的官方价推理成本，不是账单。** 它取决于 harness 里的 token 数、工具调用和缓存表现。同一张写邮件分布图上，GPT-6.2 Sol 是 $0.16、Claude Opus 5.5 是 $1.77，所以 $1–2 这个区间的数字是可信而不是离谱。
- **ACT-1 现在买不到。** 还在 design partner 阶段，"未来几周"才 GA，ACT-1.1 已经在训了。没有公开 API，也没有开源权重。
- **基座模型不是所有网关都有。** 2026-12-25 查 `api.poixe.com/v1/models` 共 188 个 ID，里面没有任何 GLM 系模型；要用 GLM-5.3-Flash 或 GLM-5.4 得走 Z.ai 或别的主机。
- **总分掩盖了方差。** 某一列排第一的模型，在另一列能排到第 24；SalesBench 的数据里，新一代模型在写邮件上甚至出现过倒退（Opus 4.6 → 4.8 → 5）。

## 如果你在按 token 付费，这意味着什么

如果一个中等规模的开源模型加上专家打分的 RL，能用 $0.03/任务拿第一，那批量、定义清晰的文本活里，账单的大头是"前沿溢价"，而不是任务本身。在按官方价 **0.8 折**、$5 起充的 Poixe AI 上，价格锚点长这样（2026-12-25 核对）：

| 模型 ID | 官方 输入 / 输出 | Poixe 输入 / 输出 |
|---|---|---|
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32 |
| `gpt-6.2-sol` | $2 / $10 | $1.60 / $8 |
| `claude-opus-5-5` | $4 / $20 | $3.20 / $16 |
| `deepseek-v4-flash` | $0.30 / $1.19 | $0.24 / $0.96 |

结论没有"前沿模型要作废了"那么夸张，更实用的是：**用专家 rubric 评好一个任务族，再按任务族选模型，比一个模型包打天下划算得多**。写邮件这一项，GPT-6 Luna 以约 $0.01/任务拿到 64.0%；再花两分钱，专用后训练能买回最后十几个点。如果你的产品在批量发 cold email，这笔账值得先算一遍再付前沿价。Poixe 的同一个 Key 同时支持 OpenAI 兼容（`https://api.poixe.com/v1`）、Anthropic（`https://api.poixe.com`，不带 `/v1`）和 Gemini 原生三种端点，换模型基本就是改个 ID。

## 参考来源

- Actively AI，Introducing ACT-1（研究报告、分数、训练三阶段、Figure 1）：https://research.actively.ai/act-1
- Actively AI，Introducing SalesBench（275 个任务、方法、单任务成本说明）：https://research.actively.ai/salesbench
- Actively AI，ACT-1 模型页：https://www.actively.ai/model
- Actively AI 新闻稿，2026-12-24：https://www.prnewswire.com/news-releases/actively-ai-releases-act-1-the-first-specialized-model-for-sales-and-customer-facing-work-that-outperforms-frontier-models-302974918.html
- Poixe AI `/v1/models`（188 个 ID）与 `price_v2` 价格档位，2026-12-25 查询：https://poixe.com/pricing · https://docs.poixe.com
