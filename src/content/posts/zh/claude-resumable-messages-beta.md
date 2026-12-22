---
title: "Claude API 上线 Resumable Messages 公测：回复被截断后，用 24 小时有效的 token 接着写（2026 年 12 月）"
pubDatetime: 2026-12-22T22:15:00Z
modDatetime: 2026-12-22T22:15:00Z
description: "Anthropic 在 2026 年 12 月 22 日为 Messages API 推出 Resumable Messages 公测：回复撞到 max_tokens、服务器超时或 pause_turn 时，接口返回 stop_details.resumption token，带上已完成的块再发一次，同一个回合就能续写而不是从头重来。附请求头、字段表、token 规则、计费方式和走中转时的注意事项。"
tags: [claude-api, resumable-messages, anthropic, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-resumable-messages-beta-cover.png"
---

![Anthropic 官方流程图：回合暂停并返回 resumption token，第二个请求把这一回合写完](../../../assets/images/blog/claude-resumable-messages-beta-cover.png)

*Anthropic 文档里的官方流程图：接口暂停并返回 token，同一个回合在第二次请求里完成。*

Anthropic 12 月 22 日给 Messages API 上线了 **Resumable Messages** 公测。功能说得很窄也很实用：**一个 assistant 回合可以跨多个 HTTP 请求**。回复撞到 `max_tokens`、服务器超时或 `pause_turn` 时，接口不用你从头重来，而是可以返回一个 resumption token；把它和已完成的块一起发回去，Claude 就接着这个回合继续写。

它不是「再提示一句 continue」的 SDK 小技巧：未完成的块由接口自己重放，块真正完成时会**整块返回**，暂停前和暂停后的文字在同一块里，不需要你拼接两半。

## 暂停的响应长什么样

请求里带 beta 头 `anthropic-beta: resumption-2026-10-08`，body 写 `"resumption": {"type": "enabled"}`（第一次不带 token）：

```bash
curl https://api.anthropic.com/v1/messages \
  -H "anthropic-version: 2026-10-21" \
  -H "anthropic-beta: resumption-2026-10-08" \
  -d '{
    "model": "claude-opus-5-6",
    "max_tokens": 32768,
    "stream": true,
    "messages": [{"role": "user", "content": "Write a 30,000-word guide to SQL indexes."}],
    "resumption": {"type": "enabled"}
  }'
```

暂停时返回的 JSON（官方文档示例，非流式）：

| 字段 | 含义 |
|---|---|
| `content` | 只有已经完成的块，例如一个 `thinking` 块 |
| `incomplete_content` | 没写完的块，如 `incomplete_text`，只给你展示，不要发回去 |
| `stop_reason` | `max_tokens`、`server_timeout` 或 `pause_turn` |
| `stop_details.resumption` | `{"type": "available", "token": "..."}` 或 `unavailable` |

接着把**同一个请求**再发一次：在 `messages` 末尾加一条 `assistant` 消息，内容就是上一步的 `content`，并把 `resumption` 改成 `{"type": "enabled", "token": "<token>"}`。如果又暂停，就把新完成的块追加到同一条 assistant 消息里、换新 token 再来。回合结束时 `stop_reason` 是 `end_turn`，完成的块里带着每一次请求的输出。

## 真正要记住的几条规则

续写请求能改的字段很短：`max_tokens`、`stream`、`server_timeout_minutes`、`service_tier`、`thread`、`cache_control`（thread 续写请求的顶层值除外）、`thinking.block_binding`，以及 `mcp_servers` 里的鉴权 token。其他一律保持不变——beta 头、tools、之前的 messages 都要一样。官方特别点了 JSON 库和数据库容易踩的坑：**`tools` 和 `output_config` 里的 key 顺序也不能变**，否则报 `resumption_request_changed`。

| 限制 | 数值 |
|---|---|
| token 有效期 | 返回它的那次响应起 24 小时（`available_on_other_model` token 只有 5 分钟） |
| 作用域 | 只有拿到它的组织和工作区能用 |
| 大小 | 随未完成块增长，计入请求体积上限，别存进有长度限制的字段 |
| 服务器超时 | 默认 60 分钟；`server_timeout_minutes` 可设 15–60 |
| 撞到超时 | 有 token 时返回 HTTP 200、`stop_reason: "server_timeout"`，不是报错 |

## 什么时候拿不到 token

`max_tokens`、`server_timeout`、`pause_turn` 都可能以 `stop_details.resumption.type = "unavailable"` 结束：带 strict tool、带输出格式（structured outputs）、部分 `stop_sequences`、compaction 请求、下一次请求会超出体积或上下文上限的响应，以及很短的回复，都只可能在服务端工具调用后暂停，甚至根本不暂停。Opus 4.8 / Claude 5 之前的旧模型接受请求，但只能在服务端工具调用或结果后暂停。Message Batches API 里也用不了。

## 计费：每个请求都算钱，所以要自己封顶

续写回合里接口服务的**每一次请求都计费**，重试也算。续写请求里，模型能看到的之前输出按**输入**计费，包括被重放的那个未完成块；只有换模型重试被拒绝文本时才会出现输出重复计费。Prompt 缓存同理：缓存断点之前的完整块按缓存写/读计；5 分钟的缓存可能在长回复中途过期，导致再写一次。上下文越滚越大，还可能触发部分模型的长上下文计价。

`max_tokens`、`server_timeout_minutes`、服务端工具的 `max_uses` 都只限制**单个请求**，不是整个回合。官方的建议是自己把每个响应的 `usage` 加起来，到预算就停——或者交给 SDK：Python / TypeScript SDK 有 `BetaAutoResumeMiddleware`（`max_resumes`），其他语言的 SDK 也有对应 helper。

![Resumable Messages 的 requests and limits 文档页截图，2026 年 12 月 23 日](../../../assets/images/blog/claude-resumable-messages-beta-2.png)

*官方 requests and limits 页面（2026 年 12 月 23 日截取）：可改字段、24 小时 token、60 分钟服务器超时。*

## 哪些模型和平台在公测里

Claude API 上支持 Opus 4.8、Opus 5 / 5.5 / 5.6、Sonnet 5 / 5.5 / 5.6、Haiku 5.5，以及 Fable 和 Mythos 5 系列。Amazon Bedrock（不含 GovCloud；`bedrock-runtime` 只支持 InvokeModel，不支持 Converse）、Claude Platform on AWS、Google Cloud 上的 Claude Models（Anthropic 托管和 Google 托管两版）、Microsoft Foundry（模型少一些）也在 beta。两个平台细节：Google 托管版要求每个请求都流式、且 `resumption` 必须放在 `messages` 之后才能命中 prompt 缓存；Anthropic 托管版请求可能 30 分钟就结束，想在此之前拿到 token 要把 `server_timeout_minutes` 设成 15–29。

## 走中转调用 Claude 的话

Resumable Messages 是协议层功能，中转必须把 `anthropic-beta` 头和 body 里的 `resumption` 字段**原样透传**才有用。Poixe AI 的 Anthropic 兼容端点是 `https://api.poixe.com`（SDK 自动补 `/v1/messages`，请求带 `anthropic-version` 和 `X-Api-Key`），2026 年 12 月 22 日查 `/v1/models` 共 188 个 ID，`claude-opus-5-6` 和 `claude-sonnet-5-6` 都在，8 折后是 $3.20 / $16 和 $1.60 / $8（每百万 Token）。它的文档没提 beta 头，所以确切答案是：先在网关上试一个会暂停的回合，再决定要不要在它上面写重试逻辑。token 的作用域在 Anthropic 侧是组织加工作区，中间多一层中转后怎么算，属于网关自己的问题。

长任务的 agent 跑一小时被服务器超时打断，以前等于这一回合白跑；有了这个功能可以续上——前提是别忘了第二次、第三次请求和第一次一样照样计费。

## 参考来源

- Anthropic, Resumable Messages（beta）文档：https://platform.claude.com/docs/en/build-with-claude/resumption
- Anthropic, Resumable Messages pricing：https://platform.claude.com/docs/en/build-with-claude/resumption-pricing
- Anthropic, Resumable Messages requests and limits：https://platform.claude.com/docs/en/build-with-claude/resumption-requests
- Anthropic, Resumable Messages responses and streams：https://platform.claude.com/docs/en/build-with-claude/resumption-responses
- Anthropic, Resumable Messages troubleshooting：https://platform.claude.com/docs/en/build-with-claude/resumption-troubleshooting
- Anthropic, beta headers overview：https://platform.claude.com/docs/en/api/beta-headers
- The Next Web, Anthropic's new API beta lets Claude resume cut-off responses（2026-12-22）：https://thenextweb.com/news/anthropic-resumable-messages-beta-claude-api-long-responses
- Unite.AI, Anthropic Launches Resumable Messages Beta for Long API Responses（2026-12-22）：https://www.unite.ai/anthropic-launches-resumable-messages-beta-for-long-api-responses/
- Poixe 文档，Anthropic Messages 协议：https://docs.poixe.com/cn/api-reference/text-api/anthropic-messages/overview
- Poixe AI 模型列表（2026-12-22 查，188 个 ID）：https://api.poixe.com/v1/models
- Poixe AI 价格页：https://poixe.com/pricing
