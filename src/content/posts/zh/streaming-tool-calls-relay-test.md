---
title: "流式 tool_calls 实测：GPT 拆成 10 片、DeepSeek 拆 14 片，Gemini 一片给完还报 finish_reason=stop（2026-12）"
pubDatetime: 2026-12-26T21:15:00Z
modDatetime: 2026-12-26T21:15:00Z
description: "同一个只带一个 function 的流式请求（stream:true、tool_choice:auto）发给 api.poixe.com 上 13 个模型：OpenAI 系把 arguments 切成 10 片，DeepSeek 切成 14 片还带空格，qwen-plus 的后续片 id 是空字符串，Gemini 三个模型整条调用一次给完、没有 index、finish_reason 写的是 stop。"
tags: [tool-calling, streaming, api-gateway, function-calling]
draft: false
ogImage: "../../../assets/images/blog/streaming-tool-calls-relay-test-cover.png"
---

![Poixe 文档的工具调用限制页：自定义 function 工具不受限，厂商内置工具按协议禁用一部分](../../../assets/images/blog/streaming-tool-calls-relay-test-cover.png)

*Poixe 文档（2026-12-27 截取）：你自己定义的 `function` 工具不受限制；Code Execution、File Search 这类厂商内置工具按协议禁用。*

流式工具调用是客户端最容易「静默失败」的地方：HTTP 200、流正常结束，就是没有工具调用，或者参数只剩半截 JSON——因为累加逻辑假设了一种对方并不发的形状。

2026-12-27 凌晨（05:20–05:40 CST），往 `https://api.poixe.com/v1/chat/completions` 发了同一个请求：`stream: true`、`tool_choice: "auto"`，只给一个函数 `get_weather`（`city`、`unit`，`unit` 枚举 `c`/`f`），提示词是「What is the weather in Paris right now in Celsius? Call the tool.」。13 个模型全部 200、全部发起了调用，但线上的字节差别很大。

## 各家拆成几片

| 模型 | tool_call 片数 | 总 chunk 数 | `finish_reason` |
|---|---|---|---|
| gpt-4o-mini | 10 | 12 | `tool_calls` |
| gpt-5.2 / gpt-5.5 | 10 | 13 | `tool_calls` |
| gpt-5.6-sol / gpt-6.3-astra | 10 | 11 | `tool_calls` |
| deepseek-v4-flash | 14 | 36 | `tool_calls` |
| deepseek-v4-pro | 14 | 47 | `tool_calls` |
| qwen-plus | 4 | 6 | `tool_calls` |
| gemini-3.8-flash / gemini-4-neon / gemini-helium | 1 | 2 | **`stop`** |
| gpt-oss-120b | 1 | 21 | `tool_calls` |

## OpenAI 系：一个头 + 九片参数

gpt-4o-mini、gpt-5.2、gpt-5.5、gpt-5.6-sol、gpt-6.3-astra 的第一片带 `id`（`call_…`）、`type: "function"`、`function.name: "get_weather"`、`arguments: ""`；之后九片只有参数文本：`{"`、`city`、`":"`、`Paris`、`","`、`unit`、`":"`、`c`、`"}`。拼起来就是合法 JSON。每一片都带 `index: 0`，这是这几个 OpenAI 模型唯一统一的设计。

## DeepSeek：14 片，空格位置不一样

deepseek-v4-flash 和 deepseek-v4-pro 把同一条调用切成 14 片，标点周围带空格：`city`、`"`、`: "`、`Paris`、`"`、`, "`、`unit`、`"`、`: "`、`c`、`"`、`}`。拼回去是 `{"city": "Paris", "unit": "c"}`——合法，只是跟 OpenAI 系不是逐字节一致。两个模型在调用前还会先吐 20–30 个内容为空的块，delta 里带 `reasoning_content` 字段。

## qwen-plus：后续片 id 是空字符串

一共 4 片。后续片长这样：`id: ""`、`type: "function"`、没有 `function.name`、`arguments` 是下一段文本。只有第一片有真 id（`call_5704d6726da346b28eacfa`）。如果客户端「看到 `id` 字段就新建一条调用」，或者断言 `id` 非空，就会多出两三个空调用。同样的请求走 OpenAI 模型从不会发 `id: ""`，所以这个 bug 只在非 OpenAI 供应商身上出现。

