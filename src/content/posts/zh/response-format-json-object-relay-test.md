---
title: "response_format json_object 实测：哪些模型要求提示词带 json、哪些直接 400、GPT-5.6/6.3 悄悄忽略（2026-12）"
pubDatetime: 2026-12-26T22:20:00Z
modDatetime: 2026-12-26T22:20:00Z
description: "2026-12-27 用 15 个模型在 api.poixe.com 上实测 response_format：json_object 不带「json」字样时 OpenAI、DeepSeek、Qwen 共 9 个模型回 400，4 个 Gemini 直接 200 返回 JSON 数组，GPT-5.6 Sol 与 GPT-6.3 Astra 连 200 都给了却返回纯文本；json_schema 在 Gemini 上 token 上限太小时返回 200 + 空内容。"
tags: [json-mode, response-format, structured-outputs, api-gateway, api-tips]
draft: false
ogImage: "../../../assets/images/blog/response-format-json-object-relay-test-cover.png"
---

![OpenAI API 文档：Structured model outputs 页面](../../../assets/images/blog/response-format-json-object-relay-test-cover.png)

*OpenAI 的 Structured model outputs 文档页（2026-12-27 截图）。Responses API 用 `text.format` 传 schema，而 Chat Completions 里 SDK 发的仍是 `response_format`。*

「`response_format` 不生效」是写代码时最难查的一类问题：它通常不报错。你要 JSON，要么拿到意料之外的 400，要么拿到 200 和一句人话。

**2026-12-27 06:00–06:20 CST**，我们把三种请求发到 `https://api.poixe.com/v1/chat/completions` 的 15 个非 Claude 模型上：提示词里没有 "json" 字样的 `json_object`、带 "json" 字样的 `json_object`、以及严格 `json_schema`。四个 Claude 模型（`claude-haiku-4-5`、`claude-sonnet-4-6`、`claude-sonnet-4-5`、`claude-haiku-5-5`）在整个时段全部 503「heavy load」，06:03 重试仍然 503，所以本文不含 Claude 结论。其余数据来自返回的 45 次请求。

## 先说结论

| 你以为 | 中转站实际行为 |
|---|---|
| `json_object` 一定返回 JSON 对象 | 第一轮 15 个模型里有 9 个回 400「messages 必须包含 json」 |
| 「必须带 json 字样」是通用规则 | 4 个 Gemini 完全不看这条，200 直接返回 JSON **数组** |
| 200 就说明格式生效了 | GPT-5.6 Sol、GPT-6.3 Astra 返回 200，内容是纯文本，`json_object` 被忽略 |
| `json_schema` 到哪都严格 | 10 个模型正常；4 个 Gemini 在 300 token 上限下返回 200 + **空内容** |
| 15 个模型能横向比 | Claude 整段 503，排除在外 |

## 第一轮：json_object，提示词不写 "json"

请求：`response_format: {"type": "json_object"}`，单条 user 消息「List two colors.」

- **400，json 字样规则（9 个模型）**：`gpt-4o-mini`、`gpt-4.1-mini`、`gpt-5.2`、`gpt-5.4-mini`、`gpt-5.5`、`gpt-oss-120b`、`deepseek-v4-flash`、`deepseek-v4-pro`、`qwen-plus`。
  - OpenAI 与 gpt-oss 原文：`'messages' must contain the word 'json' in some form, to use 'response_format' of type 'json_object'.`
  - DeepSeek 换成自己的措辞：`Prompt must contain the word 'json' in some form...`（带 `request_id`）
  - Qwen 文案相同，`code: invalid_parameter_error`
- **200，返回 JSON 数组（4 个）**：`gemini-3.8-flash`、`gemini-4-neon`、`gemini-helium`、`gemini-3.1-pro-preview` 返回 `["red","blue"]` / `["blue","red"]`。JSON 合法，但不是对象——Google 兼容层把 `json_object` 映射为 `responseMimeType: application/json`，按 Google 文档这只是「强提示」，不是 schema 保证。
- **200，返回纯文本（2 个）**：`gpt-5.6-sol` → "Blue and green."；`gpt-6.3-astra` → "Blue and green"。HTTP 200、`finish_reason: "stop"`、无报错，`response_format` 什么也没做。

## 第二轮：同样调用，但提示词里带 "json"

提示词：「Return a JSON object with keys a (a string naming two colors) and b (an integer from 1 to 10).」

15 个非 Claude 模型全部 200，返回都能 `json.loads` 并能取到 `a`、`b`——第一轮 400 的 9 个也一样。没有 markdown 围栏，没有「Here is」前缀。

一个怪现象：`gpt-5.5` 返回的 JSON 对象，键是 `【system-630-536】` 和 `【user-648-936】`，值分别是它自己的系统提示和我们的消息，而不是答案。JSON 合法、内容错——只包一层 try/except 就信结果，这种响应能把 bug 带上线。

