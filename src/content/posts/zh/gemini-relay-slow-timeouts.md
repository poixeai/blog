---
title: "Gemini 中转实测：24 次小请求 10 次超时，gemini-4-neon 稳在 2 到 3 秒，helium/hydrogen 抖到 55 秒（2026-12）"
pubDatetime: 2026-12-27T08:45:00Z
modDatetime: 2026-12-27T08:45:00Z
description: "做提示词缓存测试时顺手记了每一次 Gemini 请求的耗时：约 1,700 token 的提示词、只要回一个 OK、24 次里 14 次返回、10 次撞上 55 秒客户端超时，成功的那 14 次耗时从 2.3 秒到 50.8 秒。5,000 token 以上的一批 15 次里 13 次返回，15,500 词的提示词在 gemini-helium 上一次都没回来。附两种接口、上游 header 和 120 秒 CDN 硬超时。"
tags: [gemini, api-gateway, latency, troubleshooting]
draft: false
ogImage: "../../../assets/images/blog/gemini-relay-slow-timeouts-cover.png"
---

![Poixe 文档「非格式化错误」：经过 CDN 触发 120 秒强制超时，客户端收到的是 HTML 页面而不是 JSON](../../../assets/images/blog/gemini-relay-slow-timeouts-cover.png)

*Poixe 的错误文档：请求经过 CDN 触发 120 秒强制超时，客户端拿到的不是 JSON，而是一个 HTML 页面（docs.poixe.com，2026-12-27 截图）。*

Gemini 在中转上慢不慢，平时只能靠「感觉」。做[提示词缓存测试](/blog/posts/zh/gemini-prompt-caching-poixe/)时，我把每次请求的耗时都记了下来：其中 35 分钟的一个窗口里，24 次带着约 1,700 token 提示词、只让模型回一个 OK 的请求，**有 10 次在 55 秒内根本没返回**；而 `gemini-4-neon` 的 3 次 Chat Completions 请求全部在 2.3 到 3.2 秒内答完。

## 测试是怎么做的

- **时间**：2026-12-27 16:05–16:40 CST，一个 Poixe Key，同一台机器，全部走同一个本地 HTTP 代理。
- **接口**：`https://api.poixe.com/v1/chat/completions`（OpenAI 格式）和 `https://api.poixe.com/v1beta/models/<id>:generateContent`（原生接口，带 `x-goog-api-key`）。
- **请求**：每个模型、每个接口各 3 次，间隔 4 秒，`max_tokens: 16`，只要求回「OK」。
- **客户端超时**：55 秒。到 55 秒还没返回就记成超时，接口本身可能稍后才完成。
- **模型**：`gemini-3.8-flash`、`gemini-4-neon`、`gemini-4-hydrogen`、`gemini-helium`。

## 约 1,700 token 的提示词：14 次返回，10 次超时

| 模型 | Chat Completions（3 次，秒） | 原生接口（3 次，秒） |
| :--- | :--- | :--- |
| `gemini-3.8-flash` | 4.8 · 2.9 · 4.2 | 超时 · 37.4 · 31.9 |
| `gemini-4-neon` | 2.3 · 2.7 · 3.2 | 12.0 · 5.7 · 超时 |
| `gemini-4-hydrogen` | 超时 · 超时 · 50.8 | 超时 · 超时 · 超时 |
| `gemini-helium` | 超时 · 超时 · 17.1 | 超时 · 20.1 · 47.0 |

横着看：14 次返回里，6 次在 5 秒内、3 次在 5–20 秒、5 次超过 20 秒——而输出都只有 12 到 16 个 token。最快的是 `gemini-4-neon` 和 `gemini-3.8-flash` 的 Chat Completions；最慢的是 `gemini-3.8-flash` 的原生接口和 `gemini-4-hydrogen` 的两个接口。

## 5,000 token 以上：15 次里 13 次返回，仍有 2 次超时

第二批把 system 块拼到 4,656 词（5,000–5,038 token），客户端超时放到 60 秒：

