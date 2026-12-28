---
title: "Gemini 4 Carbon API 价格：12 月 1 日起涨回 $4/$20，Poixe 8 折后 $3.20/$16"
pubDatetime: 2026-12-28T21:15:00Z
modDatetime: 2026-12-28T21:15:00Z
description: "Gemini 4 Carbon（gemini-4-carbon）上线时的 $2/$10 介绍价已在 11 月 30 日结束，12 月 1 日起官方价 $4/$20。含各档价格表、涨价前后对照、任务成本算例、Poixe 8 折实测（$3.20/$16）与坑：思考 Token、无免费额度、2027-01-12 缓存写入涨价。"
tags: [gemini, google, 价格, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/gemini-4-carbon-pricing-cover.jpg"
---

![Gemini 4 Carbon 官方发布图（Google）](../../../assets/images/blog/gemini-4-carbon-pricing-cover.jpg)

*Google 为 Gemini 4 Carbon 做的发布主视觉，随 2026-11-10 全量开放公告发布（blog.google）。*

Gemini 4 Carbon（`gemini-4-carbon`）是 Google 第一个打着「五折介绍价」卖的前沿模型：2026 年 11 月 10 日对全部付费开发者开放时，输入 $2 / 输出 $10（每百万 Token）。这个价格撑到 **11 月 30 日** 就结束了，从 **12 月 1 日** 起官方标价是 **输入 $4、输出 $20**，缓存输入 $0.20。Google 的更新日志把它写成「standard pricing」，发言人对 The Register 的说法是「发布时公布的临时五折到期，属于计划内调整，不是突击涨价」。

如果你 12 月初账单直接翻倍，原因就是这个。下面把各档价格、涨价前后对照、Poixe 上的实际扣费、成本算例，以及发布稿里没写的几个坑一次讲完。

## Google 官方价：Gemini 4 Carbon 各档

标准付费档，每百万 Token，美元，2026-12-29 查自 Gemini API 定价页：

| 档位 | 输入 / 百万 | 缓存命中 / 百万 | 输出 / 百万 |
|---|---|---|---|
| Standard | $4.00 | $0.20 | $20.00 |
| Batch | $2.00 | $0.10 | $10.00 |
| Flex | $2.00 | $0.10 | $10.00 |
| Priority | $7.20 | $0.36 | $36.00 |
| Contributor（邀请制） | $2.00 | $0.10 | $10.00 |

![Google AI Studio 定价页的 Gemini Carbon 一节](../../../assets/images/blog/gemini-4-carbon-pricing-2.png)

*Google AI Studio 定价页的 Gemini Carbon 一节，截图于 2026-12-29：输入 $4.00、输出 $20.00（含思考 Token）、缓存输入 $0.20，只支持隐式缓存。*

单价之外有三件事会先吃掉预算：

- **输出价含思考 Token。** Carbon 支持 `low` / `medium` / `high` 三档思考，推理过程全部按输出价计费。看着 $0.02 的回答，实际常常是 $0.06。
- **没有免费额度。** 每一行 Free Tier 都写着 Not available。开启 grounding 时，内部工具的系统指令和函数声明也照算。
- **只支持隐式缓存。** 缓存命中 $0.20 / 百万（相当于 95% 折扣），但不支持显式 `cachedContents`，也就没有缓存存储费这一项。另外从 **2027 年 1 月 12 日** 起，所有 Gemini 4 模型的缓存写入按基础输入价的 1.25 倍计费，默认 5 分钟 TTL。

## 12 月 1 日到底改了什么

| 项目 | 到 2026-11-30 | 2026-12-01 起 |
|---|---|---|
| 输入 / 百万 | $2.00 | **$4.00** |
| 缓存输入 / 百万 | $0.10 | **$0.20** |
| 输出 / 百万 | $10.00 | **$20.00** |
| Batch 与 Flex | $1.00 / $0.05 / $5.00 | $2.00 / $0.10 / $10.00 |
| Priority | $3.60 / $0.18 / $18.00 | $7.20 / $0.36 / $36.00 |

同一条更新也覆盖了 Gemini 4 Argon。Argon 随后在 **12 月 15 日** 被弃用，还在请求 `gemini-4-argon` 的项目会被自动路由到 `gemini-4-carbon`，按 Carbon 涨价后的价格结算。当初为了省钱把 Argon 写死在代码里的，现在付的是 Carbon 的 12 月价。

## Poixe 上多少钱：输入 $3.20、输出 $16.00

Poixe 的计费文档写的是三步：按厂商官方价算出理论成本 → 乘平台折扣 → 从美元余额扣。2026-12-29 付费模型的折扣是 **8.0 折（× 0.8）**，价格接口中 `gemini/default/gemini-4-carbon` 一行是 4 / 0.2 / 20，档位系数 0.8：

| 项目 | Google 官方价 | Poixe（× 0.8） |
|---|---|---|
| 输入 / 百万 | $4.00 | **$3.20** |
| 缓存输入 / 百万 | $0.20 | **$0.16** |
| 输出 / 百万 | $20.00 | **$16.00** |

Poixe 只挂 Standard 这一行；Batch、Flex、Priority 是 Google 直连才有的档。最低充值 $5，2026-12-29 查 `/v1/models` 有 188 个模型 ID 共用同一个 Key（Poixe 免费页仍写「57%+ 模型免费」，Carbon 不在免费之列）。

## 一个任务到底花多少钱

按 Token 算单价容易，落到账单就糊涂。四个常见场景，都按 Standard、不吃缓存：

| 场景 | Google 官方价 | Poixe（× 0.8） | Google Batch |
|---|---|---|---|
| 极小请求：39 进 / 67 出（下文实测） | $0.001496 | $0.001197 | $0.000748 |
| 一轮 Agent 对话：20K 进 / 3K 出 | $0.14 | $0.112 | $0.07 |
| 代码评审：200K 进 / 15K 出 | $1.10 | $0.88 | $0.55 |
| 长输出：100K 进 / 200K 出 | $4.40 | $3.52 | $2.20 |

最后一行是 Carbon 真正贵的地方：20 万输出里含推理过程。好在 Google 这边长上下文没有额外倍率（不像 OpenAI 的 GPT-6 价格表超过 272K 输入后整体换档）。

## Poixe 实测（2026-12-29）

用 `https://api.poixe.com/v1/chat/completions` 发一条最小请求，`model` 填 `gemini-4-carbon`：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H 'Content-Type: application/json' \
  -d '{"model":"gemini-4-carbon","messages":[{"role":"user","content":"Reply with exactly: ok"}],"max_tokens":2000}'
```

结果：HTTP 200，4.7 秒，返回 `"model":"google/gemini-4-carbon"`，`prompt_tokens` 39、`completion_tokens` 67（可见内容只有 ok，多出来的是思考 Token），`usage.cost` 为 0.001496。这个 `cost` 字段是官方标价口径：39 × $4 + 67 × $20 ÷ 百万 = $0.001496。按 8 折结算，这次请求实际扣约 **$0.001197**。原生接口同样能用：`POST https://api.poixe.com/v1beta/models/gemini-4-carbon:generateContent`，带 `x-goog-api-key` 头。

## Carbon 和同门兄弟比

| 模型 | Google 官方 进 / 出 | Poixe 进 / 出 | 免费档 | 思考档位 |
|---|---|---|---|---|
| Gemini 4 Carbon | $4 / $20 | $3.20 / $16.00 | 无 | low / medium / high |
| Gemini 4 Neon | $3 / $15 | $2.40 / $12.00 | 无 | low / medium / high / xhigh |
| Gemini Helium | $1.50 / $7.50 | $1.20 / $6.00 | 有（免费） | 五档 |
| Gemini 4 Hydrogen | $1.50 / $7.50 | $1.20 / $6.00 | 有（免费） | low / medium / high / xhigh |

Neon 每 Token 比 Carbon 便宜 25%，Helium 和 Hydrogen 又是 Neon 的一半。Google 自己的定位是 Carbon 干重活；要不要上 Carbon，真正的问题是便宜的模型会不会多跑几轮——那最后体现为更多输出 Token，而不是更低的单价。

## 切换前该看的坑

- **上下文与输出上限。** 输入输出共用一个 1,048,576 Token 窗口；同步请求输出上限 65,536 Token，需要更长就走「long decode」，最高 1,048,576。
- **2027-01-12 缓存新规。** 缓存写入变成输入价的 1.25 倍，95% 读取折扣默认配 5 分钟 TTL。原本当缓存写入免费用的，实际输入成本会往上走。
- **中转延迟不稳定。** 这次实测 4.7 秒；Gemini 4 在中转侧的上游可能是 Vertex 或 Google 直连，同一小时的请求延迟波动可以很大。生产流量迁移前，先拿自己的提示词压一轮。
- **思考按输出计费。** 觉得 Carbon 比 Neon 贵一倍？Neon 上一段啰嗦的推理轨迹，就能把差价吃回来。

## 参考来源

- [Gemini API 定价 — Gemini Carbon](https://ai.google.dev/gemini-api/docs/pricing#gemini-4-carbon) — 2026-12-29 查
- [Gemini 4 Carbon 模型页](https://ai.google.dev/gemini-api/docs/models/gemini-4-carbon) — 2026-12-29 查
- [Gemini 4 Carbon is now available](https://blog.google/innovation-and-ai/models-and-research/gemini-models/gemini-4-carbon-now-available) — Google，2026-11-10
- [Gemini API 更新日志：Carbon 与 Argon 转为标准定价](https://ai.google.dev/gemini-api/docs/changelog) — 2026-12-01
- [Google doubles Gemini 4 Carbon and Argon API prices as launch discounts end](https://thenextweb.com/news/gemini-api-prices-double-carbon-argon-flash) — The Next Web，2026-12-07
- [Poixe 文档 — 模型定价](https://docs.poixe.com/docs/models-pricing/pricing) 与 [Google Gemini Content 协议](https://docs.poixe.com/api-reference/text-api/google-gemini-content/overview)
- Poixe 实测（2026-12-29）：`GET https://api.poixe.com/v1/models` → 188 个 ID；价格接口 `gemini/default/gemini-4-carbon` = 4 / 0.2 / 20，折扣 0.8；上文 `chat/completions` 请求返回 200
