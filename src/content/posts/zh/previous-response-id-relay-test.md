---
title: "previous_response_id 在中转 API 上能用吗：19 个 GPT 模型里 12 个保留上下文、7 个静默丢弃（2026 年 12 月实测）"
pubDatetime: 2026-12-26T14:35:00Z
modDatetime: 2026-12-26T14:35:00Z
description: "中转站的 previous_response_id 不生效是怎么回事？我拿 19 个 GPT 模型在 api.poixe.com 上各测 4 次：12 个返回 store:true 并能记住下一轮的暗号，7 个返回 store:false、被塞了一个 image_generation 工具、回答 Unknown。测试中途还有两个模型换了上游通道；store:false 再续会 400，GET /v1/responses/<id> 是 404，非 GPT 模型一律 400 拒绝。"
tags: [api-reference, api-relay, responses-api, 实测]
draft: false
ogImage: "../../../assets/images/blog/previous-response-id-cover.png"
---

![OpenAI API 文档：Passing context from the previous response，说明 previous_response_id 可以串联多轮对话](../../../assets/images/blog/previous-response-id-cover.png)

*OpenAI 的 Conversation state 文档，2026-12-26 截图：`store: true` 加 `previous_response_id`，是官方推荐省掉「重发历史」的做法。*

Responses API 相对 Chat Completions 最好卖的一点就是状态：服务端记住上一轮，下一轮只要带上 `previous_response_id` 就能续。但走中转站，你是在赌别人的代理帮你存这份状态。2026 年 12 月 26 日，我用 `https://api.poixe.com/v1/responses` 测了一遍。

## 测试方法

每个模型三次调用：第一句「Remember this code word: PINE-812. Reply OK only.」，带 `store: true`；第二句「What was the code word? Reply with just the word.」，带第一轮的 `previous_response_id`；第三句不带 id 做对照。之后再加三项：伪造 id、跨模型传 id、`store: false`；最后用 `gpt-5.4-mini` 跑一条三轮对话。

## 同一个端点，两种结果

| 分组 | 模型（共 19 个，每个 4 次） | 响应里的 `store` | 被塞的 `tools` | 「Say OK.」的输入 token |
|---|---|---|---|---|
| 保留状态 | gpt-4o-mini、gpt-4o、gpt-5.1、gpt-5.2、gpt-5.4、gpt-5.4-2026-03-05、gpt-5.4-mini、gpt-5.4-nano、gpt-5.4-pro、gpt-5.6、gpt-5.6-luna、gpt-6.2-astra | `true` | 无 | 9–10 |
| 忽略状态 | gpt-5.6-terra、gpt-6-sol、gpt-6.1-sol、gpt-6.1-terra、gpt-6.2-sol、gpt-6.3-astra、gpt-6-luna | `false` | 1 个（`image_generation`，模型 `gpt-image-2-codex`） | 305 |

第二组的续问返回 HTTP 200，回答是 **"Unknown"**，响应里 `previous_response_id: null`。没有报错，也没有警告。28 次调用里只有一次吭声：

```
400 store: true is not supported on this proxy. Each response request is independent
```

反方向才会报错：把忽略状态模型的 id 传给一个会存状态的模型，返回

```
400 Previous response with id 'resp_0260853c...' was not persisted and cannot be continued with store=true.
    Retry with `store:false` or start a new stored response.
```

![Poixe AI 文档：OpenAI Responses 协议示例里的 previous_response_id null 与 store true](../../../assets/images/blog/previous-response-id-2.png)

*Poixe 的 Responses 参考示例，2026-12-26 截图：`"store": true` 和 `"previous_response_id": null`，这是存状态那组返回的形态；丢状态那组返回的是 `store: false` 外加一个你没要的工具。*

Poixe 文档的 Responses 示例响应里写的是 `"store": true`，跟上表第一组一致；第二组走的是另一个上游代理，会往每个请求里插一个生图工具，然后把状态丢掉。

## 测试中途有两个模型换了阵营

22:06 CST，`gpt-5.6-luna` 在丢状态那条通道（`store: false`、316 输入 token），`gpt-6.1-terra` 是存状态的（`store: true`、20 token、记住了暗号）。到 22:18 CST 两者对调：`gpt-5.6-luna` 连续 14 次全部 `store: true`，`gpt-6.1-terra` 连续 14 次全部 `store: false` 并带生图工具。上面的表只是这十分钟的快照，不是永久名单——路由到哪条通道是每次请求现定的。

