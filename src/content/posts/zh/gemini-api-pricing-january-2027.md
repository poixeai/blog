---
title: "Gemini API 2027 年 1 月两次调价：3.8 Flash 元旦起翻倍到 $1.50/$7.50，1 月 12 日起 Gemini 4 缓存写入按 1.25 倍计费"
pubDatetime: 2026-12-21T23:12:00Z
modDatetime: 2026-12-21T23:12:00Z
description: "Google 三周内两次改 Gemini 的账：2027 年 1 月 1 日起 Gemini 3.8 Flash 与 3.6 Flash 从 $0.75/$3.75 涨到 $1.50/$7.50（每百万 Token），1 月 12 日起所有 Gemini 4 模型的缓存写入按基础输入价 1.25 倍计费。官方数字、每月账单前后对比、cache_control 关闭写法，以及 Poixe AI 8 折今天多少钱。"
tags: [gemini, gemini-3-8-flash, api-pricing, google, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/gemini-api-pricing-january-2027-cover.png"
---

![Google AI Studio 定价页上的 Gemini 3.8 Flash：2026 年 12 月 31 日前 $0.75/$3.75，2027 年 1 月 1 日起 $1.50/$7.50](../../../assets/images/blog/gemini-api-pricing-january-2027-cover.png)

*Google AI Studio 文档定价页 `gemini-3.8-flash`，2026-12-22 截取。优惠价 12 月 31 日到期。*

如果你在搜「Gemini API 2027 年 1 月涨价」，要记两个日期，而且打的是两批模型。**2027 年 1 月 1 日**，Gemini 3.8 Flash 和 Gemini 3.6 Flash 的促销价结束，两个都翻倍；**1 月 12 日**，所有 Gemini 4 模型的缓存写入开始按基础输入价的 1.25 倍计费。下面所有数字都来自 `aistudio.google.com` 的定价页与缓存文档（2026-12-22 截取）和同一天的 Poixe AI 价表。

## 1 月 1 日：3.8 Flash 与 3.6 Flash 翻倍

两个 Flash 模型都在吃促销价，月底到期。付费档每百万 Token：

| Gemini 3.8 Flash | 2026-12-31 前 | 2027-01-01 起 |
|---|---|---|
| 输入 | $0.75 | **$1.50** |
| 输出（含 thinking token） | $3.75 | **$7.50** |
| 上下文缓存（读） | $0.075 | $0.15 |
| 缓存存储（每百万 Token/小时） | $0.50 | $1.00 |
| Batch 批量 | $0.375 / $1.875 | $0.75 / $3.75 |

Gemini 3.6 Flash 的节奏一模一样，所以元旦之后"更便宜的那个 Flash"就不存在了。**不变**的：Gemini Helium 仍是 $1.50/$7.50（正好是 3.8 Flash 涨完的价），Gemini 3.5 Flash-Lite 仍是 $0.30/$2.50，Gemini 4 Carbon $4/$20，Gemini 4 Neon $3/$15。Flash 系列的免费档仍写着 free of charge。

算一下：一个月 5 亿输入 + 5000 万输出 Token 的客户端，官方账从 **$562.50 涨到 $1,125.00**；单次 100 万输入 + 20 万输出的请求从 $1.50 变成 $3.00。Batch 都是半价，所以不着急的活要么在年底前跑完，要么接受 Batch 的 $0.75/$3.75。

## 1 月 12 日：Gemini 4 缓存写入按 1.25 倍计费

缓存文档里还埋了第二刀，覆盖全部 Gemini 4 模型（Carbon、Neon、Hydrogen、Helium）。缓存照样默认开启，变化是：写进缓存的 Token 按所在档位基础输入价的 1.25 倍计费，同时写入后的前缀默认保证至少 5 分钟（TTL）内享受 95% 读折扣。缓存读仍是 0.05 倍，Gemini 3 及更早模型不受影响，Batch API 暂时继续免费隐式缓存。

| Gemini 4 模型 | 基础输入 | 缓存读（0.05x） | 今天的缓存写 | 1 月 12 日后的缓存写（1.25x） |
|---|---|---|---|---|
| `gemini-4-carbon` | $4.00 | $0.20 | $0 | **$5.00** |
| `gemini-4-neon` | $3.00 | $0.15 | $0 | **$3.75** |
| `gemini-4-hydrogen` / `gemini-helium` | $1.50 | $0.075 | $0 | **$1.88** |

官方文档写得很直白：多轮对话、编程助手、Agent 循环这类反复用同一前缀的负载，照样拿 95% 读折扣；单轮或每次 prompt 都不同的负载，如果不关缓存写入，就要按 1.25 倍付可缓存部分的输入。

![Google AI Studio 缓存文档中「Gemini 4 缓存与定价变更（2027 年 1 月 12 日）」一节](../../../assets/images/blog/gemini-api-pricing-january-2027-2.png)

*缓存文档里 "Upcoming Gemini 4 caching and pricing changes" 一节，2026-12-22 截取。*

### 怎么按请求关掉缓存写入

`cache_control` 可以提前加进请求，1 月 12 日生效。在 Interactions API 上该字段只作用于 input，且**不会**跨 `previous_interaction_id` 继承，所以每一轮都要传：

```python
from google import genai

client = genai.Client()

# Disable new cache writes for this turn.
interaction = client.interactions.create(
    model="gemini-4-neon",
    input="Summarize this unique document: ...",
    cache_control={"mode": "off"},
)

print(interaction.output_text)
```

关掉只是本轮不写新缓存，已经写进缓存的前缀仍然可以读。

## Poixe AI 今天多少钱（8.0 折）

Poixe 2026-12-22 的模型列表是 186 个，价格按官方价 80%（8 折）结算，$5 起充。当天价表快照，每百万输入/输出 Token：

| 模型 ID | Poixe 现在 | 若 1 月 1 日后仍按官方价 × 0.8 |
|---|---|---|
| `gemini-3.8-flash` | $0.60 / $3.00 | $1.20 / $6.00 |
| `gemini-3.6-flash` | $1.20 / $6.00 | 不变 |
| `gemini-helium` | $1.20 / $6.00 | 不变 |
| `gemini-4-neon` | $2.40 / $12.00 | 不变 |
| `gemini-4-carbon` | $3.20 / $16.00 | 不变 |
| `gemini-3.5-flash-lite` | $0.24 / $2.00 | 不变 |

两个坑先说清楚。第一，网关还没公布 1 月 12 日缓存写入怎么计费，价表里只有输入、缓存（读）、输出三列，没有单独的写入列。第二，2026-12-22 查到的 `gemini-3.6-flash` 已经按 $1.50/$7.50 官方价（Poixe $1.20/$6.00）在卖，而 Google 页面上 3.6 Flash 的 $0.75/$3.75 促销仍写着到 12 月 31 日——这周还在跑 3.6 Flash 的，直接看账单那行，别想当然。

## 尴尬的地方：1 月 1 日之后，Helium 和 3.8 Flash 同价

$1.50 输入 / $7.50 输出，正好等于 **Gemini Helium** 的价。Helium 是 Google 12 月 18 日发布的模型，100 万 Token 上下文、五档思考级别，Artificial Analysis 给它的 Intelligence Index 与 Claude Opus 5.5 持平、单任务成本大约是后者的三分之一。1 月 12 日的缓存新规会同时落在两者头上。定价表里没有任何地方说 3.8 Flash 比 Helium 便宜，所以 2027 年的默认模型，建议先拿自己的 prompt 实测一遍，别被 "Flash" 这个名字带偏——它现在不代表更便宜。

只图便宜的，`gemini-3.5-flash-lite` 两刀都没砍到：官方 $0.30/$2.50，Poixe 8 折 $0.24/$2.00。

## 12 月 31 日之前该做的事

- 不着急的任务趁促销价还在，用 3.8 Flash / 3.6 Flash 跑完。
- 批量任务走 Batch API（半价），别元旦后付全价。
- 拿 `gemini-helium` 当替代默认模型先测——同价、更新。
- Gemini 4 的单轮请求，1 月 12 日前加上 `cache_control: {"mode": "off"}`。
- 1 月 2 日对一次账单；如果某网关在 3.6 Flash 上收得比官方促销价高，你现在知道原因。

## 参考来源

- Google AI Studio，Gemini Developer API 定价（2026-12-22 截取）：https://aistudio.google.com/docs/pricing
- Gemini 3.8 Flash 定价：https://aistudio.google.com/docs/pricing#gemini-3.8-flash
- Gemini 3.6 Flash 定价：https://aistudio.google.com/docs/pricing#gemini-3.6-flash
- 上下文缓存文档「Upcoming Gemini 4 caching and pricing changes」：https://aistudio.google.com/docs/caching#gemini-4-caching-pricing-changes
- Poixe AI 模型列表（186 个，2026-12-22）：https://api.poixe.com/v1/models
- Poixe AI 价表（2026-12-22）与定价页：https://backend.poixe.com/api/tool/price_v2 · https://poixe.com/pricing
