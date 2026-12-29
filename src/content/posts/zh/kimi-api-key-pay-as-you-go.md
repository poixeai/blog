---
title: "Kimi API Key 怎么拿：按量计费平台 $1 起充、限流档位与五档推理强度（2026）"
pubDatetime: 2026-12-29T21:25:00Z
modDatetime: 2026-12-29T21:25:00Z
description: "Kimi API 平台不是 Kimi Code 会员。Key 在哪创建、base_url 怎么写、$1 最低充值怎么换 $5 代金券、六个限流档位表、K3.2 Flash 每百万 Token 多少钱，以及和 8 折中转的差价。"
tags: [kimi, api-key, pricing, moonshot]
draft: false
ogImage: "../../../assets/images/blog/kimi-api-key-pay-as-you-go-cover.png"
---

![Kimi 开放平台文档「Recharge and Rate Limiting」页面的六档限流表格](../../../assets/images/blog/kimi-api-key-pay-as-you-go-cover.png)

*Kimi 的「充值与限流」文档页，2026 年 12 月 30 日（CST）截图。档位由累计充值金额决定。*

现在市面上有两种东西都叫「Kimi API Key」。一种跟着 Kimi Code 会员走，按月订阅，只能用在编程相关的接口；另一种是 Kimi API 开放平台的按量计费 Key，先充值余额、按百万 Token 扣费。这篇只说第二种：怎么拿、最低充多少、这笔余额能买什么。

## 先说清楚：平台 Key 不是会员 Key

