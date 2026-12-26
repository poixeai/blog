---
title: "同一句话走三种协议，计 79 / 375 / 527 个输入 token：多出来的从哪来（2026 年 12 月实测）"
pubDatetime: 2026-12-26T14:45:00Z
modDatetime: 2026-12-26T14:45:00Z
description: "input_tokens 为什么比自己数的多？同一段 60 词问题走 Chat Completions、Responses、Anthropic Messages、Gemini Content：Chat Completions 五个 GPT 模型都计 79 个输入 token，Responses 三个模型计 375，Claude Sonnet/Opus 5.x 在 Messages 上计 527 而 Haiku 5.5 只有 123。多出来的 token 来源、实测数字和对应花费都在这。"
tags: [api-reference, api-relay, token-counting, 实测]
draft: false
ogImage: "../../../assets/images/blog/protocol-token-overhead-cover.png"
---

![Poixe AI 文档：文本接口协议兼容性——不做协议转换，四种协议一览](../../../assets/images/blog/protocol-token-overhead-cover.png)

*Poixe 的协议兼容页，2026-12-26 截图：四种协议、一个 base URL、协议之间不做转换——这也是同一段文字被计成不同 token 数的原因。*

按自己写的文字估一次请求的成本，在直连 API 上八九不离十。在中转上，模型还没开始读，估价就能差 6 倍。2026 年 12 月 26 日，我把同一段 60 词的提示词（结尾是「Reply with one word only: yes or no」）分别走 `https://api.poixe.com` 的四种协议，读每个协议自己返回的 token 字段。

## 各协议计了多少

| 模型 | Chat Completions | Responses | Anthropic Messages | Gemini Content（原生） |
|---|---|---|---|---|
| gpt-6.3-astra | 79 | 375 | — | — |
| gpt-6.2-sol | 79 | 375 | — | — |
| gpt-5.6-luna | 79 | 375 | — | — |
| gpt-5.4-mini | 79 | 79 | — | — |
| gpt-6.1-terra | 79 | 79 | — | — |
| claude-haiku-5-5 | 503 | — | 123 | — |
| claude-sonnet-5-6 | 503 | — | 527 | — |
| claude-opus-5-6 | — | — | 527 | — |
| gemini-4-neon | 109 | — | — | 109 |
| gemini-3.8-flash | 76 | — | — | 76 |

表里每个数字都来自响应体里的 prompt/input token 字段（`prompt_tokens`、`input_tokens` 或 `usageMetadata.promptTokenCount`）。十个回答全部正确（"no"）。

## Chat Completions 是平的那条线

五个 GPT 模型走 Chat Completions 都恰好计 79 个 prompt token、4–5 个 completion token，`reasoning_tokens: 0`。没有隐藏 system prompt，没有塞进来的工具，思考也基本没开。只要短答案，这条路最便宜也最好算。

## Responses 在五个 GPT 模型里有三个多 296 个 token

同样的文字，`gpt-6.3-astra`、`gpt-6.2-sol`、`gpt-5.6-luna` 走 `/v1/responses` 计 375 个输入 token，`gpt-5.4-mini`、`gpt-6.1-terra` 计 79 个。差别在响应体里就能看见：375 那组的 `tools` 数组多了一项请求里根本没写的 `image_generation`，模型写死 `gpt-image-2-codex`。这份工具定义就是那 296 个 token，占你输入账单的 79%。另一次同批测试里，带这份工具的请求同时是 `store: false`——也就是说这些调用还会静默丢掉多轮状态。

## Claude 5.x 在 /v1/messages 上多背了约 405 个 token

同一道问题，`claude-haiku-5-5` 计 123 个 input token，`claude-sonnet-5-6` 和 `claude-opus-5-6` 计 527 个。为了把它单独拎出来，我给十个 Claude 模型各发了一个字的 `hi`：

| 消息 | claude-4.x | claude-haiku-5-5 | claude-sonnet-5-5 / opus-5-5 | claude-sonnet-5-6 / opus-5-6 | claude-sonnet-5 / opus-5 |
|---|---|---|---|---|---|
| `hi` | 8 | 10 | 415 | 415 | 413 |
| `hi` + system | — | 27 | — | 431 | — |

4.x 模型回一个 `hi` 计 8 个 token，5.x 的 Sonnet 和 Opus 一律 415。再加一段 system prompt，Haiku 从 10 变成 27（+17），Sonnet 5.6 从 415 变成 431（+16）——多出来的那部分没变，说明它是叠在你请求之上的固定块，而不是替换掉你的 system 字段。大约是每次调用 405 个 token，换什么提示词都在。响应体里只能看到 `usage` 字段，看不到块本身的内容；这种 「不管发什么都多一个固定常数」就是被注入了一段 system prompt 的样子。Haiku 5.5 和 4.x 系列没有这一块。

