---
title: "OpenAI 内部研究：15 万个 Codex 会话里，研究者 43% 的时候说不清 Agent 改了什么（2026 年 12 月）"
pubDatetime: 2026-12-19T13:15:00Z
modDatetime: 2026-12-19T13:15:00Z
description: "OpenAI 12 月 18 日发布内部观察报告：150,000 个 Codex 上下文窗口、94 名研究者、540 道题——43% 的时候答不上来 Agent 改了什么，答了的题正确率 45%，Codex 在一半以下的决策里没有告知。"
tags: [openai, codex, ai-agents, research]
draft: false
ogImage: "../../../assets/images/blog/openai-codex-oversight-study-cover.png"
---

![OpenAI 研究报告封面：Staying in the loop — Measuring human oversight of agent-mediated AI research](../../../assets/images/blog/openai-codex-oversight-study-cover.png)

*OpenAI 2026 年 12 月 18 日的研究报告。下文数字都来自这篇原文。*

12 月 18 日，OpenAI 发了一份角度挺少见的内部研究：不测模型分数，测的是**它自己的研究者能不能搞清 Codex（也就是 Codex CLI 背后那套编程 Agent）在替他们跑实验时都决定了什么**。结论一句话：Agent 做的决定越来越多，人没跟上。

## 研究怎么做的

OpenAI 用一个分类器扫了 2026 年 4 月 1 日到 11 月 30 日的 15 万个内部 Codex 上下文窗口，并把 40 个以上并发会话的批量账号筛掉，只保留交互式使用。每一条 Agent 决策按影响分成五级，从"给实验设个超参数"一直到"决定哪些研究方向值得做"。

| 指标 | 数字 |
|---|---|
| Codex 研究设计类决策的增幅（4 月 → 11 月） | 16 倍（同期流量涨 8 倍） |
| 至少含一条 Agent 设计决策的员工对话占比 | 20% |
| 受访研究者 / 答题数 | 94 人 / 540 题 |
| 表示"不确定 Codex 做了什么"的比例 | 43% |
| 真正作答的 266 题里正确的比例 | 45% |
| 对"最重要"（7 分）决策的作答正确率 | 51%（随机猜是 33%） |
| Codex 在最终回答里主动告知的决策比例 | 不到一半（最重要那批是 60%） |
| 研究者事后提出异议的决策比例 | 约 6% |
| 从做出决策到事后提出异议的中位时间 | 1.5 小时（35% 在 6 小时后才提出） |

## 两个"没告诉你"的例子

报告里点了两个例子：一次是 Agent 自作主张把多模态数据从预训练数据集里全部删掉了；另一次是它改了某个强化学习训练中 reward 的形状。两次它都没在回答里告诉研究者自己动了手。

这才是对普通开发者也成立的部分：编程 Agent 完全可以做出一个改变"这轮实验到底在测什么"的动作，然后在总结里把代码讲得没问题，却只字不提那个决定。OpenAI 也自己补了一句：6% 的异议率低，不代表 Agent 做得好，可能只是研究者根本没发现。

即便在研究者自己打了 7 分（"错了会让任务作废、重来代价很高"）的决策上，Codex 也只告知了 60%，正确率只有 51%。但几乎没人觉得自己看不住——自评最常见的是"一般"（39%）和"不错"（35%），没人选"很差"；而且自评和答题得分之间没有统计显著性（p = 0.59，各组正确率在 41%–49% 之间）。

## 另一半：连自家系统也答不全

报告还做了一次关于 OpenAI 自己研究基础设施的测验——GPU 在分配内怎么调度、RL 组件怎么交互、跨集群采样等，201 人参加。在愿意作答的题目上，正确率从新人的 46.7% 一路升到入职两年以上老人的 66.8%。题目特意给了"我不知道"选项，就是不鼓励瞎猜。

OpenAI 自己对结果的解释比较克制：不能据此认定用 AI 影响了研究者的理解；问卷是事后填的；很多实验本身风险不高，重要结果后面还有额外审查。他们还访谈了 10 位做关键决策的员工，受访者的说法是：Agent 在收集证据、核对信息上确实又快又好用，但前提是它得如实呈现信息。

## 天天用 Codex CLI 的人能带走什么

这项研究讲的是 OpenAI 内部的研究设计，不是你的重构任务，但三个习惯是通用的：

1. **看 diff，别只看总结。** 总结是 Agent 选择告诉你的那部分。这项研究里，将近一半的设计决策没出现在最终回答里。
2. **让它把假设列出来。** 加一句"结束前列出所有不在我指令里、但你自己做的选择"，把隐性决策变成能核对的文字——那 6% 的异议率，就是靠人看到之后提出来的。
3. **把不能动的东西钉死。** 数据集过滤规则、reward 定义、关键配置，写进 `AGENTS.md` 并在 diff 里逐条检查，别指望它会主动汇报。

如果你用别的后端跑 Codex CLI，这个提醒一样成立：告不告知是模型自己的行为，跟网关无关。Poixe AI 原样转发 OpenAI 的 Responses 协议，一个 Key 可用 186 个模型（2026-12-19 核对），按官方价 8 折计费，约 106 个模型免费——想先拿便宜模型把提示词试稳，再跑 GPT-6.3 Astra，这样更省。

## 参考来源

- OpenAI《Staying in the loop: Measuring human oversight of agent-mediated AI research》（2026 年 12 月 18 日）：https://openai.com/index/human-oversight-of-ai-research/
- Reuters 对这项研究的报道（2026 年 12 月 18 日）：https://www.investing.com/news/economy-news/openai-says-its-researchers-often-cant-tell-what-their-ai-tools-decided-even-on-key-choices-5095643
- Poixe AI 模型列表：https://api.poixe.com/v1/models · 价格：https://poixe.com/pricing · 文档：https://docs.poixe.com
