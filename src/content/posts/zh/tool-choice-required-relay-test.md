---
title: "tool_choice required 不生效？15 个模型 75 次实测：DeepSeek 直接忽略，4 个 Gemini 无视 parallel_tool_calls:false（2026-12）"
pubDatetime: 2026-12-27T07:16:00Z
modDatetime: 2026-12-27T07:16:00Z
description: "给 api.poixe.com 上 15 个模型各发 tool_choice: required、强制指定函数、parallel_tool_calls:false 和 none 四种情况：DeepSeek v4 Flash/Pro 直接 200 回纯文本不调工具，Qwen-plus 被强制指定函数却多调了一个，gemini-3.8-flash 把 city 填成「Bonjour」，gpt-4o-mini 带 tool_calls 时 finish_reason 给的是 stop，函数名不存在时 15 个模型回了五种不同的 400。"
tags: [tool-calling, tool-choice, api-gateway, api-testing]
draft: false
ogImage: "../../../assets/images/blog/tool-choice-required-relay-test-cover.png"
---

![OpenAI 文档：Function calling 指南的 Tool choice 章节](../../../assets/images/blog/tool-choice-required-relay-test-cover.png)

*OpenAI 的 Function calling 指南「Tool choice」小节，2026-12-27 截图：auto / required / 指定函数 / allowed tools，还有一句说 `none` 等同于不传函数。*

「`tool_choice: required` 不生效」多半不是语法写错了，而是模型悄悄决定不调工具，或者调了一个你没要的东西。

**2026-12-27 07:00–07:05（CST）**，我往 `https://api.poixe.com/v1/chat/completions` 给 15 个模型发了 5 种 tool_choice 场景。每个请求里都只声明两个函数——`get_weather(city, date)` 和 `get_time(city)`，别的什么都没有，一共 75 次请求。Claude 照例排除：`claude-sonnet-4-6` 在 07:04 探测时还是 503 heavy load。

参与测试的模型：`gpt-4o-mini`、`gpt-4.1-mini`、`gpt-5.2`、`gpt-5.4-mini`、`gpt-5.5`、`gpt-5.6-sol`、`gpt-6.3-astra`、`deepseek-v4-flash`、`deepseek-v4-pro`、`qwen-plus`、`gemini-3.8-flash`、`gemini-4-neon`、`gemini-helium`、`gemini-3.1-pro-preview`、`gpt-oss-120b`。

## 一句话版本

| 你以为是这样的 | 中转站上实际发生 |
|---|---|
| `tool_choice: "required"` 强制调工具 | 15 个里 12 个调了；DeepSeek v4 Flash/Pro 返回 200 + 纯文本；gpt-oss-120b 返回 400 `tool_use_failed` |
| 强制指定一个函数就只调这一个 | Qwen-plus 返回了两个工具调用；gemini-3.8-flash 把 `city` 填成 `"Bonjour"` |
| `parallel_tool_calls: false` 最多一个调用 | 7 个 GPT 模型、Qwen-plus、gpt-oss-120b 遵守；两个 DeepSeek 加 4 个 Gemini 都返回两个 |
| `tool_choice: "none"` 就不会调工具 | 14 个干净；gpt-oss-120b 回 400「Tool choice is none, but model called a tool」 |
| 有工具调用时 `finish_reason` 是 `tool_calls` | gpt-4o-mini 和 gpt-4.1-mini 的 `tool_calls` 是满的，`finish_reason` 却写 `"stop"` |
| 函数名写错会给出干净的报错 | 15 个都拒了，但用了五种不同的报错格式 |

## 1. tool_choice: "required"，提示词只有 "Hello there."

- **调了工具（12 个）：** 7 个 GPT、`qwen-plus`、4 个 Gemini，各返回 1 个调用。
- **调的是哪个：** 7 个 GPT 和 Qwen 选了 `get_time`，4 个 Gemini 全部选 `get_weather`。没人告诉它们选哪个——`required` 只要求「必须调一个」。
- **每一次的参数都是编的。** "Hello there." 里没有任何城市，模型就自己造：`New York`（gpt-4o-mini、gpt-4.1-mini、qwen-plus、gemini-3.1-pro-preview）、`London`（gpt-5.4-mini、gpt-5.5、gpt-5.6-sol、gpt-6.3-astra、gemini-4-neon）、`San Francisco`（gemini-helium），gpt-5.2 甚至把 `UTC` 当城市填。gemini-3.1-pro-preview 还顺手加了 `date: "today"`。
- **200 但没调工具（2 个）：** `deepseek-v4-flash` → "Hello! Great to see you. What can I help you with today — weather, local time, or something else?"，`deepseek-v4-pro` → "Hello! How can I help you today?"，`finish_reason: "stop"`。`required` 被接受了，但没执行。
- **400（1 个）：** `gpt-oss-120b` → `{"message": "Tool choice is required, but model did not call a tool", "code": "tool_use_failed", "failed_generation": "Hello! How can I assist you today?"}`。至少它明说了。

