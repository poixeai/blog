---
title: "2026 年写代码最便宜的 LLM API：10 个模型比价，官方价 8 折后一个月花多少钱"
pubDatetime: 2026-12-17T09:10:00Z
modDatetime: 2026-12-17T09:10:00Z
description: "2026 年 12 月写代码最便宜的 LLM API 实测比价：gpt-5-nano 每百万 tokens 输入 $0.04、输出 $0.32，claude-haiku-5-5 为 $0.08/$0.40（Poixe AI 官方价 8.0 折）。附 10 个模型 ID 的价格表，以及每月 5000 万输入 + 500 万输出到底要多少钱。"
tags: [pricing, coding-agents, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/cheapest-llm-api-coding-cover.png"
---

![OpenAI API 定价页的旗舰模型价格表](../../../assets/images/blog/cheapest-llm-api-coding-cover.png)

*OpenAI 官方 API 定价页（Standard、短上下文），2026-12-17 抓取：gpt-6.3-astra $8.00 / $40.00，gpt-6.2-sol $2.00 / $10.00，gpt-6.1-terra $1.00 / $5.00，gpt-6-luna $0.10 / $0.50，单位是每百万 tokens。来源：developers.openai.com。*

「写代码最便宜的 LLM API」不是一个数字，而是一张价格表加一个用量。下面把 2026 年 12 月 17 日 Poixe AI 上的便宜档拉出来：官方美元标价、平台 **8.0 折** 之后的价格，以及每个模型跑一个月普通编码 Agent 流量要花多少钱。

## 所有数字背后的规则

Poixe AI 每个付费模型都按 **官方标价 × 0.8** 计费（就是页面上的 8.0 折），预充值余额起充 **$5**。2026-12-17 实测 `GET https://api.poixe.com/v1/models` 返回 **186 个模型 ID**。同一个 Key 支持 Chat Completions、Responses 和 Anthropic Messages 三种协议（Anthropic 的 base 是 `https://api.poixe.com/`，不带 `/v1`），单次请求 120 秒超时。

所以算账很简单：拿厂商自己的价格页乘以 0.8。下表的官方价都来自各厂商定价页，并在同一天和 Poixe 价格页核对过。

## 便宜档排名

| 模型 ID | 官方价 输入 / 输出 | Poixe 8 折 输入 / 输出 | 每月 5000 万输入 + 500 万输出 |
|---|---|---:|---:|
| `gpt-5-nano` | $0.05 / $0.40 | $0.04 / $0.32 | $3.60 |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 | $6.00 |
| `gpt-6-luna` | $0.10 / $0.50 | $0.08 / $0.40 | $6.00 |
| `gpt-5.4-nano` | $0.20 / $1.25 | $0.16 / $1.00 | $13.00 |
| `gpt-5.1-codex-mini` | $0.25 / $2.00 | $0.20 / $1.60 | $18.00 |
| `gpt-5.4-mini` | $0.75 / $4.50 | $0.60 / $3.60 | $48.00 |
| `kimi-k2.7-code` | $0.95 / $4.00 | $0.76 / $3.20 | $54.00 |
| `claude-sonnet-5-5` | $2.00 / $10.00 | $1.60 / $8.00 | $120.00 |
| `gpt-5.3-codex` | $1.75 / $14.00 | $1.40 / $11.20 | $126.00 |
| `gpt-6.3-astra` | $8.00 / $40.00 | $6.40 / $32.00 | $480.00 |

单位是美元每百万 tokens，输入 / 输出。这些 ID 都在 186 个模型列表里。「每月」一列按 5000 万输入 + 500 万输出、不算缓存命中估算，大概是一个开发者每天用编码 Agent 几轮、一周几百次调用的量。

## 一个编码月要花多少

这个量级下，便宜档不是零头，它就是账单本身：`gpt-5-nano` **$3.60**（官方价 $4.50），`claude-haiku-5-5` 或 `gpt-6-luna` **$6.00**（官方价 $7.50），`gpt-5.1-codex-mini` **$18.00**（官方价 $22.50），`claude-sonnet-5-5` **$120.00**（官方价 $150.00），`gpt-6.3-astra` **$480.00**（官方价 $600.00）。

8 折在每一行都一样。行与行之间 30 到 130 倍的差距是模型档位造成的，不是平台选谁的问题。旗舰模型重度跑一个月，够 nano 档跑好几年。

## 三个会改变总价的细节

1. **Haiku 5.5 按提示长度分档计价。** 输入 10 万 tokens 以内是 $0.10 / $0.50；超过就跳到官方 $0.50 / $2.50，也就是 Poixe 上 $0.40 / $2.00。一个 12 万 tokens 的 Agent 提示，能让这 $6.00 的月账单变成 $30.00。
2. **缓存命中比标价更值得看。** DeepSeek 的 `deepseek-flash` 高峰 $0.30 / $1.20，错峰只要一半（$0.15 / $0.60），缓存命中低到 $0.003–$0.006 每百万。高峰是 UTC 周一至周五 01:00–04:00 和 06:00–10:00。`deepseek-flash` 和 `deepseek-v4-pro` 都在 186 个模型里；因为 DeepSeek 按时段计价，实际价格以 poixe.com/pricing 的 DeepSeek 行为准。
3. **Codex 系列不是同一档价。** `gpt-5.1-codex-mini` 是 $0.20 / $1.60，`gpt-5.3-codex` 是 $1.40 / $11.20，输入输出都差 7 倍。大模型那档留给重构，别用在跑测试的循环里。

## 什么活用什么模型

- **批量改文件、总结代码、搭脚手架：** `gpt-5-nano` 或 `gpt-5.4-nano`。Agent 循环里输出价最伤钱包，这两行的输出价是 $0.32 和 $1.00。
- **工具调用循环：** `gpt-5.1-codex-mini`（$0.20 / $1.60），或者提示稳定在 10 万 tokens 以内时用 `claude-haiku-5-5`。
- **跨文件重构：** `claude-sonnet-5-5` 或 `gpt-6.2-sol`，都是 $1.60 / $8.00；用 Codex CLI 的话选 `gpt-5.3-codex`。
- **硬骨头调试：** `gpt-6.3-astra`（$6.40 / $32.00），当升级手段用，不要当日常默认。

## 三步换过去

任何 OpenAI 兼容客户端填 `https://api.poixe.com/v1`，粘贴 `poixe.com/token` 里生成的 Key，模型名照表填（`gpt-5-nano`、`claude-haiku-5-5`、`kimi-k2.7-code`）。Claude Code 用 Anthropic 的 base `https://api.poixe.com`，不带 `/v1`。先拿 `/v1/models` 对一下模型 ID 再怀疑模型——拼错了只会返回 model not found，不会自动降级。

![DeepSeek 官方 Models & Pricing 页的高峰 / 错峰价格表](../../../assets/images/blog/cheapest-llm-api-coding-2.png)

*DeepSeek 官方价格表，2026-12-17 抓取：deepseek-flash 错峰 $0.15 / $0.60、高峰 $0.30 / $1.20，缓存命中低至 $0.003。来源：api-docs.deepseek.com。*

## 参考来源

- OpenAI 官方 API 定价：https://developers.openai.com/api/docs/pricing
- Anthropic Claude 定价：https://platform.claude.com/docs/en/about-claude/pricing
- Kimi 模型推理定价：https://platform.kimi.ai/docs/pricing/chat
- DeepSeek Models & Pricing：https://api-docs.deepseek.com/quick_start/pricing
- Poixe AI 价格页（8.0 折）：https://poixe.com/pricing
- Poixe AI 文档 — 价格与计费：https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe AI 文档 — Base URL：https://docs.poixe.com/en/api-reference/introduction/base-url
- 模型列表：https://api.poixe.com/v1/models（186 个，2026-12-17 实测）
