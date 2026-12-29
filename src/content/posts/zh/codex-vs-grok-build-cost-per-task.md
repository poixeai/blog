---
title: "Codex vs Grok Build 单任务成本：同一个 GPT-6 Luna、同一个 token 单价，$0.19 和 $0.28"
pubDatetime: 2026-12-29T02:20:00Z
modDatetime: 2026-12-29T02:20:00Z
description: "Artificial Analysis 把同一个 GPT-6 Luna（Max）跑进 15 个编程 Agent 框架，同样 322 个任务、同样 token 单价：Codex 每题 $0.19，Grok Build 每题 $0.28，差 47%，差距来自轮数和工具调用次数。附原始数字、Tokedex 是什么，以及同样任务在 Poixe 上的价钱。"
tags: [codex, grok-build, api-pricing, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/codex-vs-grok-build-cost-per-task-cover.jpg"
---

![Artificial Analysis 图表：同一模型 GPT-6 Luna（Max）在 15 个编程 Agent 框架下的得分与单任务成本](../../../assets/images/blog/codex-vs-grok-build-cost-per-task-cover.jpg)

*Artificial Analysis 官方图表：同一个模型 GPT-6 Luna（Max）在 15 个编程 Agent 框架里的 Coding Agent Index 得分与单任务成本，虚线是帕累托前沿。图：Artificial Analysis，2026-12-28 发布。*

如果你按 token 单价挑编程 Agent，那所有框架都一样贵——价格是模型的，不是外面那层工具的。**2026 年 12 月 28 日**，Artificial Analysis 在发布自家开源网关 Tokedex 的时候，顺手把这笔账的另一半算了出来。

同一个模型、同一批 322 个软件工程任务、同一个 token 单价：**GPT-6 Luna（Max）在 Codex 里拿 26 分、Grok Build 里拿 25 分；单任务成本 Codex $0.19，Grok Build $0.28。**

## AA 公布的数字

| 指标（GPT-6 Luna，max 档） | Codex | Grok Build | 倍数 |
| --- | --- | --- | --- |
| Coding Agent Index 得分 | 26 | 25 | 基本持平 |
| 单任务成本 | $0.19 | $0.28 | 1.47 倍 |
| 每题轮数 | 89 | 195 | 2.19 倍 |
| 每题工具调用 | 88 | 207 | 2.35 倍 |
| 每题 token | 10.1M | 13.6M | 1.35 倍 |
| 缓存命中率 | 96% | 96% | 相同 |

Artificial Analysis 自己把差距写作 **1.4 倍**，原因归在用量上：Grok Build 轮数是 Codex 的 2.2 倍，输入 token 多 1.3 倍、输出 token 多 1.6 倍；两边缓存命中率都是 96%，缓存解释不了这个差。拿它给的两个美元数相除是 1.47 倍，1.4 是它四舍五入后的说法。

## 为什么 96% 命中缓存仍然更贵

Agent 每一轮都要把上下文重新发一遍：系统提示、工具定义、读过的文件、上一轮输出。一个要跑 195 轮的任务，读写这套工作集的次数差不多是 89 轮任务的两倍。就算 96% 的输入命中缓存，缓存也不是免费的——GPT-6 Luna 的缓存输入 $0.01/百万 token，新输入 $0.10/百万 token，每轮输出按 $0.50/百万 token 计。

所以框架不改 token 单价，它改的是**一个任务要吃掉多少 token**。AA 那张图里 15 个框架的纵向得分只差几个点，横向（成本，对数轴）从约 $0.10 拉开到约 $1。

![Tokedex 首页：Artificial Analysis 做的开源 token 路由网关](../../../assets/images/blog/codex-vs-grok-build-cost-per-task-2.png)

*Tokedex 文档首页，2026-12-29 截取。网关用 `npx @tokedex/cli gateway run` 起，兼容 OpenAI 和 Anthropic 客户端。图：Artificial Analysis。*

## Tokedex 是什么

Tokedex 是 Artificial Analysis 自己做的**开源 LLM 网关和路由器**：MIT 许可、TypeScript，可以当容器自托管，也可以 `npx @tokedex/cli gateway run` 直接跑，SDK 包了 OpenAI 和 Anthropic 两套客户端。GitHub（`ArtificialAnalysis/Tokedex`）在 2026-12-29 查询时是 **350 stars、17 forks、3 个 open issue**，文档版本 v0.1.13。

上面那份对比靠的是它的可观测性和**硬预算**：每次会话记录模型、供应商、请求数、工具调用数、token、延迟和成本；预算按美元设，花完就拒绝新请求。仓库描述里写明的接入对象包括 Claude Code、Codex 和自定义 Agent，另外还有按 AA 榜单路由和 failover。

## 100 个任务多少钱，在 Poixe 上又是多少

按 AA 公布的单任务数字，100 个 GPT-6 Luna（max）任务在 Codex 上是 **$19**，Grok Build 上是 **$28**。Poixe AI 把同一个模型按平台 8.0 折计费：`gpt-6-luna` 标价 $0.10 输入 / $0.01 缓存输入 / $0.50 输出每百万 token，Poixe 上实付 **$0.08 / $0.008 / $0.40**。如果你的用量和 AA 的接近，折算过去大约是**每题 $0.15 和 $0.22**，100 题 $15 对 $22。

这个换算有两个前提要说清。第一，8.0 折是对请求里每个 token 都打，所以可以直接按比例缩 AA 的美元数——但你的框架、模型档位、任务结构都不是 AA 那 322 个任务。第二，托管网关给你的是一个 key、一张 188 个模型的账单，它不会告诉你某次 Claude Code 会话烧了多少轮；那正是 Tokedex 要解决的事，前提是你把 Agent 指过去（或者自己从响应里记 `usage`）。

## 这份榜单没告诉你的事

- **只有一个模型、max 档、框架默认设置。** GPT-6 Luna 是便宜档；换成中档模型，两列美元数都会往上走。
- **322 个任务是三个 benchmark 拼的：** FrontierCode-AA 2.0 132 题、Terminal-Bench 4.1 66 题、SWE-Atlas-QnA-AA 124 题，在 Coding Agent Index v2.1 里等权。
- **差 1 分就是 1 分。** 26 对 25 不构成按质量挑框架的理由，成本却差了 47%。
- **标价不等于你的账单。** 如果你用的是包月订阅，上面这套按 token 的算法和你本月实际付的钱不是一回事。

## 结论

同一个模型，Codex 跑完 AA 那 322 个任务比 Grok Build 便宜 47%，两边缓存命中都是 96%。在为了省钱换模型之前，先量一量单任务轮数——你手上那个框架可能本身就是更便宜的那次切换。

## 参考来源

- [Artificial Analysis 在 X 发布的 Tokedex 与 GPT-6 Luna 框架对比](https://x.com/ArtificialAnlys/status/2137444847242117145)（2026-12-28；2026-12-29 抓取时 270 赞、46,213 浏览）
- [Tokedex 文档与首页](https://tokedex.artificialanalysis.ai/)（v0.1.13，2026-12-29 读取）
- [ArtificialAnalysis/Tokedex GitHub 仓库](https://github.com/ArtificialAnalysis/Tokedex)（MIT，2026-12-29 查询 350 stars / 17 forks / 3 open issues）
- [Artificial Analysis Coding Agent Benchmarks（index v2.1、322 题、方法说明）](https://artificialanalysis.ai/agents/coding-agents)（2026-12-29 读取）
- Poixe AI 价格数据：`https://backend.poixe.com/api/tool/price_v2` 与 `https://api.poixe.com/v1/models`（188 个模型，2026-12-29 查询）
- [Poixe AI 价格页](https://poixe.com/pricing)