| 模型 / 接口 | 第 1 次 | 第 2 次 | 第 3 次 |
| :--- | :--- | :--- | :--- |
| `gemini-4-neon` / Chat Completions | 超时 | 5.6 秒 | 5.7 秒 |
| `gemini-3.8-flash` / Chat Completions | 超时 | 45.9 秒 | 8.7 秒 |
| `gemini-helium` / Chat Completions | 17.5 秒 | 8.5 秒 | 24.6 秒 |
| `gemini-4-neon` / 原生接口 | 27.3 秒 | 14.1 秒 | 2.7 秒 |
| `gemini-3.8-flash` / 原生接口 | 10.1 秒 | 5.0 秒 | 3.7 秒 |

再往上：15,520 词（按同样词/token 比例约 17,000 token）的提示词发给 `gemini-helium` 的 Chat Completions，**一次都没回来**——4 次请求，全部在 110 秒客户端超时处被掐掉，连响应体都没看到。

## 是中转、代理，还是 Google 慢

同一时间段、同一个代理，其他模型都正常：`deepseek-v4-flash` 1.45 秒（200）、`gpt-5.4-mini` 1.62 秒（400，报 `max_tokens` 参数不对，返回很快）、`claude-haiku-4-5` 1.46 秒（503），另一次 `gemini-3.8-flash` 6.05 秒（200）。所以接口入口和代理是通的，卡住的是 Gemini 这条链路。

响应头里有个线索能解释两种接口的差别：`poixe-balancer-provider`。Chat Completions 每次成功返回都是 `google`；原生接口的 `gemini-3.8-flash` 返回的是 **`vertex`**——而它正好就是那 32 到 37 秒的几次。同一个模型 ID，换个接口就换了个上游，延迟也完全不一样。

## 120 秒那道硬墙

超过这个时间之后会发生什么，Poixe 文档写得很清楚：请求经过 CDN 触发 **120 秒**强制超时后，返回的是一个 HTML 页面而不是 JSON 错误，客户端如果直接 `response.json()` 就会得到一个解析异常。两个实际做法：

- 客户端超时设在 120 秒以内（55–90 秒比较合适），这样拿到的是干净的超时、可以重试，而不是 120 秒时突然来个 HTML。
- 重试要退避；遇到非 JSON 响应体时记下 `poixe-balancer-provider` 和 `poixe-request-id` 这两个响应头，[错误文档](https://docs.poixe.com/cn/api-reference/introduction/errors/unformatted)里就是把它们列为排查字段。

## 那该怎么办

1. **对延迟敏感的活**（交互式编程 Agent、聊天）：用 Chat Completions 打 `gemini-4-neon` 或 `gemini-3.8-flash`，这个窗口里只有这两个模型零超时。
2. **批量、后台任务**：`gemini-helium` 和 `gemini-4-hydrogen` 价格合适，但这里抖得最厉害，要配重试和宽松的超时。
3. **一个流水线别混用接口**。同一个模型走原生接口会被派到 `vertex`，表现跟 Chat Completions 完全不是一回事。
4. **很长的提示词要准备备选模型**：17,000 token 打 `gemini-helium` 110 秒都没回；路由表里放第二个模型，或者先把上下文砍短。
5. **任何表（包括这张）都要自己重测**。上游容量按小时在变，这里只是单个账号 35 分钟的采样，不是厂商事故报告。

想看结构性结论而不是某天的快照，可以看[延迟基准](/blog/posts/zh/fastest-llm-api-latency-benchmark/)（哪些家族本来就快）和[超时排查指南](/blog/posts/zh/poixe-api-errors-timeout-troubleshooting/)（非 JSON 错误体怎么处理）。

## 参考来源

- 实测数据：2026-12-27 16:05–16:40 CST 对 `api.poixe.com` 的 43 次请求（24 次小提示词、两接口；15 次中等提示词；4 次 `gemini-helium` 大提示词），外加同一窗口其他模型的 4 次对照调用。
- Poixe 文档：[非格式化错误（CDN 超时页面）](https://docs.poixe.com/cn/api-reference/introduction/errors/unformatted)、[错误类型概览](https://docs.poixe.com/cn/api-reference/introduction/errors/overview)（120 秒 CDN 超时、HTML 响应体）。
- Poixe 文档：[提示词缓存（缓存亲和性路由）](https://docs.poixe.com/cn/api-reference/introduction/prompt-caching)（绑定 5 分钟、最多 100 次、渠道报错即解除）。
