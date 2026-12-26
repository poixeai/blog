---
title: "stream_options.include_usage 实测：13 个模型都不请自来地返回 usage，Gemini 还每个块重复一次（2026-12）"
pubDatetime: 2026-12-26T21:15:00Z
modDatetime: 2026-12-26T21:15:00Z
description: "同一个流式请求，在 api.poixe.com 上对 13 个模型分别试了不写 stream_options、include_usage:true 和 false。结果 usage 每次都有，但挂在哪一个 chunk 上各家不同：Gemini 每个块都给累计值，gpt-6.3-astra 连发两个 finish 块，include_obfuscation:false 在 Google 与 gpt-oss 上是 400。"
tags: [streaming, sse, openai-api, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/stream-options-include-usage-test-cover.png"
---

![Poixe 文档的协议兼容性页面：系统不做协议转换，直接走各厂商自己的 Chat Completions 兼容实现](../../../assets/images/blog/stream-options-include-usage-test-cover.png)

*Poixe 文档（2026-12-27 截取）：中转层不转换协议，请求直接发给各厂商自己的 Chat Completions 兼容实现——这就是同一个字段在各家行为不同的原因。*

写过流式客户端的人，`stream_options: {"include_usage": true}` 基本是复制粘贴来的，然后从最后一个 chunk 里拿 `usage`。这样写的解析器能跑。但放到中转站上，值得搞清楚的是它**为什么**能跑，以及在哪会悄悄失效。

2026-12-27 凌晨（05:00–05:20 CST），往 `https://api.poixe.com/v1/chat/completions` 发了同一个流式请求，测了 13 个模型、三种写法（完全不写 `stream_options`、`include_usage: true`、`include_usage: false`），另外加测了一次 `include_obfuscation: false`。claude-haiku-4-5 三种写法全部 503（heavy load），不进结论。下面所有内容来自那 42 个返回 200 的请求。

## 一句话结论

| 想当然的假设 | 中转站的实际表现 |
|---|---|
| 只有设了 `include_usage: true` 才有 usage | 13 个模型不写 `stream_options` 也返回了 `usage` |
| `include_usage: false` 可以关掉 | 照样返回，这个开关被接受但忽略 |
| usage 在最后一个 `choices: []` 的块里 | 只有 3 个 OpenAI 模型是这样，另外 10 个挂别处 |
| `include_obfuscation: false` 能瘦身 | 3 个 OpenAI 模型生效；Gemini 全家和 gpt-oss-120b 直接 400 |

## usage 永远都在

不写 `stream_options` 时，13 个模型一个都没漏 `usage`；传 `include_usage: false` 也没有一个把它关掉。OpenAI 官方文档写的是：`usage` 只在设了 `stream_options: {"include_usage": true}` 时出现。中转站两头都没按这个约定来——要不要给由上游那一层决定，而这次没有一个上游理这个提示。

实际影响：想靠不拿 usage 块来省流量，省不了；想靠「没有 `usage`」判断流失败了，也别这么写。

## usage 到底挂在哪个块上

| 模型 | chunk 数 | usage 出现位置 | 备注 |
|---|---|---|---|
| gpt-4o-mini | 5+ | 最后一块，`choices: []` | 与 OpenAI 规范一致；每块都带 `obfuscation` |
| gpt-5.2、gpt-5.5 | 4–5 | 最后一块，`choices: []` | 同上，带 `obfuscation` |
| gpt-5.6-sol、gpt-6.3-astra | 2–3 | **第二个** `finish_reason: "stop"` 块 | 连发两个 stop；多出 `cost`、`is_byok`、`cost_details`；`id` 以 `gen-` 开头、`provider: "Azure"` |
| deepseek-v4-flash、deepseek-v4-pro | 10–40+ | 就在 finish 块上（choices 非空） | 多出 `prompt_cache_hit_tokens`；`model` 字段写的是 `deepseek-flash` |
| qwen-plus | 4 | 最后一块 | — |
| gemini-3.8-flash、gemini-4-neon、gemini-helium、gemini-3.1-pro-preview | 2–5 | **每个**块都有，累计值 | 以最后一块为准；计数含思考 token |
| gpt-oss-120b | 20–60 | 最后两个块重复出现 | 先静默推理一大段，再出字 |

同一个接口，四种形状，而且没有一种是错的。Poixe 文档说得很直白：网关「不做协议转换」，Chat Completions 请求发到哪个兼容实现，就读到那个厂商的流——OpenAI 自己的、Azure 的、Google 的兼容层、DeepSeek 的服务器。不是你拿到了一份标准化输出。

## 真正会花钱的坑

**Gemini 每个块都给一遍累计计数。** 让 `gemini-3.8-flash` 列出 1 到 10，两个内容块的 `completion_tokens` 分别是 141 和 146。只读第一块会少算，读最后一块才准。它算的 `completion_tokens` 还包含思考 token：答案 20 个字，计数 141 token；并且没有 `completion_tokens_details`，没法像 GPT 那样把推理和输出拆开。

**gpt-6.3-astra 会发两个 finish 块。** 第 N 块是 `finish_reason: "stop"` + `usage: null`，第 N+1 块几乎重复一遍但带 `usage`，外加 `cost: 0`、`is_byok: true`、`cost_details.upstream_inference_cost`（我们这轮 20 进 5 出的请求是 0.00036）。循环里看到第一个 `finish_reason` 就 `break` 的写法，会把 usage 块丢掉。那个 `cost` 是 0，而且是上游的账，不是你在 Poixe 的账单。

**DeepSeek 把数字直接塞在 finish 块。** `choices[0].delta` 是空对象，`finish_reason: "stop"` 和 `usage` 在同一块里，usage 还带 DeepSeek 专属的缓存计数（`prompt_cache_hit_tokens: 0`、`prompt_cache_miss_tokens: 32`）。只认「`choices` 为空数组」的解析器，会漏掉所有 DeepSeek 调用。

**`include_obfuscation: false` 不可移植。** 在 gpt-4o-mini、gpt-5.2、gpt-5.5 上确实把每个块的 `obfuscation` 字符串去掉了。Gemini 上是 400：`Unknown name "include_obfuscation" at 'stream_options': Cannot find field.`；gpt-5.6-sol 和 gpt-6.3-astra 本来就不发这个字段，传了也白传；gpt-oss-120b 上直接写 `stream_options.include_obfuscation is not supported`。

**另外两个 400 也记一下。** `stream: false` 时带 `stream_options`，返回 `The 'stream_options' parameter is only allowed when 'stream' is enabled.`；把它发到 `/v1/responses`，返回 `Unknown parameter: 'stream_options.include_usage'`（`code: "unknown_parameter"`）——Responses 协议没有这个字段，它的 usage 在 `response.completed` 事件里。

## 另外两个协议

`/v1/responses` 的流结束在 `response.completed`，`usage` 在这个事件的对象里。Anthropic 的 `/v1/messages` 把 usage 拆成两半：`message_start` 带输入侧，`message_delta` 带 `output_tokens` 和 `cache_creation_input_tokens`、`cache_read_input_tokens`。两个协议都不吃 `stream_options`，因为协议本身就没有这个字段。

## 该怎么写

1. 别把 `include_usage` 当成开关，永远在流里找 `usage`。
2. 取**最后一个**带 `usage` 的块，别看到 `finish_reason` 就 `break`。
3. 容忍 `choices: []` 和非空的 choices 两种形态。
4. 只调 OpenAI 自家模型时才考虑 `include_obfuscation`。
5. 遇到 Gemini，记住 `completion_tokens` 含思考，按可见文本的 3–5 倍做预算。

以上都是 Chat Completions；base 是 `https://api.poixe.com/v1`（Anthropic Messages 走 `https://api.poixe.com`，不带 `/v1`）。2026-12-27 当天 `/v1/models` 列出 188 个模型 ID；价格页按官方价 8 折，$5 起充。价格和模型列表会变，钉死某个 ID 前先看一眼 `/v1/models`。

## 参考来源

- Poixe 文档 — 文本接口协议兼容性：https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe 文档 — 与官方接口的差异：https://docs.poixe.com/cn/api-reference/introduction/differences/overview
- OpenAI — Chat Completions streaming events（`stream_options`、`obfuscation`、`usage`）：https://developers.openai.com/api/reference/resources/chat/subresources/completions/streaming-events
- OpenAI — Streaming Responses（`response.completed`）：https://developers.openai.com/api/docs/guides/streaming-responses
- Anthropic — Streaming Messages（`message_start`、`message_delta`）：https://platform.claude.com/docs/en/build-with-claude/streaming
- Poixe 价格页：https://poixe.com/pricing
