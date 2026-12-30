---
title: "2027 年 1 月大模型 API 价格表：19 个主力模型官方价 8 折实价（含 1 月 1 日调价）"
pubDatetime: 2026-12-30T22:16:00Z
modDatetime: 2026-12-30T22:16:00Z
description: "GPT-6.3 Astra、Claude Opus 5.6、Gemini 4、Grok 4.7、DeepSeek V4 在 2027 年 1 月每百万 token 多少钱：官方价 vs Poixe AI 8.0 折实价对照表，以及 1 月 1 日翻倍的 Gemini 3.8 Flash 与 1 月里的四个停服日期。"
tags: [api-pricing, api-gateway, llm-api, 对比]
draft: false
ogImage: "../../../assets/images/blog/llm-api-price-list-january-2027-cover.png"
---

![Poixe AI 价格页上的 8.0 折徽章](../../../assets/images/blog/llm-api-price-list-january-2027-cover.png)

*图：poixe.com/pricing 页面截图，2026-12-31 抓取，每一行都带同一个「8.0 折」徽章。*

这是 2027 年 1 月版的价格表。数字取自 **2026 年 12 月 31 日**（UTC 12-30 22:00）从 poixe.com/pricing 与它的价格表接口拿到的快照，单位是美元 / 每百万 token。「官方价」是厂商自己列的价，「Poixe 实价」就是官方价乘 0.8，也是从你余额里实际扣的数。

| 模型 | 官方价 输入 / 输出 | Poixe 8 折 输入 / 输出 |
|---|---|---|
| gpt-6.3-astra | $8.00 / $40.00 | $6.40 / $32.00 |
| gpt-6.2-sol | $2.00 / $10.00 | $1.60 / $8.00 |
| gpt-6-luna | $0.10 / $0.50 | $0.08 / $0.40 |
| gpt-5.6-terra | $2.00 / $12.00 | $1.60 / $9.60 |
| gpt-5.6-luna | $0.20 / $1.20 | $0.16 / $0.96 |
| gpt-5.4 | $2.50 / $15.00 | $2.00 / $12.00 |
| claude-opus-5-6 | $4.00 / $20.00 | $3.20 / $16.00 |
| claude-sonnet-5-6 | $2.00 / $10.00 | $1.60 / $8.00 |
| claude-haiku-5-5 | $0.10 / $0.50 | $0.08 / $0.40 |
| gemini-4-carbon | $4.00 / $20.00 | $3.20 / $16.00 |
| gemini-4-neon | $3.00 / $15.00 | $2.40 / $12.00 |
| gemini-4-hydrogen | $1.50 / $7.50 | $1.20 / $6.00 |
| gemini-3.8-flash | $0.75 / $3.75 | $0.60 / $3.00 |
| grok-4.7 | $2.00 / $6.00 | $1.60 / $4.80 |
| kimi-k3 | $2.94 / $14.71 | $2.352 / $11.768 |
| kimi-k2.7-code | $0.96 / $3.97 | $0.768 / $3.176 |
| deepseek-v4-pro | $1.3433 / $4.0299 | $1.0746 / $3.2239 |
| deepseek-v4-flash | $0.2985 / $1.1940 | $0.2388 / $0.9552 |
| qwen3-coder-480b-a35b-instruct | $0.82 / $3.28 | $0.656 / $2.624 |

## 8 折是怎么算出来的

- 折扣打在厂商官方价上：`官方价 × 0.8`，不是在某个加价后的基数上打折。`gpt-6.3-astra` 官方输入 $8.00，这里就是 $6.40。
- 缓存读取同样打折。`claude-opus-5-6` 官方缓存读 $0.20，命中时每百万缓存 token 收 $0.16。
- DeepSeek 和 Kimi 那几行保留了三四位小数，因为它们的官方价本来就是这么多位；0.8 是乘在精确值上，不是四舍五入后再乘。
- 一份余额管三种协议：OpenAI 兼容的 `https://api.poixe.com/v1/chat/completions`、Responses 的 `https://api.poixe.com/v1/responses`、Anthropic Messages（Claude Code 用 `ANTHROPIC_BASE_URL=https://api.poixe.com`，路径 `/v1/messages`）。
- 最低充值 $5。

## 12 月 16 日那版之后变了什么

| 项目 | 12 月 16 日 | 12 月 31 日 |
|---|---|---|
| OpenAI 旗舰 | gpt-6-astra $10 / $50 | gpt-6.3-astra $8 / $40 |
| Anthropic 旗舰 | claude-sonnet-5 $3 / $15 | claude-opus-5-6 $4 / $20，claude-sonnet-5-6 $2 / $10 |
| Google 旗舰 | gemini-4-argon $4 / $20 | gemini-4-argon 已下架，gemini-4-carbon $4 / $20 |
| Grok | grok-3 $3 / $15 | grok-4.7 $2 / $6 |
| 编程档 | — | kimi-k2.7-code $0.96 / $3.97 |

