---
title: "OpenRouter 平替怎么选：5.5% 手续费到底多花多少钱，2026 年 5 个替代方案对比"
pubDatetime: 2026-12-17T01:08:00Z
modDatetime: 2026-12-17T01:08:00Z
description: "OpenRouter 按厂商原价计费，买额度时另收 5.5%（Standard）或 8%（Business）。2026 年 5 个方案——官方价 8 折的中转、零加价网关、自建网关和 BYOK——手续费、免费额度和一笔账算给你看。"
tags: [openrouter, pricing, api-gateway, comparison]
draft: false
ogImage: "../../../assets/images/blog/openrouter-alternatives-pricing.png"
---

![OpenRouter 定价页套餐对比表](../../../assets/images/blog/openrouter-alternatives-pricing.png)

*OpenRouter 定价页（2026-12-17 实拍）：Standard 收 5.5% 平台费，Business 8%，Free 档只有 25+ 个免费模型、每天 50 次请求。*

OpenRouter 本身没大毛病，对用得多的人来说只有一个软肋：推理按厂商官方价透传，一分不加，但你买额度时要交平台费。官方 FAQ 写得很清楚——**Standard 5.5%、Business 8%，不是按请求收，是买额度时收**。如果你每个月真的在 token 上花钱，所谓「平替」通常就两个方向：让每个 token 更便宜，或者干脆不交平台费。

