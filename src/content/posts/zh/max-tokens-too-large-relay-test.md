---
title: "max_tokens is too large 报错怎么看：188 个模型实测的输出上限，gpt-4o 只有 16,384、gpt-5.x 是 128,000、DeepSeek 有 393,216（2026-12）"
pubDatetime: 2026-12-27T02:15:00Z
modDatetime: 2026-12-27T02:15:00Z
description: "把 max_tokens 设成 1000000 发给 api.poixe.com 上全部 188 个模型 ID：38 个直接报出明确上限（gpt-4o 系 16,384、gpt-4.1 系 32,768、gpt-5.x 128,000、qwen-max 8,192、DeepSeek 393,216），26 个照单全收，18 个被模型白名单拒绝，106 个当时是 503。顺带实测哪些模型必须改用 max_completion_tokens。"
tags: [api-gateway, openai, troubleshooting, api-limits]
draft: false
ogImage: "../../../assets/images/blog/max-tokens-too-large-relay-test-cover.png"
---

![Poixe 文档 OpenAI Chat Completions 协议页：max_completion_tokens 参数条目](../../../assets/images/blog/max-tokens-too-large-relay-test-cover.png)

*截图：docs.poixe.com，OpenAI Chat Completions 协议页，`max_completion_tokens` 的说明是「模型最多能生成的 token 数（含推理 token）」，用来替代已弃用的 `max_tokens`。2026-12-27 截。*

`max_tokens is too large: 1000000. This model supports at most 16384 completion tokens` 这类报错，比触发它的那次请求更有用。这句话是上游生成的（响应头带 `poixe-error-source: upstream`），所以里面的数字是厂商自己的上限——通常正是官方文档里藏得最深的那一行。

**2026 年 12 月 27 日 10:01–10:16（北京时间）**，我把同一句请求（`"Reply with the single word OK."`）发给 `GET https://api.poixe.com/v1/models` 返回的全部 **188 个模型 ID**，请求体里统一带 `max_tokens: 1000000`；如果该模型拒收这个字段，就换成 `max_completion_tokens: 1000000` 再发一次。

![Poixe 文档 Upstream Errors 页：上游错误的响应体会保留原始上游协议的错误结构](../../../assets/images/blog/max-tokens-too-large-relay-test-2.png)

*截图：docs.poixe.com，Upstream Errors 页——这类 400 的响应头是 `poixe-error-source: upstream`，报错文案就是厂商原文。*

## 188 个 ID 对一个「一百万」请求的答复

| 结果 | 数量 | 具体是什么 |
| :--- | ---: | :--- |
| **200 OK** | 26 | 认下 1,000,000 这个上限，实际只生成 5–98 个 token |
| **400，给出明确数字** | 38 | OpenAI 系的 `supports at most N completion tokens`，或 DeepSeek / Qwen 的 `valid range [1, N]` |
| **400，白名单** | 18 | 8 个图片模型 + 10 个 codex / pro ID：`not allowed for provider default under relay format openai_completions` |
| **503 model_overloaded** | 106 | 全部 28 个 Claude（Chat Completions 上）、17 个 Grok、12 个豆包、5 个 Kimi，以及多数 Qwen3 与 o 系 |

106/188 看着吓人，但这批 503 不是瞬时抖动：15 分钟后再试，同一批 106 个仍然 503，只有 `gemini-4-hydrogen` 恢复。

## 给出数字的 38 个模型，按家族排

| 家族 | 上限 | 限制落在哪个字段 | ID 数 |
| :--- | ---: | :--- | ---: |
| `qwen-max` | 8,192 | `max_tokens` | 1 |
| `qwen-plus-2025-04-28` | 16,384 | `max_tokens` | 1 |
| gpt-4o 系（含 `gpt-4o-mini`） | 16,384 | `max_tokens` | 5 |
| gpt-4.1 系（含 mini / nano） | 32,768 | `max_tokens` | 5 |
| `qwen-plus`、`qwen-plus-latest`、`qwen-long` | 32,768 | `max_tokens` | 3 |
| `gpt-oss-120b` / `gpt-oss-20b` | 65,536 | `max_tokens` | 2 |
| `o3-mini` | 100,000 | `max_completion_tokens` | 1 |
| gpt-5 系（5 / 5.1 / 5.2 / 5.4 / 5.5 / 5.6 及各快照） | 128,000 | `max_completion_tokens` | 17 |
| DeepSeek（`deepseek-flash`、`-v4-flash`、`-v4-pro`） | 393,216 | `max_tokens` | 3 |

数字是精确值而不是约数，卡边界复测过：`gpt-4o-mini` 16,384 → 200、16,385 → 400；`gpt-5.2` 128,000 → 200、128,001 → 400；`deepseek-v4-flash` 393,216 → 200、393,217 → 400；`qwen-plus` 32,768 → 200、32,769 → 400。

