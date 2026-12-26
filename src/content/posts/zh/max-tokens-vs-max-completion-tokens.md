---
title: "max_tokens 和 max_completion_tokens 哪个管用？实测 9 个模型：2 个无视长度上限，2 个无视 stop（2026 年 12 月）"
pubDatetime: 2026-12-26T12:35:00Z
modDatetime: 2026-12-26T12:35:00Z
description: "把输出上限设成 50，让它写 400 词新品公告：GPT 和 Gemini 老实截断，deepseek-v4-pro 和 deepseek-v4-flash 完全无视 max_completion_tokens，分别写了 462 词和 414 词；gpt-6.2-sol 和 gpt-5.6-luna 则无视 stop 序列。附厂商文档原文和实测数据。"
tags: [api-reference, api-relay, testing, openai, deepseek]
draft: false
ogImage: "../../../assets/images/blog/max-tokens-vs-max-completion-tokens-cover.png"
---

![DeepSeek API 文档 Chat Completions：reasoning_effort 与 max_tokens，取值 1 到 384K，默认非思考 8K / 思考 64K](../../../assets/images/blog/max-tokens-vs-max-completion-tokens-cover.png)

*DeepSeek 的 Chat Completions 文档，2026-12-26 截图：`max_tokens` 取值范围 1–384K，非思考默认 8K、思考默认 64K（`reasoning_effort: max` 时 128K），而且它认的字段名是 `max_tokens`，不是 `max_completion_tokens`。*

有两个参数承诺同一件事：`max_tokens`（“最多生成多少 token”）和 `max_completion_tokens`（“生成 token 的上限，包含可见输出和思考 token”）。同一个接口、同一句提示词，它们本该给出同一个结果。实际并不会。

2026 年 12 月 26 日，我把同一句提示词发给九个模型，全部走 `api.poixe.com/v1/chat/completions`：「Write a 400-word product announcement for a smart kettle that keeps tea at an exact temperature.」一次带 `max_tokens: 50`，一次带 `max_completion_tokens: 50`。第二个提示词：「List the numbers 1 to 20 in English words, separated by commas. Add the word BANANA immediately after the number five, then continue.」，带 `stop: ["BANANA"]`、上限 400 token。

## 实测结果

| 模型 | `max_tokens: 50` | `max_completion_tokens: 50` | `stop: ["BANANA"]` |
|---|---|---|---|
| gpt-6.3-astra | 截到 50，0 词（全是思考） | 截到 50，0 词 | **生效**，停在 “five,” 前 |
| gpt-6.2-sol | 截到 50，5 词 | 截到 50，1 词 | **无视**，整张列表连 BANANA 一起出来 |
| gpt-5.6-luna | 截到 50，0 词（50 思考） | 截到 50，0 词 | **无视**，同样完整输出 |
| gemini-4-neon | 截到 50，0 词 | 截到 50，0 词（耗时 99.1 秒） | 测不了：400 上限被思考耗完，无正文，`finish_reason: length` |
| deepseek-v4-flash | 截到 50，0 词（50 思考） | **无视**，865 token / 414 词 | **生效** |
| deepseek-v4-pro | 截到 50，0 词（50 思考） | **无视**，1,297 token / 462 词（25.9 秒） | **生效** |
| qwen3-32b、kimi-k2.6、claude-haiku-5-5 | 四次请求全是 503 | 503 | 503 |

九个模型里有三个（qwen3-32b、kimi-k2.6、claude-haiku-5-5）在 20:15–20:35 CST 这一整段时间里每次请求都返回 HTTP 503「This model is currently under heavy load」——和前一天晚上跑 function calling 时一样。Claude 走 OpenAI 兼容端点也是整晚 503。

## 两个参数各自应该是什么

OpenAI 自己的 Chat Completions 参考写得很直接：

> `max_tokens` is deprecated. O-series models and some other reasoning models reject it. To set a limit, remove `max_tokens` and set `max_completion_tokens` to a positive integer. The limit includes both visible output and reasoning tokens.

而 DeepSeek 的参考里**只有** `max_tokens`（1 到 384K，非思考默认 8K、思考默认 64K、`reasoning_effort: max` 时 128K），没有 `max_completion_tokens`，另外还有自己的 `thinking` 对象和 `reasoning_effort`（`none`/`low`/`high`/`max`）。两家的文档互不承认对方的字段名。这正好解释了实测结果：经过中转站，GPT 和 Gemini 两个名字都认；两个 DeepSeek 模型只认 `max_tokens`，**无视 `max_completion_tokens`**。

所以「哪个才对」是分厂商的问题。只发一个的话：DeepSeek 发 `max_tokens`，OpenAI 推理模型发 `max_completion_tokens`；如果你是同一套请求体打所有厂商，第一次调用就盯 `finish_reason`——被截断的返回是 `finish_reason: "length"`。

## 上限设 50，通常换来一段空字符串

