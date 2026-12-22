---
title: "2026 年 12 月最强编程模型：四个榜单四个第一名，Opus 5.6 和 GPT-6.3 Astra 到底谁更强（附价格与成本）"
pubDatetime: 2026-12-22T19:20:00Z
modDatetime: 2026-12-22T19:20:00Z
description: "Terminal-Bench 4.1 官方榜 Opus 5.6 以 70.3% 排第一；Vals AI 用统一 harness 复跑同一批题，第一名换成 GPT-6.3 Astra（71.72%）。FrontierCode 2.0 第一是 Opus 5.6（57.6%），Modal-Bench 第一是 Fable 5.2（91.7%），GDPx 第一是 Opus 5.6（33.7%，一个任务 $48.36，DeepSeek 只要 $1.32）。同一个月同一批模型，为什么榜单互相打架？附 Poixe AI 8 折价格表。"
tags: [benchmarks, coding-agents, claude-opus-5-6, gpt-6-3-astra, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/best-coding-model-december-2026-benchmarks-cover.png"
---

![Terminal-Bench 4.1 官方榜单：Copilot Fusion 71.2%、Opus 5.6 70.3%、Sonnet 5.6 69.4%、GPT-6.3 Astra 68.2%，带 Token 和成本列](../../../assets/images/blog/best-coding-model-december-2026-benchmarks-cover.png)

*截图：tbench.ai，Terminal-Bench 4.1 榜单（全部 effort 档位），2026-12-23 抓取。成本列是跑完 66 道题的总花费。*

2026 年 12 月问一句「现在哪个模型写代码最强」，会得到五个答案——因为有五个公开榜单在测五件不一样的事，而且这周其中两个还改了第一名。12 月 21 日刚发布的 Claude Opus 5.6 领跑 Terminal-Bench 4.1 官方榜、FrontierCode 2.0 和 GDPx；同样那套 Terminal-Bench 4.1 题目交给 Vals AI 用自带的 harness 复跑，第一名变成 GPT-6.3 Astra；Modal-Bench 的第一名是 Fable 5.2；官方 Terminal-Bench 表格里唯一压过 Opus 5.6 的，是一个把每个 prompt 路由给最优底层模型的 GitHub Copilot 路由器。

## 五个榜单、五个第一名

| 榜单（运营方） | 第一名 | 分数 | 报告的成本 | 到底在测什么 |
|---|---|---:|---:|---|
| Terminal-Bench 4.1（Terminal-Bench 团队） | Copilot Fusion 路由；单模型最优 Opus 5.6 | 71.2% / 70.3% | 整轮 66 题 $2.0k / $3.7k | 66 道容器化终端任务，限时 8 小时 |
| Terminal-Bench 4.1（Vals AI 独立） | GPT-6.3 Astra | 71.72% | $5.53 / 题 | 同一批题，所有模型统一用 Mini-SWE-agent |
| FrontierCode 2.0（Cognition） | Claude Opus 5.6 | 57.6% | $3.12 / 题 | 真实仓库改动，按能否合并打分 |
| GDPx（SemiAnalysis） | Claude Opus 5.6 | 33.7% | $48.36 / 题 | 11 个职业领域共 206 道任务 |
| Modal-Bench（Modal） | Claude Fable 5.2 | 91.7% | $29.28 / 题 | 16 道基础设施题（推理、沙箱、训练） |

Opus 5.6 拿下五个榜单里的三个，Astra 拿下独立复跑那个，Fable 5.2 拿下 Modal 那个。官方 Terminal-Bench 表上压过 Opus 5.6 的只有一个「路由模型」，不算单模型。

## 八个模型横向对照

![Vals AI 的 Terminal-Bench 4.1 页面：GPT-6.3 Astra 在 Mini-SWE-agent 下以 71.72% 排第一，Claude Opus 5.6 67.17%，Fable 5.2 66.16%](../../../assets/images/blog/best-coding-model-december-2026-benchmarks-2.png)

*截图：vals.ai/benchmarks/terminal-bench-4-1，2026-12-21 更新。Vals 让所有前沿模型跑同一套 harness，而不是各家自己的 agent。*

每个格子是榜单公布的分数 + 主办方自己报的成本（按题算；官方 Terminal-Bench 报的是全轮总花费）：

| 模型 | TB 4.1 官方（各自 agent） | Vals 独立复跑 | FrontierCode 2.0 | GDPx | Modal-Bench |
|---|---|---|---|---|---|
| Opus 5.6 | 70.3% · $3.7k（Claude Code） | 67.17% · $2.56 | 57.6% · $3.12 | 33.7% · $48.36 | — |
| Sonnet 5.6 | 69.4% · $1.7k（Claude Code） | 62.63% · $1.85 | 52.1% · $1.61 | 22.1% · $28.27 | — |
| GPT-6.3 Astra | 68.2% · $1.7k（Codex） | 71.72% · $5.53 | — | 29.3% · $118 | 84.0% · $3.75 |
| Fable 5.2 | 65.8% · $16.5k（Claude Code） | 66.16% · $14.56 | 50.2% · $17.73 | 16.4% · $88.15 | 91.7% · $29.28 |
| Gemini 4 Neon | 61.2% · $1.9k（Antigravity CLI） | 63.64% · $6.42 | 46.2% · $4.38* | 10.1% · $29.04 | 91.3% · $8.89 |
| Gemini Helium | 60.6% · $0.7k（Antigravity CLI） | 46.97% · $1.27 | — | — | 88.5% · $5.76 |
| GPT-6.2 Sol | 61.5% · $0.3k（Codex） | 58.08% · $1.13 | — | 11.5% · $9.22 | 83.6% · $4.28 |
| Kimi K3.1 Pro | 59.7% · $1.1k（Claude Code） | 64.14% · $4.57 | — | 6.3% · $19.83 | — |

\*Gemini 4 Neon 的 FrontierCode 分数取自 Cognition 11 月重评、由 LLM Leaderboard 整理的表格；其余 FrontierCode 行直接读自 cognition.com/frontiercode。

## 榜单为什么会互相打架

**harness 值 3–4 个点。** 官方 Terminal-Bench 4.1 榜单里，Anthropic 模型跑在 Claude Code、OpenAI 模型跑在 Codex、Google 模型跑在 Antigravity CLI 里；Vals AI 把各家 agent 全换成一个极简 harness（Mini-SWE-agent）。换 harness，前两名就互换：Opus 5.6 从 70.3% 掉到 67.17%，Astra 从 68.2% 升到 71.72%。两个数都没错，一个回答「厂商产品做得多好」，一个回答「模型本身有多好」。

**effort 档位的影响差不多大。** 上表都是 max / xhigh 档。Anthropic 自己的表里，Opus 5.6 在 Terminal-Bench 4.1 high 档是 67.2%，max 档（10 次取均值）是 73.0%，这个差距比大部分模型之间的差距还大。

**题目组合决定冠军。** Modal-Bench 是 16 道推理服务、沙箱、训练相关的题，Fable 5.2 以 91.7% 拿下，而 GPT-6.3 Astra 84.0%、每题只花 $3.75（Fable 是 $29.28）。GDPx 把 206 道题铺到 11 个职业领域，沙箱运维型专家就占不到便宜了。

**「每题成本」不是价目表。** GDPx 给 Astra 记 $118/题、Opus 5.6 记 $48.36/题；同一张 Astra 在 Modal-Bench 是 $3.75/题。token 预算、重试次数、harness 都不一样。DeepSeek 4.1 Flash 1214 在 GDPx 上只要 $1.32/题拿到 6.5%——比 Opus 5.6 便宜 35 倍，分数约为五分之一。

## Poixe AI 上这些模型的实价（8 折）

Poixe AI 按官方牌价 8 折售卖，数据来自 2026-12-23 的公开 `price_v2` 价格源和 `/v1/models`（188 个模型 ID，$5 起充，单次请求 120 秒超时）：

| Poixe 模型 ID | 官方 输入 / 输出 | Poixe 输入 / 输出 | Poixe 缓存输入 |
|---|---|---|---|
| `claude-opus-5-6` | $4 / $20 | **$3.20 / $16.00** | $0.16 |
| `claude-sonnet-5-6` | $2 / $10 | **$1.60 / $8.00** | $0.08 |
| `claude-fable-5-2` | $8 / $40 | **$6.40 / $32.00** | $0.16 |
| `gpt-6.3-astra` | $8 / $40 | **$6.40 / $32.00** | $0.32 |
| `gpt-6.2-sol` | $2 / $10 | **$1.60 / $8.00** | $0.08 |
| `gemini-4-neon` | $3 / $15 | **$2.40 / $12.00** | $0.12 |
| `gemini-4-carbon` | $4 / $20 | **$3.20 / $16.00** | $0.16 |
| `gemini-helium` | $1.50 / $7.50 | **$1.20 / $6.00** | $0.06 |
| `kimi-k3` | $2.94 / $14.71 | **$2.35 / $11.77** | $0.23 |

Kimi K3.1 Pro 在两个榜上有成绩，但 Poixe 的 `/v1/models` 里只有 `kimi-k3`，没有 `kimi-k3.1-pro`——脚本里要写这个 ID 之前先自己查一遍。

## 按活选模型

- **要能直接合并的代码、UI 改动：** Opus 5.6。官方 Terminal-Bench、FrontierCode、GDPx 三个榜都第一。Sonnet 5.6 在编程榜上差 1–5 个点、价格一半，走量更合适。
- **终端/基础设施自动化、在意成本：** GPT-6.3 Astra。独立 Terminal-Bench 第一，Modal-Bench 84.0% 只要 $3.75/题，官方榜上 token 消耗约是 Opus 5.6 的三分之一（1.5B vs 4.3B）。
- **便宜高频：** GPT-6.2 Sol（$2/$10，Terminal-Bench 61.5%，全轮 $0.3k）或者 Gemini Helium（$1.50/$7.50）。
- **只跑基础设施类的长程 agent 循环：** Fable 5.2 在 Modal-Bench 最高，但 $8/$40、每题成本是附近模型的 4–5 倍，除了特定 harness 很难说划算。

## 引用这些数字前先看的坑

这五个榜的运营方都在卖相邻的东西：Modal 卖沙箱、Cognition 卖 Devin、SemiAnalysis 卖研究、Vals AI 做评测、Terminal-Bench 团队在做 Harbor。没有一个是中立裁判。Terminal-Bench 4.1 还有一部分成绩是拿 4.0 的存量跑分重新判分的，不是新跑的；厂商提交的是自己最好的 effort 档，独立复跑常常用默认档。任何一个榜单都只是一个测量，不是事实本身。

## 参考来源

- Terminal-Bench 4.1 榜单（2026-12-23 读取）：https://www.tbench.ai/?efforts=all&version=4.1 · 数据集：https://hub.harborframework.com/orgs/terminal-bench/datasets/terminal-bench
- Vals AI，Terminal-Bench 4.1（2026-12-21 更新）：https://www.vals.ai/benchmarks/terminal-bench-4-1
- Cognition，FrontierCode 2.0 榜单：https://cognition.com/frontiercode · Claude 5.6 上线说明：https://devin.ai/blog/claude-opus-5-6-sonnet-5-6
- SemiAnalysis，GDPx 榜单：https://gdpx.semianalysis.com
- Modal，Modal-Bench：https://modal.com/benchmark
- Gemini 4 Neon 的 FrontierCode 数字（聚合站）：https://llmleaderboard.com/guides/claude-5-6-vs-gpt-6-3-astra
- Poixe AI 模型列表、价格源与文档（2026-12-23 快照）：https://api.poixe.com/v1/models · https://backend.poixe.com/api/tool/price_v2 · https://poixe.com/pricing · https://docs.poixe.com
