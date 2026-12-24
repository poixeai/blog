---
title: "OpenRouter 402、429 报错怎么解决：余额、限流与换中转的三行配置（2026 年 12 月）"
pubDatetime: 2026-12-25T02:10:00Z
modDatetime: 2026-12-25T02:10:00Z
description: "按 OpenRouter 官方文档讲清 402 和 429：402 的三种不同来源（余额、Key 额度、在途消费预算）、:free 免费模型 20 次/分钟与每天 50 或 1000 次的档位、什么时候没有 Retry-After，以及换到官方价 8 折中转的三行 base_url 配置。"
tags: [openrouter, api-errors, api-gateway, pricing]
draft: false
ogImage: "../../../assets/images/blog/openrouter-402-429-errors-cover.png"
---

![OpenRouter API 文档 Errors and Debugging：错误响应结构与状态码](../../../assets/images/blog/openrouter-402-429-errors-cover.png)

*截图：openrouter.ai/docs/api_reference/errors-and-debugging，2026-12-25 抓取。*

402 卡在重试循环里，和跑了一晚上 `:free` 模型吃到的 429，看起来是一回事，其实都不是「再试一次」能解决的。OpenRouter 官方文档把限制分成三套系统——信用额度、预算、速率——每一套返回的状态码、响应头和解决办法都不一样。这篇按 2026 年 12 月的文档一次讲全。

## 错误长什么样，以及那些「其实是错误」的 200

OpenRouter 的错误体是 `{ error: { code, message, metadata? } }`，HTTP 状态码跟 `error.code` 一致。有两个地方最容易踩：

- 请求已经被受理、模型在生成过程中才出错时，HTTP 状态是 `200`，错误在 body 里：`response.error` 或者 `choices[0].error`，旁边可能还有半截内容。
- 流式请求中途撞上限流，不会返回 HTTP 429，而是发一个 SSE 事件，`finish_reason` 为 `"error"`——因为 200 已经发出去了。

只检查 `status_code` 的客户端，会把这种情况记成「成功」然后拿到一个空答案。

## 值得记住的状态码

| 状态码 | 文档里的含义 |
|---|---|
| 400 | 请求非法：参数缺失或非法、CORS |
| 401 | 凭据无效：Key 过期、被禁用或写错 |
| 402 | 额度不足——或者在途消费预算不够 |
| 403 | 预算上限、护栏拦截、权限不足或内容审核 |
| 408 | 请求超时 |
| 429 | 被限流 |
| 502 | 所选模型宕机，或上游返回了非法响应 |
| 503 | 没有符合路由要求的可用供应商 |

## 402 不只是「余额为零」

会返回 402 的有三种情况：

1. **账户余额**小于等于 0——这种情况连免费模型也会被挡。
2. **单个 Key 自己的额度**用完了（`GET /api/v1/key` 里的 `limit`、`limit_remaining`）。
3. **在途消费预算**。OpenRouter 是请求结束时才扣费，所以它会对每个正在跑或刚跑完的付费请求，按预估成本先冻结一笔。冻结总额上限是你的余额的一个比例，比例和上限是动态的、没公开。免费模型、纯 BYOK、企业/订阅/开票账户不受这条约束。

不用猜，响应里的 `error.metadata.limit_source` 会告诉你：

| `limit_source` | 含义 | 怎么解决 |
|---|---|---|
| `openrouter_credits` | 余额付不起这个请求，或单次请求大到超出预算 | 充值，或者把请求改小 |
| `openrouter_key_limit` | 这个 Key 的额度用完了 | 调高 Key 的额度上限 |
| `openrouter_in_flight_budget` | 别的请求占满了预算，余额本身没问题 | 按 `Retry-After` 等一会儿再重试 |

只有第三种是「等一下再试」。没有 `Retry-After` 头的 402 不是。每个错误都还带一句 `remedy_hint`，但文档明说：按 `limit_source` 分支，别去解析那句提示文案。

两个接口能让你在撞墙前看清数字：`GET /api/v1/key` 返回 `usage`、`usage_daily`、`limit_remaining`、`budgets`、`effective_budget` 和 `free_model_daily_requests`；`GET /api/v1/credits` 返回 `total_credits` 和 `total_usage`，相减是余额，但需要账号级 management key 或管理员个人 Key，否则 403。金额单位都是美元。

组织层面设的预算（护栏预算、工作区预算）返回的是 **403** 不是 402，消息结尾是「$X of $Y used; resets <ISO 时间>」。窗口按 UTC 算：日预算 00:00 UTC 重置，周预算周一 00:00 UTC，月预算每月 1 日。

## 429：三种限制，三种等法

| 撞的限制 | `Retry-After` | `X-RateLimit-Reset` |
|---|---|---|
| 单 IP 突发限制（Key 管理、分析接口） | 有 | 有 |
| 免费模型与每日 Key 管理限制 | 没有 | 有 |
| 新账号限制 | 没有 | 没有 |
| 上游供应商的推理限流 | 只有当所有试过的供应商都给了才会带 | 没有 |

