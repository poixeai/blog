---
title: "Fireworks Flex 和 Spot 怎么用：后台 Agent 最便宜的 LLM API，便宜 50%–75%，DeepSeek V4.1 Flash 1214 缓存输入免费（2026）"
pubDatetime: 2026-12-25T11:07:00Z
modDatetime: 2026-12-25T11:07:00Z
description: "Fireworks 在 2026 年 12 月 22 日把 Flex 和 Spot 两个新推理档位正式开放：多数模型比 Standard 便宜 50%，叠加成 Flex Spot 最多便宜 75%，DeepSeek V4.1 Flash 1214 在 Flex 下缓存输入直接 0 元。这里给真实单价、一轮 Agent 的算账，以及 Spot 的 Tier 3 门槛和什么时候还是单 Key 更省事。"
tags: [fireworks, llm-api-pricing, deepseek, coding-agents, cost]
draft: false
ogImage: "../../../assets/images/blog/fireworks-flex-spot-cover.png"
---

![Fireworks Flex 与 Spot 发布图：最高便宜 75%，DeepSeek V4.1 Flash 1214 Flex 缓存输入免费](../../../assets/images/blog/fireworks-flex-spot-cover.png)

*Fireworks 的 Flex / Spot 发布图（2026 年 12 月 22 日）。*

跑通宵的 Agent——补测试、重构、调研循环、批量评测——账单大头不是模型有多聪明，而是它每一轮都在重读同一段上下文。Fireworks 在 2026 年 12 月 22 日把两个新档位正式开放：**Flex** 和 **Spot**，多数模型都比 Standard 便宜 50%，两个叠起来的 **Flex Spot** 是 Standard 的 25%，而 **DeepSeek V4.1 Flash 1214 在 Flex 下缓存输入直接免费**。

下面把价目表、一轮 Agent 的真实算账、以及宣传图上没写的坑一次说清楚。

## Flex 和 Spot 到底是什么

| 档位 | 比 Standard 便宜 | 代价 | 适合 | 怎么调 |
|---|---|---|---|---|
| Standard | 0% | — | 有人等着看结果的交互场景 | 普通模型 ID |
| Flex | 50%（多数模型） | 生成慢一些（1214 约 100 tok/s），已开始的请求不会被抢占 | 长时间跑的后台 Agent | Flex 模型 ID |
| Spot | 50% | 可用性：吃空闲算力，尽力而为，新会话可能排队或 429/503 | 评测、合成数据、回补任务 | `service_tier: "spot"` 或 Spot 模型 ID |
| Flex Spot | 75% | 两者都要接受 | 可重试的离线任务 | Flex Spot 模型 ID |

四档走同一个 Fireworks Serverless API，切换只是改模型 ID 或 `service_tier`，不用重写集成。

## 每百万 Token 的真实单价

主推的 DeepSeek V4.1 Flash 1214，也是唯一一个缓存输入降到 0 的模型：

| DeepSeek V4.1 Flash 1214（美元 / 百万 Token） | 未缓存输入 | 缓存输入 | 输出 |
|---|---|---|---|
| Standard | $0.15 | $0.003 | $0.60 |
| Flex | $0.075 | **$0** | $0.60 |
| Spot | $0.075 | $0.0015 | $0.30 |
| Flex Spot | $0.0375 | **$0** | $0.30 |

模型 ID：`accounts/fireworks/routers/deepseek-v4p1-flash-1214-flex`、`accounts/fireworks/routers/deepseek-v4p1-flash-1214-flex-spot`。

其他模型可以看规律：

| 模型 | Standard（入 / 缓存 / 出） | Flex（入 / 缓存 / 出） |
|---|---|---|
| GLM 5.3 | $1.40 / $0.26 / $4.40 | $0.70 / $0.13 / $2.20 |
| GLM 5.3 Flash | $0.15 / $0.03 / $0.50 | $0.075 / $0.015 / $0.25 |
| Kimi K3 | $3.00 / $0.30 / $15.00（Spot $1.50 / $0.15 / $7.50） | — |
| Kimi K3.1 Pro | $2.00 / $0.20 / $10.00（Spot $1.00 / $0.10 / $5.00） | — |
| Qwen 4 Max | $1.50 / $0.075 / $4.50（Spot $0.75 / $0.0375 / $2.25） | — |

![Fireworks 价格对比图：DeepSeek V4.1 Flash 1214、1017 与 GLM 5.3 的 Standard 和 Flex 单价](../../../assets/images/blog/fireworks-flex-spot-2.png)

*Fireworks 官方 Standard → Flex 价格对比图（2026 年 12 月），第一行 1214 的缓存输入直接标成 Free。*

## 算一轮后台 Agent 的账

假设一次请求：10 万 Token 上下文、94% 缓存命中（Fireworks 说自家平台上 94% 的 DeepSeek Token 都是缓存命中）、输出 2K Token。单轮成本（美元）：

| 渠道 | 单轮成本 | 对比 Flex |
|---|---|---|
| Fireworks 1214 Standard | $0.00238 | +44% |
| Fireworks 1214 Flex | $0.00165 | — |
| Fireworks 1214 Spot | $0.00119 | −28% |
| Fireworks 1214 Flex Spot | $0.00082 | −50% |
| Poixe `deepseek-v4-flash`（官方价 × 0.8） | $0.00379 | +130% |

