---
title: "GDPx 榜单出炉：Opus 5.6 33.7% 登顶，GPT-6.3 Astra 一次任务 $118，DeepSeek 只要 $1.32（2026 年 12 月）"
pubDatetime: 2026-12-22T18:10:00Z
modDatetime: 2026-12-22T18:10:00Z
description: "SemiAnalysis 的 GDPx v1.0 榜单：11 个领域、206 个任务，Claude Opus 5.6 以 33.7% 排第一，DeepSeek V4.1 Flash 1214 以 6.5% 成为最强开源权重模型。分数差 27 个点，单任务成本差了 89 倍：Opus $48.36、GPT-6.3 Astra $118、DeepSeek $1.32。附每个点多少钱、以及这些模型在 Poixe AI 上 8 折后的价格。"
tags: [gdpx, benchmarks, agentic, claude, deepseek, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/gdpx-leaderboard-cost-per-task-2026-cover.png"
---

![GDPx v1.0 榜单：Claude Opus 5.6 33.7%、单任务 $48.36，GPT 6.3 Astra 29.3%、$118，DeepSeek 4.1 Flash 1214 6.5%、$1.32](../../../assets/images/blog/gdpx-leaderboard-cost-per-task-2026-cover.png)

*截图：gdpx.semianalysis.com 榜单页，2026-12-22（UTC）抓取。成本列是按官方 API 牌价算的单任务平均花费。*

SemiAnalysis 的 **GDPx v1.0** 和常见的刷榜不太一样。206 个任务来自 14 家专业数据合作方、覆盖 11 个领域（软件工程、芯片设计、量化交易、材料科学、AI 对齐等），每个模型每道题跑三次取平均，各领域等权。

榜单页（2026-12-23 读取）在分数旁边放了一列成本，这一列才是重点：第一名 33.7 分、单任务 **$48.36**；第三名 29.3 分、**$118**；最强的开源权重模型 6.5 分、**$1.32**。

## 榜单

| # | 模型 | GDPx 分数 | 单任务成本 | 单任务输出 Token |
|---|---|---|---|---|
| 1 | Claude Opus 5.6 | **33.7%** | $48.36 | 657K |
| 2 | GPT-Ada | 33.6% | 无公开价 | — |
| 3 | GPT 6.3 Astra | 29.3% | **$118** | 542K |
| 4 | Claude Sonnet 5.6 | 22.1% | $28.27 | 676K |
| 5 | Claude Fable 5.2 | 16.4% | $88.15 | 1.23M |
| 6 | Claude Opus 5.5 | 11.9% | $51.87 | 549K |
| 7 | GPT 6.2 Sol | 11.5% | $9.22 | 201K |
| 8 | Gemini 4 Neon | 10.1% | $29.04 | 644K |
| 10 | Claude Sonnet 5.5 | 8.2% | $45.27 | 967K |
| 11 | Qwen 4 Max | 7.4% | $11.72 | 342K |
| 12 | DeepSeek 4.1 Flash 1214 | 6.5% | **$1.32** | 505K |
| 13 | Kimi K3.1 Pro | 6.3% | $19.83 | 139K |
| 14 | DeepSeek 4.1 Flash 1017 | 5.4% | $0.94 | 246K |
| 15 | GPT-6 Luna | 5.1% | $0.92 | 438K |

第 9 名 Meta 的 Muse Wonder Full 同样没有公开 API 价，被榜单排除在成本图之外。第 2 名 GPT-Ada 是 OpenAI Voyager 里邀请制的模型，根本买不到。

![GDPx 官方社交卡：榜单名与标语「Measuring frontier model capabilities across the most valuable domains」](../../../assets/images/blog/gdpx-leaderboard-cost-per-task-2026-2.png)

*GDPx 官方 OG 图（gdpx.semianalysis.com）。*

## 一个点要多少钱

用分数除以成本，顺序完全反过来：

| 模型 | 每 1 美元买到的分 | 每个点多少钱 |
|---|---|---|
| GPT-6 Luna | 5.54 | $0.18 |
| DeepSeek 4.1 Flash 1214 | 4.92 | $0.20 |
| GPT 6.2 Sol | 1.25 | $0.80 |
| Claude Sonnet 5.6 | 0.78 | $1.28 |
| Claude Opus 5.6 | 0.70 | $1.44 |
| Gemini 4 Neon | 0.35 | $2.88 |
| Kimi K3.1 Pro | 0.32 | $3.15 |
| GPT 6.3 Astra | 0.25 | $4.03 |
| Claude Fable 5.2 | 0.19 | $5.38 |

GPT-6.3 Astra 单任务价格是 Sonnet 5.6 的 4.2 倍，只多 7.2 个点，摊到每个点是 $4.03 对 $1.28。Opus 5.6 是少数「贵得值」的：全场最高分，成本却不到 Astra 的三分之一。Fable 5.2 是这一页最亏的一行——16.4 分要 $88.15。

## 开源权重：分数打平，价格差 15 倍

DeepSeek 4.1 Flash 1214（6.5%）和 Kimi K3.1 Pro（6.3%）只差 0.2 个点，SemiAnalysis 帖子里给的价格差是约 15 倍（$1.32 对 $19.83）。DeepSeek 上一版 1017 还在帕累托前沿上（$0.94），GPT-6 Luna 更便宜（$0.92，5.1 分）。在这个榜上，开源权重已经不是质量故事，是价格故事。

## 看榜要注意的四件事

- **脚手架不一样。** GDPx 有原生 harness 就用原生的，没有就默认 OpenCode。DeepSeek 1214 用的是 Claude Code 的 harness、Kimi 用的是 Kimi Code，都是 max 推理档——分数里有一部分是脚手架贡献的。
- **页面不给误差条。** 第 12 和第 13 名差 0.2 个点，没有说明是否显著，SemiAnalysis 也没声称显著。
- **成本只算 Token。** Astra 的 $118 是 542K 输出加上输入的牌价，不含你实际运行它时的订阅或工具费用。
- **领域等权。** 软件工程满分、法律零分，和反过来算出来的平均分一样。只关心某个领域就直接看领域视图，别用平均分。

## 这些模型在 Poixe 上什么价

上面有报价的模型里，Poixe AI 有 6 个，按官方牌价 8 折（每百万 Token 输入 / 输出，2026-12-23 数据）：

| Poixe 上的模型 ID | 官方牌价 | 8 折后 | GDPx 分数 |
|---|---|---|---|
| `claude-opus-5-6` | $4 / $20 | $3.20 / $16.00 | 33.7% |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 | 29.3% |
| `claude-sonnet-5-6` | $2 / $10 | $1.60 / $8.00 | 22.1% |
| `gpt-6.2-sol` | $2 / $10 | $1.60 / $8.00 | 11.5% |
| `gemini-4-neon` | $3 / $15 | $2.40 / $12.00 | 10.1% |
| `deepseek-flash` | $0.30 / $1.19 | $0.24 / $0.96 | 6.5% |

Kimi K3.1 Pro 和 Qwen 4 Max 在 12 月 23 日的 `/v1/models` 里还没有。Poixe 的 OpenAI 兼容入口是 `https://api.poixe.com/v1`，Anthropic Messages 入口是 `https://api.poixe.com`（不带 `/v1`），$5 起充，单次请求 120 秒超时——一道 50 万输出 Token 的 GDPx 题不可能一次调用跑完，反正都得套 Agent 循环。

## 参考来源

- GDPx v1.0 榜单页（分数、单任务成本、输出 Token，2026-12-23 读取）：https://gdpx.semianalysis.com/
- SemiAnalysis GDPx 方法说明：https://newsletter.semianalysis.com/p/gdpx-measuring-frontier-model-capabilities
- SemiAnalysis 在 X 上的帖子（2026-12-19）：DeepSeek 1214 得 6.5%、$1.32 一题，Kimi K3.1 Pro 6.3%、$19.83（FourWeekMBA 同日转述）
- Poixe AI 价格与模型列表快照（2026-12-23）：https://poixe.com/pricing · https://docs.poixe.com · https://api.poixe.com/v1/models
