---
title: "Batch API 对比 2026：OpenAI、Claude、Gemini 批量接口都是一半价钱，24 小时出结果怎么用"
pubDatetime: 2026-12-17T23:20:00Z
modDatetime: 2026-12-17T23:20:00Z
description: "OpenAI Batch API、Claude Message Batches、Gemini Batch API 都是官方价 5 折、24 小时窗口，但批次大小、文件格式、被拒参数和结果保留时间各不相同；附 1000 万输入 + 200 万输出的三种价格对照。"
tags: [batch-api, api-gateway, openai, claude, gemini]
draft: false
ogImage: "../../../assets/images/blog/batch-api-cover.png"
---

![Claude Platform Docs 的 Batch processing 页](../../../assets/images/blog/batch-api-cover.png)

*Claude Platform Docs 的 Batch processing 页（2026-12-18 截图）：Message Batches API 吃和 Messages 一样的请求，按半价计费。*

如果一批任务能等到明天再要结果，三家厂商都会给你半价。OpenAI 的 Batch API、Anthropic 的 Message Batches API、Google 的 Gemini Batch API 都是官方同步价的 5 折，都承诺 24 小时窗口。折扣一样，规则不一样。下面按 2026 年 12 月 18 日各家官方文档核对：各自收什么、拒什么，1000 万输入 + 200 万输出在一家要多少钱，以及卖 8 折实时请求的中转站该放在哪个位置。

## 折扣相同，规则不同

| | OpenAI Batch API | Claude Message Batches | Gemini Batch API |
|---|---|---|---|
| 价格 | 同步价 5 折 | 所有用量 5 折（输入、输出、特殊 Token） | 标准价 5 折 |
| 窗口 | 24 小时（`completion_window` 只能是 `"24h"`） | 多数 1 小时内完成，超 24 小时过期 | 目标 24 小时；pending/running 超 48 小时过期 |
| 单批上限 | 50,000 请求 / 200 MB 文件 | 100,000 请求 / 256 MB | inline 总计 20 MB 以内，或 JSONL 文件最大 2 GB |
| 创建接口 | `POST /v1/batches`（先 upload `files`） | `POST /v1/messages/batches` | `POST /v1beta/models/{model}:batchGenerateContent` |
| 结果保留 | 默认 30 天，可设 1 小时–30 天 | 创建后 29 天 | 看 `JOB_STATE_*` 状态，过期即无结果 |

三家都收 JSONL，都要求每条请求有唯一 ID（OpenAI 和 Claude 叫 `custom_id`，Gemini 叫 `key`），而且对「没跑成的请求」和「跑出结果的请求」怎么处理也各不相同。

## OpenAI：一行一个接口调用

批次文件每一行是一个带 `method`、`url`、`body` 的请求，可以指向 `/v1/responses`、`/v1/chat/completions`、`/v1/embeddings`、`/v1/completions`、`/v1/moderations`、`/v1/images/generations` 或 `/v1/images/edits`；一个文件只能用一个模型：

```jsonl
{"custom_id": "request-1", "method": "POST", "url": "/v1/responses", "body": {"model": "gpt-6-luna", "input": "Reply with the word blue.", "reasoning": {"effort": "none"}, "max_output_tokens": 64}}
{"custom_id": "request-2", "method": "POST", "url": "/v1/responses", "body": {"model": "gpt-6-luna", "input": "Reply with the word green.", "reasoning": {"effort": "none"}, "max_output_tokens": 64}}
```

限速和同步请求分开：批次不占每模型的请求数/Token 限额，但入队 Token 在提交时就算数，并且和 `2h`、`8h` 的 background 模式共用 Batch/Background 池。每小时最多创建 2,000 个批次，输出 Token 没有上限。超过 24 小时没跑完的批次变成 `expired`：跑完的响应照常写进 output 文件并计费，没跑的在 error 文件里标 `batch_expired`。输出和错误文件默认创建后 30 天过期，`output_expires_after` 可以设 1 小时到 30 天。

## Claude：几乎什么请求都能塞进去

Messages API 能发的请求基本都能进批次：图片（vision）、工具调用（包括 web search、web fetch 等 server tools）、system、多轮对话、extended thinking 和大多数 beta 功能，而且一批里可以混着不同请求类型。只有少数参数会直接报校验错误：`stream: true`、Fast mode 的 `speed`、服务端 `fallbacks`、`max_tokens: 0`（缓存预热）以及 async tools 的 `wait_20261101`。

