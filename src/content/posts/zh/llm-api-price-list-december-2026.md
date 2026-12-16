---
title: "2026 年 12 月 API 价格表：15 个主力模型，官方价 8 折"
pubDatetime: 2026-12-16T13:55:53Z
modDatetime: 2026-12-16T13:55:53Z
description: "GPT-6、Claude Sonnet 5.5、Gemini 4、DeepSeek V4 现在每百万 token 多少钱：官方标价 vs Poixe AI 的 8.0 折，一张表看完。"
tags: [pricing, api-gateway, free-models]
draft: false
ogImage: "../../../assets/images/blog/llm-price-list-cover.png"
---

![Poixe AI 价格页：每行都是 8.0 折](../../../assets/images/blog/llm-price-list-cover.png)

*截图：Poixe AI 价格页，2026-12-16 抓取（ChatGPT 分组）。*

下面这张表是 **2026 年 12 月 16 日**当天的价格快照，直接取自 Poixe AI 价格页。所有上架模型都标着同一个 **8.0 折**——也就是官方美元标价的 80%（便宜 20%），单位是美元 / 每百万 token：

| 模型 | 官方 输入 / 输出 | Poixe AI 输入 / 输出 |
|---|---|---|
| gpt-6-astra | $10.00 / $50.00 | $8.00 / $40.00 |
| gpt-6-sol | $2.00 / $10.00 | $1.60 / $8.00 |
| gpt-6-luna | $0.10 / $0.50 | $0.08 / $0.40 |
| gpt-5.5 | $5.00 / $30.00 | $4.00 / $24.00 |
| gpt-5.4-nano | $0.20 / $1.25 | $0.16 / $1.00 |
| claude-sonnet-5-5 | $2.00 / $10.00 | $1.60 / $8.00 |
| claude-sonnet-5 | $3.00 / $15.00 | $2.40 / $12.00 |
| claude-sonnet-4-6 | $3.00 / $15.00 | $2.40 / $12.00 |
| gemini-4-argon | $4.00 / $20.00 | $3.20 / $16.00 |
| gemini-4-neon | $3.00 / $15.00 | $2.40 / $12.00 |
| gemini-3.7-flash | $0.75 / $3.75 | $0.60 / $3.00 |
| grok-3 | $3.00 / $15.00 | $2.40 / $12.00 |
| grok-3-fast | $5.00 / $25.00 | $4.00 / $20.00 |
| deepseek-v4-pro | $1.3433 / $4.0299 | $1.0746 / $3.2239 |
| deepseek-v4-flash | $0.4478 / $1.3433 | $0.3582 / $1.0746 |

## 怎么看这张表

- **不是倍率游戏**：折扣直接乘在官方标价上，`官方价 × 0.8`。所以 `gpt-6-astra` 是 $10.00 → $8.00 输入、$50.00 → $40.00 输出。
- **单位统一**：美元 / 1M tokens，输入 / 输出，与厂商公布的计价单位一致。
- **一个 Key 三种协议**：同一份余额可走 OpenAI 兼容 Chat Completions、Anthropic Messages（Claude Code）和 OpenAI Responses（Codex CLI）。
- **DeepSeek 为什么有四位小数**：官方标价本身是四位小数，平台按 0.8 精确折算，没有取整。

## 另一条便宜的路：106 个免费模型

除了付费价目表，平台一共上架 **186 个模型**，其中 **106 个可免费调用**（覆盖率超 57%）。免费对话模型用 `:free` 后缀，配小额度配额（大杯 5–20 次/天，小杯 50–1,000 次/天，另有 Claude Code / Codex CLI 的 CLI2API 免费资源），适合在充值前先验证客户端。

## 开始用需要什么

| 项目 | 说明 |
|---|---|
| 起充门槛 | $5 |
| 支付方式 | 支付宝、信用卡、加密货币 |
| 免费额度 | 约 106 个模型，按日配额 |
| 平台折扣 | 所有上架模型 8.0 折 |
| 模型列表 | 186 个，见 `api.poixe.com/v1/models` |

## 做预算前先核对

价格会随厂商发版变化——这张表是快照，不是合同。真正充值前请打开 [poixe.com/pricing](https://poixe.com/pricing)，核对你要调用的那个模型 ID 所在行（折扣列就写在价格旁边）。模型 ID 也要看准：`claude-sonnet-5-5` 不是 `claude-sonnet-5`。

![Poixe AI 价格表行：官方价与平台价](../../../assets/images/blog/llm-price-list-rows.png)

*截图：Poixe AI 价格页表格行（2026-12-16）。*

## 参考来源

- Poixe AI 价格页（2026-12-16 快照）：https://poixe.com/pricing
- Poixe AI 免费模型与配额：https://poixe.com/products/free
- Poixe AI 模型列表（`/v1/models`，186 个模型）：https://api.poixe.com/v1/models
- Poixe AI 文档：https://docs.poixe.com
