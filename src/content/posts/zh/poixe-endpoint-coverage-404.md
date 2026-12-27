---
title: "Poixe 支持哪些 OpenAI 接口：4 个文本协议能用，其余 24 条路径都是纯文本 404（2026-12 实测）"
pubDatetime: 2026-12-27T04:30:00Z
modDatetime: 2026-12-27T04:30:00Z
description: "在 api.poixe.com 上逐个打 24 条 OpenAI / Anthropic 接口路径：embeddings、moderations、audio、images、files、batches、fine-tuning、rerank、count_tokens、/v1/me 全部返回纯文本 404 page not found，而且发生在鉴权之前。真正存在的只有 4 个文本协议、/v1/models 和两个账单接口。"
tags: [api-gateway, openai-api, embeddings, api-design, poixe]
draft: false
ogImage: "../../../assets/images/blog/poixe-endpoint-coverage-404-cover.png"
---

![Poixe 文档协议兼容性页：Protocols at a glance，四张协议卡片](../../../assets/images/blog/poixe-endpoint-coverage-404-cover.png)

*截图：docs.poixe.com，API 参考 → 协议兼容性。四张卡片就是全部：Chat Completions、Responses、Anthropic Messages、Gemini Content。2026-12-27 截。*

把现成的 OpenAI SDK 指向一个中转站，最先挂的往往不是模型，而是你忘了的那个辅助接口——`client.embeddings.create()`、一次文件上传、健康检查里的 `/v1/me`。在 `api.poixe.com` 上，这些统一返回 `404 page not found`：纯文本，没有 JSON，也没有请求 ID。

**2026 年 12 月 27 日 12:02–12:08（北京时间）**我用 30 多条请求把这张图逐个探了一遍：24 条有名字的接口路径，外加 3 条对照路径。

## 能用的

| 路径 | 方法 | 状态 | 说明 |
| :--- | :--- | :--- | :--- |
| `/v1/chat/completions` | POST | 200 | OpenAI Chat Completions |
| `/v1/responses` | POST | 200 | 要写 `max_output_tokens`，不是 `max_tokens` |
| `/v1/messages` | POST | 路由存在 | 不带 key 回 400；Claude 忙的时候回 503 `model_overloaded` |
| `/v1beta/models/{id}:generateContent` | POST | 200 | Google Gemini Content，带 `x-goog-api-key` |
| `/v1/models` | GET | 200 | 不需要 API Key，末尾加斜杠也能通 |
| `/dashboard/billing/usage` | GET | 200 | 累计消耗，单位美分，加 `/v1` 前缀也行 |
| `/dashboard/billing/subscription` | GET | 200 | 占位对象 |

## 是 404 的

下面每一条都是 HTTP 404、`content-type: text/plain`、正文正好是 `404 page not found`：

| 类别 | 实测路径 |
| :--- | :--- |
| 向量 | `POST /v1/embeddings` |
| 审核 | `POST /v1/moderations` |
| 语音 | `POST /v1/audio/speech`、`POST /v1/audio/transcriptions` |
| 生图 | `POST /v1/images/generations` |
| 文件与批处理 | `GET/POST /v1/files`、`GET/POST /v1/batches`、`POST/GET /v1/fine_tuning/jobs` |
| 重排 | `POST /v1/rerank` |
| 数 token | `POST /v1/messages/count_tokens`、`POST /v1/responses/input_tokens` |
| 单模型查询 | `GET /v1/models/gpt-5.2` |
| 账户与用量 | `GET /v1/me`、`GET /v1/user`、`GET /v1/usage`、`GET /v1/credits`、`GET /v1/credits/balance`、`GET /v1/organization/projects` |
| 账单杂项 | `GET /dashboard/billing/credit_grants`、`GET /dashboard/billing/credit_balance` |
| 其它 | `GET /v1/models:deprecations` |

一共 24 条路径，从外面看一模一样。

## 怎么区分「路由 404」和「真报错」

四个检查就能定性，四条都指向路由层而不是模型层：

- **连鉴权都不做。** `POST /v1/embeddings` 不带任何头、带合法 key，返回同一段纯文本 404。对比一下 `POST /v1/chat/completions` 不带 key：**400**，JSON 正文，带 `poixe-error-source: system` 和 `poixe-request-id`。
- **随手编的路径长得一样。** `POST /v1/foo` 返回的字节完全相同，去掉版本号的 `POST /embeddings` 也是。如果你的错误正文是 Go 那句默认字符串，请求根本没进 Poixe 自己的错误处理。
- **没有 Poixe 的响应头。** 真错误带 `poixe-request-id`，这些 404 只有 `content-type: text/plain`。
- **永远不会说「模型不存在」。** 模型名错是 400（`The model you requested is unknown`），路径不存在是 404——两层完全不同的东西。

Poixe 文档里已经有这一类响应的页面——「非格式化错误」：正文「可能不是 JSON，而是纯文本或 HTML 页面」。文档讲的是网关 HTML 页和超时，但对客户端来说，不支持的路由直接 404 是同一类问题：不处理非 JSON 响应，SDK 会先抛解析异常，而不是给你一条有用的报错。

![Poixe 文档「非格式化错误」页：响应正文可能不是 JSON，而是纯文本或 HTML 页面](../../../assets/images/blog/poixe-endpoint-coverage-404-2.png)

*截图：docs.poixe.com，API 参考 → 错误处理 → 非格式化错误。文档提醒客户端↔系统这条链路上会出现纯文本正文；上面那批 404 正是这种。2026-12-27 截。*

## 那该怎么办

| 你想要的 | 这个中转给什么 |
| :--- | :--- |
| 做 RAG 的向量 | 没有。`text-embedding-3-small` 带合法 key 也是 404。再开一家厂商，或者本地跑 embedding 模型。 |
| 生图 | 不走 `/v1/images/generations`；Gemini 图片模型（`nano-banana`、`nano-banana-pro`、`nano-banana-2`）走 Gemini Content 协议。 |
| 语音输入 / 输出 | 压根没有 `/v1/audio/*` 路由。 |
| 读 PDF 或文件 | 没有上传接口，把字节（base64）直接塞进对话请求里。 |
| 数 token | 没有服务端计数接口，本地 tokenizer + 响应里的 `usage`。 |
| 批处理折扣 | 没有 `/v1/batches`。但并发便宜：我们的限流测试 8 分钟打了 2,845 次请求，零 429。 |
| 查单个模型 | 拉 `/v1/models` 自己搜；这份列表每次顺序都在变，`created` 就是当前时间。 |

## 几个值得记的细节

- `/v1/responses` 会拒收 `max_tokens`，报 `Unknown parameter: 'max_tokens'`（上游 400，带 `poixe-error-source: upstream`），要传 `max_output_tokens`。
- 鉴权失败是 **400** 而不是 401——账单接口也一样。按 401 判断「key 无效」的代码会漏掉。
- `GET /v1/models/` 末尾带斜杠能通；`GET /v1/dashboard/billing/usage/trailing` 是 404。

## 参考来源

- Poixe 文档，文本接口协议兼容性（四个文本协议）：https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe 文档，非格式化错误（纯文本响应）：https://docs.poixe.com/cn/api-reference/introduction/errors/unformatted
- Poixe 文档，错误类型概览与系统级错误：https://docs.poixe.com/cn/api-reference/introduction/errors/overview
- 接口实测，2026-12-27 12:02–12:08 CST，`https://api.poixe.com`（24 条有名字的路径 + 3 条对照，带 key 与不带 key 各测）
- Poixe 价格与免费额度：https://poixe.com/pricing