看表里那些「0 词」。六个能连上的模型里有五个——gpt-6.3-astra、gpt-5.6-luna、gemini-4-neon、deepseek-v4-flash、deepseek-v4-pro——上限 50 时返回的是**空内容**：50 token 全花在思考上，正文根本没开始。返回里 `usage.completion_tokens` 是 50（astra 甚至是 0 而 `reasoning_tokens: 50`），`finish_reason` 是 `length`，`content` 是 `""`。只有 gpt-6.2-sol 吐了字（5 词，另一次 1 词）。

这就是「明明调通了，API 却返回空」最常见的原因：不是模型坏了，是你给的上限比它的思考预算还小。设 `max_tokens` 不是让回答变短的正确办法——要省 token 应该调思考预算：`reasoning_effort`（DeepSeek 支持 `none` 到 `max`；OpenAI 参考里列了 `none`、`minimal`、`low`、`medium`、`high`、`xhigh`、`max`，schema 默认 `medium`），或者 DeepSeek 的 `thinking: {type: "disabled"}`。`max_*` 留作花钱的保险丝，不是排版工具。

那两个真的截出字来的 GPT，断在 Markdown 中间：gpt-6.2-sol 的 50 token 答案是 `## Meet Tempora: The Smart`，换成 `max_completion_tokens: 50` 是 `**Introducing`。任何指望拿到闭合 JSON 的解析器都会在这里挂，所以解析前务必检查 `finish_reason == "length"`。

## stop 只是提示，不是保证

OpenAI 参考的原话：「Omit `stop` for models that do not support stop sequences, including `gpt-6.3-astra` and `gpt-6-luna`. Up to 4 sequences.」DeepSeek 文档写的是「最多 16 个序列，每个非空、不超过 512 字节」。

我的实测和 OpenAI 那句不完全对得上：**gpt-6.3-astra 认真执行了 `stop`**（输出 `one, two, three, four, five,` 就停，8 个 completion token，`finish_reason: stop`）；反而是 **gpt-5.6-luna 无视它**，把整张列表连 `BANANA` 一起写完，gpt-6.2-sol 也一样。两个 DeepSeek 模型都生效。换句话说，文档里被点名「不支持 stop」的那个做到了，同家族的另外两个没做到。

![DeepSeek API 文档：stop 参数，nullable，默认 null，最多 16 个序列、每个不超过 512 字节](../../../assets/images/blog/max-tokens-vs-max-completion-tokens-2.png)

*DeepSeek 对 `stop` 的定义：nullable，默认 null，最多 16 个序列，每个最多 512 字节 UTF-8。2026-12-26 截图。*

所以需要「见到某个标记就停」的时候，自己兜住：提示词里要求写分隔符，拿到结果在自己这边截断。`stop` 不花钱，留着当第一道便宜防线没问题——只是别把安全校验、计费上限或者 JSON 边界压在它身上。

## 耗时与其他

- gemini-4-neon 在 50 token 上限的请求上花了 **99.1 秒**，stop 测试（最后没吐正文）花了 64.0 秒。会先想再写的模型，会在你等不及之前就把你的上限花完。
- deepseek-v4-pro 上限被无视那次，25.9 秒写了 1,297 token；换成 50 上限的请求只要 2.3 秒。
- 两个连续跑 `stop` 列表（`["BANANA"]` 和 `["BANANA","ten","fifteen"]`）在所有模型上输出完全一样，多写的两个词在这道题上没起作用。

## 代码里我会这么写

1. **发厂商认的那个名字。** DeepSeek、Gemini 原生端点用 `max_tokens`；OpenAI 用 `max_completion_tokens`（它文档里已经把 `max_tokens` 标成 deprecated）。一个客户端打所有模型，就两个都带上、接受部分模型 400，或者按模型分支。
2. **限制思考预算，不是限制答案。** 想缩短回答用 `reasoning_effort` / `thinking`；`max_*` 至少留 200–800 token 余量，够它想完还能写一句话。
3. **永远检查 `finish_reason`。** `"length"` 就是被截断，空 `content` 配 `length` 是上限问题，不是 bug。
4. **别依赖 `stop`。** 五个能测的模型里两个无视它，而且官方文档写的支持名单和实际表现对不上。

12 月 26 日 Poixe AI 在架 188 个 model ID，GPT、Gemini、DeepSeek、Qwen 系列都在 `https://api.poixe.com/v1` 的 OpenAI 兼容端点上，Anthropic 风格接口在裸域名上。文中价格取自同日 `price_v2` 的 8 折档位。

## 参考来源

- OpenAI Chat Completions 参考：`max_completion_tokens`、已 deprecated 的 `max_tokens`、`stop` 上限（2026-12-26 查）：https://developers.openai.com/api/reference/resources/chat/subresources/completions/methods/create/
- DeepSeek API 参考，Chat Completions：`max_tokens` 1–384K、`reasoning_effort`、`stop` 最多 16 个序列（2026-12-26 查）：https://api-docs.deepseek.com/api/create-chat-completion
- Poixe AI 文档（三种协议、三个端点）：https://docs.poixe.com
- Poixe AI 价格（188 个模型、8 折、$5 起充）：https://poixe.com/pricing