Kimi API 开放平台（platform.kimi.ai）是纯按量计费，没有订阅套餐——月之暗面自己的产品对比文档写得很明确。Kimi Code 是另一个产品，有自己的 Key 和专属 base URL，配置方法见[Kimi Code API Key 怎么拿](https://poixeai.github.io/blog/posts/zh/kimi-code-api-key/)。如果你只是想在脚本、Agent 或者 Claude Code 里调用 `kimi-k3.2-flash`，需要的是平台 Key。

## Key 在哪创建

1. 登录 https://platform.kimi.ai/，进控制台的 **API Keys** 页面：https://platform.kimi.ai/console/api-keys
2. 新建一个 Key 并立刻复制，页面不会长期展示完整明文。
3. 存进环境变量，不要写进代码：

```bash
export MOONSHOT_API_KEY="YOUR_KIMI_API_KEY"
```

4. 客户端 base_url 填 `https://api.moonshot.ai/v1`：

```python
base_url="https://api.moonshot.ai/v1"
```

5. 模型 ID 从当前列表里选：`kimi-k3.2-flash`、`kimi-k3.1-pro`、`kimi-k3.1-pro-highspeed`、`kimi-k3`。

同一个 Key 在 Chat Completions、Responses、Messages 三种接口和 OpenAI / Anthropic SDK 上都能用，已有的 Claude Code 或 Codex 配置只要换 base URL、Key 和模型名。

## $1 起充，累计 $5 送 $5 代金券

新账号必须先有余额才能调通，最低充值 **$1**——比大多数中转站 $5 的门槛低。月之暗面还有一个活动：累计充值达到 **$5** 时会收到 **$5 代金券**。代金券本身不计入累计充值，所以这 $5 不会把你直接推进下一档。

对第一次测试的人来说账更划算：充 $5 拿到 $5 余额，再加 $5 代金券，等于 $5 换 $10 的可用额度。

## 限流档位跟着充值总额走

限流按账号累计充值金额分档，这是 Kimi 文档里的现行表格：

| 用户等级 | 累计充值 | 并发 | RPM | TPM | TPD | Web Search QPS |
|---|---:|---:|---:|---:|---:|---:|
| Tier 0 | $1 | 1 | 3 | 500,000 | 1,500,000 | 1 |
| Tier 1 | $10 | 15 | 100 | 2,000,000 | 不限 | 3 |
| Tier 2 | $20 | 40 | 100 | 3,000,000 | 不限 | 5 |
| Tier 3 | $100 | 50 | 200 | 3,000,000 | 不限 | 10 |
| Tier 4 | $1,000 | 60 | 200 | 4,000,000 | 不限 | 20 |
| Tier 5 | $3,000 | 100 | 300 | 5,000,000 | 不限 | 50 |

比数字更重要的四个细节：

- **所有模型共用一份额度。** 文档写明限流在所有模型之间共享，后台批量任务会把交互式会话的额度吃掉。
- **限流按 `max_completion_tokens` 预扣，** 不是按实际输出算。你设了 64k 输出上限、实际只回 300 Token，这次请求照样按 64k 计。不设这个字段则按模型默认值计。对 Tier 0 来说这是实打实的天花板：一次 1M 上下文的请求就吃掉每日 1.5M TPD 的大半。
- **429 会带响应头**，`X-RateLimit-Limit`、`X-RateLimit-Remaining`、`X-RateLimit-Reset`，退避重试读这三个值就行。
- **单次请求最长 2 小时。** 超过会返回 504。

## 每百万 Token 的官方价

![Kimi 平台 Model Inference Pricing 页面的 K3 与 K2 价格表](../../../assets/images/blog/kimi-api-key-pay-as-you-go-2.png)

*Kimi 的模型推理定价页，2026 年 12 月 30 日（CST）截图。单位：美元/百万 Token，不含税。*

| 模型 | 输入 | 输出 | 缓存命中 | 缓存写入 5m / 1h |
|---|---:|---:|---:|---:|
| `kimi-k3.2-flash` | $0.30 | $1.20 | $0.006 | $0.30 / $0.60 |
| `kimi-k3.1-pro` | $2.00 | $10.00 | $0.20 | $2.00 / $4.00 |
| `kimi-k3.1-pro-highspeed` | $4.00 | $20.00 | $0.20 | $4.00 / $8.00 |
| `kimi-k3` | $3.00 | $15.00 | $0.30 | $3.00 / $6.00 |

上下文缓存自动开启，默认 TTL 5 分钟，缓存写入单独计费；命中缓存的输入价只有正常输入价的 2%，每次命中会把 TTL 续上。Batch 批量推理按标准价 6 折，但只对 `kimi-k3.1-pro` 和 `kimi-k3` 开放，K3.2 Flash 没有。

## 官方直连 vs 8 折中转

Poixe AI 上同族 Moonshot 模型的挂牌价是官方价 8 折，起充 $5。2026 年 12 月 30 日核对 `api.poixe.com/v1/models`（188 个 ID）与官方价格页：

| 模型 | Kimi 官方（输入 / 输出） | Poixe 折前标价 | Poixe 8 折后 |
|---|---:|---:|---:|
| `kimi-k3` | $3.00 / $15.00 | $2.94 / $14.71 | $2.35 / $11.77 |
| `kimi-k2.7-code` | $0.95 / $4.00 | $0.96 / $3.97 | $0.77 / $3.18 |
| `kimi-k3.2-flash` | $0.30 / $1.20 | 未上架 | — |

两个不好听但必须说清的坑。第一，**这个快照里中转站上没有 `kimi-k3.2-flash`**，Kimi 系的 ID 只有 `kimi-k2.5`、`kimi-k2.6`、`kimi-k2.7-code`、`kimi-k2.7-code-highspeed`、`kimi-k3`。如果你冲 K3.2 Flash 来，目前只能走 Kimi 官方平台。第二，中转站便宜的 Kimi 型号是 **K2 世代**，而官方说整个 K2 系列会在 2026 年 12 月底下线（10 月 31 日起新用户已经不能选）。单价便宜，保质期短。

所以怎么选取决于用途：只是想压测一个 Flash 负载，平台 $1 的门槛和 K3.2 Flash 的价格很难被打败；如果你本来就是一个 Key 同时跑 Claude、GPT、Gemini 和 Kimi，并且想统一一张账单，中转更合适。

## 文档里值得读两遍的三件事

1. **K3.2 Flash 永远在思考。** 思考模式关不掉，`reasoning_effort` 有五档（`low`、`medium`、`high`、`xhigh`、`max`），**默认是 `max`**。官方文档自己提醒 max 档容易过度思考，日常任务要显式设 `low`/`medium`/`high`，只把 `xhigh`/`max` 留给真正难的活，否则你在为不需要的推理付输出 Token。
2. **前缀缓存是严格逐字匹配的。** 前缀里只要变了任何东西——一个时间戳、一个随机 ID、工具定义顺序变了——后面的内容就不能复用；缓存也不能手动清，只能等 TTL 过期。
3. **K2 在退场。** `kimi-k2.7-code`、`kimi-k2.7-code-highspeed`、`kimi-k2.6` 已经不对新用户开放，预计 2026 年 12 月底下线，`kimi-k2.5` 已标注弃用。长期项目别建在这些 ID 上。

## 参考来源

- Kimi API 平台：快速开始 / 获取 API Key：https://platform.kimi.ai/docs/get-your-api-key
- Kimi API 平台：模型推理定价：https://platform.kimi.ai/docs/pricing/chat
- Kimi API 平台：充值与限流：https://platform.kimi.ai/docs/pricing/limits
- Kimi API 平台：简介（限流共享、2 小时超时、429/504）：https://platform.kimi.ai/docs/introduction
- Kimi API 平台：模型列表（模型、上下文、下线计划）：https://platform.kimi.ai/docs/models
- Kimi API 平台：上下文缓存：https://platform.kimi.ai/docs/guide/context-caching
- Kimi K3.2 Flash 快速开始（固定单价、reasoning_effort 五档）：https://platform.kimi.ai/docs/guide/kimi-k3-2-flash-quickstart
- Poixe AI 模型列表（188 个 ID，2026-12-30 核对）与价格页：https://api.poixe.com/v1/models · https://poixe.com/pricing