## 第三轮：json_schema，严格模式，以及它悄悄失败的地方

请求：`response_format: {"type": "json_schema", "json_schema": {"name": "colors", "strict": true, "schema": {"type": "object", "properties": {"a": {"type": "string"}, "b": {"type": "integer"}}, "required": ["a", "b"], "additionalProperties": false}}}`，提示词完全不提 JSON。

| 模型 | 状态 | 内容 | finish_reason | completion_tokens |
|---|---|---|---|---|
| gpt-4o-mini、gpt-4.1-mini、gpt-5.2、gpt-5.4-mini、gpt-5.5、gpt-5.6-sol、gpt-6.3-astra | 200 | `{"a":"...","b":7}` | stop | 9–94 |
| deepseek-v4-flash、deepseek-v4-pro | 200 | 符合 schema | stop | 69–107 |
| qwen-plus、gpt-oss-120b | 200 | 符合 schema | stop | 19–246 |
| gemini-3.8-flash、gemini-4-neon、gemini-helium、gemini-3.1-pro-preview | 200 | **空字符串** | **length** | 285–300（顶到上限） |

Gemini 那一行是坑：300 token 上限下 HTTP 200、没有错误码、`content` 为空、`finish_reason: "length"`。把 `max_tokens` 提到 2000 后，4 个 Gemini 全部返回正确对象——代价是一个两字段对象吃掉 208（`gemini-3.8-flash`）、352（`gemini-4-neon`）、472（`gemini-helium`）、390（`gemini-3.1-pro-preview`）个 completion token。这些思考 token 和输出共用同一个上限；Google 文档也提醒 JSON 模式「不保证 100% 合法 JSON」，而 token 账本才是 200 上限把正常请求变成空字符串的原因。

![Google AI Studio 文档：Structured outputs 页面](../../../assets/images/blog/response-format-json-object-relay-test-2.png)

*Google Gemini API 的 Structured outputs 文档页（2026-12-27 截图）。Gemini 原生用 `responseSchema` 接 JSON Schema；OpenAI 兼容层把 `json_object` 映射为 `responseMimeType: application/json`，只是提示。*

同样 4 个 Gemini 在 2000 上限下跑 `json_object` 也正常（208–239 completion token），返回带两个键的对象。

## 客户端要改的五件事

1. **只用 `json_object` 不传 schema 时，提示词里一定保留 "json" 字样。** 9 个模型会 400；更危险的是 GPT-5.6 Sol / GPT-6.3 Astra，200 返回纯文本。
2. **需要固定结构就用 `json_schema`。** 所有非 Claude 模型都接受严格 schema 并返回两个必填键；Gemini 的 `json_object` 只保证「任意合法 JSON」，连数组都给。
3. **给 Gemini 留足 token。** `json.loads()` 之前先看 `finish_reason == "length"`；200 里的空字符串是 token 预算问题，不是解析问题。
4. **校验解析后的对象，而不只是能不能解析。** gpt-5.5 的怪对象和 Gemini 的数组都能解析成功。
5. **别假设同一个端点下 `response_format` 行为一致。** Poixe 文档写明不做协议转换：Chat Completions 请求会到各厂商自己的兼容实现，5.6 / 6.3 这种「200 但不执行参数」的情况会被 400 遮住。

## 顺带核对的事实

2026-12-27 当天 `GET https://api.poixe.com/v1/models` 返回 **188 个模型 ID**；官方价 **8.0 折**、**$5 起充**，免费模型页口径为 57%+ 覆盖——想先低成本验证 JSON 输出的，可以拿免费模型先跑一遍 schema 再上生产。

## 参考来源

- OpenAI Structured model outputs：https://developers.openai.com/api/docs/guides/structured-outputs
- OpenAI Chat Completions API 参考（`response_format`）：https://developers.openai.com/api/reference/resources/chat/subresources/completions/methods/create/
- Google Gemini API Structured outputs：https://ai.google.dev/gemini-api/docs/structured-output
- Google Cloud Generate content with the Gemini API — GenerationConfig（`responseMimeType`、JSON 模式提示）：https://docs.cloud.google.com/gemini-enterprise-agent-platform/reference/models/inference
- Poixe Docs 兼容性与差异（不做协议转换）：https://docs.poixe.com/en/api-reference/introduction/differences/overview
- Poixe AI 价格与免费模型：https://poixe.com/pricing · https://poixe.com/products/free
- 实测：2026-12-27 06:00–06:20 CST 向 `POST https://api.poixe.com/v1/chat/completions` 发 45 次请求（15 模型 × 3 变体；Claude 因 503 排除）
