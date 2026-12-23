---
title: "Gemini 3.8 Flash 明年 1 月 1 日涨价一倍：同一把 Key 能换的 9 个更便宜 API（2026 年 12 月）"
pubDatetime: 2026-12-23T00:20:00Z
modDatetime: 2026-12-23T00:20:00Z
description: "Gemini 3.8 Flash 2027 年 1 月 1 日起官方价翻倍：输入 $0.75 变 $1.50、输出 $3.75 变 $7.50、缓存读取 $0.075 变 $0.15。同一把 Poixe Key 上还有 9 个更便宜的模型——DeepSeek V4 Flash、Gemini 3.5 Flash-Lite、GPT-6.1 Terra、Grok 4.3、Claude Haiku 5.5 等，附官方价、8 折价和一个示例任务的账单。"
tags: [gemini, api-pricing, api-gateway, comparison, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/gemini-3-8-flash-price-increase-alternatives-cover.png"
---

![Poixe AI 文档「模型价格」页：先算官方费用，再应用平台折扣，最后从余额扣除](../../../assets/images/blog/gemini-3-8-flash-price-increase-alternatives-cover.png)

*Poixe AI 文档「模型价格」（2026-12-23 截图）：先按厂商官方价算官方费用，再打平台折扣（8 折），最后从美元余额里扣折后金额。*

**Gemini 3.8 Flash 涨价**落在 2027 年 1 月 1 日，付费档直接翻倍。Google 的 Gemini Developer API 价格页现在还并排印着两列：输入 `$0.75`「through December 31, 2026」、`$1.50`「starting January 1, 2027」；输出 `$3.75` 变 `$7.50`；缓存读取 `$0.075` 变 `$0.15`。Gemini 3.6 Flash 是同一张时间表。

如果你的 Key 本来就指向网关，躲开这轮涨价只需要改一个字符串——请求体里的 `model`。下面 9 个模型今天就在同一把 Poixe Key 上，列出官方价、8 折之后的价格，以及一个示例任务实际扣多少钱。

## 1 月 1 日到底变了什么

| 每百万 Token（官方价） | 2026-12-31 前 | 2027-01-01 起 |
|---|---|---|
| 输入 | $0.75 | **$1.50** |
| 输出（含思考 Token） | $3.75 | **$7.50** |
| 上下文缓存读取 | $0.075 | **$0.15** |
| 缓存存储（每百万 Token 每小时） | $0.50 | **$1.00** |
| Batch | $0.375 / $1.875 | **$0.75 / $3.75** |

两个 Flash 模型的免费层价格页仍写「Free of charge」，翻倍只打付费档。

![Google AI Studio 价格页上的 Gemini 3.5 Flash-Lite：输入 $0.30、输出 $2.50](../../../assets/images/blog/gemini-3-8-flash-price-increase-alternatives-2.png)

*同一张价格页上的 Gemini 3.5 Flash-Lite（2026-12-23）：输入 $0.30、输出 $2.50 每百万 Token，缓存读取 $0.03，没有列 1 月的变动。*

## 同一把 Key 上更便宜的 9 个 ID

单位都是每百万 Token。「8 折」= 官方价的 80%，这是 Poixe AI 的计费方式（官方费用 × 平台折扣）。最后一列是算出来的示例账，不是跑分：**80 万缓存命中输入 + 20 万新输入 + 6 万输出**，按 2026-12-23 价格表的 8 折价计。

| 模型 ID | 官方价 入 / 出 | 8 折 入 / 出 | 示例任务 8 折 |
|---|---|---|---|
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 | $0.046 |
| `gpt-6-luna` | $0.10 / $0.50 | $0.08 / $0.40 | $0.046 |
| `deepseek-v4-flash` | $0.30 / $1.19 | $0.24 / $0.96 | $0.109 |
| `gemini-3.5-flash-lite` | $0.30 / $2.50 | $0.24 / $2.00 | $0.187 |
| `gpt-6.1-terra` | $1.00 / $5.00 | $0.80 / $4.00 | $0.432 |
| `deepseek-v4-pro` | $1.34 / $4.03 | $1.07 / $3.22 | $0.437 |
| `grok-4.3` | $1.25 / $2.50 | $1.00 / $2.00 | $0.448 |
| `kimi-k2.7-code` | $0.96 / $3.97 | $0.77 / $3.18 | $0.466 |
| `gemini-helium` | $1.50 / $7.50 | $1.20 / $6.00 | $0.648 |
| *`gemini-3.8-flash`（1 月 1 日起）* | $1.50 / $7.50 | $1.20 / $6.00 | *$0.696* |
| `gpt-6.2-sol` | $2.00 / $10.00 | $1.60 / $8.00 | $0.864 |
| `claude-sonnet-5-6` | $2.00 / $10.00 | $1.60 / $8.00 | $0.864 |

基准这笔账：0.8 × $0.15 + 0.2 × $1.50 + 0.06 × $7.50 = 官方价 **$0.870**，8 折后 $0.696。换成 DeepSeek V4 Flash：0.8 × $0.006 + 0.2 × $0.2985 + 0.06 × $1.194 = $0.136 → 8 折 **$0.109**，同样 Token 形状大约便宜 6 倍——它的缓存读取只要每百万 $0.006，你越依赖缓存，它领先越多。

怎么选看活，价格不是唯一排序。要同厂平替，Gemini 3.5 Flash-Lite 是 Google 家族里最接近的一档；GPT-6.1 Terra 和 DeepSeek V4 Pro 落在 $1–$1.4 输入区间，输出比涨价后的 Flash 便宜 5 倍上下；Haiku 5.5 和 GPT-6 Luna 是批处理、分类这类任务的底线价。质量侧看博客里的 12 月编程模型横评和每任务成本系列（见文末来源）。

## 换模型就是改一个字段

不用换账号、不用换 base URL。同一把 Key、同一个端点：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gemini-3.5-flash-lite","messages":[{"role":"user","content":"hello"}]}'
```

上线前先对一遍实时列表：`GET https://api.poixe.com/v1/models` 在 2026-12-23 返回 **188 个 ID**，免费页口径约 106 个免费（57%+）。上表 9 个 ID 都在列表里。Claude Code、Codex CLI 改的也是同一个位置——网关三种协议（Chat Completions / Responses / Anthropic Messages）都通。

## 换之前先看三个坑

**1. 8 折不是对抗官方涨价的护身符。** Poixe 的算法是「厂商官方价 × 0.8」，厂商一动，账单跟着动。12-23 的快照里 `gemini-3.6-flash` 已经是 $1.50/$7.50，而 `gemini-3.8-flash` 还在 $0.75/$3.75——同一张表里促销列和常规列并存。别把「网关里现在还是原价」当成 12 月 31 日之后也成立。

**2. 换厂商，缓存账本就变了。** Gemini 把思考 Token 计入输出、缓存存储按小时收费（1 月 1 日起每百万 Token 每小时 $1.00）；GPT 系列则是缓存写入加价，`gpt-6.1-terra` 的缓存写入列 $1.25、输入 $1.00，另有更便宜的 12 小时档。原有的 prompt cache 不会跨厂商带走，切换后的第一天通常最贵。

**3. 单价便宜不等于任务便宜。** 一个爱写长的模型能把省下的单价吃回去——这个月 Kimi K3.2 Flash 的实测就是这样：单价便宜 8 倍，按每任务成本算只剩 2.4 倍。真要换，先按任务记一周 token 再定。

## TL;DR

- Gemini 3.8 Flash、3.6 Flash 2027-01-01 涨价一倍：$1.50/$7.50，缓存读取 $0.15，缓存存储 $1.00/百万 Token/小时。
- 同一把 Poixe Key 上有 9 个更便宜的 ID：`deepseek-v4-flash`、`gemini-3.5-flash-lite`、`gpt-6.1-terra`、`deepseek-v4-pro`、`grok-4.3`、`kimi-k2.7-code`、`gemini-helium`、`claude-haiku-5-5`、`gpt-6-luna`。
- 一个示例任务（80 万缓存输入 + 20 万新输入 + 6 万输出）：Gemini 3.8 Flash 8 折 $0.696，DeepSeek V4 Flash $0.109，Gemini 3.5 Flash-Lite $0.187。
- 同 Key 同端点，只改 `model`；先用 188 个 ID 的列表核对。

## 参考来源

- [Google AI Studio：Gemini Developer API pricing](https://ai.google.dev/gemini-api/docs/pricing)（2026-12-23 抓取；3.8 Flash `$0.75` 到 12-31、`$1.50` 起 1-1；3.5 Flash-Lite `$0.30/$2.50`）
- [Poixe AI 文档：模型价格](https://docs.poixe.com/cn/docs/models-pricing/pricing) 与 2026-12-23 价格表快照（`price_config` × `level_config` 0.8）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models)（188 个 ID，2026-12-23 核对）与 [价格页](https://poixe.com/pricing)
- [Poixe 博客：Gemini API 2027 年 1 月两次调价](https://poixeai.github.io/blog/posts/zh/gemini-api-pricing-january-2027/)
- [Poixe 博客：Kimi K3.2 Flash 每任务成本](https://poixeai.github.io/blog/posts/zh/kimi-k3-2-flash-cost-per-task/) 与 [2026 年 12 月编程模型横评](https://poixeai.github.io/blog/posts/zh/best-coding-model-december-2026-benchmarks/)
