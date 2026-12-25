---
title: "Mistral Vibe 换 harness：Mistral 5 Nano 从 31.3 涨到 41.7，Flash 43.1 到 47.5，但 Nano 每任务贵了 20%"
pubDatetime: 2026-12-25T06:40:00Z
modDatetime: 2026-12-25T06:40:00Z
description: "2026-12-24，Mistral 5 发布一周后，官方说给 Vibe 编程 Agent 换了更好的 harness，权重没动。在 Artificial Analysis 的 Coding Agent Index v2.1 上，Mistral 5 Nano 从 31.3 到 41.7，Flash 从 43.1 到 47.5。代价是 Nano 多烧 32% token、每任务贵 20%；而且对比的基线跑在 10 月的老版本上。"
tags: [mistral, mistral-vibe, coding-agent, benchmarks]
draft: false
ogImage: "../../../assets/images/blog/mistral-vibe-harness-cover.jpg"
---

![Mistral AI 2026-12-24 在 X 上发布的 Artificial Analysis Coding Agent Index 图表](../../../assets/images/blog/mistral-vibe-harness-cover.jpg)

*Mistral 12 月 24 日帖子附图，Artificial Analysis Coding Agent Index v2.1：Mistral Vibe + Mistral 5 Flash 43 → 47，Mistral 5 Nano 31 → 42。*

Mistral 5 发布一周后，Mistral 在 12 月 24 日说给 Vibe 换了一个「更好的 harness」——也就是包在模型外面的那层软件：喂什么上下文、怎么跑工具、什么时候停。模型权重没动。在 Artificial Analysis 的 Coding Agent Index v2.1 上（最高推理档），**Mistral 5 Nano 从 31.3 涨到 41.7**，**Mistral 5 Flash 从 43.1 涨到 47.5**。

分数是标题。更有意思的是每任务的账单，以及对比基线跑在哪一天。

## 独立评测里的前后对比

Artificial Analysis 之前就测过这两个模型跑 Vibe 的成绩。把 12 月 23 日的存档榜单和 12 月 25 日的实时页对一遍，能拿到完整的每任务数据：

| Mistral Vibe，Max 档 | 5 Nano（旧） | 5 Nano（新） | 5 Flash（旧） | 5 Flash（新） |
|---|---|---|---|---|
| Coding Agent Index v2.1 | 31.3 | 41.7 | 43.1 | 47.5 |
| 每任务 API 成本 | $0.35 | $0.42 | $0.67 | $0.63 |
| 单任务耗时 | 33.8 分钟 | 26.5 分钟 | 30.3 分钟 | 24.5 分钟 |
| 步数 | 119 | 132 | 111 | 105 |
| 总 token | 17.6M | 23.2M | 17.4M | 17.2M |
| 输出 token | 187.4k | 110.7k | 130.1k | 90.0k |

也就是说 Nano 这十点多的涨幅不是白来的：token 多烧 32%，每任务贵 20%；换来的是快 21%、输出 token 少 41%。Flash 反过来——分数更高，每任务便宜约 5%，时间少六分钟。

这个指数是三个基准的等权平均：FrontierCode-AA 2.0（132 题，Cognition 出题、Artificial Analysis 实现）、Terminal-Bench 4.1（66 题，Laude Institute）、SWE-Atlas-QnA-AA（124 题，Scale AI 出题、Artificial Analysis 调整评分）。每题三次尝试，共 322 题。

| 分项 | 5 Nano（旧 → 新） | 5 Flash（旧 → 新） |
|---|---|---|
| Terminal-Bench 4.1 | 26.3 → 40.4 | 47.0 → 53.0 |
| SWE-Atlas-QnA-AA | 48.4 → 61.6 | 57.5 → 62.9 |
| FrontierCode-AA 2.0 | 19.2 → 23.0 | 24.7 → 26.4 |

Nano 的涨幅几乎全在终端操作和代码问答（分别 +14.1 和 +13.2）；真正按「维护者愿不愿意合这个 patch」打分的 FrontierCode 只涨 3.8 分。

## 47.5 和 41.7 排在哪

两个模型都还在中游。同一张指数、同样「best effort」档，12 月 25 日实时榜单：

