---
title: "Poixe 免费模型能调工具吗？24 个 :free ID 实测：13 个给出 tool_call，Gemini 卡在 thought_signature（2026-12）"
pubDatetime: 2026-12-27T03:22:00Z
modDatetime: 2026-12-27T03:22:00Z
description: "把同一个 get_weather 工具 schema 发给 24 个 Poixe :free 模型 ID：13 个返回正确的 tool_calls，3 个 429，9 个 503；第二轮 11 个里 9 个通过，两个 Gemini 报 400 是因为循环里丢了 extra_content.google.thought_signature。同一请求的 prompt_tokens 从 57 到 244。"
tags: [function-calling, free-models, api-gateway, gemini, testing]
draft: false
ogImage: "../../../assets/images/blog/free-models-tool-calling-poixe-cover.png"
---

![Poixe 文档「工具调用限制」：自定义 function 工具不受限，受限的是厂商内置工具](../../../assets/images/blog/free-models-tool-calling-poixe-cover.png)

*截图：docs.poixe.com，「工具调用限制」页——你自己定义的 `function` 工具不受限，受限的是厂商内置工具。2026-12-27 截。*

Poixe 的免费额度定位是「测试用」：80 个可调用的 `:free` ID，按桶分配 2 到 20 rpm。所以我第一个想知道的是：免费档到底能不能做 **function calling**，还是工具调用只给付费模型。

**2026 年 12 月 27 日 11:08–11:20（北京时间）**，我把同一个单工具请求发给 **24 个 `:free` ID**（名单来自 `backend.poixe.com/api/tool/free_paid_models`，含重试共 26 次请求）：`POST https://api.poixe.com/v1/chat/completions`，`tool_choice: "auto"`，`max_tokens: 200`，提示词只有一句：“What's the weather in Paris right now? Use the get_weather tool.”

## 24 个 ID 的答卷

| 结果 | ID | 数量 |
| :--- | :--- | ---: |
| 200，返回正确的 `tool_calls` | `gpt-4o-mini:free`、`gpt-4o:free`、`gpt-4.1-mini:free`、`gpt-5.2:free`、`gpt-5-mini:free`、`gpt-oss-120b:free`、`gemini-2.5-flash:free`、`gemini-2.5-flash-lite:free`、`gemini-2.5-pro:free`、`gemini-3-flash-preview:free`、`qwen-max:free`、`qwen-plus:free`、`qwen3-8b:free` | 13 |
| 429 `rpm_limit_exceeded` | `o4-mini:free`（两次）、`claude-sonnet-4-20250514:free`、`gemini-2.5-pro:free`（第一次） | 3 |
| 503 `model_overloaded` | `claude-sonnet-4-5-20250929:free`、`qwen3-coder-480b-a35b-instruct:free`、`qwen-turbo:free`、`doubao-seed-1-6-250615:free`、`doubao-seed-1-6-flash-250615:free`、`grok-4:free`、`grok-3-mini:free`、`qwq-plus:free`、`gpt-3.5-turbo:free` | 9 |

13 个成功的全是 `finish_reason: "tool_calls"`、`content: ""`，参数是 `{"city": "Paris"}`（三个 Qwen 带了个空格），没有模型偷懒用文字回答。那几次 429 是我自己搓出来的：4 秒一轮等于 15 rpm，而大杯模型限 **2 rpm**（未充值每天 5 次）。`gemini-2.5-pro:free` 12 秒后重试就 200 了。

## 第二轮：把工具结果喂回去

往第一批答复的 11 个模型里追加一条 `role: "tool"` 消息（`{"temp_c": 7, "condition": "rain", "wind_kph": 18}`）。**9 个顺利收尾**——gpt-4o-mini、gpt-4o、gpt-4.1-mini、gpt-5.2、gpt-oss-120b、qwen-max、qwen-plus、qwen3-8b、gemini-2.5-flash-lite，都回了一句含 7°C、下雨、18 km/h 的话。

翻车的两个是另外两个 Gemini：

```text
400  gemini-2.5-flash:free, gemini-3-flash-preview:free
Function call is missing a thought_signature in functionCall parts.
```

