---
title: "Perplexity API 价格：Orchestrator 费率、使用等级门槛和新的 128 MiB 上限（2026 年 12 月）"
pubDatetime: 2026-12-30T03:30:00Z
modDatetime: 2026-12-30T03:30:00Z
description: "Perplexity 的 Orchestrator API 按各模型官方价计费，Claude Opus 5.6 要累计充够 $250 才给用，12 月又把请求体上限从 32 MiB 提到了 128 MiB。这里整理常调模型的完整费率表、等级门槛卡在哪、ZDR 排除清单，以及同样的 token 走 Poixe 8 折要多少钱。"
tags: [perplexity, api-pricing, orchestrator, api-relay, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/perplexity-orchestrator-api-pricing-cover.png"
---

![Perplexity Orchestrator Models & Pricing 页面的 Anthropic 标签，2026-12-30 截取](../../../assets/images/blog/perplexity-orchestrator-api-pricing-cover.png)

*Perplexity 官方文档 Orchestrator Models & Pricing，Anthropic 标签页，单位：美元 / 百万 token，2026-12-30 截取。*

以前说「Perplexity API 价格」，基本就是 $5 / 1000 次 Sonar 搜索。Orchestrator API 结束私有预览之后，同一把 Key 也能调 Claude、GPT、Gemini、Grok、Ergo 和开源模型，按各模型官方价、按 token 计费，没有单次请求费。既然这样，它和 API 中转站就能直接比价了。下面是真实的账单、附带的规则，以及同一批 token 在中转站要花多少。

## 一把 Key，四种请求格式

Orchestrator API 是无状态的：每次都要把整段对话发过去，`previous_response_id` 这类靠服务端存状态的字段会返回 HTTP 400。它**不带联网搜索**——要带引用的回答得走 Agent API，要排序搜索结果走 Search API（$5 / 1000 次，Fast Search $1 / 1000 次）。

| 格式 | SDK Base URL |
|---|---|
| OpenAI Chat Completions | `https://api.perplexity.ai/orchestrator/v1` |
| OpenAI Responses | `https://api.perplexity.ai/orchestrator/v1` |
| Anthropic Messages | `https://api.perplexity.ai/orchestrator`（不带 `/v1`） |
| Gemini `generateContent` | `https://api.perplexity.ai/orchestrator`（只对 Gemini 系模型） |

模型 ID 带厂商前缀：`anthropic/claude-opus-5-6`、`openai/gpt-6.3-astra`、`google/gemini-4-carbon`、`perplexity/deepseek-v4.1-flash-1214`。`perplexity/auto` 会在每次请求时挑一个模型，并按实际服务的模型计费。

## 12 月的变更：32 MiB 提到 128 MiB

![Perplexity API changelog：Orchestrator API 请求体上限 128 MiB](../../../assets/images/blog/perplexity-orchestrator-api-pricing-2.png)

*官方 changelog 里的这条更新，2026-12-30 截取。上限覆盖整个请求体，包括内联的 base64 图片。*

- **请求体上限从 32 MiB 升到 128 MiB**（134,217,728 字节），适用于 `/chat/completions`、`/messages` 和 `/responses`。超了返回 HTTP 413，而且响应体可能是 HTML 页面而不是 JSON error 对象，先看状态码。个别模型能吃下的更少：`anthropic/claude-haiku-4-5` 在约 32 MB 就会返回 400 `Input is too long.`。
- **Anthropic 模型的 prompt cache 只有 5 分钟 TTL**。`prompt_cache_options.ttl` 可以写 `"5m"`；`"30m"` 在 Anthropic 模型上已弃用，会按 5 分钟处理。`/responses` 现在返回的是 `"ttl": "5m"`，不再是 `"30m"`。
- **DeepSeek V4.1 Flash 1017 于 2027-01-15 下线**。把 `perplexity/deepseek-v4.1-flash` 换到 `perplexity/deepseek-v4.1-flash-1214`，后者上下文 1,048,576 token，最多能输出 393,216 token（含推理）。

## 费率表，旁边放一列中转价

Perplexity 按官方原价计费。Poixe 的价格表里同时有官方原价和 `0.8` 倍率（官网价格页上的「8.0 折」），缓存读取同样打折。下表单位是美元 / 百万 token，两边都在 2026-12-30 核对。

| 模型 | Perplexity Orchestrator（输入 / 缓存 / 输出） | 等级 | Poixe 8.0 折（输入 / 缓存 / 输出） |
|---|---|---|---|
| Claude Opus 5.6 | 4.00 / 0.20 / 20.00 | Tier 2 | 3.20 / 0.16 / 16.00 |
| Claude Sonnet 5.6 | 2.00 / 0.10 / 10.00 | Tier 1 | 1.60 / 0.08 / 8.00 |
| GPT-6.3 Astra | 8.00 / 0.40 / 40.00 | Tier 1 | 6.40 / 0.32 / 32.00 |
| Gemini 4 Carbon | 4.00 / 0.20 / 20.00 | Tier 1 | 3.20 / 0.16 / 16.00 |
| Gemini 4 Neon | 3.00 / 0.15 / 15.00 | Tier 1 | 2.40 / 0.12 / 12.00 |
| Gemini 4 Hydrogen | 1.50 / 0.075 / 7.50 | Tier 1 | 1.20 / 0.06 / 6.00 |
| Kimi K3 | 3.00 / 0.30 / 15.00 | Tier 0 | 2.352 / 0.232 / 11.768 |
| DeepSeek V4.1 Flash 1214 | 0.30 / 0.006 / 1.20 | Tier 0 | 0.2388 / 0.0048 / 0.9552 |

Poixe 用裸 ID（`claude-opus-5-6`、`gpt-6.3-astra`、`gemini-4-carbon`、`deepseek-v4-flash`），不带厂商前缀，迁移脚本改个字符串就行。2026-12-30 实测 `/v1/models` 有 188 个 ID，免费页口径是「57%+ 免费」，$5 起充。注意 Anthropic 那条入口：Poixe 的 base URL 不带 `/v1`（`https://api.poixe.com`），OpenAI 兼容接口在 `https://api.poixe.com/v1`；请求超时 120 秒。

## 使用等级卡在哪

等级看的是账号**历史累计充值**，不是当前余额：Tier 0 是 $0，Tier 1 要累计 $50，Tier 2 要 $250，再往上 $500、$1,000、$5,000。模型那一行标了最低等级，卡住的时候很直接：

- `anthropic/claude-opus-5-6`、`claude-opus-5-5`、`claude-fable-5-2` 要 **Tier 2**（累计充 $250）。
- `google/gemini-4-carbon`、`gemini-4-neon`、`gemini-helium`、`gemini-4-hydrogen` 要 Tier 1。
- `perplexity/deepseek-v4.1-flash*`、`kimi-k3`、`glm-5.3-flash` 这些 Tier 0 就能调。

没到门槛会拿到 HTTP 402，报错信息里直接写模型名，例如 `The model 'anthropic/claude-opus-5-5' requires usage tier 2 or higher, and your organization is on tier 1.` 开了**严格零数据留存（strict ZDR）**的组织，`claude-fable-5`、`-5-1`、`-5-2`、`claude-opus-5-6`、`gpt-6.3-astra`、`gpt-6.2-astra` 和 `amazon/ergo-1.0` 一律 403。被限流（429）的请求不计费，等多久看 `Retry-After`。

Poixe 那边没有等级阶梯：$5 起充，价格表上的模型都能调。

## 算一笔账

一轮 Claude Opus 5.6：输入 100,000 token，其中 80,000 命中缓存，输出 20,000 token。

| | Perplexity | Poixe（8.0 折） |
|---|---|---|
| 未缓存输入（2 万） | $0.080 | $0.064 |
| 缓存读取（8 万） | $0.016 | $0.0128 |
| 输出（2 万） | $0.400 | $0.320 |
| **合计** | **$0.496** | **$0.3968** |

上面费率表每一行都是同一个结果：8 折就是便宜 20%。

## 怎么选

想要一把 Key 打通 Anthropic、OpenAI、Google、xAI、Amazon 和开源模型，想在请求级别用 `perplexity/auto` 做路由，又不想自己写故障转移，而且账号已经跨过目标模型要求的等级——那就用 Orchestrator。遇到 402 先别怀疑代码，去 API Console 的 Pricing 页看一眼自己的等级。

如果核心诉求就是账单，中转更直接：原价减 20%、缓存读取也打折、$5 起充、没有使用等级门槛，还有约 106 个免费模型可以先白嫖再决定。有一件事别混：Perplexity 面向订阅用户的应用积分（帮助中心口径「100 credits = $1」）和 API 余额是两套账，节日送的那批积分不会出现在 API 余额里。

## 参考来源

- Perplexity Docs — [Orchestrator API Quickstart](https://docs.perplexity.ai/docs/orchestrator/quickstart)（base URL、四种格式、等级可用性）
- Perplexity Docs — [Orchestrator Models & Pricing](https://docs.perplexity.ai/docs/orchestrator/models)（费率、上下文、等级、ZDR 说明；2026-12-30 查）
- Perplexity Docs — [Rate Limits & Usage Tiers](https://docs.perplexity.ai/docs/admin/rate-limits-usage-tiers)、[Orchestrator FAQ](https://docs.perplexity.ai/docs/orchestrator/faq)
- Perplexity Docs — [Changelog](https://docs.perplexity.ai/docs/resources/changelog)（128 MiB 请求体上限、Anthropic 缓存 TTL、DeepSeek V4.1 Flash 下线）
- Perplexity Docs — [Pricing](https://docs.perplexity.ai/docs/getting-started/pricing)（无单请求费；Search API $5/1000）
- Poixe AI — [价格页](https://poixe.com/pricing) 与 `https://backend.poixe.com/api/tool/price_v2`（原价 + 0.8 倍率，2026-12-30 查）；[文档 Quickstart](https://docs.poixe.com/cn/docs/get-started/quickstart)
- Poixe AI — `/v1/models`（2026-12-30 为 188 个 ID）、[免费模型页](https://poixe.com/products/free)（57%+ 免费）
