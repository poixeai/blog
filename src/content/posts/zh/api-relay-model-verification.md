---
title: "中转站检测：你调的 Claude 真是 Claude 吗？5 个查「掺水」的硬方法（2026）"
pubDatetime: 2026-12-23T03:05:00Z
modDatetime: 2026-12-23T03:05:00Z
description: "问模型「你是谁」没用，/v1/models 列出来也说明不了什么。用 tokenizer 差值、thinking signature、后台 requested/processed 日志、账单反推和固定上游五招，可以给中转站查掺水、换模型留证据。"
tags: [api-gateway, api-tips, pricing]
draft: false
ogImage: "../../../assets/images/blog/api-relay-model-verification-cover.png"
---

![Poixe 文档：View Logs 页面](../../../assets/images/blog/api-relay-model-verification-cover.png)

*docs.poixe.com 的 View Logs 页面（2026-12-23）：每条日志都保留你请求的模型和实际处理的模型、供应商。*

中文圈里这事有两个说法：中转站「掺水」或者「换模型」。你按 Claude Opus 5.6、GPT-6.2 Sol 的价格付钱，背后实际应答的却是一个便宜模型。输出风格越来越像，光看聊天内容经常分辨不出；不老实的中转站更不会主动交代。

好消息是不用靠猜。下面 5 个方法能留下可复查的证据，而且都能用普通 key 跑。文中数字和文档原文来自 2026-12-23 当天对 Poixe AI 和各家官方文档的核对。

## 先排除两个「什么也证明不了」的方法

**问模型「你是什么模型」。** 自我认知只是提示词层面的行为，中转站在前面塞一句「你是 Claude，由 Anthropic 开发」，很多模型都会照念。就算直连官方端点，模型的自我认知也不可靠。

**看 `/v1/models`。** 把一个 ID 写进模型列表，成本就是一行 JSON。2026-12-23 实测 `GET https://api.poixe.com/v1/models` 返回 HTTP 200、15,566 字节、188 个模型 ID，字段只有 `id`、`object`、`created`、`owned_by`。它只能证明这个名字存在，不能证明你的请求到了对的权重。

## 1. tokenizer 差值：最便宜、最客观的指纹

每个响应都带 `usage.prompt_tokens`。token 数由模型的分词器（tokenizer）产生，不同家族、不同代际的分词器不一样。

Anthropic 的文档直接留了可以下手的缝：「**Claude 4.7 及之后的模型和 Claude Mythos Preview 使用了新分词器；同样的输入文本比早期模型多出约 30% 的 token。**」也就是说，如果你按 `claude-sonnet-5-6` 付钱，返回的 prompt_tokens 却和旧版 Claude 分词器对得上，就值得问一句。

为了抵消中转站偷偷加的 system prompt，用同一段文本发两次请求：一次传 `T`，一次传 `T + T`（文本重复一遍）。两次 prompt_tokens 的差值就是 `T` 单独的 token 数：

```
tokens(T) ≈ prompt_tokens(T + T) − prompt_tokens(T)
```

同一段文本再到官方端点（或用厂商自己的 `count_tokens` 接口：Anthropic 是 `POST /v1/messages/count_tokens`）跑一遍，把数字存成基线。两个注意点：相减前记得把 usage 里缓存相关的 token 字段加进去；另外 Poixe 本身没有 count_tokens 路由——实测 `POST https://api.poixe.com/v1/messages/count_tokens` 返回 404 page not found，所以只能用两次调用的差值法。

## 2. 协议原生字段：换掉的模型伪造不出来

如果中转站卖的是推理模型，就去要只有官方协议才会返回的字段：

- **Anthropic extended thinking** 会在回答前返回 thinking 块，每块带一个 **signature**。官方文档的定义是「完整思考内容的加密副本，Claude 下一轮可以接着用」。
- **OpenAI Responses** 的 reasoning items 是不透明的；在无状态模式（`store: false`，或启用了零数据保留 ZDR）下，`output` 里的 reasoning item 默认带 `encrypted_content` 字段，且 API 不会返回推理正文。

你买的是「Claude Opus 5.6 thinking」，回来却没有 `signature`；或者「GPT-6.2 Sol reasoning」根本没有 reasoning items——要么没走官方协议，要么中间多了一层把字段吃掉的转换器。Poixe 文档把这个边界写得很清楚：请求直接按该协议走厂商官方实现，不把 Chat Completions 和 Messages 互转。

## 3. 响应里的 model 字段和后台 requested/processed 日志

