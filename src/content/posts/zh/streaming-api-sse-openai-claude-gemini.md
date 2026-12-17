---
title: "流式输出 API 2026 对照：OpenAI、Claude、Gemini 的 SSE 事件、usage 怎么取、断流怎么修"
pubDatetime: 2026-12-17T22:10:00Z
modDatetime: 2026-12-17T22:10:00Z
description: "OpenAI Responses / Chat Completions、Claude Messages、Gemini 三家流式接口对照：读哪些 SSE 事件、Token 用量藏在哪、中途报错长什么样，以及为什么中转站上超过 120 秒的流会被切断。"
tags: [streaming, sse, api-guide, claude, openai, gemini]
draft: false
ogImage: "../../../assets/images/blog/streaming-api-cover.png"
---

![Gemini 流式文档：interaction.created、step.delta、step.stop、interaction.completed 组成的 SSE 事件流](../../../assets/images/blog/streaming-api-cover.png)

*Google 的 Streaming interactions 文档（2026-12-18 核对）：每条 SSE 都是 `event:` 行加一行 JSON `data:`，最后的 `interaction.completed` 才带 `usage`。*

流式本身不要钱——同一个问题，一次性返回还是分五十块蹦出来，Token 单价一样。但三家的写法完全不统一：一块数据叫什么、用量统计藏在哪、HTTP 200 已经发出去之后才出事怎么报，各家一个样。下面按 2026 年 12 月 18 日的官方文档把三家摆在一起，再说走中转时多出来的那个坑。

## OpenAI：两套 API，两种流

**Chat Completions** 还是老式流：`stream: true` 之后是一行行 data-only SSE，每块是 `chat.completion.chunk`，文本在 `choices[].delta.content`，工具参数在 `delta.tool_calls`，最后一块带 `finish_reason`，整条流以 `data: [DONE]` 结束。

用量默认不给。加 `stream_options: {"include_usage": true}`，会在 `[DONE]` 之前多来一块，带整条请求的 `usage`、`choices` 固定为空数组；其余每一块的 `usage` 都是 `null`。官方专门提醒：流一旦中断，这一块可能永远收不到。另外默认每个 chunk 都带一个 `obfuscation` 字符串（用来抹平包长、缓解旁路攻击），嫌占带宽可以设 `stream_options: {"include_obfuscation": false}` 关掉。

**Responses** 则把裸 chunk 换成了有名字的语义事件，在 Python 里就是 `for event in stream` 然后按 `event.type` 分支：

| 事件 | 含义 |
|---|---|
| `response.created` / `response.in_progress` | 请求已受理 |
| `response.output_text.delta` | 文本增量，读 `event.delta` |
| `response.output_item.done` / `response.output_text.done` | 某个 item/片段结束，不代表整条响应成功 |
| `response.completed` | 真正结束，`response.usage` 在此给最终值 |
| `response.incomplete` / `response.failed` / `error` | 需单独处理 |

官方明确说：`output_text.done` 只结束一个文本片段，打印出去的字在拿到 `response.completed` 之前都算“临时结果”；而且迭代器**可能不抛异常就结束**，哪怕响应根本没完成——所以循环退出后要自己检查收到的是哪个终止事件。如果是 `background: true` 加 `stream: true`，从上次保存的事件游标续读同一条响应，别再新建一条。

## Claude：有名字的事件，累计式用量

`/v1/messages` 上加 `stream: true`，SSE 的骨架是固定的：

1. `message_start`：一个 `content` 为空的 Message 对象；
2. 每个内容块依次 `content_block_start`、若干 `content_block_delta`、`content_block_stop`（都带 `index`）；
3. 一个或多个 `message_delta`：改顶层字段，比如 `stop_reason`；
4. `message_stop`。

delta 是分类型的：正文用 `text_delta`；工具调用用 `input_json_delta`，给的是**半截 JSON 字符串**，要把字符串拼起来、等 `content_block_stop` 到了再整体解析（最终的 `input` 一定是对象）；开了思考还有 `thinking_delta`。注意 `message_delta.usage` 里的 Token 数是**累计值**；`ping` 事件可能夹在任意两条事件之间。

200 之后才出错，长这样：`event: error` 加 `{"type":"error","error":{"type":"overloaded_error",...}}`，相当于非流式时的 HTTP 529。用 SDK 会被转成异常，自己读裸 SSE 就得自己接。官方还说事件类型以后会新增，遇到不认识的要忽略而不是崩掉。

