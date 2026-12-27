---
title: "gpt-4o / gpt-4.1 明年 1 月 14 日停服：中转上还挂着的 46 个老模型 ID 多少钱、还能不能调通（2026-12 实测）"
pubDatetime: 2026-12-27T01:20:00Z
modDatetime: 2026-12-27T01:20:00Z
description: "OpenAI 弃用页写着 gpt-4o、gpt-4o-mini、gpt-4.1、gpt-4.1-mini 都在 2027-01-14 停服，gpt-3.5-turbo 和 gpt-4-0613 早已退役。Poixe 的 /v1/models 里这些老快照还在：46 个逐个试了一遍，12 个 200、34 个 503；价格上 gpt-4-0613 打 8 折后输入仍是 gpt-5.4-mini 的 40 倍。"
tags: [api-gateway, openai, pricing, model-deprecation]
draft: false
ogImage: "../../../assets/images/blog/gpt-4o-shutdown-legacy-model-prices-cover.png"
---

![OpenAI 弃用页的 Upcoming deprecations 表格，能看到 2027 年 1 月 14 日的 gpt-4o / 4.1 行](../../../assets/images/blog/gpt-4o-shutdown-legacy-model-prices-cover.png)

*截图：developers.openai.com 的 deprecations 页「Upcoming deprecations」（2026-12-27）——gpt-4o、gpt-4o-mini、gpt-4.1、gpt-4.1-mini 的停服日期都是 **2027 年 1 月 14 日**，推荐替代 `gpt-6-luna`。*

还在代码里硬写老模型名的，OpenAI 的弃用页上有一行不太好看：**gpt-4o、gpt-4o-2024-08-06、gpt-4o-2024-11-20、gpt-4o-mini、gpt-4o-mini-2024-07-18、gpt-4.1、gpt-4.1-mini 统一在 2027 年 1 月 14 日停服**，离今天只剩 18 天。再往前的行更干脆：gpt-3.5-turbo 和 gpt-4 的停服日期已经落在 2026 年。

但中转的 `/v1/models` 不会把它们摘掉。于是 2026-12-27 上午 09:13–09:20（CST），我拉了模型列表和价格接口，从中挑出 46 个老 ID，每个发一条请求：「Reply with the single word OK.」，`max_tokens: 64`（该写 `max_completion_tokens` 的模型按它要求换字段）。

## 46 个里 12 个还能答，34 个 503

| 结果 | 个数 | 分别是哪些 |
| :--- | ---: | :--- |
| **200 OK** | 12 | gpt-4o-2024-08-06、gpt-4o-2024-11-20、gpt-4o-mini-2024-07-18、gpt-4.1-nano、qwen-max、gemini-2.5-flash-lite、gemini-2.5-flash、gemini-2.5-pro、gemini-3.1-flash-lite、gemini-3.5-flash-lite、o3-mini、gpt-5-mini |
| **503**「currently under heavy load」 | 34 | gpt-3.5-turbo 三个快照、gpt-4 / gpt-4-0613、gpt-4-turbo、gpt-4-0125-preview、gpt-4-1106-preview、gpt-4o-2024-05-13、o1、o1-mini、o1-2024-12-17、o4-mini、o3、qwen3-0.6b / 1.7b / 4b / 8b / 14b / 32b、qwen-turbo、grok-3 / grok-3-mini / grok-3-mini-fast、doubao-1.5 lite / pro、kimi-k2.5、kimi-k2.6、claude-haiku-4-5-20251001、claude-sonnet-4-0、claude-opus-4-1-20250805 |

两点要说清楚。`o3-mini` 和 `gpt-5-mini` 是换成 `max_completion_tokens` 之后才 200 的，用 `max_tokens` 会报 `400 Unsupported parameter`。另外这个 200/503 的划分和 OpenAI 的停服日期并不严格对应：gpt-5-mini、o3-mini 官方都列为已退役却还能答，claude-sonnet-4-0 落到 503 组又有它自己的原因。所以这是一份时间点读数（09:13 和 09:20 各跑一次，结果一致），不能当保险。

当前别名是另一回事——同一时间段里 `gpt-4o`、`gpt-4.1`、`gpt-4.1-mini`、`gpt-4o-mini` 全部 200，距离官方停服还有 18 天。

## 老 ID 在中转上打 8 折是多少钱

下表单位是每百万 Token，价格 = 官方价 × 0.8 默认折扣（Poixe 按官方价 8 折计费，$5 起充）。