| Agent（best effort 档） | Index v2.1 | 每任务成本 |
|---|---|---|
| Antigravity CLI – Gemini 4 Neon (Xhigh) | 58.8 | $6.86 |
| Claude Code – Claude Sonnet 5.6 (Max) | 57.3 | $3.93 |
| Codex – GPT-6.3 Astra (Max) | 55.3 | $6.20 |
| GitHub Copilot – MAI Code 2.1 (Max) | 53.5 | $0.52 |
| **Mistral Vibe – Mistral 5 Flash (Max)** | **47.5** | **$0.63** |
| **Mistral Vibe – Mistral 5 Nano (Max)** | **41.7** | **$0.42** |

Mistral 给 Mistral 5 的卖点是效率，这次更新在这条线上是有用的：Nano 41.7 分、$0.42，离 Flash 之前的 43.1 只差 1.4 分，每任务便宜 37%。但附近最便宜的点不是 Mistral 的——GitHub Copilot 的 MAI Code 2.1 (Max) 在同一张表上是 53.5 分、$0.52。这里的分数和成本都是 Artificial Analysis 按 token 单价估的 API 成本，不是订阅价。

## 到底改了什么，其实说不清——包括基线

Artificial Analysis 给每次跑都打了 harness 版本标签。「之前」是 `2.26.0-ml5-5-0-nano-max-r13` 和 `2.26.0-ml5-5-0-flash-max-r13`，「之后」是 `3.2.7-w5rc1-nano-max` 和 `3.2.7-w5rc1-flash-max`。公开的 Vibe 版本 v2.26.0 和 v3.2.7 分别发布于 **10 月 6 日** 和 **12 月 18 日**——所以这个对比跨了约十一周的 harness 开发，不是只比 12 月 24 日这一次改动。如果你已经在跑 3.2.x，实际提升会更小。

引用这些数字之前还有两点要知道：

- **Mistral 没说改了什么。** 帖子只有前后分数和一张图，没讲 harness 里动了哪里；changelog 里也没有哪条发布说明能和这张新成绩对上。公开版本 v3.2.8（12 月 22 日）和 v3.2.9（12 月 23 日）是修 bug 加功能，不是 harness 重构公告。
- **只重跑了 Nano 和 Flash。** Mistral Vibe 跑 Mistral Large 4 (High) 在两次快照里都是 40.6，版本标签仍是 `3.0.0-v14`。

## 要不要升？

Vibe 是 Apache 2.0 开源项目，仓库在 [github.com/mistralai/mistral-vibe](https://github.com/mistralai/mistral-vibe)：截至 2026-12-25 有 5,754 star、114 个 release、最新 v3.2.9。`vibe update` 就能原地升级，而这些分数测的正是 harness，所以没什么理由停在旧版本上。但 Nano 涨 10.4 分请当成「很可能」而不是「保证」：跑分用的是内部快照标签，Artificial Analysis 也没有公布误差范围。

想让这个 harness 跑 Mistral 不卖的模型也可以——Vibe 的 `config.toml` 里能接任何 OpenAI 兼容服务商，具体写法见同批的[《Mistral Vibe 接 Poixe：config.toml 配一个 OpenAI 兼容 provider》](/blog/posts/zh/mistral-vibe-poixe-api/)。注意 Poixe 目前货架上没有 Mistral 5 Nano / Flash（2026-12-25 查 `api.poixe.com/v1/models` 共 188 个模型，无 mistral 条目），要用 Mistral 自家模型还是得走 Mistral API 或其他转售方。

## 参考来源

- [Mistral AI 的 X 帖子，2026-12-24](https://x.com/MistralAI/status/2136113685974421903)：「Nano: 31 → 42. Flash: 43 → 47. Scores on the Artificial Analysis Coding Agent Index」
- [Artificial Analysis — Coding Agent Benchmarks](https://artificialanalysis.ai/agents/coding-agents)：2026-12-25 实时榜单（index、成本、token、步数、版本标签）
- [Artificial Analysis — Coding Agent Benchmarks，2026-12-23 存档](https://web.archive.org/web/20261223010211/https://artificialanalysis.ai/agents/coding-agents)：更新前的数字与版本标签
- [Artificial Analysis — coding agents 方法论](https://artificialanalysis.ai/methodology/coding-agents-benchmarking)：322 题、每题三次、三项等权
- [github.com/mistralai/mistral-vibe](https://github.com/mistralai/mistral-vibe)：Apache-2.0，v3.2.7 / v3.2.8 / v3.2.9 与 CHANGELOG（2026-12-25 读取）
- Poixe AI：[模型列表](https://api.poixe.com/v1/models) · [价格](https://poixe.com/pricing)
- 本站相关：[Mistral 5 Nano / Flash 开源预览版发布](/blog/posts/zh/mistral-5-nano-flash-preview/)
