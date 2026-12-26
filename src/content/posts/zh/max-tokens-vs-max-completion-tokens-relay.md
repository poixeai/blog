---
title: "max_tokens 还是 max_completion_tokens？同一个 API 中转 13 个模型实测：3 种 400，还有 200 但一个字都没有"
pubDatetime: 2026-12-26T20:35:00Z
modDatetime: 2026-12-26T20:35:00Z
description: "同一个 URL、同一句 prompt，四种参数组合：13 个模型在 api.poixe.com 上给出三种 400（OpenAI「不支持该参数」、「两个别一起写」、Google 的 text/plain JSON 数组），gpt-oss-120b 和 gemini-4-neon 则返回 200 但 content 是空字符串——因为上限把思考 token 也算进去了。"
tags: [api, max-tokens, debugging, openai, poixe-ai]
draft: false
---

传 `max_tokens`，回来 `400 Unsupported parameter`；同一个 URL 换 `max_completion_tokens`，另一个模型正常——但是 `200`，`content` 是空字符串。HTTP 状态码不会告诉你哪个模型是哪一种。

这就是全部结论：API 中转只转发 JSON，不会替你统一参数名，各家校验规则原样透传。我们往同一个端点发了四种请求形状，逐个记录是 200、是 400、还是「200 但里面什么都没有」。

## 怎么测的

- 端点：`POST https://api.poixe.com/v1/chat/completions`，同一把 key，2026-12-27 04:05–04:40 CST。
- 提示词：`Reply with exactly one word: OK`。
- 每个模型测四种：只写 `max_tokens: 16`、只写 `max_completion_tokens: 16`、两个都写、两个都不写。
- 13 个模型给出了确定结果。另有 8 个在该时段所有组合都返回 `503 model_overloaded`，不计入：`claude-haiku-4-5`、`claude-sonnet-5-6`、`claude-opus-5-6`、`claude-fable-5-2`、`grok-4.7`、`kimi-k2.7-code`、`kimi-k3`、`o4-mini`。

| 模型 | `max_tokens` | `max_completion_tokens` | 两个都写 | 都不写 |
| :--- | :--- | :--- | :--- | :--- |
| `gpt-4o-mini` | 200 | 200 | **400**「两个不能同时写」 | 200 |
| `gpt-5.2` | **400** 不支持 | 200 | **400** 不支持 | 200 |
| `gpt-5.4` | **400** 不支持 | 200 | **400** 不支持 | 200 |
| `gpt-5.5` | **400** 不支持 | 200 | **400** 不支持 | 200 |
| `o3-mini` | **400** 不支持 | 200 | **400** 不支持 | 200 |
| `gpt-5.6-sol` | 200 | 200 | 200 | 200 |
| `gpt-6.3-astra` | 200 | 200 | 200 | 200 |
| `gemini-3.8-flash` | 200，空，`finish_reason=length` | 200，空，`length` | **400** Google `INVALID_ARGUMENT` | 200 |
| `gemini-4-neon` | 200，空，`length` | 200，空，`length` | **400** Google `INVALID_ARGUMENT` | 200 |
| `deepseek-v4-flash` | 200 | 200 | 200 | 200 |
| `deepseek-v4-pro` | 200 | 200 | 200 | 200 |
| `qwen-plus` | 200 | 200 | 200 | 200 |
| `gpt-oss-120b` | 200，空，`length` | 200，空，`length` | 200，空，`length` | 200 |

## 三种 400，来自三个地方

**1. `gpt-4o-mini`：两个别一起写。** 单独写哪个都 200，一起写就拒绝，`invalid_request_error`：

```
Setting 'max_tokens' and 'max_completion_tokens' at the same time is not supported.
```

**2. `gpt-5.2` / `gpt-5.4` / `gpt-5.5` / `o3-mini`：`max_tokens` 已经没收。** 每次都是同一句，`code: unsupported_parameter`，`param: max_tokens`：

```
Unsupported parameter: 'max_tokens' is not supported with this model. Use 'max_completion_tokens' instead.
```

这和 OpenAI 官方文档一致：Chat Completions 参考页仍列着 `max_tokens`，但标了 **deprecated**，并注明「O 系列模型和部分其他推理模型会拒绝它；要设上限，请删掉 `max_tokens`，改为给 `max_completion_tokens` 一个正整数。该上限同时包含可见输出和 reasoning token」。

**3. Gemini：这是 Google 的报错，不是中转的。** 给 `gemini-3.8-flash` 或 `gemini-4-neon` 同时写两个参数，会拿到一个 **JSON 数组** 的 400，Content-Type 是 `text/plain; charset=utf-8`：