| 模型 | 官方价 输入/输出 | 8 折后 输入/输出 | 状态 |
| :--- | ---: | ---: | :--- |
| `gpt-4-0613` | $30 / $60 | **$24 / $48** | 2026-10-23 已退役 |
| `gpt-4-turbo-2024-04-09` | $10 / $30 | $8 / $24 | 2026-10-23 已退役 |
| `gpt-4o-2024-05-13` | $5 / $15 | $4 / $12 | 今天 503 |
| `gpt-4o-2024-08-06` | $2.50 / $10 | $2 / $8 | 2027-01-14 停服 |
| `gpt-4o-mini-2024-07-18` | $0.15 / $0.60 | $0.12 / $0.48 | 2027-01-14 停服 |
| `gpt-3.5-turbo-0125` | $0.50 / $1.50 | $0.40 / $1.20 | 2026-10-23 已退役 |
| `o1` | $15 / $60 | $12 / $48 | 2026-10-23 已退役 |
| `o3-mini` | $1.10 / $4.40 | $0.88 / $3.52 | 今天 200 |
| `claude-haiku-4-5-20251001` | $1 / $5 | $0.80 / $4.00 | 今天 503 |
| `gemini-2.5-flash-lite` | $0.10 / $0.40 | $0.08 / $0.32 | 今天 200 |
| `qwen3-8b` | $0.08 / $0.27 | $0.064 / $0.216 | 今天 503 |
| **`gpt-5.4-mini`** | $0.75 / $4.50 | **$0.60 / $3.60** | 现役 |
| **`gemini-3.8-flash`** | $0.75 / $3.75 | $0.60 / $3.00 | 现役 |
| **`deepseek-v4-flash`** | $0.30 / $1.19 | $0.239 / $0.955 | 现役 |
| **`qwen-plus`** | $0.11 / $0.27 | $0.088 / $0.216 | 现役 |
| **`gpt-6.3-astra`** | $8 / $40 | $6.40 / $32 | 现役 |

并排看，「老模型因为旧所以便宜」这个直觉直接崩了：

- `gpt-4-0613` 折后 $24 输入 / $48 输出，是 gpt-5.4-mini 输入价的 **40 倍**、输出价的 **13.3 倍**；连今天的顶配 gpt-6.3-astra（输入 $6.40）都比它便宜 3.75 倍。
- `gpt-3.5-turbo-0125` 输出 $1.20，是 qwen-plus（$0.216）的 **5.6 倍**。
- `o1` 输出 $48，是 gpt-5.2（$11.20）的 **4.3 倍**。
- 真正便宜的老模型都是小号：gemini-2.5-flash-lite（$0.08 / $0.32）、qwen3-8b、doubao-1-5-lite（$0.032 / $0.064）、gpt-4o-mini。而现役小模型基本把它们全盖住了——deepseek-v4-flash $0.239 / $0.955 就能有 2026 年的水平。

## 别名、快照，以及该钉哪个

别名（`gpt-4o`）跟着官方当前提供的版本走，快照（`gpt-4o-2024-08-06`）才是带着停服日期的那一个。在中转上两者都只是 `/v1/models` 里的字符串，而上游不再接单之后，那份列表还会继续挂着这些老字符串——那 34 个 503 就是它在实际调用里的样子。

如果看老模型只是为了便宜，上面的数字说明现役小模型更便宜、也更可用。如果是为复现性钉死快照，先翻一下弃用表：gpt-4o / 4.1 系列只剩 18 天，官方给的替代是 gpt-6-luna。2027-01-14 之后还要跑的东西，最好在那之前换掉，并且换完再测一次——厂商停服之后中转可能还能路由一阵子，也可能某天直接断掉。

## 参考来源

- OpenAI API deprecations（停服日期与替代模型）：https://developers.openai.com/api/docs/deprecations
- Poixe 模型列表：https://api.poixe.com/v1/models（188 个 ID，2026-12-27 09:05 CST 抓取）
- Poixe 价格接口：https://backend.poixe.com/api/tool/price_v2（2026-12-27 09:07 CST 抓取；`price_config` × `level_config` 0.8）
- Poixe 定价与充值：https://poixe.com/pricing —— 官方价 8 折，$5 起充
- 实测：46 个老 ID + 6 个现役别名，各一条 `POST /v1/chat/completions`，2026-12-27 09:13–09:35 CST