## Gemini：一片给完，没有 index，finish_reason 是 stop

试的三个 Gemini（gemini-3.8-flash、gemini-4-neon、gemini-helium）都只发一个带工具调用的块：`arguments: "{\"city\":\"Paris\",\"unit\":\"c\"}"` 完整给全，id 也是真的，块的 `finish_reason` 却是 `"stop"`。同一个请求改成 `stream: false`，返回的 `finish_reason` 是 `"tool_calls"`（gemini-3.8-flash 已验证）。如果你的循环写的是 `if finish_reason == "tool_calls": handle()`，Gemini 的流式调用会直接漏过去。

这一块里还有两个细节：`tool_calls` 对象**没有 `index` 字段**；delta 上挂着一个 `extra_content.google.thought_signature`（一段很长的 base64），是 Google 兼容层用来续推理的。下一步要把 assistant 消息回传时，整条工具调用对象原样留着，别从四个字段自己重建。

## 预算陷阱：推理先把 token 花光

gpt-oss-120b 先花 20 个空块推理，再一片把调用给全（`id: fc_…`、`finish_reason: "tool_calls"`），一条调用总共 21 个块。gemini-3.1-pro-preview 直接被推理拖死：`max_tokens: 200` 时流以 `finish_reason: "length"` 结束，`completion_tokens: 196`，一条工具调用都没有；换成 `max_completion_tokens: 1500` 重发，第一块就给出调用，只用了 116 token。不是坏了，是上限比思考小。

## 网关本身允许什么

自己定义的 function 工具不限：文档明确说自定义 `function` 工具不受限制。受限的是厂商内置工具，当前禁用清单为——Responses 协议的 `code_interpreter`、`computer_use_preview`、`file_search`、`image_generation`；Anthropic Messages 的 `code_execution_20250522`、`code_execution_20250825`；Gemini Content 的 `code_execution`、`file_search`。`web_search`（OpenAI / Anthropic）和 `google_search`、`google_maps`（Gemini）是允许的，按官方同样的规则计费。工具调用被拒或者凭空消失时，先对一遍这张清单，再查自己的 schema。

## 一个能扛住上面所有的解析器

```
calls = {}
async for chunk in stream:
    for choice in chunk.choices:
        for tc in (choice.delta.tool_calls or []):
            slot = calls.setdefault(tc.get("index") or 0, {
                "id": None, "name": None, "type": "function", "args": ""})
            fn = tc.get("function") or {}
            if tc.get("id"):
                slot["id"] = tc["id"]
            if fn.get("name"):
                slot["name"] = fn["name"]
            slot["args"] += fn.get("arguments") or ""
    if chunk.usage:
        usage = chunk.usage
```

三条规则都来自上面的表：缺 `index` 就当 0；`id` 只在非空时覆盖；判断有没有调用看 `calls`，不看 `finish_reason`。另外 `finish_reason` 之后还要继续读——Gemini 每个块的 `usage` 都有，别家把 usage 放在 stop 之后又补的一块里。

所有请求都用 `https://api.poixe.com/v1`（Anthropic Messages 是 `https://api.poixe.com`，不带 `/v1`）。2026-12-27 当天 `/v1/models` 列出 188 个模型 ID，价格按官方价 8 折，$5 起充。

## 参考来源

- Poixe 文档 — 工具调用限制：https://docs.poixe.com/cn/api-reference/introduction/differences/tools
- Poixe 文档 — 文本接口协议兼容性：https://docs.poixe.com/cn/api-reference/introduction/protocols
- OpenAI — Chat Completions streaming events（`delta.tool_calls`）：https://developers.openai.com/api/reference/resources/chat/subresources/completions/streaming-events
- OpenAI — Function calling 指南：https://developers.openai.com/api/docs/guides/function-calling
- Anthropic — Streaming Messages（content block 与 tool_use）：https://platform.claude.com/docs/en/build-with-claude/streaming
- Google — Gemini API function calling：https://ai.google.dev/gemini-api/docs/function-calling
- Poixe 价格页：https://poixe.com/pricing