Poixe 口径：`deepseek-v4-flash` 标价 $0.2985 / $0.00597 / $1.194，按 8 折计费 → **$0.239 / $0.005 / $0.955** 每百万（Poixe `price_v2`，2026-12-25 核对）。Fireworks 说长上下文 Agent 轮次用 Flex Spot 比 DeepSeek 官方高峰价低 84%，在上面的高缓存画像下这个量级站得住，因为缓存那一半是 0。

结论不客气：**同一个模型、高缓存循环下，Fireworks 比走 8 折聚合站便宜 56%–78%。** 如果你的负载长这样，就该搬。

## 宣传图上没写的坑

- **Spot 有 Tier 3 门槛。** 账号累计消费或充值满 $500 才升到 Tier 3，低于这个档位请求 Spot 直接回 `403`；Flex 没有这个门槛。
- **Serverless Spot 目前仅限美国区**（Fireworks 价格页标注 US-only）。
- **不会自动回退。** Spot 返回 429/503 时，Fireworks 不会偷偷帮你走 Standard。要么按 `Retry-After` 重试 Spot，要么自己显式回退到 Flex/Standard。
- **Flex 牺牲速度、不牺牲可靠性。** 1214 约 100 tok/s，已经开始的请求不会被抢占。有人在等结果就用 Standard 或 Ultra-fast。
- **缓存免费只有一个模型一个档位。** 只有 DeepSeek V4.1 Flash 1214 的 Flex / Flex Spot 缓存输入是 $0；GLM 5.3 Flex 的缓存输入是 $0.13，还是半价，但不是免费。
- **跑分是官方自测。** 「每个完成任务便宜 2.2–2.6 倍」基于 Fireworks 自己的 DeepSWE（1214 得分 80.0%、每任务 $0.16）和内部 WorkIndex 图表，Token 账比榜单可信。

## 什么时候单 Key 反而更省事

Token 单价不等于总账单。一个 Key 覆盖 Claude、Gemini、GPT、DeepSeek，省掉第二张账单、第二个后台和第二次充值，所以上面那张表两头都说明问题：

| 需求 | 更划算的选择 |
|---|---|
| 通宵跑的 DeepSeek 后台任务、缓存复用极高 | Fireworks 1214 Flex / Flex Spot |
| GLM 5.3、Kimi K3、Qwen 4 Max 的批量评测、合成数据 | Fireworks Spot（需 Tier 3+） |
| 交互式写代码要 Claude 5.6 / Opus、Gemini 4、GPT-6.x，还要顺带 DeepSeek | [Poixe AI](https://poixe.com/pricing)：`/v1/models` 188 个模型（2026-12-25），OpenAI 兼容 `https://api.poixe.com/v1`，Anthropic Messages 用 `https://api.poixe.com`（不带 `/v1`），$5 起充，官方价 8 折 |

两者也不冲突：同一个产品的后台任务走 Fireworks Flex Spot，交互部分走 Poixe Key。

## 常见问题

**Fireworks 上 DeepSeek V4.1 Flash 1214 Flex 多少钱？** 未缓存输入 $0.075、缓存输入 $0、输出 $0.60（每百万 Token）。Spot 是 $0.075 / $0.0015 / $0.30，Flex Spot 是 $0.0375 / $0 / $0.30。

**Flex 或 Spot 要换接口吗？** 不用，同一个 Serverless API，切模型 ID 或 `service_tier: "spot"` 即可。

**Spot 请求返 429 / 403 是什么原因？** 403 是账号没到 Tier 3；429 是空闲算力紧张，Spot 不保证可用性，按 `Retry-After` 重试或回退 Flex。

**Flex 会变慢吗？** 会，1214 大约 100 tok/s，但不会被抢占，所以官方把它定位给长时间运行的后台 Agent，而不是交互式延迟场景。

**Poixe AI 有 DeepSeek V4.1 Flash 吗？** Poixe 列的是 `deepseek-v4-flash`，8 折后 $0.239 / $0.005 / $0.955，没有 0 元缓存档和 Spot 档。缓存型 Agent 循环选 Fireworks，一个 Key 通吃 Claude / Gemini / GPT 就选 Poixe。

## 参考来源

- [Fireworks 官方博客 — Cost-efficient inference for background agents with Flex and Spot（2026-12-22）](https://fireworks.ai/blog/flex-spot-generally-available)（GA 日期、50%/75% 折扣、1214 Flex 缓存免费、模型 ID、94% 缓存命中、DeepSWE 数字）
- [Fireworks Pricing](https://fireworks.ai/pricing)（Flex / Spot / Flex Spot 价目表、Spot US-only、Tier 3 说明），2026-12-25 抓取
- [Fireworks Docs — Spot Serverless](https://docs.fireworks.ai/guides/spot-serverless)（Tier 3 / $500、低档位 403、不自动回退、模型 ID）
- Poixe AI `price_v2` 接口（`deepseek/default/deepseek-v4-flash`，`level_config 2000 = 0.8`）与 [`/v1/models`](https://api.poixe.com/v1/models)（188 个），2026-12-25 核对
- [Poixe AI 价格页](https://poixe.com/pricing) 与 [文档](https://docs.poixe.com)
- 本站相关：[Cheapest LLM API for coding](/blog/posts/en/cheapest-llm-api-for-coding/)、[API 中转比价怎么看倍率](/blog/posts/en/api-relay-pricing-ratios-2026/)