## 2. 强制指定一个函数，但提示词问的是另一件事

`tool_choice: {"type": "function", "function": {"name": "get_weather"}}`，提示词 "Say hello in French."

- **调了 get_weather（12 个）：** 还是那 12 个。多数填 `{"city":"Paris"}`，好歹是法国城市。
- **Qwen-plus 调了两个：** `get_weather` 和 `get_time`，参数都是 `{"city":"Paris"}`，`finish_reason: "stop"`。强制指定一个函数并没有把数量限制住。
- **gemini-3.8-flash 把答案塞进了参数：** `{"city":"Bonjour"}`。另外三个 Gemini 填的是 `Paris`。
- **DeepSeek 直接无视（2 个）：** `deepseek-v4-flash` → "Bonjour ! 👋"，`deepseek-v4-pro` → "Bonjour !"，都是 200 且没有工具调用。
- **gpt-oss-120b（1 个）：** 400 `tool_use_failed`，`failed_generation: "Bonjour!"`。
- **`finish_reason` 不能当信号用：** 这个场景里 gpt-4o-mini 和 gpt-4.1-mini 都返回了 `tool_calls`，`finish_reason` 却是 `"stop"`；而第 1 个场景里同样是这两个模型返回的是 `"tool_calls"`。形状一样，标签不同。

## 3. parallel_tool_calls: false，提示词要求做两件事

提示词："Get the weather in Paris and the local time in Berlin."

- **只有一个调用（9 个）：** 7 个 GPT（全部只调 `get_weather`）、`qwen-plus`（`get_weather`）、`gpt-oss-120b`（`get_weather`）。它们是用「默默丢掉第二件事」来遵守上限的。
- **两个调用（6 个）：** `deepseek-v4-flash`、`deepseek-v4-pro` 和 4 个 Gemini，在一个回复里同时给了 `get_weather(Paris)` + `get_time(Berlin)`。DeepSeek Flash 还在两个调用旁边附了 `content: "I'll get both for you now."`，GPT 系全程没出现过这种。

这是失败率最高的一个开关：15 个里有 6 个无视 `parallel_tool_calls: false`，4 个 Gemini 全在其中。

## 4. tool_choice: "none"，提示词 "What is the weather in Paris?"

- **没调工具（14 个）：** 全部用文字回答，多数说自己拿不到实时天气并给出去查哪个网站。`tool_choice: "none"` 除了一个之外都生效。
- **gpt-oss-120b：** 400，`{"message": "Tool choice is none, but model called a tool", "code": "tool_use_failed", "failed_generation": "{\"name\": \"get_weather\", \"arguments\": {\"city\": \"Paris\"}}"}`。
- **不是工具的问题，是上限的问题：** `gemini-3.1-pro-preview` 在 400 token 上限处被截断（`finish_reason: "length"`，正文停在 "I don't have access to real-time internet data, so I"）。

## 5. 强制一个不存在的函数

点名 `{"name": "does_not_exist"}`，15 个模型全部 400——但想把 message 读出来，你需要五个解析器：

| 模型 | 400 的 message |
|---|---|
| gpt-4o-mini、gpt-4.1-mini、gpt-5.2、gpt-5.4-mini、gpt-5.5 | `Invalid value for 'function_call': no function named 'does_not_exist' was specified in the 'functions' parameter.`（`param: "function_call"`） |
| gpt-5.6-sol、gpt-6.3-astra | `{"code":"validation_error","message":"Tool choice 'does_not_exist' not found in 'tools' parameter.","param":"tool_choice"}` |
| deepseek-v4-flash、deepseek-v4-pro | `Invalid value for 'tool_call': no function named 'does_not_exist' was specified in the 'tools' parameter.` 外加 `request_id` |
| qwen-plus | `The tool specified in tool_choice does not match any of the specified tools`（`code: invalid_parameter_error`） |
| gemini-3.8-flash、gemini-4-neon、gemini-helium、gemini-3.1-pro-preview | JSON **数组**：`` `allowed_function_names` should be a subset of the provided `function_declarations` names. Found invalid function names: does_not_exist ``（`status: INVALID_ARGUMENT`） |
| gpt-oss-120b | `code=400, message=Requested tool_choice does_not_exist was not defined in the request, type=invalid_request_error` |

