---
title: "SubQ Savant 1.5 API 价格：4M 上下文限时 5 折，$0.05/$0.25 每百万 Token，模型 ID subq-savant-1.5（2026 年 12 月）"
pubDatetime: 2026-12-22T10:25:00Z
modDatetime: 2026-12-22T10:25:00Z
description: "Subquadratic 于 2026 年 12 月 21 日发布 SubQ Savant 1.5：4M Token 上下文不变，编程与工具调用增强，所有渠道限时 5 折到 12 月 27 日 23:59 PST —— 输入 $0.05、缓存 $0.005、输出 $0.25 每百万 Token。模型 ID subq-savant-1.5、速率限制、强制推理默认参数、Artificial Analysis 跑分，以及 Poixe AI 上可替代的模型。"
tags: [subq, subquadratic, long-context, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/subq-savant-1-5-api-pricing-cover.png"
---

![Subquadratic 官方发布的 SubQ Savant 1.5 封面，2026 年 12 月 21 日](../../../assets/images/blog/subq-savant-1-5-api-pricing-cover.png)

*Subquadratic 的 SubQ Savant 1.5 发布卡片（2026 年 12 月 21 日）。图片来源：Subquadratic。*

Subquadratic 在 2026 年 12 月 21 日发布了 **SubQ Savant 1.5** —— 还是 12 月 2 日上线的那款 4M Token 上下文模型的新 checkpoint。按官方说法，首 19 天服务了 **100 万亿 Token、超过 25 万用户**。上下文窗口和价格都没变，变的是编码、工具调用和延迟；同时所有分发渠道（含自家 API 和第三方网关）限时 5 折 7 天。

折到 API 上就是：**输入 $0.05 / 缓存输入 $0.005 / 输出 $0.25 每百万 Token**，截止 **12 月 27 日 23:59 PST**（北京时间 12 月 28 日 15:59），原价是 $0.10 / $0.01 / $0.50。

## Savant 1.5 每百万 Token 价格

| 项目 | 原价 | 5 折（到 12 月 27 日 23:59 PST） |
|---|---|---|
| 输入 | $0.10 | **$0.05** |
| 缓存输入 | $0.01 | **$0.005** |
| 输出 | $0.50 | **$0.25** |

官方文档还补了三条对算账很关键的规定：**任何长度的提示词都是同一单价**（没有长上下文加价）；**推理 Token 按输出计费**并计入 `completion_tokens`；图片输入标价每百万 $0.10。公告写的是 5 折「覆盖所有分发渠道，包括自家 API 和第三方网关」。

![Subquadratic 公告里的 Savant 1.5 定价区：原价划线，旁边是 5 折价](../../../assets/images/blog/subq-savant-1-5-api-pricing-2.png)

*Subquadratic 公告中「Available now, 50% off for the next 7 days」一节（2026 年 12 月 22 日截图）：输入 $0.10 → $0.05，缓存 $0.01 → $0.005，输出 $0.50 → $0.25。*

按上面的费率算几个例子：

| 用量 | 5 折价 | 原价 |
|---|---|---|
| 4M 输入 Token，无缓存（打满窗口） | $0.20 | $0.40 |
| 4M 输入 Token，全部命中缓存 | $0.02 | $0.04 |
| 1M 输入 + 200K 输出 | $0.10 | $0.20 |
| 100K 输入 + 20K 输出 | $0.01 | $0.02 |

## 怎么调 subq-savant-1.5

接口是 OpenAI 兼容的 `https://api.subq.ai/v1`，同时提供 **Chat Completions** 和 **Responses**，API Key 在 console.subq.ai 创建。

```bash
curl https://api.subq.ai/v1/chat/completions \
  -H "Authorization: Bearer $SUBQ_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model": "subq-savant-1.5", "messages": [{"role": "user", "content": "..."}]}'
```

文档里这个模型的状态是 **Early access**，4M 上下文，支持图片输入（文本输出）、文件、function calling、结构化输出和推理。OpenRouter 上的 slug 是 `subquadratic/subq-savant-1.5`；发布公告还列了 OpenCode、Vercel、Baseten、Command Code、TrueFoundry、Hopscotch 等网关。

有三个默认值迁移时容易踩：**推理关不掉**（只能传 `low`、`high`、`max`，传 `none` 返回 400）；**temperature 只能省略或传 1**（其它值在 Chat Completions 返回 400）；默认推理强度是 `high`。多轮对话想提高缓存命中，每轮带同一个 `prompt_cache_key`（或 `x-session-id` 请求头）。

## 跑分：长上下文专精，不是前沿模型

下面这张表的分数由 Artificial Analysis 跑出（数据截至 2026 年 12 月 20 日），各模型取官方公布的最高配置：

| 指标 | Savant 1.5 | Sonnet 5.5 | Opus 5.5 | Haiku 5.5 | GPT-6.3 Astra | DeepSeek 4.1 Flash 1214 |
|---|---|---|---|---|---|---|
| AA Coding Agent Index | 51.3 | 56.3 | 58.2 | 29.6 | 55.3 | 49.0 |
| SWE-Atlas-QnA-AA | **73.7%** | 64.2% | 65.9% | 33.9% | 55.1% | 63.4% |
| Terminal-Bench 4.1 | 49.0% | 65.7% | 64.6% | 31.8% | 66.2% | 54.0% |
| AA Intelligence Index | 37 | 52 | 55 | 34 | 61 | 38 |
| 上下文窗口 | 4M | 1M | 1M | 1M | 1M | 1M |

规律很清楚：问「整个代码库」的问题它最强（SWE-Atlas-QnA 73.7% 全表第一），但在 Agent 编程和通用智力上落后 Sonnet、Opus、Astra。Subquadratic 还宣称 4M Token 下 RULER 拿到 **90.8%**。对成本影响最大的是长上下文定价：SubQ 的脚注说 Haiku 5.5 超过 100K Token 后按 5 倍收费、OpenAI 模型超过 272K 后 2 倍收费，而 Savant 任何长度同价。

## 速率限制与套餐

速率限制现在随累计充值额度自动升级：

| 档位 | 累计购买额度 | 每分钟 请求数 / 输入 / 输出（Savant） |
|---|---|---|
| Start | $0 | 250 / 5M / 500K |
| Build | $100 | 500 / 10M / 1M |
| Scale | $500 | 1K / 20M / 2M |

企业可单独谈。每天高频使用的可以订月付套餐：**Explorer $50/月**（Build 档限制）、**Adventurer $100/月**（Scale 档限制），都没有 5 小时上限。

## Poixe AI 上有 SubQ Savant 1.5 吗？

截至 2026 年 12 月 22 日没有。Poixe 的 `/v1/models` 返回 **188 个 ID**，没有 `subq` 或 `savant` 相关条目。如果想一个 Key 调其它全部模型，Poixe 上按官方价 8 折算最接近的几款：

| Poixe 模型 ID | Poixe 折后 输入 / 输出 每百万 | 100K 输入 + 20K 输出 |
|---|---|---|
| `claude-haiku-5-5` | $0.08 / $0.40 | $0.016 |
| `gpt-6-luna` | $0.08 / $0.40 | $0.016 |
| `deepseek-v4-flash` | $0.239 / $0.955 | $0.043 |
| `claude-sonnet-5-5` | $1.60 / $8.00 | $0.32 |

同样 100K + 20K 的用量，Savant 1.5 在促销期只要 **$0.01** —— 比走 Poixe 8 折的 Sonnet 5.5（$0.32）便宜 32 倍，比 Sonnet 官价（$0.40）便宜 40 倍；就算按 Savant 原价 $0.02 算，也还是 Sonnet 官价的 1/20。当然代价是能力：高强度写代码，Sonnet、Opus、Astra 仍然更强。

## 上车前要清楚的坑

- **5 折是首发窗口，不是新价格。** 12 月 27 日 23:59 PST（北京时间 12 月 28 日 15:59）结束，1 月预算要按 $0.10 / $0.50 做。
- **默认限速只够一次打满窗口。** Start 档每分钟 5M 输入 Token，一次 4M 的请求就占掉 80%；想提速靠累计买额度（$100、$500），不是靠申请。
- **参数限制。** 推理强制开启且默认 `high`，temperature 固定 1；从能关闭推理的模型迁过来，不改字段就会一路 400。
- **跑分是厂商挑的。** 虽是 Artificial Analysis 跑的分，但指标组合由 Subquadratic 选定；「前沿级工具调用」和更低延迟是公告自述，1.5 目前还没有第三方独立复测。
- **它不是硬核编码的 Sonnet 替代品。** AA Coding Agent Index 51.3 落在 DeepSeek 4.1 Flash（49.0）和 Gemini 4 Hydrogen（52.3）之间，低于 Sonnet 5.5（56.3）。它的长处是不用 RAG 直接读几百万 Token，而不是编程榜第一。
- **文档仍标 Early access**，而且模型页里 1.4 和 1.5 条目混在一起 —— 以 Models API 返回的可用列表为准。

## 常见问题

**SubQ Savant 1.5 多少钱？** 促销期到 12 月 27 日 23:59 PST：输入 $0.05、输出 $0.25 每百万 Token；之后恢复 $0.10 / $0.50。缓存输入促销期 $0.005、原价 $0.01。

**模型 ID 是什么？** `subq-savant-1.5`；在 OpenRouter 上是 `subquadratic/subq-savant-1.5`。base URL 是 `https://api.subq.ai/v1`。

**上下文窗口多大？** 400 万 Token，长提示词和短提示词同价。

**能在 Poixe AI 上调吗？** 不能 —— 2026 年 12 月 22 日核对，188 个模型 ID 里没有 SubQ。要用就单独开 `https://api.subq.ai/v1` 的 Key，或者其它模型继续用 Poixe。

## 参考来源

- [Subquadratic：SubQ Savant 1.5 — Improved Coding and Long-Horizon Agentic Tasks（2026 年 12 月 21 日）](https://subq.ai/subq-savant-1-5)
- [Subquadratic 文档：Models & pricing](https://docs.subq.ai/using-the-api/models/) —— 模型 ID、状态、端点、默认参数与价格，2026 年 12 月 22 日核对
- [Subquadratic：Rate Limit Tiers（2026 年 12 月 17 日）](https://subq.ai/rate-limit-tiers)
- [Subquadratic 官网首页](https://subq.ai/) —— 「50% off until 11:59 PM PT Sun Dec 27」
- [Poixe AI 模型列表](https://api.poixe.com/v1/models)（188 个 ID）与 [price_v2](https://backend.poixe.com/api/tool/price_v2) —— 8 折后价，2026 年 12 月 22 日核对
- 站内相关：[2026 长上下文 API 价格](/blog/posts/zh/long-context-api-pricing-2026/)、[写代码最便宜的 LLM API](/blog/posts/zh/cheapest-llm-api-for-coding/)、[Poixe base URL 指南](/blog/posts/zh/poixe-base-url-guide/)
