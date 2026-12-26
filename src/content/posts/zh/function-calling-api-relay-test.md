---
title: "Function calling 实测：6 个模型 8 道工具调用题全对，每千次调用最便宜 $0.07、最贵 $2.46（2026 年 12 月）"
pubDatetime: 2026-12-26T11:25:00Z
modDatetime: 2026-12-26T11:25:00Z
description: "同一份三个工具的 JSON Schema、同一个中转接口、6 个模型 8 道题：工具调用全对，prompt token 却从 172 到 625，1000 次调用账单 $0.07 到 $2.46。另外 3 个模型整个时段都是 503。"
tags: [function-calling, api-relay, pricing, testing]
draft: false
ogImage: "../../../assets/images/blog/function-calling-api-relay-test-cover.png"
---

![Poixe 文档：工具调用限制](../../../assets/images/blog/function-calling-api-relay-test-cover.png)

*Poixe 官方文档里的「工具调用限制」页：自定义 function 不限，厂商内置工具受限。截图于 2026-12-26。*

工具调用（tool calling / function calling）通常被认为是模型之间还拉得开差距的地方。于是我做了个小测试：一个 OpenAI 兼容接口、三个很小的工具、8 道题、9 个模型，时间 2026 年 12 月 26 日 19:00–19:20（CST）。

结果无聊但有用：能回答的 **6 个模型每道题都对了**——函数选对、参数是合法 JSON、要求两件事时一次返回两个并行调用、不需要工具时不乱调。真正拉开差距的是账单：**每千次调用 $0.07 到 $2.46，差 35 倍**，而输出质量看不出差别。另外还有 3 个模型全程没回话。

## 我到底发了什么

接口：`https://api.poixe.com/v1/chat/completions`，`tool_choice: "auto"`，非流式，`max_completion_tokens` 1200–1500。工具块是三个函数——`get_weather(city, date, unit)`、`convert_currency(amount, from, to)`、`create_ticket(title, priority)`——紧凑 JSON 共 944 个字符。8 道题分别是：普通问天气、货币换算、「只回 OK」、一句话要两件事（需要同时调两个工具）、中文问天气、「列出你的工具别调用」、带千分位的 `1,200 USD`、以及一个没说城市的天气问题。

## 实测结果

| 模型 | 通过 | prompt token 均值 | completion token 均值 | 平均耗时 | 单次成本 | 每千次成本 |
|---|---|---|---|---|---|---|
| gpt-5.6-luna | 8/8 | 179 | 38.6 | 1.36s | $0.000066 | $0.07 |
| deepseek-v4-flash | 8/8 | 546 | 105.6 | 1.10s | $0.000231 | $0.23 |
| gpt-6.2-sol | 8/8 | 179 | 34.5 | 2.48s | $0.000563 | $0.56 |
| deepseek-v4-pro | 8/8 | 609 | 107.8 | 2.22s | $0.001002 | $1.00 |
| gpt-6.3-astra | 8/8 | 179 | 37.2 | 5.72s | $0.002340 | $2.34 |
| gemini-4-neon | 8/8 | 363 | 132.5 | 9.08s | $0.002461 | $2.46 |

成本按每次响应 `usage` 里的 token 数 × 12 月 26 日 `backend.poixe.com/api/tool/price_v2` 的折后价（0.8 倍档位）算：luna $0.16/$0.96 每百万，deepseek-v4-flash $0.2388/$0.9552，gpt-6.2-sol $1.60/$8，deepseek-v4-pro $1.0746/$3.2239，gpt-6.3-astra $6.40/$32，gemini-4-neon $2.40/$12。

## 真正不一样的地方

**同一份 Schema，prompt token 172 到 625。** 每个请求里的工具块完全一样，用户消息只有一句话。三个 GPT 模型数出来 172–195 个 prompt token，gemini-4-neon 354–380，deepseek-v4-flash 539–562，deepseek-v4-pro 602–625。各家分词和计数方式不同，但你付钱看的是响应里那个数。如果你每次请求都挂 20 个工具，乘数就从这里吃掉利润。

**GPT 系模型多报了一个我没定义的工具。** 让它列出工具时，gpt-6.3-astra、gpt-6.2-sol、gpt-5.6-luna 都吐了四个名字：我定义的三个，加上 `multi_tool_use.parallel`。这是 OpenAI Responses 那套并行包装漏进 Chat Completions 的工具列表。这里无害，但如果你按工具名做路由，撞名是真事。