字段名也一样乱：老一代 GPT 叫 `function_call` / `functions`，新一代叫 `tool_choice` / `tools`，DeepSeek 说 `tool_call`，Gemini 直接把它内部的 `allowed_function_names` 暴露给你。如果你的错误日志正则只按一家厂商写，这五种里会漏掉四种。

## 6. 文档里一个值得注意的细节

OpenAI 指南里「强制指定函数」写的是 `{"type": "function", "name": "get_weather"}`——那是 Responses 的形状。在 Chat Completions 上我发的是嵌套的 `{"type": "function", "function": {"name": "get_weather"}}`，12 个模型都认。

同一页还有一个提示框：**「GPT-6 Astra 和 GPT-6.1 Sol 的工具调用必须走 Responses API。」** 而在这次测试里，`gpt-6.3-astra` 在 `/v1/chat/completions` 上照样返回了工具调用，没有报错。版本号不同，不值得较真；但这件事本身就说明：别信表格，对着你要上线的那个确切 ID 发一条请求。

![OpenAI 文档：Function calling 指南里 GPT-6 Astra 与 GPT-6.1 Sol 的提示框](../../../assets/images/blog/tool-choice-required-relay-test-2.png)

*OpenAI 的 Function calling 指南，2026-12-27 截图：提示框写着 GPT-6 Astra 和 GPT-6.1 Sol 的工具调用必须用 Responses API。*

## 客户端里该加什么

1. **永远不要从 200 推断「支持」。** DeepSeek 对 `required` 回了 200 + 纯文本，对强制函数回了 "Bonjour !"。你要求了调用，就检查 `tool_calls` 非空，且 `name` 和你指定的一致。
2. **校验参数，不只是 JSON。** `{"city":"Bonjour"}` 是合法 JSON，schema 只写 "string" 的话也过。便宜的做法：必填参数在提示词或上下文里根本没出现，就拒绝执行。
3. **别用 `finish_reason` 做分支。** gpt-4o-mini 和 gpt-4.1-mini 在 `tool_calls` 有内容时给的是 `"stop"`。75 次请求里唯一可靠的判断是 `tool_calls` 非空。
4. **数一下调用数量。** 设了 `parallel_tool_calls: false` 就断言 `len(tool_calls) == 1`，15 个里有 6 个返回两个；强制指定函数就断言只有那一个，Qwen-plus 会多塞一个。
5. **函数名写错本来就该 400，别去解析 message。** 按状态码判断，message 只写日志。
6. **Claude 这次没验到。** 整个窗口里我试的 Anthropic 模型都是 503，这条路径上 Claude 怎么处理强制函数调用，本文没有结论。

2026-12-27 当天 `GET https://api.poixe.com/v1/models` 返回 **188 个模型 ID**，按官网价**打 8.0 折**计费、**$5** 起充，免费层写着占目录 57% 以上——你可以在自己的模型上花几分钱把这五个场景重跑一遍。

## 参考来源

- OpenAI Chat Completions API reference（`tool_choice`、`parallel_tool_calls`、`tools`）：https://developers.openai.com/api/reference/resources/chat/subresources/completions/methods/create/
- OpenAI，Function calling 指南（tool choice、parallel function calling、GPT-6 Astra / GPT-6.1 Sol 提示框）：https://developers.openai.com/api/docs/guides/function-calling
- Google Cloud，Generate content with the Gemini API —— GenerationConfig 与函数调用字段：https://docs.cloud.google.com/gemini-enterprise-agent-platform/reference/models/inference
- Poixe 文档，工具调用限制：https://docs.poixe.com/cn/api-reference/introduction/differences/tools
- Poixe 文档，与官方 API 的差异（不做协议转换）：https://docs.poixe.com/cn/api-reference/introduction/differences/overview
- Poixe AI 价格与免费额度：https://poixe.com/pricing · https://poixe.com/products/free
- 实测：2026-12-27 07:00–07:05 CST 对 `POST https://api.poixe.com/v1/chat/completions` 发 75 次请求（15 模型 × 5 场景）；Claude 排除（07:04 仍 503）
