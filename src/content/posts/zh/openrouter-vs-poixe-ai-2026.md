---
title: "OpenRouter vs Poixe AI 对比：同一批模型，两边价格差多少（2026 年 12 月）"
pubDatetime: 2026-12-16T14:15:21Z
modDatetime: 2026-12-16T14:15:21Z
description: "OpenRouter 按官方原价透传、信用卡充值收 5.5% 手续费；Poixe AI 所有上架模型官方价 8 折。GPT-6、Claude Sonnet 5.5、Gemini 4、DeepSeek V4 逐项对比表。"
tags: [openrouter, pricing, api-gateway, comparison]
draft: false
---

OpenRouter 和 Poixe AI 都是「一个 API Key 调各家模型」。但两边的定价逻辑完全不同，把两个价格页摆在一起算一下，差别其实很直观。

下面数据都在 **2026 年 12 月 16 日**拉取：OpenRouter 的公开 `/api/v1/models` 接口和 FAQ，Poixe AI 的价格页和 `/v1/models`。

## 两种定价模式

| | OpenRouter | Poixe AI |
|---|---|---|
| 模型数量 | `/api/v1/models` 返回 473 个模型 ID（含 `:batch` 变体） | `/v1/models` 返回 186 个模型 |
| 推理定价 | 透传厂商官方价，推理不加价 | 所有上架模型官方美元价 8.0 折（便宜 20%） |
| 充值手续费 | 信用卡充值收 5.5%（最低 $0.80）；加密货币 5%（无最低） | $5 起充；支持支付宝、信用卡、加密货币 |
| 免费额度 | 付费模型无长期免费额度 | 约 106 个模型可免费调用（按日配额） |
| 协议 | OpenAI 兼容 | OpenAI 兼容、Anthropic Messages（Claude Code）、OpenAI Responses（Codex CLI） |

## 价格对比：美元 / 每百万 token（输入 / 输出）

| 模型 | 官方标价 | OpenRouter | Poixe AI（8.0 折） |
|---|---|---|---|
| GPT-6 Astra（`openai/gpt-6-astra`） | $10 / $50 | $10 / $50 | **$8 / $40** |
| GPT-6 Sol（`openai/gpt-6-sol`） | $2 / $10 | $2 / $10 | **$1.60 / $8** |
| GPT-6 Luna（`openai/gpt-6-luna`） | $0.10 / $0.50 | $0.10 / $0.50 | **$0.08 / $0.40** |
| Claude Sonnet 5.5（`anthropic/claude-sonnet-5.5`） | $2 / $10 | $2 / $10 | **$1.60 / $8** |
| Gemini 4 Argon（`google/gemini-4-argon`） | $4 / $20 | $4 / $20 | **$3.20 / $16** |
| Gemini 4 Neon（`google/gemini-4-neon`） | $3 / $15 | $3 / $15 | **$2.40 / $12** |
| DeepSeek V4 Pro（`deepseek/deepseek-v4-pro`） | $1.3433 / $4.0299 | **$0.888 / $1.508** | $1.0746 / $3.2239 |

OpenRouter 价格取自其 models 接口返回的 `pricing`（每 token 单价 × 100 万）；Poixe 价格取自价格页的「官方价 → 平台价」两列。

## 这张表怎么读

**GPT / Claude / Gemini 上，Poixe 的 8.0 折就是实打实比官方价和 OpenRouter 低 20%。** 同样一笔账单，差的是两成。

**OpenRouter 要把充值手续费算进去才对等。** 官方 FAQ 写明：PayGo Standard 用信用卡买额度收 5.5%（最低 $0.80），加密货币收 5%（无最低）。刷卡充 $100 额度实际付 $105.50，相当于在你充进去的钱上多加约 5.5%。

**这次快照里 DeepSeek 是例外。** OpenRouter 的 `deepseek/deepseek-v4-pro` 挂牌 $0.888 / $1.508，比 Poixe 的 8 折价（$1.0746 / $3.2239）还低；Poixe 显示的官方价是 $1.3433 / $4.0299。不同渠道拿到的上游价格不完全一样，别指望一家在所有模型上都便宜——按你真正要用的那个模型逐项比。

**两边的模型 ID 写法不一样。** OpenRouter 带命名空间和点号（`anthropic/claude-sonnet-5.5`），Poixe 是不带前缀的连字符写法（`claude-sonnet-5-5`）。迁移或双写配置前先做好映射。

## 怎么选

- **要模型最全、供应商路由、批量变体** → OpenRouter 473 个模型的清单更大。
- **想在 GPT / Claude / Gemini 上更便宜、先用免费额度验证、支付宝充值** → Poixe 8.0 折 + 约 106 个免费模型 + $5 起充。
- **跑编程 Agent** → 两边都兼容 OpenAI 协议；Poixe 另外把 Anthropic Messages（Claude Code）和 Responses（Codex CLI）的接入也写在同一把 Key 下。

不管用哪家：先充最低额度，用你真正要用的模型 ID 跑一次冒烟测试，再对比实际账单。

## 参考来源

- OpenRouter FAQ（定价与手续费：信用卡 5.5% / 加密货币 5%；推理透传不加价）：https://openrouter.ai/docs/faq
- OpenRouter 模型接口（473 个模型与每 token 价格，2026-12-16 快照）：https://openrouter.ai/api/v1/models
- Poixe AI 价格页（官方价与 8.0 折，2026-12-16 快照）：https://poixe.com/pricing
- Poixe AI 模型列表：https://api.poixe.com/v1/models
- Poixe AI 免费模型：https://poixe.com/products/free
