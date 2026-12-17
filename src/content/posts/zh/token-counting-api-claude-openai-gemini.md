---
title: "发请求前先数 Token：Claude count_tokens、OpenAI input_tokens、Gemini countTokens 三家计数接口对照（2026）"
pubDatetime: 2026-12-17T19:15:00Z
modDatetime: 2026-12-17T19:15:00Z
description: "Claude 的 /v1/messages/count_tokens 免费、OpenAI 的 /v1/responses/input_tokens 复用 Responses 输入、Gemini 的 :countTokens 返回 total_tokens；附 400「prompt is too long」、上下文超限的 stop_reason，以及中转站返回 404 时的替代做法。"
tags: [api-tips, token-counting, api-gateway, troubleshooting]
draft: false
ogImage: "../../../assets/images/blog/token-counting-api-cover.png"
---

![Claude Platform Docs: Token counting](../../../assets/images/blog/token-counting-api-cover.png)

*Claude Platform Docs 的 Token counting 页（2026-12-18 截图）：接口和 Messages 吃同样的入参，返回 input_tokens。*

最贵的 400，是在你把整段提示词发完才发现超长的那种。现在三大厂商都给了专门的 Token 计数接口，其中两个免费。但三家长得完全不一样：路径不同、鉴权头不同、返回字段也不同；而且中转站未必会转发它们。

下面按 2026 年 12 月 18 日各家官方文档核对一遍。

## 三个计数接口对照

| 厂商 | 接口 | 返回 | 费用 |
|---|---|---|---|
| Claude | `POST /v1/messages/count_tokens` | `input_tokens` | 免费，按账号档位限速 |
| OpenAI | `POST /v1/responses/input_tokens` | `input_tokens`（object 为 `response.input_tokens`） | 单独调用不另计费 |
| Gemini | `POST /v1beta/models/{model}:countTokens` | `total_tokens` | 免费 |

三家的入参都和真正发请求时一样：system、tools、图片、文件都会被算进去，而不是只算你肉眼可见的那段文字。

## Claude：count_tokens

```bash
curl https://api.anthropic.com/v1/messages/count_tokens \
  -H "x-api-key: $ANTHROPIC_API_KEY" \
  -H "content-type: application/json" \
  -H "anthropic-version: 2026-10-21" \
  -d '{
    "model": "claude-opus-5-5",
    "system": "You are a scientist",
    "messages": [{"role": "user", "content": "Hello, Claude"}]
  }'
```

接之前要知道的几点：

- **免费，但有限速。** 官方文档写明 token counting 免费，按 usage tier 给 RPM：Start 5,000、Build 10,000、Scale 20,000。它和发消息的限速互相独立，数 Token 不会占你正式请求的额度。
- **有些输入它不收。** 服务端工具（web search、web fetch、code execution、tool search）、MCP connector，以及用 `url` 或 `file` 作为来源的 `image`/`document` 块，都会返回 `invalid_request_error`；图片和 PDF 改传 base64。
- **返回的是估算值。** 实际请求的 input 可能差一点点；Anthropic 为系统优化自动加的 Token 不向你计费。
- **换模型要重新数。** Claude 4.7 及之后的模型用了新分词器，同样的文字比旧模型多出大约 30% 的 Token，别拿旧数字估新账。

超上下文的表现也分模型：如果输入本身就超过窗口，API 返回 `400 invalid_request_error`，消息是 “prompt is too long”；Claude 4.5 及之后，输入加 `max_tokens` 超过窗口时请求会被接受，生成撞到上限后以 `stop_reason: "model_context_window_exceeded"` 结束；更早的模型要加 beta 头 `model-context-window-exceeded-2025-08-26` 才有这个行为，否则直接报校验错误。

## OpenAI：input_tokens

```bash
curl https://api.openai.com/v1/responses/input_tokens \
  -H "Authorization: Bearer $OPENAI_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model": "gpt-6.3-astra", "input": "Tell me a joke."}'
```

Python SDK 里是 `client.responses.input_tokens.count(model=..., input=...)`。它沿用 Responses API 的输入格式，文本、消息、图片、文件、工具、对话都能算。

