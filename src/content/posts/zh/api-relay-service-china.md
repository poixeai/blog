---
title: "API 中转服务怎么挑（国内 2026）：充值、备用域名、超时与失败计费 8 项检查"
pubDatetime: 2026-12-17T14:12:00Z
modDatetime: 2026-12-17T14:12:00Z
description: "在国内选 API 中转服务，先看这 8 件事：折扣怎么算、余额是什么币种、主/副/备用接口的差别、120 秒超时、请求中断后是否还扣费，以及鉴权头怎么写。"
tags: [api-relay, china, api-gateway, pricing]
draft: false
ogImage: "../../../assets/images/blog/api-relay-service-china-cover.png"
---

![Poixe 文档里的主接口、副接口与备用接口](../../../assets/images/blog/api-relay-service-china-cover.png)

*Poixe 的接口地址文档把入口分了三档：主接口（Cloudflare，120 秒超时）、副接口（裸机直连，约 600 秒）、备用域名。来源：Poixe 文档。*

在国内调 Claude、GPT、Gemini，卡人的通常就两件事：海外账单付不了，线路时不时抽风。**API 中转服务** 就是冲这个来的——一个 Key、一个余额、一个入口，背后接多家厂商。但「中转」这两个字底下差别极大，有些差别要等充完钱才发现。

