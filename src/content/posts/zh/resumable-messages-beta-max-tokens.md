---
title: "Claude 输出被 max_tokens 截断怎么办：Resumable Messages beta 说明，中转实测 16 次都没给 token"
pubDatetime: 2026-12-27T19:25:00Z
modDatetime: 2026-12-27T19:25:00Z
description: "Anthropic 12 月 22 日开测 Resumable Messages（beta 头 resumption-2026-10-08）：回答停在 max_tokens、服务器超时或 pause_turn 时，API 可以暂停并返回一个 resumption token，下一条请求带着它接着写完同一个 assistant 回合。本文整理官方流程、字段、计费规则，并用 Poixe 的 Anthropic 端点实测 16 次：参数收下了，token 一次没回。"
tags: [claude, anthropic, max-tokens, resumable-messages, 实测]
draft: false
ogImage: "../../../assets/images/blog/resumable-messages-beta-max-tokens-cover.png"
---

![Claude Platform Docs 的 Resumable Messages 页面：四步流程图，标出 anthropic-beta: resumption-2026-10-08、incomplete_content、stop_reason max_tokens 与带 token 的 stop_details.resumption](../../../assets/images/blog/resumable-messages-beta-max-tokens-cover.png)

*Anthropic 官方文档里的暂停/续写流程图，截图自 platform.claude.com，2026-12-28。*

Claude 回答撞到 `max_tokens` 就断在半句话上，以前只有两条路：把「继续」当成新的一条用户消息发过去，接受文风轻微漂移；或者一开始就把上限调大，赌它够用。**2026 年 12 月 22 日**，Anthropic 放出了一个治本功能：**Resumable Messages**，beta 头是 `resumption-2026-10-08`。

逻辑不复杂。回答停在 `max_tokens`、服务器超时或 `pause_turn` 时，API 可以把这一回合暂停，返回一个 **resumption token**；下一条请求把已完成的块和 token 一起发回来，Claude 就从断点接着写。一个 assistant 回合，跨多条请求。

功能上线那天我们写过协议本身（[Claude API Resumable Messages](/blog/posts/zh/claude-resumable-messages-beta/)），这篇补上当时说「得自己测」的那一步：用 Poixe 的 key 在中转上发了 16 次带参数的请求，token 一次都没回来。下面依次是官方流程、线上字段、怎么计费，以及实际抓到的响应长什么样的。

## 官方流程

1. 请求头带 `anthropic-beta: resumption-2026-10-08`，body 里写 `"resumption": {"type": "enabled"}`，不带 token。
2. API 暂停并返回：`content`（只含完整块）、`incomplete_content`（比如 `incomplete_text`，仅供查看）、`stop_reason: "max_tokens"`、`stop_details.resumption: {"type": "available", "token": "..."}`。
3. 再发同一请求：完整块作为一条 `assistant` 消息，外加 `"resumption": {"type": "enabled", "token": "..."}`。`incomplete_content` 不要发回去，上游会自己重放。
4. 写完后 `stop_reason: "end_turn"` 就是这一回合结束。续写的请求也可能再次暂停，所以代码要按 `stop_details.resumption.type` 是否 `available` 循环。

搭之前先记住这几条：

| 项目 | 规则 |
|---|---|
| token 有效期 | 从返回它的那条响应起 24 小时 |
| 作用域 | 只能在同一组织、同一工作区用 |
| 大小 | 随未完成块增长，计入请求体积上限 |
| 换模型 token | `available_on_other_model`（拒答接力用）5 分钟过期 |
| 服务器超时 | 默认 60 分钟，`server_timeout_minutes` 可设 15–60 |
| 支持模型 | Claude Opus 4.8 与 Claude 5 及之后；老模型只能在服务端工具调用处暂停 |
| 支持平台 | Claude API（beta）、Bedrock（仅 InvokeModel）、Google Cloud 两种托管、Microsoft Foundry |

SDK 里有自动循环的中间件：`BetaAutoResumeMiddleware`（Python、TypeScript、PHP、Ruby）、`BetaAutoResumeHandler`、`betaresumption.WithResumes()`、`BetaAutoResumeInterceptor`、`beta_max_resumes()`。底层还是同一个 beta 头，文档明确写了每一条请求都计费。

![Anthropic 官方文档的 Resumable Messages 标题卡](../../../assets/images/blog/resumable-messages-beta-max-tokens-2.png)

*官方文档页的标题卡，搜功能名时看到的就是这张。截图自 platform.claude.com，2026-12-28。*

## 计费怎么算

- **每条请求都收费**，重试也算。
- **输出不重复计**：暂停前的文本不会当输出再收一次。
- **输入会变大**：续写请求里，模型看得到的之前输出算作 input，未完成块也计入 `input_tokens`。
- **提示缓存可能过期**：一个 5 分钟的缓存可能撑不到长回答结束，续写请求会把 prompt 重新写进缓存；之前的输出还可能把某些模型顶进长上下文价档。

官方给的省钱口径：自己累加 `usage`，到预算就停。`max_tokens` 和 `server_timeout_minutes` 都只管一条请求。

## 实测：16 次带参数，0 个 token

我用 Poixe 的 Anthropic 兼容端点（`https://api.poixe.com/v1/messages`，`x-api-key`），模型 `claude-sonnet-5-6` 和 `claude-opus-5-6`，故意给「写一篇 6000 字索引指南」这种提示词去撞 `max_tokens`：

