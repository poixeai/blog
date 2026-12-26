---
title: "API 中转站怎么检测（进阶）：6 个探针抓出隐藏路由、静默丢参数和多算的 token（2026 实测）"
pubDatetime: 2026-12-26T15:12:00Z
modDatetime: 2026-12-26T15:12:00Z
description: "大多数中转站检测文章没走到这一步：读出没人写在文档里的字段、发一个 logprobs、同一句提示词在三种协议下数 token、看流式最后一块。全部数据来自 2026-12-26 对 api.poixe.com 的实测。"
tags: [api-relay, api-gateway, debugging, openai-api]
draft: false
ogImage: "../../../assets/images/blog/api-relay-deep-checks-cover.png"
---

![Poixe 文档「指定模型厂商（路由）」页](../../../assets/images/blog/api-relay-deep-checks-cover.png)

*Poixe 文档的「指定模型厂商（路由）」页：不加前缀时系统自动挑一个可用上游；加 `provider/` 前缀可以固定，但价格可能变。*

API 中转站是你代码和模型之间的黑盒。第一层检测——`/v1/models` 能不能不鉴权访问、坏 key 返回什么、三条协议路由在不在、`usage` 跟价格页对不对得上、首字节多快、120 秒会怎样——已经写在[上一份 curl 清单](https://poixeai.github.io/blog/posts/zh/api-relay-test-checklist/)里。这篇假设那些全过了，往下再挖一层：**到底是哪个上游在回答、我传的参数有没有被当回事、token 到底按多少扣、流式响应最后一块藏了什么**。

下面每个数字都来自 2026-12-26 23:00–23:10（CST）发往 `https://api.poixe.com/v1` 的请求；同一时刻模型列表返回 188 个 ID。文中不出现任何 key。

![Poixe 文档「获取模型列表」页](../../../assets/images/blog/api-relay-deep-checks-2.png)

*Poixe 文档的 `GET /v1/models`：这个端点不需要鉴权，2026-12-26 返回 188 个模型 ID。*

## 1. 读那些文档没写的字段

向 `/v1/chat/completions` 发一条普通请求（`gpt-5.4-mini`，内容「Say OK.」），顶层字段是：

`choices, created, id, model, object, prompt_filter_results, routing, service_tier, system_fingerprint, usage`

重点看两个。`model` 返回的是 **`gpt-5.4-mini-2026-03-17`**——上游快照，不是你请求的别名。`routing.serving_pipereplica` 在连续两次调用里变了：

- 第一次：`d20261219161118-1f683388-default-r0-dp0-default`
- 第二次：`d20261212024548-1c4b549a-default-r2-dp0-default`

Anthropic 风格的 `POST /v1/messages`（`claude-haiku-5-5`）给的回执更长：`model: "anthropic/claude-haiku-5.5"`、`provider` 字段、`inference_geo: "global"`、`service_tier: "standard"`、`speed: "standard"`、`is_byok: false`，以及 `usage.cost: 3.3e-06` 和 `cost_details.upstream_inference_cost: 3.3e-06`（输入 1.3e-06 + 输出 2e-06，那次只有 13 个输入 token、4 个输出 token）。

**怎么判**：连打十次，上游快照稳不稳、副本 ID 会不会跳。如果副本在变，那就算 `temperature: 0` 也别指望输出一致，token 数也可能跟着变（见第 3 条）。Poixe 文档提供了 `provider/<模型名>` 前缀来固定上游，同时提醒「指定厂商可能改变价格」。

## 2. 传一个上游可能不认的参数

同一句「Reply with one word: yes or no. Is 2+2=4?」，加上 `logprobs: true, top_logprobs: 2`：

| 模型 | HTTP | 响应里有 `logprobs` 吗 | 结论 |
|---|---|---|---|
| `gpt-4o-mini` | 200 | 有 | 「Yes」logprob -1.86e-06，「yes」-13.50 |
| `gpt-5.4-mini` | 200 | 有 | 正常返回 |
| `gpt-6.2-sol` | 200 | **完全没有这个字段** | 静默丢弃 |
| `gemini-4-neon`（走 `/chat/completions`） | 400 | — | Google 原始报错：`Unknown name "logprobs"`、`Unknown name "seed"` |

同一个请求，三种表现：照做、悄悄忽略、上游直接拒。200 只代表有人回了包，不代表你的参数生效了。参数影响计费或评测时，要比对返回字段，而不是只看状态码。

## 3. 同一句提示词，在三种协议下各算多少 token

60 个英文词、结尾「Reply with one word only: yes or no」：

| 模型 | 协议 | 输入 token | 输出 token |
|---|---|---|---|
| `gpt-5.4-mini` | Chat Completions | 79 | 4 |
| `gpt-6.2-sol` | Chat Completions | 79 | 5 |
| `gpt-5.4-mini` | Responses | 79 | 5 |
| `gpt-6.2-sol` | Responses | **375** | 5 |
| `claude-haiku-5-5` | Messages | 123 | 3 |
| `claude-sonnet-5-6` | Messages | 123 | 21 |

`gpt-6.2-sol` 走 Responses 比同一段文字走 Chat Completions 多算 296 个输入 token，输入账单是 4.7 倍。我们上一轮实测追到原因是这条路由注入了工具且 `store: false`。按 Poixe 官方价 8 折（`gpt-6.2-sol` 输入 $2 → $1.60 / 百万 token），296 个 token 每次 $0.000474，**每 1000 次约 $0.47**，全是你没打过的字。Claude Messages 对同样文字算 123 个 token，GPT 只算 79 个。

而且 token 数不是固定的：`claude-sonnet-5-6` 在 22:08–22:14 那一轮量到 **527** 个输入 token，23:05 用一模一样的提示词再测是 **123**——同一个别名，路由变了。做预算要留余量，换厂商或通道后重新量。

## 4. 流式请求打一次，看最后一块

带上 `"stream": true, "stream_options": {"include_usage": true}`。最后一个 SSE 事件的 `choices` 是空数组，带完整 usage：

`"usage":{"prompt_tokens":9,"completion_tokens":4,"total_tokens":13}`，同块里还有 `model`、`obfuscation`、`routing`。如果中转站从不发 usage 块，流式调用根本没法对账，你只能信控制台。把生产 Agent 切到流式之前先测这一条。

## 5. 第二次调用时看缓存和成本字段

上面几次新请求里，`prompt_tokens_details.cached_tokens` 是 0，Claude 返回 `cache_creation_input_tokens: 0`、`cache_read_input_tokens: 0`、`ephemeral_5m_input_tokens: 0`、`ephemeral_1h_input_tokens: 0`。字段是存在的、会动的——当天早些时候的[缓存实测](https://poixeai.github.io/blog/posts/zh/prompt-cache-hit-test-relay/)里，重复长提示词确实计到了缓存读取。如果同样的长提示词打十遍这些字段都是 0，说明你在按全价付输入费，还以为有折扣。Claude 的 `usage.cost` 和 `cost_details.upstream_inference_cost` 还能让你对照上游收了多少、你账上扣了多少。

## 6. 同一请求重复五次，把所有字段摊开比

`temperature: 0` 在中转上不是可复现保证：[当天上午的实测](https://poixeai.github.io/blog/posts/zh/temperature-0-determinism-test/)里，6 个可达模型各跑 5 次，出现 5 种不同答案。每次重复都记下 `routing`、token 数和延迟——副本 ID 在变，比「模型变笨了」更能解释漂移。

## 6 个探针清单

1. `model` 和 `routing` 字段在不在、重复调用稳不稳？
2. 能不能用 `provider/` 固定上游？固定后价格变不变？
3. 传的参数在响应里有没有对应字段？（`logprobs`、`seed`、`top_logprobs`）
4. 同一段文字三种协议各算多少输入 token（上面是 79 / 375 / 123）？
5. 流式请求有没有 `include_usage` 的 usage 块？
6. `cached_tokens`、`cache_creation_input_tokens`、`cache_read_input_tokens`、`usage.cost` 暴露了吗？

## Poixe 在这 6 条上的表现

- `GET /v1/models` 返回 200、188 个 ID；模型名写错会给明确的 400：「The model you requested is unknown. Please choose another model.」
- Chat 响应暴露上游快照和副本；Anthropic 响应暴露 `provider`、`inference_geo`、`usage.cost`。
- 参数不是一律生效：`gpt-4o-mini`、`gpt-5.4-mini` 返回 logprobs，`gpt-6.2-sol` 200 但丢掉，Gemini 在 OpenAI 兼容路径直接拒 `logprobs`/`seed`。
- 输入 token 按协议不同、还会随路由变；`gpt-6.2-sol` 的 Responses 路由多 296 个。
- 计费是官方价 8 折，$5 起充，base URL `https://api.poixe.com/v1`，Anthropic Messages 是 `https://api.poixe.com`（不带 `/v1`）。

愿意把这些字段露出来的中转站，比只回一个 `{"choices": [...]}` 的好查。你手上那家要是藏路由、静默丢参数、流式不给 usage，先跑完上一份清单，再跑这 6 条。

## 参考来源

- Poixe 文档，指定模型厂商（路由）：https://docs.poixe.com/en/docs/models-pricing/provider-routing
- Poixe 文档，协议兼容性：https://docs.poixe.com/en/api-reference/introduction/protocols
- Poixe 文档，获取模型列表：https://docs.poixe.com/en/api-reference/extension-api/models/overview
- Poixe 文档，Anthropic Messages：https://docs.poixe.com/en/api-reference/text-api/anthropic-messages/overview
- Poixe 价格页：https://poixe.com/pricing
- Poixe 博客，中转站检测清单：https://poixeai.github.io/blog/posts/zh/api-relay-test-checklist/
- Poixe 博客，提示词缓存实测：https://poixeai.github.io/blog/posts/zh/prompt-cache-hit-test-relay/
- Poixe 博客，temperature 0 复现实测：https://poixeai.github.io/blog/posts/zh/temperature-0-determinism-test/
- 以上所有探针输出：2026-12-26 22:08–23:10 CST 发往 `https://api.poixe.com/v1` 的请求。
