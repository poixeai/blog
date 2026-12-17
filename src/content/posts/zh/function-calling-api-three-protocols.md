---
title: "Function Calling API 2026：同一个天气工具，OpenAI、Claude、Gemini 三种写法对照"
pubDatetime: 2026-12-17T12:22:00Z
modDatetime: 2026-12-17T12:22:00Z
description: "函数调用（Function Calling）的逻辑每家一样，JSON 却不能照抄。同一个 get_weather 工具在 OpenAI Chat Completions、Responses、Anthropic Messages 和 Gemini 里的写法，以及中转网关会禁掉哪些内置工具。"
tags: [function-calling, api-tips, openai, anthropic, gemini]
draft: false
ogImage: "../../../assets/images/blog/function-calling-api-cover.png"
---

![OpenAI 开发者文档的 Function calling 指南](../../../assets/images/blog/function-calling-api-cover.png)

*截图：OpenAI 开发者文档 Function calling 指南，现在默认展示 Responses API 示例，2026-12-17 抓取。*

Function calling（函数调用，也叫 tool calling）各家的思路一模一样：你用 JSON Schema 描述一个函数，模型决定要不要调用并返回结构化参数，你的代码执行完把结果塞回去，模型再给最终回答。变的是字段名、参数形态，以及你必须原样回传的那个 ID。

下面这个 `get_weather` 工具，分别按 OpenAI、Anthropic、Google 官方文档（2026-12-17 核对）写一遍，最后讲一个文档里很少提的事：走中转网关时，哪些工具会被拦。

## 循环本身没区别

1. 发用户消息 + 工具定义列表；
2. 模型返回一个工具调用，而不是（或者先于）文字；
3. 你去执行它要的操作；
4. 把调用和结果追加进对话，再发一次；
5. 模型带着结果给出回答。

下面所有差异，都只是第 1 步和第 4 步用不同方言写。

## OpenAI：Chat Completions 和 Responses

**Chat Completions** 把内容包在 `function` 里：

```json
{
  "model": "gpt-5.6-terra",
  "tools": [{
    "type": "function",
    "function": {
      "name": "get_weather",
      "description": "Get the current weather for a city.",
      "parameters": {
        "type": "object",
        "properties": { "location": { "type": "string" } },
        "required": ["location"]
      }
    }
  }],
  "messages": [{ "role": "user", "content": "Weather in Paris?" }]
}
```

返回在 `choices[0].message.tool_calls[]`，每项带 `id`、`function.name` 和 `function.arguments`——注意 `arguments` 是 **JSON 字符串**不是对象，要自己 parse。回传时发一条 assistant 消息加每个调用一条：

```json
{ "role": "tool", "tool_call_id": "call_abc123", "content": "{\"temp_c\": 25}" }
```

**Responses API** 把工具定义拍平：`{"type": "function", "name": "get_weather", "description": "...", "parameters": {...}}`。输出是一个 `type: "function_call"` 的 item，带 `call_id`、`name` 和 JSON 编码的 `arguments`；结果用 `{"type": "function_call_output", "call_id": "call_abc123", "output": "..."}` 回传。

两条 OpenAI 专属规矩：文档写明 **GPT-6 Astra 和 GPT-6.1 Sol 的工具调用必须走 Responses API**；`tool_search`（把不常用工具的 schema 延迟加载）只支持 `gpt-5.4` 及以后。`tool_choice: {"type": "function", "name": "get_weather"}` 强制调某一个函数，`parallel_tool_calls: false` 限制一轮只调一个。

## Claude：Anthropic Messages

Anthropic 用 `input_schema` 而不是 `parameters`，参数返回时就是 JSON 对象：

```json
{
  "model": "claude-sonnet-5-5",
  "max_tokens": 1024,
  "tools": [{
    "name": "get_weather",
    "description": "Get the current weather for a city.",
    "input_schema": {
      "type": "object",
      "properties": { "location": { "type": "string" } },
      "required": ["location"]
    }
  }],
  "messages": [{ "role": "user", "content": "Weather in Paris?" }]
}
```

Claude 想调用时返回 `stop_reason: "tool_use"` 和一个 `tool_use` 内容块，含 `id`、`name`、`input`。回传时把 assistant 的 content 原样追加，再加一条 user 消息，里面放 `tool_result` 块：

```json
{
  "role": "user",
  "content": [{
    "type": "tool_result",
    "tool_use_id": "toolu_01A...",
    "content": "15 degrees Celsius, partly cloudy"
  }]
}
```

