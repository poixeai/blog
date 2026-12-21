---
title: "Gemini API 国内怎么用：中转接入、价格与常见报错（2026）"
pubDatetime: 2026-12-21T13:45:00Z
modDatetime: 2026-12-21T13:45:00Z
description: "Gemini API 官方不支持中国大陆、香港和澳门地区，直连第一步就卡住。三条可行路线、Poixe AI 上 Gemini Content（v1beta）与 OpenAI 兼容接口的真实配置、官方价 8 折后的每百万 Token 价格，以及会遇到的报错与 120 秒超时。"
tags: [gemini, api-gateway, 国内, 价格, api-relay]
draft: false
ogImage: "../../../assets/images/blog/gemini-api-china-cover.png"
---

![Poixe AI 文档：Google Gemini Content 协议页，展示 v1beta generateContent 端点](../../../assets/images/blog/gemini-api-china-cover.png)

*Poixe AI 文档的 Google Gemini Content 协议页，2026-12-21 截图。模型名写在 URL 里，鉴权用 `x-goog-api-key`。*

在国内调 Gemini API，请求往往还没走到模型就挂了。Google 官方维护一份 Gemini API 与 Google AI Studio 的可用地区清单，**中国大陆、香港、澳门都不在名单里**，台湾在。这是地区限制，不是你代码写错了——所以搜「Gemini API 国内怎么用」，一屏全是中转广告。

![Google AI Studio 可用地区页面，2026-12-21 截图](../../../assets/images/blog/gemini-api-china-2.png)

*Google 的可用地区页，2026-12-21 截图。名单从 Albania 到 Zimbabwe，里面没有中国大陆、香港和澳门。*

## 三条路，把代价说清楚

| 路线 | 需要什么 | 会卡在哪 |
|---|---|---|
| Google 官方直连 | 支持地区的账号、能出海的网络、Google 收的卡 | 网络和账单都跟支持地区绑定；不支持地区的访客打开 AI Studio 会被跳转到地区说明页 |
| API 中转（如 Poixe AI） | 账号、一个 Key、四个协议端点任选 | 受中转方的模型清单和 120 秒 CDN 超时约束 |
| 自建代理 | 一台海外服务器 + 自己的 Google Key | 你照样要先有支持地区的 Key 和卡，还多了一台要运维的机器 |

多数国内开发者最后选中转，下面讲具体怎么接。

## Poixe AI 上 Gemini 到底怎么调

Poixe 文档里写得很清楚：同一个域名兼容 **四种文本协议**——OpenAI Chat Completions、OpenAI Responses、Anthropic Messages、Google Gemini Content。有一条比宣传语更重要：**平台不做协议转换**。发 Gemini Content 请求，就走厂商原生 Gemini Content 实现；发 Chat Completions，就走 Chat Completions 兼容路径。模型不支持你选的协议就直接失败，换协议，别重试。

| 协议 | 地址 | 鉴权头 |
|---|---|---|
| Gemini Content | `https://api.poixe.com/v1beta/models/<模型>:generateContent` | `x-goog-api-key: $POIXE_API_KEY` |
| Chat Completions | `https://api.poixe.com/v1/chat/completions` | `Authorization: Bearer $POIXE_API_KEY` |
| Responses | `https://api.poixe.com/v1/responses` | `Authorization: Bearer $POIXE_API_KEY` |
| Anthropic Messages | `https://api.poixe.com`（不带 `/v1`） | 按 Anthropic 文档，`x-api-key` 或 bearer |

Gemini Content 的模型名在 URL 里，流式还是另一个端点：

```bash
# 非流式
curl "https://api.poixe.com/v1beta/models/gemini-2.5-flash:generateContent" \
  -H "x-goog-api-key: $POIXE_API_KEY" \
  -H 'Content-Type: application/json' \
  -X POST \
  -d '{"contents":[{"parts":[{"text":"Hello!"}]}]}'

# 流式（SSE）
curl "https://api.poixe.com/v1beta/models/gemini-2.5-flash:streamGenerateContent?alt=sse" \
  -H "x-goog-api-key: $POIXE_API_KEY" \
  -H 'Content-Type: application/json' \
  -X POST \
  -d '{"contents":[{"parts":[{"text":"写一段 Python 读取 CSV"}]}]}'
```

已经用 OpenAI SDK 的项目不用改代码：同一个 Key，`base_url` 指向 `https://api.poixe.com/v1` 就行。模型名格式是 `[前缀/]<base_model>[:free]`：`google/gemini-2.5-flash` 指定厂商，不写前缀走默认路由；`:free` 只能用于 Chat Completions 且只能走默认路由。