充钱之前，先问这 8 个问题。下面用 [Poixe AI 的文档](https://docs.poixe.com/cn/api-reference/introduction/base-url)当样本（说明：这个博客就是 Poixe 的），每一条你都可以自己点开原文核对。

## 1. 价格到底怎么算

市面上两种写法。一种是**倍率**，在厂商官方价上乘一个数（0.8x、1.2x）；另一种是**折扣**，先按官方 token 单价算出官方费用，再对这笔费用打折。听起来差不多，比价时特别容易混。

Poixe 写得比较直白：先按厂商官方 token 单价算官方费用，再乘平台折扣，最后从余额扣。文档举的例子是 8 折——官方费用 $1，实际扣 $0.80。要问清楚的是：折扣乘在哪一层，缓存命中、缓存写入是不是同样打折。

## 2. 余额是按什么币种记的

有的平台按美元记，有的按人民币固定比例记。关键看充值页显示的单位，以及折扣和币种怎么叠加。

Poixe 的充值和余额都以**美元（USD）**记账。在线充值由 Stripe 提供支付能力，文档列出的常见方式有 Link、银行卡（Visa / Mastercard 等）、ACH 转账、支付宝、微信支付，并注明以支付页为准。需要**发票、合同或对公付款**的，走单独的人工充值入口。对公司采购来说，「能不能开票」是选型指标，不是备注。

## 3. 主接口、副接口、备用接口

这块最「国内」，也最容易被测评文略过。Poixe 公布了三档入口，共用同一套令牌和协议：

| 档位 | 域名 | CDN | 超时 | 高可用 |
|---|---|---|---|---|
| 主接口 | `api.poixe.com` | Cloudflare | 120 秒强制 | 有 |
| 副接口 | `api-eu-central-1-dc8.poixe.com`、`dc15` | 无（裸机直连） | 理论约 600 秒 | 单点，互备靠客户端 |
| 备用接口 | `de-fsn-std.api-px.com`（高吞吐）、`nl-ams-cn.api-px.com`（线路优化） | 无 | 无 120 秒限制 | 单点 |

备用域名存在的原因文档写得很直接：主域名受**大陆运营商封锁**时用它。如果从你的网络访问 `api.poixe.com` 不通或者很慢，第一件事就是换这个域名——Key 不用换，只换 host。

## 4. 请求半路断了，钱算谁的

主接口那 120 秒的 Cloudflare 超时，可能正好砍掉一个非流式请求：上游其实已经生成完了，费用也计了，但你这边什么都没收到。所以有两个必问项：**没拿到响应还扣不扣费**、**事后能不能取回来**。

Poixe 的做法是 **中断响应找回（Recoveries）**，地址 `https://api.poixe.com/v1/recoveries`。非流式请求中断后系统会自动暂存结果，可以列出列表、用原始请求 JSON 反查，或者直接 `GET /v1/recoveries/{request_id}` 拿完整响应。文档说这个接口不额外收费。`request_id` 在日志页也能看到。

## 5. 支持哪些协议、鉴权头怎么写

Poixe 同一个域名支持四种文本协议：OpenAI Chat Completions、OpenAI Responses、Anthropic Messages、Google Gemini Content，并且明确写了**不做协议转换**——用 Chat Completions 调的请求，直接走上游厂商自己的 Chat Completions 实现。这点关系到 prompt caching、工具调用、reasoning 字段这些跨协议对不齐的东西。

鉴权头三种任选其一：`Authorization: Bearer <key>`、`x-api-key: <key>`、`x-goog-api-key: <key>`。两个头里塞不同的 Key，平台会在转发前直接返回 400「多个鉴权头冲突」。Anthropic 系的 base URL 是 `https://api.poixe.com`（不带 `/v1`），Claude Code 认的就是这个。

## 6. 限流的范围与撞墙之后

Poixe 的[速率限制文档](https://docs.poixe.com/cn/docs/models-pricing/rate-limits)说明：RPM 上限是**账户级别**的，账号下所有模型、所有接口共用一套额度，上限大小跟账户权益档位走。单模型的容量也不一样，同一个账号可能这个模型 200、那个模型超载。要检查的是：撞限流时是不是明确告诉你退避，以及能不能申请更高额度。Poixe 的建议是客户端做指数退避，高并发场景联系团队评估配额。

## 7. 模型数量和 ID 写法

聚合平台的模型名跟厂商写法不一样。Poixe 用连字符：`claude-sonnet-5-5`、`claude-opus-5-5`、`gpt-6.3-astra`、`gemini-4-neon`、`deepseek-flash`、`grok-4.7`、`kimi-k3`；到了 OpenRouter 那边会写成 `anthropic/claude-sonnet-5-5`。别信文章的截图，直接看线上 `/v1/models`：2026-12-17 实测 Poixe 返回 185 个 ID，这个数几乎每天都在变。

## 8. 出问题时你能看到什么

要问的三件事：有没有状态页、有没有请求级日志、能不能按 request_id 反查。Poixe 提供了状态页 `status.poixe.com`、日志页 `poixe.com/log`，以及模型容量页 `poixe.com/model`。错误文档也按来源分了类——上游厂商的、平台自己的、CDN 返回的未格式化 HTML——区别在于该重试还是该改配置。

## 一张检查表

| # | 要问的问题 | Poixe 的答案（文档，2026 年 12 月） |
|---|---|---|
| 1 | 官方价打折还是倍率？ | 官方价 × 平台折扣（文档例子：8 折） |
| 2 | 余额币种、支付方式、能不能开票？ | USD；Stripe（Link、Visa/Mastercard、ACH、支付宝、微信支付）；发票/合同走人工充值 |
| 3 | 国内线路有几档入口？ | 主接口 + 2 个裸机副接口 + 2 个 `api-px.com` 备用域名 |
| 4 | 请求断了还扣费吗？ | Recoveries 暂存非流式中断响应，取回不额外收费 |
| 5 | 支持哪些协议和鉴权头？ | 4 种协议不做转换；3 种鉴权头任选一 |
| 6 | 限流按什么范围算？ | 账户级 RPM，按权益档位 |
| 7 | 模型和 ID 怎么给？ | `/v1/models`，连字符命名，数量每天变 |
| 8 | 状态、日志、诊断在哪？ | `status.poixe.com`、`poixe.com/log`、`poixe.com/model` |

这些都不复杂，只是一旦钱充进去，有些问题就不好再问了。所以问在前面。

## 参考来源

- Poixe 文档 — 接口地址（主接口 / 副接口 / 备用接口）：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe 文档 — 模型价格（官方价 × 平台折扣、USD 结算）：https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe 文档 — 账单充值（Stripe、支付渠道、人工充值）：https://docs.poixe.com/cn/docs/dashboard/top-up
- Poixe 文档 — 文本接口协议兼容性：https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe 文档 — 多个鉴权头冲突：https://docs.poixe.com/cn/api-reference/introduction/errors/common/auth-header-conflict
- Poixe 文档 — 中断响应找回：https://docs.poixe.com/cn/api-reference/extension-api/recoveries/overview
- Poixe 文档 — 速率限制：https://docs.poixe.com/cn/docs/models-pricing/rate-limits
- Poixe 模型列表（2026-12-17 实测 185 个）：https://api.poixe.com/v1/models
- Poixe 价格页：https://poixe.com/pricing
- Poixe 服务状态：https://status.poixe.com