先看响应体里的 `model` 是不是你请求的那个 ID，有些便宜中转站会回一个泛化名或错的版本号。更硬的是服务端日志能把**请求的**和**实际处理的**摆在一起对比：

按 Poixe 的 View Logs 文档，每条成功计费的请求都会记录（保留最近 3 天）：请求模型 / 实际处理模型、请求供应商 / 实际处理供应商、prompt/completion/缓存 token 数、费用、分段延迟和请求 ID。这种字段设计才能让你事后审计，而不是信官网宣传页。如果一家中转站从头到尾没有任何「实际处理的模型」字段，那出问题你也没法查。

## 4. 账单反推、上下文上限和缓存行为

拿 `usage` 乘公开单价，和账单那一行对一下。Poixe 每个模型的单价都公开，并按厂商官方价 0.8 折计费（2026-12-23 核对的 price_v2 里 `level_config` 为 0.8）。token 消耗和模型宣称的分词器量级对不上，就是一个信号。

再试它标的上下文窗口：把输入按步骤加到接近宣称的上限。换成上下文更小的便宜模型，通常会远早于价目表上的数字就报错。这个测试要花真 token，每个平台或每个固定路线跑一次就够，不必每次请求都测。

## 5. 固定上游供应商，和官方端点对一次基线

默认路由会挑一个健康的上游，对可用性是好事，但多了一段黑盒。Poixe 支持用 `provider/<base_model>` 前缀固定供应商，文档里的例子有 `openai/gpt-4o`、`azure/gpt-5.2`、`anthropic/claude-sonnet-4-5-20250929`、`google/gemini-2.5-flash`。文档也提醒：指定供应商的计费可能和默认路由不同，生产固定前先确认价格。

固定之后，用同一段固定 prompt 分别在官方端点和中转站跑一遍，对比 token 数（第 1 步）、协议字段（第 2 步）、`model` 回显和回答结构。之后觉得哪里不对，随时可以复跑这份基线。

![Poixe 文档：指定模型厂商（路由）](../../../assets/images/blog/api-relay-model-verification-2.png)

*docs.poixe.com 的「指定模型厂商（路由）」页面，2026-12-23。*

## 对照清单

| 检查项 | 看起来正常 | 看起来可疑 |
| --- | --- | --- |
| tokenizer 差值 | 契合同代模型的分词器 | 吻合旧版或别家分词器 |
| thinking / reasoning 字段 | 支持时 `signature` 或 `encrypted_content` 在 | 字段缺失或被剥掉 |
| 实际处理模型日志 | requested = processed，供应商可见 | 全站找不到 processed 信息 |
| 账单反推 | usage × 公开单价 = 账单 | token 数明显不属于这个模型 |
| 上下文上限 | 接近宣称窗口仍可用 | 远早于宣称值就失败 |

没有哪一项能单独当铁证。但同时把三四个指标叠起来，换模型的成本就高得难以藏住；更明显的信号其实是透明度：一个敢公开模型列表、逐模型价格、供应商固定和 requested/processed 日志的中转站，想偷偷做手脚难得多。2026-12-23 当天，Poixe 公开了 188 个模型 ID，价格按官方价 0.8 折，$5 起充，同一批模型支持 OpenAI Chat Completions、Responses、Anthropic Messages 和 Gemini 四种协议（`https://api.poixe.com/v1`，Anthropic Messages 为 `https://api.poixe.com`，不带 `/v1`）。

## 参考来源

- Poixe 文档 — 查看日志：https://docs.poixe.com/en/docs/dashboard/logs
- Poixe 文档 — 指定模型厂商（路由）：https://docs.poixe.com/en/docs/models-pricing/provider-routing
- Poixe 文档 — 文本接口协议兼容性：https://docs.poixe.com/en/api-reference/introduction/protocols
- Poixe 文档 — 获取模型列表：https://docs.poixe.com/en/api-reference/extension-api/models/overview
- Anthropic 文档 — Token counting（Claude 4.7+ 新分词器说明）：https://platform.claude.com/docs/en/build-with-claude/token-counting
- Anthropic 文档 — Thinking（thinking 块与 signature）：https://platform.claude.com/docs/en/build-with-claude/thinking
- OpenAI 文档 — Reasoning guide（reasoning items、`encrypted_content`）：https://developers.openai.com/api/docs/guides/reasoning
- Poixe AI 价格页：https://poixe.com/pricing
- 2026-12-23 实测：`GET https://api.poixe.com/v1/models`（200，188 个 ID）、`POST https://api.poixe.com/v1/messages/count_tokens`（404）