| 测法 | 变体 | 结果 |
|---|---|---|
| 不带 beta 头，`max_tokens` 300 | 基线 | 200，`stop_reason: max_tokens`，`stop_details: null` |
| 只带请求头 | `anthropic-beta: resumption-2026-10-08` | 200，`stop_details: null` |
| 只带 body 字段 | `"resumption": {"type":"enabled"}` | 200，`stop_details: null` |
| 头和字段都带，300 / 1200 / 1500 | 9 次非流式 | 200，`stop_reason: max_tokens`，`stop_details: null`，没有 `incomplete_content` |
| 流式，`max_tokens` 1200 | SSE | 277 个 delta，`content_block_stop` 上没有 `incomplete`，没有 `replayed` 的 delta，`stop_details: null` |
| 假 token | `{"type":"enabled","token":"Er0BCkYIBxgCbogus…"}` | **200**，正常回答 |

最后一行是关键。真 API 收到畸形 token 会返回 400 `invalid_request_error`，错误码 `error.details.error_code: "resumption_token_invalid"`。这里却给了个 `end_turn` 的正常响应，说明这个字段在网关到上游之间被丢掉了——根本不存在需要校验的续写状态。

带 beta 头或字段（或两者）的 16 次请求里，15 次 200，1 次 400：`"Azure Provider native Anthropic HTTP error."`，同一份 body 一分钟后又能过。这条链路的路由不是粘性的；成功那几次的响应里带 `provider` 字段，模型名写成 `anthropic/claude-sonnet-5.6`，说明是 OpenAI 风格的聚合路由转发给 Anthropic，Anthropic 专属的 beta 参数就这样被静默吞掉了。

同一次测试还踩到一个坑：这个端点不认新版 version 字符串。照 Anthropic 文档示例发 `anthropic-version: 2026-10-21`，会返回 `"Invalid anthropic-version. Supported values: 2023-06-01 (or omit the header)."`，得用 `2023-06-01`。

## 现在还要更多输出，能怎么办

token 没透传之前，办法还是老几样：

1. **调大 `max_tokens`。** 这两个模型在本平台可以给很大的上限；但思考模式常开，会吃掉同一份额度，排查前先看 `usage.output_tokens_details.thinking_tokens`。
2. **拆任务。** 让模型分章写，而不是让它一口气写三万字。
3. **用用户消息续写。** 把半截文本塞进 `assistant` 消息，再来一句「从这里接着写」。能用，但这是新回合，风格会有轻微漂移。
4. **长文本走 Batch**，别用流式硬扛一条超大回答。
5. **先用假 token 测链路**，再写重试逻辑。假 token 返回 200，就说明这功能在你这条路线上没生效，不用真花 1500 个输出 token 才知道。

## Poixe AI 用户须知

同一把 key 在 `https://api.poixe.com/v1/models` 上仍是 188 个模型 ID（2026-12-28 核对），价目表 8 折、$5 起充、约 106 个带每日额度的免费模型。Anthropic 格式走 `https://api.poixe.com`（base 不带 `/v1`），OpenAI 格式走 `https://api.poixe.com/v1`。

长输出的工程做法还是那套：`max_tokens` 显式设定、客户端开流式方便随时截断、代码里留一条「继续」的兜底。等哪天中转把 Resumable Messages 透传了，切换成本也就是两个字段加一个请求头，把请求体构造函数留着就行。

## 参考来源

- [Anthropic — Resumable Messages](https://platform.claude.com/docs/en/build-with-claude/resumption)（beta 头 `resumption-2026-10-08`、流程、支持模型与平台；2026-12-28 核对）
- [Anthropic — Resumable Messages requests and limits](https://platform.claude.com/docs/en/build-with-claude/resumption-requests)（token 有效期、作用域、大小、`server_timeout_minutes` 15–60、允许变更的字段）
- [Anthropic — Resumable Messages responses and streams](https://platform.claude.com/docs/en/build-with-claude/resumption-responses)（`incomplete_content`、`stop_details.resumption`、`incomplete` / `replayed` 流字段）
- [Anthropic — Resumable Messages pricing](https://platform.claude.com/docs/en/build-with-claude/resumption-pricing) 与 [troubleshooting](https://platform.claude.com/docs/en/build-with-claude/resumption-troubleshooting)（`resumption_token_invalid` 等错误码）
- [Anthropic — API release notes](https://docs.anthropic.com/en/release-notes/api)（发布日期 2026-12-22）
- 实测：`POST https://api.poixe.com/v1/messages`，2026-12-28 03:00–03:35 CST，`claude-sonnet-5-6` / `claude-opus-5-6`，16 次带 resumption 的请求，所有 200 响应 `stop_details` 均为 null
- [Poixe AI 模型列表](https://api.poixe.com/v1/models)、[价格](https://poixe.com/pricing)（188 个 ID、8 折、约 106 个免费、$5 起充；2026-12-28 核对）
- 站内相关：[Claude Code API 报错排查](/blog/posts/zh/claude-code-api-error-fix/)、[prompt is too long 怎么办](/blog/posts/zh/claude-code-prompt-is-too-long/)、[Anthropic Messages 中转实测](/blog/posts/zh/anthropic-messages-relay-test/)