这是我测试代码的锅，不是网关的。Gemini 的 tool_call 会多带一个字段：

```json
{"id": "call_10860700764241694977", "type": "function",
 "function": {"name": "get_weather", "arguments": "{\"city\":\"Paris\"}"},
 "extra_content": {"google": {"thought_signature": "EsUC..."}}}
```

我的循环只按 `id` + `type` + `function` 重建 assistant 消息（大部分手写 agent 循环都这么干），把 `extra_content` 丢了。改成**原样回传**整个 assistant 消息后，重试的三个 Gemini 全部 200：`gemini-2.5-flash:free`、`gemini-3-flash-preview:free`、`gemini-2.5-pro:free`。结论：客户端要囤 tool call，就囤整个 message 对象，别只留你看得懂的那三个字段。

## 同一个请求，prompt token 差 4.3 倍

工具 schema 本身也要钱，而且两家算法差得很远。完全相同的请求：

| `:free` ID | prompt_tokens | completion_tokens（含推理） |
| :--- | ---: | :--- |
| `gemini-2.5-flash-lite:free` | 57 | 15 |
| `gpt-4o-mini:free` / `gpt-4o:free` / `gpt-4.1-mini:free` | 59 | 14 |
| `gemini-2.5-flash:free` / `gemini-3-flash-preview:free` | 62 | 16 / 59 |
| `gpt-oss-120b:free` | 135 | 38（11 推理） |
| `gpt-5.2:free` | 140 | 17 |
| `qwen-plus:free` | 162 | 19 |
| `qwen3-8b:free` | 166 | 166（146 推理） |
| `qwen-max:free` | 244 | 17 |

三个要点：同一份 JSON schema，Gemini 和 GPT-4o 系只算约 60 个 prompt token，Qwen 要 200 个。`qwen3-8b:free` 为一次工具调用烧了 **146 个推理 token**，比其他模型整个回答都长。而免费档每请求输入上限是 **4,000 token**，一个胖 schema 先把额度吃掉一截。

## 落地建议

- **工具调用不是付费功能**：能到的免费家族（GPT、Gemini、Qwen）在 `:free` ID 上都能给出合法 `tool_calls`，文档限制的只是厂商*内置*工具。
- **`:free` 仍然只能用 Chat Completions**：按命名文档，`:free` 不能带 provider 前缀，也不能走 Responses 或 Anthropic Messages（见下图）。所以免费档的工具调用只是 Chat Completions 这一条路。
- **给 503 留预算**：这 12 分钟里 24 个 ID 有 9 个返回 `model_overloaded`——和上周免费模型清单那篇看到的规律一致。要维护一个备选列表，而不是押一个 ID。
- **三类 400/429 处理方式不同**：429 是慢一点（且没有 `Retry-After` 头）；503 是换模型；Gemini 的 400 是你的循环丢了字段。

![Poixe 文档「模型命名」第 3 节：:free 只能用默认路由、只能走 OpenAI Chat Completions](../../../assets/images/blog/free-models-tool-calling-poixe-2.png)

*截图：docs.poixe.com，「模型命名」第 3 节——`:free` 只能用 default 路由，且只能用 OpenAI Chat Completions 端点。2026-12-27 截。*

## 参考来源

- Poixe 文档，工具调用限制（自定义 `function` 工具不受限）：https://docs.poixe.com/cn/api-reference/introduction/differences/tools
- Poixe 文档，模型命名（`:free` 规则）：https://docs.poixe.com/cn/api-reference/introduction/model-naming
- poixe.com/products/free —— 大杯 2 rpm / 5 rpd、4,000 输入 / 2,000 输出；小杯 20 rpm / 50 rpd、4,000 输入 / 4,000 输出
- `https://backend.poixe.com/api/tool/free_paid_models`（80 个 `:free` ID，2026-12-27 11:00 CST）
- 实测：`https://api.poixe.com/v1/chat/completions`，2026-12-27 11:08–11:20 CST（24 个 `:free` ID、同一个 `get_weather` schema、第二轮带工具结果）
