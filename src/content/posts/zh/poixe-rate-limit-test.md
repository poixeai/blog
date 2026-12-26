---
title: "Poixe API 速率限制实测：256 并发、每分钟 1,815 次请求，没等到一个 429（2026 年 12 月）"
pubDatetime: 2026-12-26T17:20:00Z
modDatetime: 2026-12-26T17:20:00Z
description: "Poixe 的速率限制文档不给具体数字。我们往 api.poixe.com 打了 2,845 次请求：256 并发突发、持续一分钟 1,815 次、Chat Completions 与 Anthropic Messages 混打，0 个 429。把延迟、响应头和真正会先坑你的那个 400 都记下来了。"
tags: [api-relay, rate-limit, "429", poixe, testing]
draft: false
ogImage: "../../../assets/images/blog/poixe-rate-limit-test-cover.png"
---

![Poixe 文档：速率限制页](../../../assets/images/blog/poixe-rate-limit-test-cover.png)

*Poixe 文档的 Rate Limits 页：用户级全局限额，跟账号档位绑定，但没写具体数字。截图 2026-12-27。*

每个中转站的客服群里都会有人问「速率限制是多少」，得到的答案都差不多——「看情况」。Poixe 的文档换了种说法讲同一件事：速率限制是**用户级别的全局限额**，和账号额度、权益挂钩，所有模型、所有接口共用一套，没有单模型单独额度。全文没有任何 RPM 数字。

所以我们自己测。**2026 年 12 月 27 日 01:01–01:09 CST**，一个普通付费账号往 `https://api.poixe.com/v1` 打了 **2,845 次请求**，既有突发并发也有持续压测，结果：一个 429 都没有。

## 文档到底承诺了什么

速率限制页只有三条要点：

- **RPM**：每分钟允许的请求数上限
- **全局限额**：所有模型、所有接口合并计数，不是每个模型一套
- **即时生效**：额度或权益变了，速率上限自动更新

没有档位表，没有突发额度，也没告诉你该看哪个响应头。真触发了限流，文档建议：客户端做指数退避重试、对并发排队或限流、高并发找团队评估配额。另外给了个容量状态页 `poixe.com/model`。

说得诚实，但你写客户端的时候仍然不知道 30 并发是正常还是找死。

## 测试方法：先突发，再持续

全程用 `gpt-4o-mini`，同一句提示词（「Reply with one word: OK」），输出限 5–8 个 token，避免生成长度污染延迟数据。请求从一台 Linux 机器经 HTTP 代理发出，所以耗时里包含了客户端建连。

| 同时并发 | 是否全 200 | p50 | p95 | 最慢 |
| ---: | :--- | ---: | ---: | ---: |
| 1 | 1 / 1 | 1.83 s | 1.83 s | 1.83 s |
| 4 | 4 / 4 | 1.76 s | 1.83 s | 2.77 s |
| 16 | 16 / 16 | 1.77 s | 1.92 s | 1.93 s |
| 64 | 64 / 64 | 1.58 s | 1.90 s | 3.48 s |
| 128 | 128 / 128 | 1.73 s | 2.03 s | 3.90 s |
| 256 | 256 / 256 | 1.88 s | 2.37 s | 3.80 s |

两点值得注意。第一，零非 200 响应——没有 429、没有 503、没有连接重置。第二，**延迟几乎没动**：即使 256 路同时连，p50 依然在 1.58–1.88 秒之间，而普通脚本平时根本不会打到 256 并发。

接着持续压一分钟：

| 压力 | 一分钟完成请求数 | 错误 | p50 | 最慢 |
| :--- | ---: | ---: | ---: | ---: |
| 8 并发，60 秒 | 433 | 0 | 1.07 s | 2.95 s |
| 32 并发，60 秒 | 1,815 | 0 | 1.03 s | 3.05 s |

**60 秒 1,815 次请求**，单个账号约每秒 30 次，全部 200，p50 大约 1 秒。文档说所有模型和接口共用一套额度，所以我们又混了两个协议：同一瞬间发 64 个 Chat Completions（`gpt-4o-mini`）加 64 个 Anthropic Messages（`claude-haiku-5-5`）。128 个全 200，p50 1.68 秒，p95 2.1 秒。全局限额这条对得上。

## 响应头能看到什么，看不到什么

正常响应里**完全没有 `x-ratelimit-*` 系列头**——没有上限、没有剩余额度、没有重置时间，也没有 `retry-after`。有的是：