两个 SDK 细节：`.messages.stream()` 可以用 `text_stream` 直接拿文本，`get_final_message()` 则把整条流拼回和 `create()` 一样的 Message 对象——`max_tokens` 很大的时候有用，因为 SDK 会内部走流式来躲开 HTTP 超时。流断了要续写：4.5 及以前的模型把已收到的部分作为 assistant 消息放回去继续；4.6 及以后要改成一条 user 消息让模型接着写。tool_use 和 thinking 块没法半截恢复。

![Claude 文档 Event types 一节：四步事件流与 usage 累计提示](../../../assets/images/blog/streaming-api-2.png)

*Claude 的 Streaming messages 文档（2026-12-18 核对）：四步事件流、usage 累计提示和 `overloaded_error` 示例。*

## Gemini：按“步骤”流，不是按 chunk

Google 现在的 Streaming interactions 文档写的是 Interactions API 的流：`stream: true` 之后先来 `interaction.created`，每个步骤是 `step.start` → 若干 `step.delta` → `step.stop`，最后 `interaction.completed` 带 `usage`。步骤有类型：`model_output`（文本）、`thought`（思考摘要，只在你开了 thinking summaries 时才有）、`function_call`（参数以 `arguments_delta` 字符串下发，要自己拼接）。失败时会发 `error` 事件，比如 `{"code":"gateway_timeout"}`。

如果你走的是 Gemini **Content** 协议，流式是另一个地址——`POST .../models/{model}:streamGenerateContent?alt=sse`，每块带 `usageMetadata`（`promptTokenCount`、`candidatesTokenCount`、`totalTokenCount`、`thoughtsTokenCount`）。Poixe 文档里收录的是 Content 协议、不是 Interactions，所以中转上走的是后者。

## 走 Poixe AI 的流式

Poixe 对四种文本协议都是**原样转发、不做协议转换**：OpenAI Chat Completions（`https://api.poixe.com/v1`）、OpenAI Responses（`/v1/responses`）、Anthropic Messages（`/v1/messages`，SDK 的 base URL 填 `https://api.poixe.com`）和 Google Gemini Content（`/v1beta/models/{model}:streamGenerateContent?alt=sse`，鉴权用 `x-goog-api-key`）。计费和流不流没关系：按官方价打 8 折，流式只是延迟选择，不是省钱手段。

真正的坑在主域名：`api.poixe.com` 挂 Cloudflare，有 **120 秒强制超时**，开着的流也一样算。深度思考模型或者长代码回答，可能在 120 秒整被切断。Poixe 文档给的解法是：长流改用裸机副接口 `api-eu-central-1-dc8.poixe.com`、`api-eu-central-1-dc15.poixe.com`（无 120 秒限制、理论约 600 秒，但是单点，客户端要自己做互备切换），或者不经过 CDN 的备用域名 `de-fsn-std.api-px.com`、`nl-ams-cn.api-px.com`。真被切了，还能用 Poixe 的中断响应找回（Recoveries）接口取暂存的半截回复。Base URL 的细节见 [Poixe 接口地址指南](/blog/posts/zh/poixe-base-url-guide/)，协议清单见 [Anthropic 兼容 API 端点](/blog/posts/zh/anthropic-compatible-api-endpoint/)。

## 参考来源

- OpenAI，[Streaming API responses](https://developers.openai.com/api/docs/guides/streaming-responses)、[Chat Completions streaming events](https://developers.openai.com/api/reference/resources/chat/subresources/completions/streaming-events)（2026-12-18 核对）
- Anthropic，[Streaming messages](https://platform.claude.com/docs/en/build-with-claude/streaming)（2026-12-18 核对）
- Google，[Streaming interactions](https://ai.google.dev/gemini-api/docs/streaming)（2026-12-18 核对）
- Poixe，[Anthropic Messages 协议](https://docs.poixe.com/cn/api-reference/text-api/anthropic-messages/overview)、[Google Gemini Content 协议](https://docs.poixe.com/cn/api-reference/text-api/google-gemini-content/overview)、[接口地址](https://docs.poixe.com/cn/api-reference/introduction/base-url)、[价格](https://poixe.com/pricing)