```json
[{"error": {"code": 400, "message": "max_tokens and max_completion_tokens cannot both be set", "status": "INVALID_ARGUMENT"}}]
```

我自己的探测脚本就在这儿崩了——`AttributeError: 'list' object has no attribute 'get'`，因为默认按对象解析。你的客户端如果写 `response.json()["error"]`，Gemini 的拒绝会表现成代码崩溃，而不是一个 400。

## GPT-6 什么都收，比有规则更坑

`gpt-5.6-sol`、`gpt-6.3-astra` 四种写法全部 200——只写 `max_tokens`、只写 `max_completion_tokens`、一起写、都不写都一样。而三代之前的 `gpt-5.2` 直接拒收 `max_tokens`。

也就是说，用最新 GPT-6 调通的代码（旧 SDK 默认值、各种封装、网上大部分教程都写 `max_tokens`），换成 `gpt-5.2`、`gpt-5.4`、`gpt-5.5`、`o3-mini` 的那一秒就 400。DeepSeek、Qwen 和 GPT-6 一样：四种全 200，不吭声。

## 不报错的那种：200 + `finish_reason: "length"` + 空内容

上限给 16 token 时，`gpt-oss-120b` 和两个 Gemini 都返回了「成功」响应，`content` 是空字符串。把上限抬高，同一句话就答得出 `OK`：

| 模型 | 上限 | `completion_tokens` | `reasoning_tokens` | 内容 |
| :--- | ---: | ---: | ---: | :--- |
| `gpt-oss-120b` | 400 | 77 | 67 | `OK` |
| `gemini-4-neon` | 不传 | 96 | 未上报 | `OK` |
| `gemini-3.8-flash` | 400 | 86 | 未上报 | `OK` |
| `gpt-6.3-astra` | 400 | 5 | 0 | `OK` |
| `deepseek-v4-flash` | 400 | 10 | 8 | `OK` |

上限把思考 token 一起算进去了。Anthropic 的 Messages 文档一句话写得很清楚：「思考 token 计入 `max_tokens` 上限」。所以给思考型模型设 16 不是「上限小」，是「上限为零」。

这不是 16 token 才有的怪事。在另一组 5 轮测试里（下一篇文章），把上限定成 **900**：`gemini-4-neon` 五轮回复全是空字符串，`deepseek-v4-flash` 五轮里有两轮为空，`gemini-3.8-flash` 和 `deepseek-v4-pro` 说到一半被截断。这些全都是 HTTP 200、`finish_reason: "length"`、没有 `error` 字段。

## 到底该写哪个

1. **OpenAI `gpt-5.2` 及更新、`o3`/`o4`：**只写 `max_completion_tokens`。
2. **Claude 系列、以及 `/v1/messages`：**写 `max_tokens`（Anthropic 原生协议只有这个；文档也说明思考 token、server tools 会让 `usage.output_tokens` 超过它）。
3. **DeepSeek、Qwen、`gpt-oss`、走 OpenAI 兼容端点的 Gemini：**今天两个名字都收，选一个固定用。
4. **永远不要两个都写。** 两家会拒，其中一家还拒成一半客户端解析不了的样子。
5. **给思考型模型留余量**（2,000–4,000，或者干脆不传），并且检查 `finish_reason == "length"` 和空 `content`——200 不等于有答案。

## 两个说明

Claude 全家在整个测试窗口都是 503 `model_overloaded`，所以这篇**不对** Claude 的参数行为下结论，只引用 Anthropic 文档（Claude 用 `max_tokens`，思考 token 计入其中）。以上测的都是 OpenAI Chat Completions 端点，`/v1/messages` 是另一套参数。

同一小时核过的 Poixe 口径：`GET /v1/models` 188 个模型 ID、官方价 8.0 折、$5 起充；OpenAI 兼容 base `https://api.poixe.com/v1`，Anthropic base `https://api.poixe.com`（不带 `/v1`）。中转能替你省掉多把 key，但省不掉读厂商的参数文档。

## 参考来源

- [OpenAI API 参考 — Chat Completions `create`（`max_completion_tokens`、`max_tokens` 弃用说明）](https://developers.openai.com/api/reference/resources/chat/subresources/completions/methods/create.md)
- [Anthropic API 参考 — Messages（`max_tokens`，思考 token 计入）](https://platform.claude.com/docs/en/api/messages)
- 本人对 `https://api.poixe.com/v1/chat/completions` 的请求，2026-12-27 04:05–04:40 CST，13 个模型 × 4 种参数组合
- `https://api.poixe.com/v1/models` — 188 个 ID，2026-12-27 04:02 CST
- [Poixe 价格页](https://poixe.com/pricing) — 8.0 折、$5 起充
