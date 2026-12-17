---
title: "DeepSeek API 价格 vs Claude（2026）：峰谷时段、缓存命中与每百万 Token 实价"
pubDatetime: 2026-12-17T15:10:00Z
modDatetime: 2026-12-17T15:10:00Z
description: "DeepSeek API 价格表（峰值/谷时两档）和 Claude 统一价逐项对比，算一遍每天 1000 万 Token 的编程 Agent 账单，以及接入 Poixe AI 官方价 8 折之后差多少。"
tags: [deepseek, claude-api, pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/deepseek-vs-claude-api-price-cover.png"
---

![DeepSeek API Docs 的 Models & Pricing 页面，包含 deepseek-flash 和 deepseek-v4-pro 两列价格](../../../assets/images/blog/deepseek-vs-claude-api-price-cover.png)

*截图：DeepSeek API Docs，Models & Pricing，2026-12-17 抓取。价格单位是美元 / 百万 Token。*

「DeepSeek 便宜、Claude 贵」在 2026 年 12 月只对了一半。DeepSeek 每个模型按**时段**给两个价，Claude 只有一个价；而且 Claude 现在最便宜的那个模型，输出价还比 DeepSeek 的旗舰低。下面两张价格表都来自厂商自己的定价页，核对时间 **2026 年 12 月 17 日**，后面再算一个真实编程 Agent 一天要花多少钱。

## DeepSeek API 价格：峰值、谷时两档

DeepSeek 目前只挂两个模型：`deepseek-flash`（现在由 DeepSeek-V4.1-Flash-1214 提供服务）和 `deepseek-v4-pro`。每个都有高峰价和谷时价，谷时正好是高峰的一半。

| 每百万 Token | deepseek-flash 谷时 | deepseek-flash 高峰 | deepseek-v4-pro 谷时 | deepseek-v4-pro 高峰 |
|---|---|---|---|---|
| 输入（缓存命中） | $0.003 | $0.006 | $0.022 | $0.044 |
| 输入（缓存未命中） | $0.15 | $0.30 | $0.66 | $1.32 |
| 输出 | $0.60 | $1.20 | $1.98 | $3.96 |

同一页上还有三个细节比价格本身更重要：

- **高峰时段是 UTC 01:00–04:00 和 06:00–10:00，周一到周五**（北京时间 09:00–12:00、14:00–18:00）。其余所有时间——包括周末和中国法定节假日——都算谷时。
- **模型名是 `deepseek-flash`**。旧名 `deepseek-v4-flash` 还能用，按 Flash 的价计费。两个模型都是 100 万 Token 上下文、最多 38.4 万 Token 输出；视觉输入只有 `deepseek-flash` 支持。
- **并发上限差很多**：`deepseek-flash` 是 2500，`deepseek-v4-pro` 只有 500。

## Claude API 价格：统一价，缓存另算

Anthropic 现在这条产品线没有分时段计价，影响账单的主要是缓存和 prompt 长度。

| 每百万 Token | 输入 | 缓存命中 | 输出 |
|---|---|---|---|
| Claude Fable 5.2 | $8.00 | $0.20 | $40.00 |
| Claude Opus 5.5 | $4.00 | $0.20 | $20.00 |
| Claude Sonnet 5.5 | $2.00 | $0.10 | $10.00 |
| Claude Haiku 5.5（prompt ≤100K） | $0.10 | $0.01 | $0.50 |

缓存读取按输入价的 0.025 倍（Fable 5.2）或 0.05 倍（Opus 5.5、Sonnet 5.5）计。Haiku 5.5 是阶梯价：单次请求的 prompt 超过 10 万输入 Token，整个请求都按 $0.50 输入 / $2.50 输出计。Batch API 输入输出都打五折。

## DeepSeek API 价格 vs Claude：只看输出 Token

Agent 的账单大头是输出，所以把输出这一列单独拎出来，按每百万 Token 从便宜到贵排：

| 模型 | 档位 | 输出 / 百万 Token |
|---|---|---|
| Claude Haiku 5.5 | 统一价 | $0.50 |
| deepseek-flash | 谷时 | $0.60 |
| deepseek-flash | 高峰 | $1.20 |
| deepseek-v4-pro | 谷时 | $1.98 |
| deepseek-v4-pro | 高峰 | $3.96 |
| Claude Sonnet 5.5 | 统一价 | $10.00 |
| Claude Opus 5.5 | 统一价 | $20.00 |
| Claude Fable 5.2 | 统一价 | $40.00 |

这张表有两个反直觉的地方。Claude Haiku 5.5 输出 $0.50，比 `deepseek-flash` 连谷时价（$0.60）都便宜，更别说高峰的 $1.20。而 `deepseek-v4-pro` 高峰 $3.96，只比 Sonnet 5.5 便宜 2.5 倍左右，不是一个数量级的差距。DeepSeek 真正的优势是对 Sonnet、Opus、Fable 这几档，不是对 Claude 最小的模型。

## 算一天账：编程 Agent 的真实用量

假设一天的用量是：**输入 1000 万 Token（其中 800 万缓存命中、200 万未命中），输出 50 万 Token**。按上面两张表逐行算（8 × 缓存命中价 + 2 × 未命中价 + 0.5 × 输出价）：

| 模型 | 每天成本（美元） |
|---|---|
| Claude Haiku 5.5 | $0.53 |
| deepseek-flash 谷时 | $0.62 |
| deepseek-flash 高峰 | $1.25 |
| deepseek-v4-pro 谷时 | $2.49 |
| deepseek-v4-pro 高峰 | $4.97 |
| Claude Sonnet 5.5 | $9.80 |
| Claude Opus 5.5 | $19.60 |
| Claude Fable 5.2 | $37.60 |

在这个量级下，`deepseek-flash` 峰谷两档一天差 $0.63。对一个开发者来说是小钱，对每天跑上千次这种任务的批处理就是真金白银。

## 换成 8.0 折的中转网关怎么算

Poixe AI 把两家的模型放在同一个 Key 下，所有上架模型统一按 **8.0 折**计费，也就是官方列表价 × 0.8。折后价格：

| 模型 | 官方 输入 / 输出 | Poixe AI 输入 / 输出 |
|---|---|---|
| Claude Fable 5.2 | $8.00 / $40.00 | $6.40 / $32.00 |
| Claude Opus 5.5 | $4.00 / $20.00 | $3.20 / $16.00 |
| Claude Sonnet 5.5 | $2.00 / $10.00 | $1.60 / $8.00 |
| Claude Haiku 5.5 | $0.10 / $0.50 | $0.08 / $0.40 |
| deepseek-flash | $0.30 / $1.20（高峰） | 约 $0.24 / $0.96 |
| deepseek-v4-pro | $1.32 / $3.96（高峰） | 价格页标 8.0 折 |

付钱之前注意三点：

- **网关对每个 DeepSeek 模型只显示一个价，不分峰谷。** 它的 DeepSeek 行是按高峰价换算的，夜里不会自动再打折。
- **网关行可能比厂商晚一步更新。** DeepSeek 12 月中旬才更新 V4.1-Flash 和价格表，下单前去看 [poixe.com/pricing](https://poixe.com/pricing) 上那一行的当天数字。
- 同一个余额覆盖 Chat Completions、Responses、Anthropic Messages 三套协议。Claude Code 把 `ANTHROPIC_BASE_URL` 指向 `https://api.poixe.com`（不带 `/v1`）；OpenAI 格式的客户端用 `https://api.poixe.com/v1`。最低 $5 起充，请求 120 秒超时，186 个模型里有 106 个可以免费用、带每日额度。

## 怎么选

- **批量分类、抽取、摘要，预算优先：** Claude Haiku 5.5 或 `deepseek-flash` 谷时，上面那个用量一天都在半美元上下。
- **长链路编程 Agent：** Sonnet 5.5 或 Opus 5.5，一天差的那 $8–$16 比一次任务失败重跑的成本低。
- **100 万 Token 长上下文：** DeepSeek 的 100 万上下文、38.4 万输出，输入 $0.30–$1.32。
- **批量跑夜班任务：** 直连 DeepSeek 就避开 UTC 01:00–04:00 和 06:00–10:00（工作日），其余时间整段按谷时半价算。

## 参考来源

- DeepSeek API 文档，Models & Pricing：https://api-docs.deepseek.com/quick_start/pricing（2026-12-17 核对）
- Anthropic Claude 官方价格页：https://platform.claude.com/docs/en/about-claude/pricing（2026-12-17 核对）
- Poixe AI 价格页：https://poixe.com/pricing
- Poixe AI 计费文档：https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe AI 模型列表：https://api.poixe.com/v1/models
- Poixe AI 免费模型与额度：https://poixe.com/products/free