Opus 5.6 和 Sonnet 5.6 是 Anthropic 12 月 21 日发的，输入价仍是 $4 / $2，地板没动，但老款 `claude-opus-5`（$5 / $25）摆在旁边就显得贵了。真正降价的是 Grok：grok-4.7 的 $2 输入 / $6 输出，只有 grok-4 的 $3 / $15 的三分之二和 40%。

## 跨过午夜就变的部分

![Google Cloud 的 Gemini 定价页，Gemini 3.8 Flash 引入价横幅](../../../assets/images/blog/llm-api-price-list-january-2027-2.png)

*图：Google Cloud 的 Gemini 定价页，2026-12-31 抓取：$0.75 / $3.75「through December 31, 2026」，2027 年 1 月 1 日起变成 $1.5 / $7.5。*

`gemini-3.8-flash` 和 `gemini-3.6-flash` 在 **2027 年 1 月 1 日**翻倍：输入 $0.75 → $1.50，输出 $3.75 → $7.50。打 8 折就是今天 $0.60 / $3.00，明天起 **$1.20 / $6.00**。价格表里 3.6 Flash 已经是涨价后的官方价，所以午夜真正会动的是 3.8 Flash。1 月里另外还有三个日子要看：

- **1 月 12 日**：Gemini 4 系列缓存写入按基础输入价的 1.25 倍计费，默认 TTL 5 分钟。
- **1 月 14 日**：OpenAI 停掉 `gpt-4o` 和 `gpt-4.1`。
- **1 月 22 日**：`claude-opus-4-5` 退役。

完整清单在 [2027 年 1 月 AI API 九个截止日期](/blog/posts/zh/january-2027-ai-api-deadlines/) 这篇。

## 同一个任务，不同账单

一百万输入 token 加 20 万输出 token，按上面的 8 折价算：

| 模型 | 这一单要花 |
|---|---|
| gpt-6.3-astra | $12.80 |
| gemini-4-neon | $4.80 |
| claude-sonnet-5-6 | $3.20 |
| gemini-3.8-flash | 今天 $1.20，1 月 1 日起 $2.40 |
| deepseek-v4-flash | $0.43 |
| claude-haiku-5-5 | $0.16 |

差距就是选型这件事的全部理由：同一个活，旗舰模型的账单是小 Flash / Haiku 档的 80 倍。不需要大模型的活，账单一算就清楚了。

## 做预算前注意

- **各家模型 ID 写法不同。** 这里是 `claude-sonnet-5-6`、`kimi-k2.7-code`，OpenRouter 那边写 `anthropic/claude-sonnet-5.6`。ID 以 `/v1/models` 为准，别从博客文章里抄。
- **Responses 有白名单。** `/v1/responses` 只放一部分模型，用 `provider/<model>` 前缀能多开个别厂商，不确定就用 Chat Completions（[实测记录](/blog/posts/zh/responses-api-model-allowlist-test/)）。
- **免费模型有量但有限额。** 平台在线模型 ID 有 188 个，免费页口径是约 106 个可免费调用、每天有小额度，用来验证客户端可以，别拿来跑生产（[免费额度拆解](/blog/posts/zh/106-of-186-models-are-free-what-poixe-free-tier-covers/)）。
- **这只是快照。** 价格会跟着厂商改动走，定预算前请到 [poixe.com/pricing](https://poixe.com/pricing) 核对你要调的那个 ID 那一行。

## 参考来源

- Poixe AI 价格页与价格表 `https://backend.poixe.com/api/tool/price_v2`，2026-12-31 查询：https://poixe.com/pricing
- Poixe AI 模型列表（`/v1/models`，2026-12-31 为 188 个 ID）：https://api.poixe.com/v1/models
- Poixe AI 文档（计费、令牌、充值）：https://docs.poixe.com
- Google Cloud Gemini 定价页（$0.75 → $1.5 横幅与 Gemini 4 表格），2026-12-31 抓取：https://cloud.google.com/gemini-enterprise-agent-platform/generative-ai/pricing
- Google AI Studio 定价页（2027-01-12 起 Gemini 4 缓存写入变更），2026-12-31 抓取：https://aistudio.google.com/docs/pricing
- 2027 年 1 月停服/调价日期：https://poixeai.github.io/blog/posts/zh/january-2027-ai-api-deadlines/