状态从 `processing_status: in_progress` 变成 `ended`，结果从 `results_url` 流式读取，每条结果是 `succeeded`、`errored`、`canceled` 或 `expired`，运行中的批次可以取消。批次按 Console 的 Workspace 隔离，不占 Messages 的速率限制（它有自己的 HTTP 和排队限制）。提示词缓存的折扣可以和批次 5 折叠加，但并发处理下缓存命中是「尽力而为」，Anthropic 说典型命中率在 30%–98%。还有一个只有批次能用的东西：带 `output-300k-2026-03-24` beta 头可以把 `max_tokens` 提到 300,000，同步 Messages 不行。

## Gemini：只走 generateContent

Gemini 的 Batch API 只支持 generateContent 协议（不走 Interactions API）。小批次用 inline 请求（总大小 20 MB 以内）；大批次用 Files API 上传 JSONL，文件上限 2 GB。批量 embedding 和批量生图都支持，上下文缓存也能在批次里用（命中按标准缓存价）。状态是 `JOB_STATE_PENDING`、`RUNNING`、`SUCCEEDED`、`FAILED`、`CANCELLED`、`EXPIRED`（pending 或 running 超过 48 小时）。跑完先看 `batchStats.failedRequestCount`，再逐行解析成响应或错误对象。

## 1000 万输入 + 200 万输出，各花多少钱

![OpenAI Developers 的 Batch API 页](../../../assets/images/blog/batch-api-2.png)

*OpenAI Developers 的 Batch API 页（2026-12-18 截图）：便宜 50%、独立的排队 Token 限额、24 小时完成窗口。*

| 模型 | 官方价（每百万输入 / 输出） | 批次 5 折 | Poixe 实时 8 折 |
|---|---|---|---|
| `gpt-6.3-astra` | $8 / $40 | $80 | $128 |
| `claude-opus-5-5` | $4 / $20 | $40 | $64 |
| `claude-sonnet-5-5` | $2 / $10 | $20 | $32 |
| `gemini-4-neon` | $3 / $15 | $30 | $48 |
| `gemini-3.7-flash` | $0.75 / $3.75 | $7.50 | $12 |
| `claude-haiku-5-5` | $0.10 / $0.50 | $1 | $1.60 |

官方价按 2026-12-18 各厂价格页和 Poixe 价格快照核对；批次列是把官方价乘 5 折。最后一列不是批次报价，是同样的量走中转站、按标准 8 折实时调用的价格。就这一单来说，等一天比走中转站再省约 37.5%。

## 中转站能做 Batch 吗？基本不能

Poixe 文档里列了四种文本协议（Chat Completions、Responses、Anthropic Messages、Gemini Content），扩展接口只有模型列表和中断响应找回，系统接口是令牌、渠道、供应商。索引里没有 batch 接口，文档也写明它只做原生转发、不做协议转换，所以批量任务还是用厂商自己的 Key 打厂商自己的 API。

中转站解决的是另一种需求：现在就要结果。Poixe 上架模型按官方价 8 折计费，主接口带 Cloudflare 120 秒强制超时，这也正是长耗时的异步任务该进批次队列、而不是塞进同步请求的理由。拿不准就一个问题：有没有人或服务在等这个结果？有就同步发，没有就进批次。

## 什么情况别用批次

- 要流式输出：批次结果是文件，不是 SSE。Claude 批次里直接拒 `stream: true`。
- 要靠工具结果决定下一步的 Agent 循环：24 小时不是一个回合。
- 截止时间比窗口短的：超过 24 小时就过期，只留下跑完的部分。
- 输入超过文件上限的（OpenAI 200 MB、Claude 256 MB、Gemini 2 GB），先拆。

## 参考来源

- OpenAI — Batch API 指南：https://developers.openai.com/api/docs/guides/batch
- OpenAI — API 定价：https://developers.openai.com/api/docs/pricing
- Anthropic — Batch processing：https://platform.claude.com/docs/en/build-with-claude/batch-processing
- Google — Gemini Batch API：https://ai.google.dev/gemini-api/docs/batch-api
- Poixe — 文本接口协议兼容性：https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe — 模型价格文档：https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe — 模型列表与价格快照：https://api.poixe.com/v1/models、https://poixe.com/pricing（2026-12-18 核对）