等待策略：有 `Retry-After` 用它，没有就用 `X-RateLimit-Reset`（Unix 毫秒时间戳），都没有就指数退避加随机抖动。

大家最爱问的免费模型额度，文档写得很直白。ID 以 `:free` 结尾的模型，按你历史累计充值额分档：

| 累计充值 | 每分钟请求 | 每天请求 |
|---|---|---|
| 少于 10 美元 | 20 | 50 |
| 至少 10 美元 | 20 | 1000 |

高档次会提前 1 美元生效（目前是 9 美元）以吸收汇率和充值手续费误差。Key 管理写操作（创建、修改、删除）另有每天 1 万次的上限。新账号还有一条：首次充值后的一段时间内，部分付费模型有临时的每模型每分钟限制，触发的 429 消息以「Rate limit reached: new accounts are limited to…」开头。官方 FAQ 也是同样的数：免费模型每天 50 次，买过 10 美元额度就是 1000 次。

OpenAI、Anthropic、Vercel、OpenRouter 的 SDK 会自动遵守各自重试状态码上的 `Retry-After`，但**没有任何一个 SDK 会自动重试 402**，这一步得自己写。

## 真正有用的修法

- **`:free` 模型 429**：充至少 10 美元（每日额度直接 ×20），或者换付费版本，付费版本没有平台级请求上限。
- **上游供应商 429**：加 fallback 模型，或者放宽 provider 路由，让更多供应商 eligible。
- **402 在途预算**：捕获错误、读 `Retry-After`、显式重试；把 `max_tokens`、输入长度、图片数降下来，让预估值塞得进预算。
- **流式中断**：在 SSE 里处理 `finish_reason: "error"`，别只看状态行。
- **提前监控**：轮询 `GET /api/v1/key`，盯 `free_model_daily_requests`——它只报每日计数和上限，不报每分钟那条。

## 换中转能改变什么，不能改变什么

谁家都有限制，区别在于你按什么价计费、限制有没有写在明面上。Poixe AI 的文档把速率限制描述为「用户级别的全局限额」，所有模型共用，按账户额度与权益分档，不公布固定数字；给出的建议是指数退避、客户端队列、高并发联系团队评估配额，并在 poixe.com/model 看服务容量。计费和 OpenRouter 不同：先按模型官方价算出官方费用，再乘平台折扣（文档示例就是 8 折，官方价 $1 的费用实际扣 $0.80），余额按美元记账。在线充值走 Stripe，支付页通常有 Link、Visa/Mastercard、ACH、支付宝、微信支付，企业另有开票/合同的人工充值入口。免费页口径是 57%+ 的模型免费，`GET https://api.poixe.com/v1/models` 在 2026-12-25 返回 188 个模型 ID。

排查时更有用的是它的错误结构：平台侧错误会在 `error.source` 标记 `system`（余额不足、令牌过期或被禁用），和上游厂商错误分开。也就是说「该充值」和「该等会儿」在日志里能一眼分开，这比一个光秃秃的 402 强。

## 三行配置换过去

```bash
# OpenAI 兼容客户端
export OPENAI_BASE_URL=https://api.poixe.com/v1
export OPENAI_API_KEY=sk-poixe-...

# Anthropic Messages 客户端（注意没有 /v1）
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=sk-poixe-...
```

模型 ID 是裸名：`claude-sonnet-5-5`、`deepseek-v4-pro`，不像 OpenRouter 那样带 `anthropic/` 前缀和点号。迁移前先拉一遍 `/v1/models` 把名字对好。

## 参考来源

- OpenRouter 文档，Errors and Debugging：https://openrouter.ai/docs/api_reference/errors-and-debugging（2026-12-25 访问）
- OpenRouter 文档，Limits（信用、预算、速率三类限制，Retry-After 表，免费模型额度，402 处理）：https://openrouter.ai/docs/api_reference/limits（2026-12-25 访问）
- OpenRouter FAQ（刷卡充值 5.5%、加密货币 5% 手续费，免费请求 50 → 1000）：https://openrouter.ai/docs/faq（2026-12-25 访问）
- Poixe AI 文档，速率限制：https://docs.poixe.com/cn/docs/models-pricing/rate-limits.md（2026-12-25 访问）
- Poixe AI 文档，模型价格与 8 折示例：https://docs.poixe.com/cn/docs/models-pricing/pricing.md（2026-12-25 访问）
- Poixe AI 文档，账单充值与支付渠道：https://docs.poixe.com/cn/docs/dashboard/top-up.md（2026-12-25 访问）
- Poixe AI 文档，错误类型概览（`error.source: system`）：https://docs.poixe.com/cn/api-reference/introduction/errors/overview.md（2026-12-25 访问）
- Poixe AI `GET https://api.poixe.com/v1/models` → 188 个 ID，模型 ID 于 2026-12-25 核对