这篇不是之前那篇 [OpenRouter vs Poixe 逐项比价](https://poixeai.github.io/blog/posts/zh/openrouter-vs-poixe-ai-2026/) 的重复，而是清单视角：5 个方案，各自到底收多少钱，分别解决什么问题。

## 先把 5.5% 算明白

| 套餐 | 平台费 | 模型 | 免费额度 |
|---|---|---|---|
| Free | 无 | 25+ 个免费模型、4 家免费厂商 | 每天 50 次请求 |
| Standard | 买额度时收 5.5% | 700+ 模型、100+ 厂商 | 免费模型 20 次/分、50 次/天（充值满 $10 后升到 1,000 次/天） |
| Business | 买额度时收 8% | 700+ 模型 | 同样的上限，额度更高 |
| Enterprise | 可谈折扣 | 700+ 模型 | 定制 |

两个会改变算式的细节：

- **免费额度跟充值挂钩。** 定价页写明免费模型限制在每分钟 20 次、每天 50 次，「账户累计充值满 $10 后升到每天 1,000 次」。
- **BYOK 有一段免费区。** 带自己的厂商 Key 走 OpenRouter，每月前 $25,000 官方价推理不收平台费，超出部分收 5%。

所以 Standard 档刷卡充 $100 额度，实际付 $105.50，拿到 $100 可用余额。这就是要拿去对比的数字。

## 5 个替代方案，按你想解决的问题分

| 方案 | 是什么 | 你付多少 | 免费额度 | 适合谁 |
|---|---|---|---|---|
| **Poixe AI** | 聚合中转，一把 Key 兼容 4 种文本协议 | 所有上架模型官方价 × 0.8（便宜 20%），$5 起充 | 186 个模型里约 106 个可加 `:free` 后缀免费调，有每日配额 | 想在 GPT / Claude / Gemini 上按 token 省钱 |
| **Vercel AI Gateway** | 带 Credits 的网关，零加价 | 厂商原价，token 不收平台费 | 每月 $5 额度，仅限部分模型，不支持 BYOK | 已经用 Vercel 的前端/Next.js 团队 |
| **Cloudflare AI Gateway** | 控制层：分析、日志、缓存、限流、路由与回退 | 自己带厂商 Key、自己付厂商；网关在所有 Cloudflare 套餐里都可用 | 随 Cloudflare 账户提供 | 给现有 Key 前面加缓存、可观测和回退 |
| **LiteLLM** | 开源自建网关 | 厂商账单 + 自己的服务器和运维 | 无，它是软件 | 要完全控制、内部统一策略 |
| **留在 OpenRouter 用 BYOK** | 带自己的 Key 继续用 OpenRouter | 原价；每月前 $25k 免平台费，之后 5% | 同样的免费模型上限 | 离不开 100+ 厂商和路由能力 |

## 一笔账：每月 $50 的推理

假设一个月在 Claude Sonnet 5.5（输入 $2 / 输出 $10 每百万 token）上花掉 $50 官方价：

| 渠道 | 实付 | 说明 |
|---|---|---|
| 厂商直连 | $50.00 | 官方价 |
| OpenRouter Standard | $52.75 | $50 推理 + 买额度时 5.5% |
| Vercel AI Gateway | $50.00 | 零加价，Credits 按原价 |
| Poixe AI | $40.00 | 上架模型官方价 8 折 |

换成一次具体任务——同一个模型 100 万输入 token 加 20 万输出 token（官方价 $4.00）：OpenRouter $4.22，Vercel $4.00，Poixe $3.20。

两个照抄自家对比文的提醒：各平台模型 ID 写法不同；例外也确实存在。DeepSeek 系列在之前的快照里，OpenRouter 的挂牌价有时比 Poixe 的 8 折还低，所以要比就比你要跑的那个具体模型，别比谁家 logo 更好看。

## 免费额度横向对比

| | OpenRouter Free | Poixe AI | Vercel AI Gateway |
|---|---|---|---|
| 免费额度 | 25+ 个免费模型；50 次/天、20 次/分；充 $10 后 1,000 次/天 | 186 个模型里约 106 个可加 `:free`，按模型每日配额 | 每月 $5 额度 |
| 要不要先充钱 | 想提日上限就要 | 不用，免费模型随时可用 | 月额度用完就要 |
| 模型范围 | Free 档 25+，Standard 700+ | 上架 186 个，约 106 个免费 | 免费档只有部分模型，付费档全量 |

如果你主要是拿 agent 和各种模型乱试、暂时不想花钱，106 个能加 `:free` 的模型比每天 50 次更耐用。如果你要的是 100+ 厂商的供应商路由、而且本来就在付 Vercel 的钱，走网关更省事。

![Vercel AI Gateway 定价文档](../../../assets/images/blog/openrouter-alternatives-vercel.png)

*Vercel 的 AI Gateway 定价文档（2026-12-17 实拍）：token 不收加价、不收平台费，每月送 $5 额度。*

## 迁移就改三行

上面这些大多兼容 OpenAI Chat Completions，客户端要动的就是 base_url、Key 和模型 ID：

```python
from openai import OpenAI

client = OpenAI(
    api_key="YOUR_POIXE_TOKEN",
    base_url="https://api.poixe.com/v1",
)

r = client.chat.completions.create(
    model="claude-sonnet-5-5",   # 不是 anthropic/claude-sonnet-5.5
    messages=[{"role": "user", "content": "ping"}],
)
```

| OpenRouter 模型 ID | Poixe 模型 ID |
|---|---|
| `anthropic/claude-sonnet-5.5` | `claude-sonnet-5-5` |
| `openai/gpt-6.3-astra` | `gpt-6.3-astra` |
| `google/gemini-4-neon` | `gemini-4-neon` |

跑 Claude Code 的话，Anthropic Messages 的 Base URL 是 `https://api.poixe.com`，**不带 `/v1`**；跑 Codex CLI 用 `https://api.poixe.com/v1`，并且要选支持 Responses 协议的模型。如果主域名在你的网络里不稳定，同一把令牌也能用在文档列出的副接口和备用域名上。

## 到底选哪个

- **每月在 GPT / Claude / Gemini 上花几百美元以上** → 8 折中转吊打零加价网关：原价再收 5.5%，比 0.8 × 原价贵约 32%（$50 推理分别是 $52.75 和 $40）。
- **离不开 100+ 厂商、batch 变体、区域路由** → 离开 OpenRouter 未必划算，用 BYOK 把每月 $25k 以上的手续费砍掉。
- **想给现有 Key 加缓存、限流和日志** → Cloudflare AI Gateway 当控制层用，别当计费层用。
- **Key 不能交给第三方** → 自建 LiteLLM。
- **只是试试** → 先用免费模型，再充最小额度（Poixe $5，OpenRouter 充 $10 解锁每天 1,000 次免费请求），对一遍真实月账单再决定。

## 参考来源

- OpenRouter 定价页（套餐、5.5% / 8% 平台费、免费上限、BYOK 额度）：https://openrouter.ai/pricing
- OpenRouter FAQ（手续费在买额度时收，不按请求收）：https://openrouter.ai/docs/faq
- Vercel AI Gateway 定价（零加价、每月 $5 免费额度、BYOK）：https://vercel.com/docs/ai-gateway/pricing
- Cloudflare AI Gateway 概览（分析、缓存、限流、路由；所有套餐可用）：https://developers.cloudflare.com/ai-gateway/
- LiteLLM GitHub（65,156 star，2026-12-17 核对）：https://github.com/BerriAI/litellm
- Poixe AI 价格页（官方价 → 平台价、8.0 折）：https://poixe.com/pricing
- Poixe AI 免费模型：https://poixe.com/products/free
- Poixe 文档 — 接口地址：https://docs.poixe.com/cn/api-reference/introduction/base-url
- 模型列表：https://api.poixe.com/v1/models（186 个，2026-12-17 核对）