- `poixe-request-id`：出问题时客服唯一能追的编号
- `poixe-balancer-model`：实际服务的上游快照（如 `gpt-4o-mini-2024-07-18`）
- `poixe-balancer-provider`：厂商通道
- 上游透传的字段，OpenAI 通道还能看到 `openai-processing-ms`
- `server: cloudflare`

也就是说你没法在突发前查剩余额度，只能出问题后处理——所以客户端的写法比具体数字更重要。

## 120 秒那堵墙，为什么我们没撞上

文档里还有一条不是速率限制的限制：请求过了 CDN 的强制超时（**120 秒**），拿回来的是**一个 HTML 页面，不是 JSON**。文档建议改走 Base URL 页里的副接口（裸机直连）。上游错误页还给了两个排查用的头：`Poixe-Error-Source: upstream` 和 `Poixe-Request-Id`。

![Poixe 文档：非格式化错误与 CDN 超时页](../../../assets/images/blog/poixe-rate-limit-test-2.png)

*「非格式化错误」页：超过 120 秒的 CDN 超时可能返回 HTML 而不是 JSON 错误。截图 2026-12-27。*

我们本来想用长输出撞这个 120 秒，结果撞不上，因为中转站太快：

| 模型 | 输出 token | 实际耗时 | 速度 |
| :--- | ---: | ---: | ---: |
| deepseek-v4-flash | 8,000 | 17.1 s | 约 468 tok/s |
| gpt-5.4-mini | 5,303 | 19.5 s | 约 272 tok/s |
| gpt-4o-mini | 840 | 7.5 s | 约 112 tok/s |

按这个速度，120 秒意味着 3.2 万到 5.6 万个输出 token，已经超出网关里大多数模型的输出上限。现实里这个超时路径是给上游卡住准备的，不是给长回答准备的；即便如此，解析之前先看一眼 `content-type` 仍然是好习惯。

## 真正先坑到你的错，不是 429

同一场测试里，`gpt-5.4-mini` 对着一个再普通不过的请求回了 400：

```json
{"error": {"message": "Unsupported parameter: 'max_tokens' is not supported with this model. Use 'max_completion_tokens' instead.",
 "type": "invalid_request_error", "param": "max_tokens", "code": "unsupported_parameter"}}
```

两个细节：这个响应体的 `content-type` 是 `text/plain`，严格按头先判断 JSON 的客户端会在读到内容前就抛错；另外这类参数错误**不能重试**，跟 429 完全不是一类。模型专属的参数规则——新 GPT 模型只认 `max_completion_tokens`、Gemini 在 OpenAI 兼容端点上拒绝 `seed`/`logprobs`——花在排查上的时间远比被限流多。

## 一个两种错都能扛的客户端

1. **自己控并发。** 16–32 路稳稳在实测范围内；要更高先用自己的 key 量一遍。
2. **只重试 408/409/429/5xx**，指数退避加随机抖动；400 永远不要重试。
3. **先看 `content-type`**，HTML 正文按超时处理，别当错误信息解析。
4. **每次失败都记 `poixe-request-id`**，这是客服唯一能查的东西。
5. **延迟突然变高时看 `poixe.com/model`**，文档指的就是这个容量页。

## 这次实测的边界

一个账号、一个便宜模型、大约八分钟、一个入口域名。免费档模型可能有别的策略，文档也明确说限制跟账号档位绑定，所以你的上限可能不同。但数字说明了：2026 年 12 月底，一个正常付费账号的 Poixe，在你需要自建队列的那个量级上并没有触发限流。

## 参考来源

- [Poixe 文档 — 速率限制](https://docs.poixe.com/cn/docs/models-pricing/rate-limits)
- [Poixe 文档 — 非格式化错误（120 秒 CDN 超时）](https://docs.poixe.com/cn/api-reference/introduction/errors/unformatted)
- [Poixe 文档 — 上游错误（`Poixe-Error-Source`）](https://docs.poixe.com/cn/api-reference/introduction/errors/upstream)
- [Poixe 文档 — 错误类型概览](https://docs.poixe.com/cn/api-reference/introduction/errors/overview)
- [Poixe 文档 — 接口地址 / 备用接口](https://docs.poixe.com/cn/api-reference/introduction/base-url)
- `https://api.poixe.com/v1/models` — 2026-12-27 01:00 CST 为 188 个模型 ID
- 自测数据：2026-12-27 01:01–01:09 CST 向 `https://api.poixe.com/v1/chat/completions` 与 `/v1/messages` 共 2,845 次请求
- [poixe.com/pricing](https://poixe.com/pricing) — 官方价 0.8 折、$5 起充