## 状态相关的其它坑

- **先 `store: false` 再续：** `gpt-5.4-mini` 返回 400 `Previous response with id '...' not found.` id 存在，存储副本不存在。
- **跨模型串联：** `gpt-5.4-mini` 的 id 传给 `gpt-6.2-sol`，200 但被忽略（"Unknown"）；`gpt-4o-mini` 的 id 传给 `gpt-5.4-mini`，400 not found。存储是按模型隔离的，不是按账号。
- **乱填 id：** 存状态的模型回 400 `not found`，丢状态的模型回 200 `OK.`，直接无视这个字段。
- **正常多轮是通的：** `gpt-5.4-mini` 第三轮要求「列出两个暗号」，答出 `PINE-812, MAPLE-913`，输入 token 依次 20 → 46 → 65。
- **没有读取接口：** `GET /v1/responses/<id>` 返回 `404 page not found`，通过中转查不到也删不掉已存响应。
- **只放行 GPT 模型：** `deepseek-v4-flash`、`deepseek-v4-pro`、`gemini-4-neon`、`claude-sonnet-5-6`、`claude-haiku-5-5`、`qwen3-32b`、`kimi-k3`、`gpt-oss-120b` 全部返回 `400 Model <id> is not allowed for provider default under relay format openai_responses.`（`grok-4.7` 是 503；`gpt-6.1-sol` 第一次 400，下一次就正常了）。Poixe 的协议兼容页写明系统不做协议转换，Responses 只在上游本身支持时才可用。

## 你没要的那个工具

丢状态的通道会给每个请求加一个 `image_generation` 工具：五个词的提示词多出 296 个输入 token，占输入账单的 79%。按 Poixe 折后价（官方价 8 折）算：

| 模型 | 折后输入 $/M | 每次多花 | 每 1,000 次 |
|---|---|---|---|
| gpt-6.3-astra | 6.40 | $0.001894 | $1.89 |
| gpt-6.2-sol / gpt-6.1-sol / gpt-6-sol / gpt-5.6-terra | 1.60 | $0.000474 | $0.47 |
| gpt-6.1-terra | 0.80 | $0.000237 | $0.24 |
| gpt-6-luna | 0.08 | $0.000024 | $0.02 |

同一段 60 词提示词走 Chat Completions，`gpt-6.3-astra` 计 79 个输入 token、不带工具；走 `/v1/responses` 计 375 个。这个 296 token 只存在于 Responses 路径。

## 怎么避坑

1. **先看 `response.store` 再信 id。** 是 `false` 就把这次当无状态，自己把历史塞回 `input`。
2. **留一条回退路。** 自己维护历史数组只多一个 list，赌中转存了状态会换来一个静默的错误答案。
3. **不要跨模型串**，也别指望按 id 取回响应。
4. **换版本、忙时可以重测一遍。** 十分钟内就有两个模型换了通道，没有任何通知。
5. **非 GPT 模型走 Chat Completions 或 Messages。** 同一个 base URL 都能用，唯独 Responses 不行。

## 测试环境

`https://api.poixe.com/v1/responses`，2026-12-26 22:03–22:26 CST，19 个模型约 250 次调用。当晚 Poixe 有 188 个模型 ID，按官方价 80% 计费，$5 起充；成本表用的是同一天读到的 `backend.poixe.com/api/tool/price_v2`。

## 参考来源

- OpenAI API 文档 — Conversation state，「Passing context from the previous response」（2026-12-26 核对）：https://developers.openai.com/api/docs/guides/conversation-state
- OpenAI API 参考 — Create a response，`previous_response_id` 与 `store`（2026-12-26 核对）：https://developers.openai.com/api/reference/resources/responses/methods/create
- Poixe AI 文档 — 文本接口协议兼容性（「不做协议转换」）：https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe AI 文档 — OpenAI Responses 协议示例（`"store": true`）：https://docs.poixe.com/cn/api-reference/text-api/openai-responses
- Poixe AI 价格页与公开价格接口：https://poixe.com/pricing