## 价格：每百万 Token 多少钱（2026-12-21 核对）

Poixe 的计费顺序是「先按官方价算官方费用 → 再乘平台折扣 → 扣折后金额」，文档举例就是 8 折，价格快照里 2,000 档带的是 `0.8`。快照里的 Gemini 行，单位美元 / 百万 Token：

| 模型 | 列表价 输入 / 输出 | 8 折后 |
|---|---|---|
| `gemini-2.5-flash-lite` | 0.10 / 0.40 | 0.08 / 0.32 |
| `gemini-2.5-flash` | 0.30 / 2.50 | 0.24 / 2.00 |
| `gemini-3.7-flash` | 0.75 / 3.75 | 0.60 / 3.00 |
| `gemini-3.8-flash` | 0.75 / 3.75 | 0.60 / 3.00 |
| `gemini-helium` | 1.50 / 7.50 | 1.20 / 6.00 |
| `gemini-3.1-pro-preview` | 2.00 / 12.00 | 1.60 / 9.60 |
| `gemini-4-neon` | 3.00 / 15.00 | 2.40 / 12.00 |

当天 `/v1/models` 返回 **186 个 ID**，其中 Gemini 系列 20 个，从 `gemini-2.5-flash` 到 `gemini-helium`、`gemini-4-carbon`、`gemini-4-hydrogen`、`gemini-4-neon`。免费页口径是约 106 个免费模型（57%+），但记住 `:free` 只支持 Chat Completions。

## 国内怎么充值

文档写的是美元（USD）计价、由 Stripe 提供支付能力，常见支付方式包括 Link、银行卡（Visa / Mastercard）、ACH 转账、**支付宝、微信支付**，实际以支付页展示为准。两种充值：在线自助，或人工充值（签合同、开发票、对公采购走这个入口）。最低充值额看账单页显示的 $5。

## 会遇到的报错，按出现顺序

- **Key 不对。** 2026-12-21 用假 Key 实测 `POST /v1beta/models/gemini-2.5-flash:generateContent` 和 `POST /v1/chat/completions`：都返回 HTTP **400**，`{"error":{"message":"Incorrect API key provided.","type":"invalid_request_error","source":"system"}}`。Key 在控制台的令牌页创建；每个 Key 还能单独设 Key 余额，Key 余额用完会被自动禁用，哪怕账户还有余额。
- **模型存在但报 404 / not supported。** 协议不匹配。Gemini Content 不会被翻译成 Chat Completions，换协议即可。
- **400 鉴权头冲突。** 同时带多个不同的 Key 头会报专门错误，只发当前协议该发的那一个。
- **长回答在 120 秒被掐。** 主接口 `api.poixe.com` 走 Cloudflare，有 120 秒硬超时；长流式改用裸机副接口 `https://api-eu-central-1-dc8.poixe.com` 或 `-dc15`，约 600 秒，但它们是单点。
- **主域名被运营商封。** 文档给了备用域名 `https://de-fsn-std.api-px.com` 和 `https://nl-ams-cn.api-px.com`，功能一致。
- **被限流。** 速率限制按账号、所有模型和接口共享，文档没给固定 RPM，客户端要带指数退避，并到模型状态页看容量。

## 结论

对国内个人开发者，中转一次解决两个问题：支持地区要求 + 海外卡，价格是官方价 8 折，想保留 Gemini 原生请求格式也能直接用。代价也要写明白：不转协议、主域名 120 秒上限、模型清单以 `/v1/models` 当天结果为准，别看旧文章。

## 参考来源

- Google AI Studio — Available regions for Google AI Studio and Gemini API：https://ai.google.dev/gemini-api/docs/available-regions （2026-12-21 核对）
- Poixe 文档 — Google Gemini Content 协议：https://docs.poixe.com/cn/api-reference/text-api/google-gemini-content/overview
- Poixe 文档 — 文本接口协议兼容性：https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe 文档 — 模型命名：https://docs.poixe.com/cn/api-reference/introduction/model-naming
- Poixe 文档 — 接口地址与超时：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe 文档 — 账单充值：https://docs.poixe.com/cn/docs/dashboard/top-up
- Poixe 文档 — 计费与折扣：https://docs.poixe.com/cn/docs/models-pricing/pricing
- 2026-12-21 查询：https://api.poixe.com/v1/models 、https://backend.poixe.com/api/tool/price_v2 、https://poixe.com/pricing