`tool_choice: {"type": "auto", "disable_parallel_tool_use": true}` 限制一轮最多一个调用；`{"type": "tool", "name": "get_weather"}` 强制调用。一个容易忽略的计费点：只要带了 `tools`，API 会自动加一段工具使用的 system prompt，算输入 Token——**Claude Sonnet 5.5 和 Opus 5.5 在 auto / none 下是 286 Token**，强制调用时更多。

## Gemini：两条路，同一个模型

Google 文档现在主推较新的 **Interactions API**：工具写成 `{"type": "function", "name": "get_weather", "description": "...", "parameters": {...}}`，读 `interaction.steps[]` 里 `type: "function_call"` 的步骤（字段 `name`、`arguments`、`id`）；结果用带 `call_id` 的 `function_result` 步骤回传，自己管历史时传 `store: false`。

Poixe 提供的 **generateContent** 这条路仍然完全受支持——Google 迁移指南原话如此，只是建议新项目用 Interactions。这里工具列表是 `tools: [{"functionDeclarations": [{ "name", "description", "parameters" }]}]`；响应是带 `functionCall: { "name", "args" }` 的 part，下一轮加一个 `role: "user"` 的 part，内含 `functionResponse: { "name", "response", "id" }`。Gemini 3 及以后在 `v1beta1` 上必须把 `functionCall.id` 对上；并行的多个调用要在同一个 `Content` 里按原顺序回传，否则直接 400。

## 字段对照表

| 协议 | 工具 schema 字段 | 调用标记 | 回传字段 | 要回传的 ID |
|---|---|---|---|---|
| OpenAI Chat Completions | `tools[].function.parameters` | `message.tool_calls[]` | `role: "tool"` | `tool_call_id` |
| OpenAI Responses | `tools[].parameters` | output item `function_call` | `function_call_output` | `call_id` |
| Anthropic Messages | `tools[].input_schema` | 内容块 `tool_use` | 内容块 `tool_result` | `tool_use_id` |
| Gemini generateContent | `tools[].functionDeclarations[]` | part `functionCall` | part `functionResponse` | `id`（v1beta1，Gemini 3+） |
| Gemini Interactions | `tools[]` + `type: "function"` | step `function_call` | step `function_result` | `call_id` |

## 中转网关会改什么：内置工具

自定义函数到处都能用，厂商**内置工具**就不一定了。上游对内置工具单独计费（按次、按秒、按文件），聚合网关很难精确分摊，所以 Poixe 在文档里列了禁用清单：

| 协议 | 禁用的内置工具 | 仍可用 |
|---|---|---|
| OpenAI Responses | `code_interpreter`、`computer_use_preview`、`file_search`、`image_generation` | `web_search`（按官方规则计费） |
| Anthropic Messages | `code_execution_20250522`、`code_execution_20250825` | `web_search` |
| Gemini Content | `code_execution`、`file_search` | `google_search`、`google_maps` |

![Poixe 文档：工具调用限制](../../../assets/images/blog/function-calling-api-2.png)

*截图：Poixe 文档「工具调用限制」页——自定义 function 不受限，只针对厂商内置工具，2026-12-17 抓取。*

文档的原则是「能用则用，无法计费/不可控的才禁用」，并明确自定义 `function` 工具不受这些限制。还有一点很关键：Poixe **不做协议转换**——用 Chat Completions 调 Claude，走的是 Anthropic 官方的 Chat Completions 兼容实现，厂商自己的坑仍然在。

## 价格与端点

工具定义、工具结果、工具使用的 system prompt 都按输入 Token 计费，所以一长串工具列表不是免费的——`tool_search` 就是为这个存在的。Poixe 上所有模型按官方价再打 **8.0 折**（减 20%），**最低 5 美元起充**，2026-12-17 核对模型列表共 **186 个**。OpenAI 系协议 base URL 是 `https://api.poixe.com/v1`；Anthropic Messages 是 `https://api.poixe.com`（不带 `/v1`）；Gemini Content 是 `https://api.poixe.com/v1beta/models/<model>:generateContent`。

## 参考来源

- OpenAI — Function calling 指南：https://developers.openai.com/api/docs/guides/function-calling
- Anthropic — Tool use with Claude：https://platform.claude.com/docs/en/agents-and-tools/tool-use/overview
- Google — Function calling with the Gemini API：https://ai.google.dev/gemini-api/docs/function-calling
- Google Cloud — Migrate to the Interactions API：https://docs.cloud.google.com/gemini/platform/models/capabilities/interactions/migrate-to-interactions-api
- Poixe 文档 — 文本接口协议兼容性：https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe 文档 — 工具调用限制：https://docs.poixe.com/cn/api-reference/introduction/differences/tools
- Poixe 文档 — 接口地址：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI 价格页：https://poixe.com/pricing
- 模型列表：https://api.poixe.com/v1/models（186 个，2026-12-17 实测）