![Poixe AI 文档的 Anthropic Messages 响应示例：usage 里 input_tokens、cache_creation_input_tokens、cache_read_input_tokens、output_tokens 四个字段](../../../assets/images/blog/protocol-token-overhead-2.png)

*Poixe 的 Anthropic Messages 参考页，2026-12-26 截图：一句「Hello!」计 `input_tokens: 9`。响应里没有任何字段会告诉你上游又加了输入 token。*

提示缓存也看不到这块：所有 Claude 调用返回的 `cache_creation_input_tokens` 和 `cache_read_input_tokens` 都是 0，连第二次完全相同的请求也是 0。

## Claude 走 OpenAI 兼容端点直接 503

我把同一段问题也发给了 `/v1/chat/completions` 上的 `claude-sonnet-5-6` 和 `claude-haiku-5-5`，两次都返回：

```
503 This model is currently under heavy load. Please switch to another model or try again later.
```

同一时间 `/v1/messages`（主机是 `https://api.poixe.com`，不带 `/v1`）上的 Anthropic 模型正常回答。Claude 走 Messages 路径。

## Gemini 两种协议计的一样

`gemini-4-neon` 走 Chat Completions 和走原生 `:generateContent` 都报 109 个 prompt token，`gemini-3.8-flash` 两边都是 76，完全一致，没有多余块。差别只在思考 token 报在哪：原生返回 `promptTokenCount: 109`、`candidatesTokenCount: 2`、`thoughtsTokenCount: 174`；走 Chat Completions 时，同一模型在一次思考偏长的运行里报 `completion_tokens: 235`，把思考算进了 completion。提示词一样，但别跨协议对比 Gemini 的输出 token 数。

## 看不见的 token 值多少钱

按 Poixe 折后价（官方价 8 折），每次和每 1,000 次：

| 模型 | 折后输入 $/M | 多出的 token | 每次多花 | 每 1,000 次 | 占输入账单 |
|---|---|---|---|---|---|
| gpt-6.3-astra（Responses） | 6.40 | 296 | $0.001894 | $1.89 | 78.9% |
| gpt-6.2-sol（Responses） | 1.60 | 296 | $0.000474 | $0.47 | 78.9% |
| gpt-5.6-luna（Responses） | 0.16 | 296 | $0.000047 | $0.05 | 78.9% |
| claude-sonnet-5-6（Messages） | 1.60 | 405 | $0.000648 | $0.65 | 76.8% |
| claude-opus-5-6（Messages） | 3.20 | 405 | $0.001296 | $1.30 | 76.8% |

一句话的提示词，这块开销就是账单主体；三千 token 的长提示词，它就只是零头。问题是你不读 usage 字段，就不知道自己处在哪种情况。

## 怎么办

1. **按返回的 `usage` 做预算，别按本地 tokenizer。** 你的 tokenizer 不可能知道中转加了什么。
2. **把 `tools` 跟 `usage` 一起打日志。** `tools` 里多一项就能解释 296 个 token，而且它在受影响模型的每次 Responses 调用里都是悄悄开着的。
3. **短提示词优先 Chat Completions。** 同样的文字、同样的答案，79 对 375。
4. **Claude 5.x 每次调用按多 405 个 token 算**，或者换没有这块的 Haiku 5.5 / 4.x 模型。
5. **Claude 用 `/v1/messages`**，别走 OpenAI 兼容端点。

## 测试环境

`https://api.poixe.com/v1/chat/completions`、`/v1/responses`、`/v1/messages`、`/v1beta/models/<id>:generateContent`，2026-12-26 22:08–22:14 CST 共 36 次调用：5 个 GPT 模型 × 两种协议、3 个 Claude 模型走 Messages、10 个 Claude 模型发 `hi`、2 个 Claude 模型走 Chat Completions、2 个 Gemini 模型 × 两种协议，外加重复请求。当晚 Poixe 有 188 个模型 ID，按官方价 80% 计费，$5 起充。

## 参考来源

- Poixe AI 文档 — 文本接口协议兼容性（「不做协议转换」）：https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe AI 文档 — Anthropic Messages 协议参考（`usage` 示例）：https://docs.poixe.com/cn/api-reference/text-api/anthropic-messages
- Poixe AI 文档 — OpenAI Responses 协议参考：https://docs.poixe.com/cn/api-reference/text-api/openai-responses
- OpenAI API 文档 — Conversation state：https://developers.openai.com/api/docs/guides/conversation-state
- Anthropic 文档 — Messages API 的 usage 字段：https://platform.claude.com/docs/en/api/messages
- Poixe AI 价格页与公开价格接口：https://poixe.com/pricing