那本地跑 `tiktoken` 不行吗？OpenAI 文档自己列了坑：本地分词器算不了图片和文件，`字符数 / 4` 会明显偏；工具 schema 带来的 Token 很难手工估；不同模型的 reasoning、缓存行为还会改变计数。服务端返回的数里还包含 role、消息边界这类格式 Token，它们不会出现在你的文本里。

文档里的两个要求：`max_output_tokens` 只传给 `responses.create`，计数接口不接受；输出也可能比看见的多——channel、工具调用等格式 Token 不显示在 content 里，所以 `max_tokens` 要留余量。

![OpenAI Developers: Counting tokens](../../../assets/images/blog/token-counting-api-openai.png)

*OpenAI Developers 的 Counting tokens 页（2026-12-18 截图）。*

## Gemini：countTokens

```bash
curl -X POST "https://generativelanguage.googleapis.com/v1beta/models/gemini-4-hydrogen:countTokens" \
  -H "x-goog-api-key: $GEMINI_API_KEY" \
  -H "Content-Type: application/json" \
  -H "Api-Revision: 2026-05-20" \
  -d '{"contents": [{"parts": [{"text": "The quick brown fox."}]}]}'
```

Google 的粗算规则仍然好用：1 个 Token 大约 4 个字符，100 个 Token 大约 60–80 个英文单词。请求发出去后，响应里的 `usage` 才是准数，而且字段最细：`total_input_tokens`、`total_output_tokens`、`total_thought_tokens`、`total_cached_tokens`、`total_tool_use_tokens`、`total_tokens`。

## 中转站实测：这两个接口返回 404

Poixe AI 是按厂商原生协议转发、不做协议转换的，所以只在厂商侧存在的接口，在中转站不一定有路由。2026 年 12 月 18 日实测：

```text
POST https://api.poixe.com/v1/messages/count_tokens   -> 404 page not found
POST https://api.poixe.com/v1/responses/input_tokens  -> 404 page not found
```

所以在这类网关上，比较实际的做法是：纯文本的 OpenAI 格式先用 tiktoken 本地估，正式请求发出去后再看响应里的 `usage`——那本来就是你被计费的数字。想提前压预算，就拿官方价乘平台折扣：Poixe 所有上架模型统一 8.0 折，即官方美元价的 80%。

5 万 Token 输入 + 2 千 Token 输出，按 8.0 折算：

| 模型 | 官方价 | Poixe 折后 |
|---|---|---|
| `claude-haiku-5-5` | $0.006 | $0.0048 |
| `claude-sonnet-5-5` | $0.120 | $0.096 |
| `gpt-6.3-astra` | $0.480 | $0.384 |
| `gemini-3.7-flash` | $0.045 | $0.036 |

## 发送前的 4 条检查

1. 网关有计数路由就直接用；没有就纯文本本地估，发完以 `usage` 为准。
2. 输入加输出一起对上下文窗口；Claude 4.5+ 超了会变成 `model_context_window_exceeded`，而不是 400。
3. 换模型系列就重新数一遍，分词器是会变的。
4. 用了 tools 就多留一点余量给隐藏的格式 Token。

## 参考来源

- Anthropic — Token counting: https://platform.claude.com/docs/en/build-with-claude/token-counting
- Anthropic — Context windows: https://platform.claude.com/docs/en/build-with-claude/context-windows
- OpenAI — Counting tokens: https://developers.openai.com/api/docs/guides/token-counting
- OpenAI — Count input tokens API reference: https://developers.openai.com/api/reference/resources/responses/subresources/input_tokens/methods/count
- Google — Understand and count tokens: https://ai.google.dev/gemini-api/docs/tokens（跳转到 https://aistudio.google.com/docs/tokens）
- Poixe — 与官方接口的兼容性与差异: https://docs.poixe.com/cn/api-reference/introduction/differences/overview
- Poixe — 模型价格文档: https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe — 模型列表与价格快照: https://api.poixe.com/v1/models、https://poixe.com/pricing（2026-12-18 CST 核对）
