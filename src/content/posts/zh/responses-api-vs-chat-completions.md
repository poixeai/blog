---
title: "Responses API 和 Chat Completions 该用哪个？2026 中转 API 协议选择与迁移指南"
pubDatetime: 2026-12-17T01:06:00Z
modDatetime: 2026-12-17T01:06:00Z
description: "同一把 Key 下的两个 OpenAI 端点：/v1/chat/completions 和 /v1/responses。OpenAI 官方现在推荐哪个、迁移要改哪几处，以及中转网关不做协议转换时该怎么选。"
tags: [api-tips, openai, codex-cli, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/responses-vs-chat-protocols.png"
---

![Poixe 文档「文本接口协议兼容性」页](../../../assets/images/blog/responses-vs-chat-protocols.png)

*Poixe 文档「文本接口协议兼容性」（2026-12-17 实拍）：一个入口地址兼容 4 种协议，但不做协议转换。*

2026 年接一个 OpenAI 兼容的 API，第一道选择题还是那两个端点：`POST /v1/chat/completions` 还是 `POST /v1/responses`。两个都还活着，同一把 Key 都能调，返回结构却不一样。下面把区别、官方态度、迁移要改的字段，以及中转场景下容易踩的那一半讲清楚。

## 先说结论

- **新项目、推理模型、要用工具和多轮 Agent** → Responses（`/v1/responses`）。
- **已有代码、普通对话/分类、想让更多厂商的模型都能跑** → Chat Completions（`/v1/chat/completions`）仍然是最稳的默认。
- **Claude Code** → 两个都不是，它走 Anthropic Messages（`/v1/messages`）。

## OpenAI 官方现在怎么说

官方迁移指南里有一句很直白的话：「While Chat Completions remains supported, Responses is recommended for all new projects.」Chat Completions 继续支持，但新项目建议用 Responses。

![OpenAI 文档 Migrate to the Responses API 页](../../../assets/images/blog/responses-vs-chat-openai-migrate.png)

*OpenAI Developers「Migrate to the Responses API」页（2026-12-17 实拍）。*

指南列出的具体好处：

| 官方说法 | 页面原文要点 |
|---|---|
| 表现更好 | 同样的提示词和设置，推理模型在 SWE-bench 上提升 3% |
| 默认就是 Agent 循环 | 一次请求内可调内置工具：联网搜索、文件搜索、computer use、代码解释器、远程 MCP |
| 成本更低 | 内部测试里缓存利用率比 Chat Completions 高 40%–80% |
| 有状态上下文 | `store: true` + `previous_response_id` 跨轮保留推理和工具上下文 |
| 加密推理 | 不落库也能用高级推理 |
| 输入更灵活 | `input` 可传字符串或 items 列表，另有 `instructions` 和 `developer` 消息 |

## 并排对比

| | Chat Completions | Responses |
|---|---|---|
| 端点 | `POST /v1/chat/completions` | `POST /v1/responses` |
| 输入 | `messages[]`，带 role | `input` 字符串或 items[]，另可给 `instructions` |
| 输出 | `choices[0].message.content` | `output[]` 数组，SDK 里取 `output_text` |
| 多轮历史 | 每次重发整个消息数组 | 自己拼，或者 `store: true` + `previous_response_id` |
| 一次生成多条 | 支持 `n` 参数 | 不支持，一次一条 |
| 音频 | 输入和输出都行 | 只支持输入 |
| 内置工具 | 没有 | 有（联网/文件搜索、computer use、代码解释器、MCP） |

文档给的记忆方式：Chat Completions 的输入输出是「消息（Messages）」数组；Responses 是「条目（Items）」数组，`function_call`、`function_call_output` 和 `message` 是平级的条目，不再挤在一个对象里。

## 同一个提示词，两个请求

```bash
# Chat Completions
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gpt-5.2","messages":[{"role":"user","content":"你好！"}]}'

# Responses
curl https://api.poixe.com/v1/responses \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gpt-5.2","input":"你好！"}'
```

Responses 的返回里有 `output[]`、`status`，用量拆成 `input_tokens_details.cached_tokens` 和 `output_tokens_details.reasoning_tokens`。想看清一笔账单里有多少是思考 token，这两个字段比 Chat Completions 直观。

## 放到中转网关上会怎样

这才是最容易忽略的一半。Poixe 的文档写得很清楚：**同一个 Base URL 兼容 4 种文本协议**——OpenAI Chat Completions、OpenAI Responses、Anthropic Messages、Google Gemini Content，而且**不做协议转换**：用 Chat Completions 调某个厂商的模型，系统直接走该厂商官方的 Chat Completions 实现，而不是先用别的协议调完再翻译回来。

由此有两条规则：

1. **能不能用 Responses，取决于厂商和模型。** 文档写明「仅当你要调用的模型厂商本身支持 Responses（或提供兼容实现）时才可用」。不支持就会失败，这时退回 Chat Completions——文档推荐它作为默认选择，因为兼容性最好。
2. **写厂商前缀会缩小选项。** 像 `openai/gpt-5.2` 这种带前缀的写法表示固定走该厂商；如果它当前不可用，或者该模型不支持对应协议，请求直接失败，不会自动换路。

## 迁移清单

| Chat Completions | Responses |
|---|---|
| `messages: [{role: "system", ...}]` | `instructions`（或一条 `developer` 消息） |
| `messages` | `input` |
| `max_tokens` | `max_output_tokens` |
| `response_format: {type: "json_schema"}` | `text.format: {type: "json_schema"}` |
| `choices[0].message.content` | SDK 的 `output_text`，或自己遍历 `output[]` |
| `n: 2` | 已移除 |
| 流式 `choices[].delta.content` | 带类型的事件：`response.created`、`response.output_item.done`、`response.completed` |

稳妥做法：先在一个分支里把客户端指向 `/v1/responses`，跑一个推理密集的任务，对照 usage 对象和你日志里的实际花费，确认无误再删旧分支。

## 什么情况下继续用 Chat Completions

- 已有代码能跑，也没有 Agent 循环。切换不会立刻带来收益。
- 一个应用里要调很多非 OpenAI 的模型。Chat Completions 覆盖面最广，中转文档也建议普通生成用它。
- 你需要音频输出或 `n` 参数——这两样只有 Chat Completions 有。
- 你在跑 Codex CLI。它发的是 Responses 请求，选的模型必须支持这个协议。

## 费用与日志

协议本身不改价目表：按模型、按 token 计费，Poixe 上架 186 个模型统一官方价 8 折，其中约 106 个还能加 `:free` 后缀免费调用，$5 起充。变的是你能看到多少：Responses 把推理 token 单独列出来，查账时很有用。如果请求被 CDN 的 120 秒超时掐断，用 Recoveries 接口取回已生成的结果，别重发——重发很可能再扣一次。

一个实测省钱的小习惯：第一次跑长上下文之后，回头看一眼 `cached_tokens`。如果 5 万 token 的重复前缀在缓存字段里还是 0，说明提示词缓存没命中，先把这个问题解决，再去优化别的。

## 参考来源

- OpenAI Developers — Migrate to the Responses API：https://developers.openai.com/api/docs/guides/migrate-to-responses
- Poixe 文档 — 文本接口协议兼容性（四协议、不做协议转换）：https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe 文档 — OpenAI Responses 协议：https://docs.poixe.com/cn/api-reference/text-api/openai-responses/overview
- Poixe 文档 — OpenAI Chat Completions 协议：https://docs.poixe.com/cn/api-reference/text-api/openai-completions/overview
- Poixe 文档 — 模型命名与厂商路由：https://docs.poixe.com/cn/api-reference/introduction/model-naming
- Poixe 文档 — 接口地址（主接口 / 副接口 / 备用接口）：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI 价格页：https://poixe.com/pricing
- Poixe AI 免费模型：https://poixe.com/products/free
- 模型列表：https://api.poixe.com/v1/models（186 个，2026-12-17 核对）