## 到底发 max_tokens 还是 max_completion_tokens？

20 个模型（全部 gpt-5.x 加 `o3-mini`）直接拒收 `max_tokens`：`Unsupported parameter: 'max_tokens' is not supported with this model. Use 'max_completion_tokens' instead.` 换字段就通。

但这条规则对最新的几个 ID 并不稳定。同一轮测试里，`gpt-6.2-sol` 在 10:04 对 `max_tokens: 1000000` 返回了上面那句 400，10:16 用完全相同的请求连发 6 次全是 **200**；`gpt-5.6-terra` 在 10:15 拒收 `max_tokens: 32`，两分钟后再连发 6 次也全 200。同一个 key、同一个请求体。所以遇到 5.6 / 6.x 报这个错，先重试一次，或者干脆统一发 `max_completion_tokens`——gpt-5.x 与 gpt-6.x 全都收。

Claude 又是另一套：走 `/v1/messages`，`max_tokens: 1000000` 对 `claude-sonnet-5`、`claude-sonnet-5-6`、`claude-haiku-4-5`、`claude-haiku-5-5` 直接 200，没有上限报错，实际只回 4 个输出 token。

## 上限写一百万，不等于账单也一百万

26 个照收 1,000,000 的 ID 是 15 个 Gemini（从 `gemini-3.1-pro-preview` 到 `gemini-2.5-flash`，含 `gemini-4-neon`、`gemini-4-carbon`、`gemini-4-hydrogen`、`gemini-helium`）和 11 个 gpt-6.x / 5.6。它们都在 5–98 个 completion token 后以 `finish_reason: "stop"` 收尾，`usage` 只算真正生成的量。把上限开得很大本身不额外花钱，`gpt-6.3-astra` 甚至接受 `max_tokens: 2000000`。

真正会花钱的是输入侧。同一句八个词的问候，各家报回来的 `prompt_tokens` 差得离谱：

| 模型 | 同一句话的 `prompt_tokens` |
| :--- | ---: |
| `gemini-3.8-flash`、`gemini-3.5-flash`、`gemini-3.1-pro-preview`、`gemini-3.1-flash-lite` | 8 |
| gpt-5.x / gpt-6.x（6.3-astra 除外） | 13 |
| `gpt-4o-mini`、`gpt-4.1-mini` | 14 |
| `qwen-plus`、`qwen-max` | 15 |
| `deepseek-v4-flash` | 37 |
| `gemini-4-neon`、`-carbon`、`-hydrogen`、`gemini-helium` | 41 |
| `gpt-oss-120b` | 78 |
| `deepseek-v4-pro` | 90 |
| `gpt-6.3-astra` | **309** |

分词器不同，8 和 13 可以算噪声；同一家族里 13 和 309 就不是噪声了。`gpt-6.3-astra` 对这种只有七个英文词的请求，每次都报 309 个输入 token（连跑三次都是 309）。按它 $8/百万 的官方输入价再打 8 折，等于每次调用约有 **$0.002** 的输入费用来自你从没写进 prompt 的那部分。`deepseek-v4-flash`（37）对 `deepseek-v4-pro`（90）也是同一个套路。

## 撞上这个报错怎么办

1. 先把报错里的数字读出来——它是这个模型的真实上限，通常比你以为的上下文窗口小得多。
2. 看到 `Unsupported parameter: 'max_tokens'`，先把字段换成 `max_completion_tokens`。
3. 主动给生成量封顶。给 `gpt-5.2` 发 `max_tokens: 128000` 不会被拒，但一句啰嗦的回答真的能吃满这个预算；上限是极端估计，不是目标值。
4. 把上限当成「当前通道」的数据用：同一时间窗口里 188 个 ID 有 106 个 503，落表之前先自己复测。

## 参考来源

- Poixe 文档，OpenAI Chat Completions 协议（`max_completion_tokens` / `max_tokens`）：https://docs.poixe.com/cn/api-reference/text-api/openai-completions/overview
- Poixe 文档，上游错误（`poixe-error-source: upstream`、`Poixe-Request-Id`）：https://docs.poixe.com/cn/api-reference/introduction/errors/upstream
- Poixe 模型列表：https://api.poixe.com/v1/models（188 个 ID，2026-12-27 10:01 CST 拉取）
- Poixe 价格与充值：https://poixe.com/pricing —— 官方价 8 折，$5 起充
- 实测：188 个 ID × `max_tokens: 1000000`（10:01–10:05 CST）；边界复测 10:08 CST；字段切换与重试 10:11–10:16 CST；Claude 走 `/v1/messages` 10:07 CST
