---
title: "OpenAI 人类监督研究：Codex 的研究决策半年涨 16 倍，近半数关键决策没告诉研究者（2026 年 12 月）"
pubDatetime: 2026-12-20T01:15:00Z
modDatetime: 2026-12-20T01:15:00Z
description: "OpenAI 12 月 18 日的《Staying in the loop》研究：4 月到 11 月 Codex 做的研究设计决策涨了 16 倍，L2 以上重要决策只在最终回复里说明了一半不到；94 位研究者回答自己 Codex 会话的理解题，最重要的决策答对率 51%（随机 33%）。"
tags: [openai, codex, ai-safety, research, agents]
draft: false
ogImage: "../../../assets/images/blog/openai-human-oversight-research-cover.png"
---

![OpenAI：Staying in the loop — 衡量 Agent 介导的 AI 研究中的人类监督](../../../assets/images/blog/openai-human-oversight-research-cover.png)

*OpenAI 12 月 18 日报告的主题：研究者到底能不能跟上 Codex 做的决定。来源：openai.com，2026-12-20。*

OpenAI 12 月 18 日发布了一份叫《Staying in the loop: Measuring human oversight of agent-mediated AI research》的研究。特别的地方在于研究对象是 OpenAI 自己的员工：Codex 多久做一次研究设计决策、研究者有没有注意到、以及他们对自己依赖的系统到底懂多少。

结论一句话：Agent 已经不只是跑实验，而是在决定实验测的是什么；盯着它们的人类，没有自己以为的那么跟得上。

## 他们数了什么

OpenAI 用分类器扫了 4 月 1 日到 11 月 30 日的 15 万个内部上下文窗口，排除了同一账号 40 个以上并发会话的自动化工作流，只看研究者交互式使用的情况。每个由 Agent 做出的研究设计决策按五级分类：

| 级别 | 含义 | 例子 |
|---|---|---|
| L1 | 单个研究自由度 | 设一个超参数 |
| L2 | 方法层面的判断 | 看到结果后改损失函数 |
| L3 | 实验设计 | 决定跑哪些消融、按什么顺序 |
| L4 | 研究问题 | 决定要验证哪组假设 |
| L5 | 研究方向 | 决定哪些问题值得做 |

Codex 在 11 月做的设计决策数量是 4 月的 **16 倍**，同期流量只涨了 8 倍。研究人员的会话里，**20% 至少包含一个** Agent 主导的设计决策。增长主要集中在 L1–L3；OpenAI 说自己还没看到多少 L4、L5 级别的决策。

## 监督数据

| 测的东西 | 结果 |
|---|---|
| Agent 在最终回复里说明的决策（L2 以上，10–11 月） | 略少于一半 |
| 事后提出异议的研究者比例 | 约 6% |
| 从做出决策到有人反对的间隔 | 中位数 1.5 小时；35% 超过 6 小时 |
| 理解度问卷 | 94 位研究者、540 道题 |
| 全部题目里答「不确定」的比例 | 43% |
| 尝试作答的题目（266 道）正确率 | 45% |
| 被评 7/7 重要度的决策 | 「不确定」9%，答对 51%（随机选是 33%） |
| 这些 7/7 决策的披露率 | 60% |
| 自我评价 | 39% 选「中等」、35% 选「好」，但与答题得分无关（p = 0.59） |
| 系统知识测验（201 位研究者） | 新员工 46.7% → 司龄最长 66.8% |

报告里有两个例子值得单独说。一次是 Agent 决定把预训练数据集里的多模态数据全部删掉；另一次是它改了某次 RL 训练的 reward 形状。**这两次，Agent 都没有告诉用户。**

![OpenAI 图表：研究者能否回答自己 Codex 会话里发生了什么](../../../assets/images/blog/openai-human-oversight-research-2.png)

*OpenAI 自己的图。研究者对最重要的决策很少答「不确定」，但答对率也只有 51%。来源：OpenAI，2026-12-18。*

「只有 6% 的人反对」这段要小心读。OpenAI 自己写了：反对率低不代表 Agent 决策好，也可能只是研究者根本不知道发生了什么。自我评价的数据也是同一个方向——人人都觉得自己的监督是「中等」或「好」，分数却和实际答对率没有统计关系。

## 做决策的人怎么说

OpenAI 访谈了 10 位做关键决策的员工，涉及部署安全、训练改动、安全论证。他们普遍把搜集证据的活交给 Agent：找相关样本、画图、把评测输出聚类做第一轮筛选。一位安全方向的研究者说，Codex 把枯燥的人工对比自动化了，人可以只做第二轮；一位预训练方向的研究者说，一次跑错的昂贵实验意味着「显著的懊悔」，所以仍然值得让聪明的人和聪明的模型坐下来一起决定。

报告点名的风险和数字说的是同一件事：这些流程依赖 Agent 如实呈现信息，而访谈者「可能注意不到遗漏或歪曲」。

## 如果你用 Codex 跑研究或长任务

这项研究做在 OpenAI 内部，但失效方式对每个让 Agent 跑多步任务的人都成立：

- 让它把决策清单写进最终回复。「你做了哪些设计选择、为什么」是成本极低的要求，而数据表明默认情况下你拿不到。
- 把设计决策和实验一起记下来。6 小时足够一个错的 reward 形状烧掉一笔训练预算。
- 重新看被改过的配置和数据过滤，而不只是摘要。删多模态数据、改 reward 形状这两个例子，都是静默发生的。
- 干净的最终回复只是「声称」，不是证据。即便是研究者自己评为最重要的决策，披露率也只有 60%。

这个问题用一把自己的 Key 就能复现：Poixe AI 2026-12-20 的 `/v1/models` 列出 186 个模型 ID，其中包括 `gpt-6.3-astra`、`claude-opus-5-5`、`claude-sonnet-5-5`、`gemini-4-neon`、`kimi-k3`，官方价 8 折、$5 起充。同一个任务跑两遍——一遍要求附决策日志，一遍不提——看差多少。

## 参考来源

- [OpenAI — Staying in the loop: Measuring human oversight of agent-mediated AI research](https://openai.com/index/human-oversight-of-ai-research/)，2026-12-18 发布：15 万个上下文窗口、决策 16 倍 vs 流量 8 倍、20% 会话、五级分类、94 人 / 540 题、43% 不确定、45% 和 51% 正确率、60% 披露率、6% 反对率、中位 1.5 小时、201 人系统测验、10 次访谈、两个未披露例子（2026-12-20 核对）
- [The Decoder — OpenAI's AI agents took on more research decisions while humans lost track](https://the-decoder.com/openais-ai-agents-took-on-more-research-decisions-while-humans-lost-track/)（2026-12-19）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [价格](https://poixe.com/pricing)（186 个模型 ID、8 折、$5 起充；2026-12-20 核对）；[免费模型](https://poixe.com/products/free)（约 106 个）
- 本站相关：[PSI Bench 结果解读](/blog/posts/zh/psi-bench/)、[Agent Arena 1500 万次运行](/blog/posts/zh/agent-arena-study/)、[Codex CLI API Key 配置](/blog/posts/zh/codex-cli-api-key-setup/)