**中文城市名，有的翻译有的不翻译。** 中文提问时，gemini-4-neon 和 deepseek-v4-pro 写的是 `"city": "Hangzhou"`，而 gpt-6.3-astra、gpt-6.2-sol、gpt-5.6-luna、deepseek-v4-flash 直接把 `"city": "杭州"` 传过来。两种都是合法 JSON，但只有一种能命中你写死英文键的查表函数——归一化得自己做。

**有的模型一边回话一边调工具。** deepseek-v4-flash 在 8 道题里有 2 次返回了非空 `content`（"I'll look that up for you."）外加 `tool_calls`。如果你的代码假设「有 tool_calls 时 content 一定是 null」，就会重复输出或直接报错。

**延迟和价格没关系。** gpt-5.6-luna 平均 1.36s、deepseek-v4-flash 1.10s，gemini-4-neon 平均 9.08s——其中一次只是让它回个「OK」，花了 39.28s。8 次请求里的思考 token：astra 59、sol 37、luna 73、deepseek-v4-pro 319、deepseek-v4-flash 251。

**没有模型乱调工具。** 「只回 OK」和「列出工具」六家都是纯文字；没说城市的天气问题，六家都是反问「哪个城市」而不是瞎编一个。至少在这几道题上，Schema 里 `required` 是兜得住的。

## 另外三个模型全程挂

9 个模型里有 3 个——`qwen3-32b`、`kimi-k2.7-code`、`claude-sonnet-5-6`——**每一次请求都返回 HTTP 503**（19:03–19:20 CST 之间全部失败，19:22 左右单独重试仍是 503）：

```
{"error":{"message":"This model is currently under heavy load. Please switch to another model or try again later."}}
```

20 分钟的窗口里三分之一的模型不可用。跑 Agent 循环时，503 应该当成路由信号（换模型），而不是一条记下来然后原样重试的错误——错误信息本身就叫你换。

## 中转站会禁掉哪些工具

自定义 `function` 工具是安全的。Poixe 文档里「工具调用限制」页写明，限制只针对**厂商内置工具**：内置工具按调用次数、时长或资源单独计费，聚合网关没法稳定分摊。12 月 26 日查到的禁用清单：

- **OpenAI Responses：** `code_interpreter`、`computer_use_preview`、`file_search`、`image_generation`
- **Anthropic Messages：** `code_execution_20250522`、`code_execution_20250825`
- **Google Gemini Content：** `code_execution`、`file_search`

搜索类工具（OpenAI / Claude 的 `web_search`、Gemini 的 `google_search` 和 `google_maps`）仍可用，按官方规则计费。需要执行代码，文档给的出路是把你自己的沙箱包成一个自定义 function。

![Poixe 文档：当前禁用清单（按协议）](../../../assets/images/blog/function-calling-api-relay-test-2.png)

*同一页里的禁用清单：OpenAI Responses 的四个内置工具默认关闭。截图于 2026-12-26。*

## 这个测试证明不了什么

8 道题、跑了一轮、一个中转站，也没测 `strict` 模式。工具结果回传给模型的第二轮没测，一次挂 20 个工具没测，嵌套和数组参数也没测。简单 Schema 上 6/6 全对，只能说明工具调用已经是标配，不能说明你的 15 工具生产 prompt 每家都扛得住。真正影响账单的几件事——每个工具吃多少 prompt token、多出来的隐藏工具名、content 和 tool_calls 同时返回、以及有多少模型会一起 503——厂商对比表里都不写。

## 参考来源

- Poixe 文档「工具调用限制」（2026-12-26 查）：https://docs.poixe.com/cn/api-reference/introduction/differences/tools
- Poixe 文档 Base URL 与协议入口：https://docs.poixe.com/cn/api-reference
- Poixe 价格页（8.0 折、$5 起充）：https://poixe.com/pricing
- 价格接口快照，2026-12-26：`https://backend.poixe.com/api/tool/price_v2`
- 模型列表与数量（188 个）：`https://api.poixe.com/v1/models`，2026-12-26
- 测试记录：8 题 × 8 模型，2026-12-26 19:00–19:22 CST（6 个作答，3 个 503）
