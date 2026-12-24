---
title: "Claude Code 报错 400 adaptive thinking is not supported on this model：原因与六种修复（2026 年 12 月）"
pubDatetime: 2026-12-24T07:15:00Z
modDatetime: 2026-12-24T07:15:00Z
description: "Claude Code 里冒出 API Error 400 adaptive thinking is not supported on this model，看着像账号或额度问题，其实是请求格式问题：客户端发了 thinking {type: adaptive}，接盘的模型只认扩展思考（Claude 4.5 系列），或者上游根本不接受这个字段。本文列出各 Claude 模型对 adaptive / enabled 的接受情况、Claude Code 为什么会发 adaptive、Anthropic 官方 issue 里三种真实场景，以及六种按顺序能修好的办法（含 CLAUDE_CODE_DISABLE_ADAPTIVE_THINKING、CLAUDE_CODE_DISABLE_THINKING）。"
tags: [claude-code, claude-api, api-errors, thinking, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-adaptive-thinking-400-error-cover.png"
---

![Anthropic「Thinking types by model」表格：Claude Opus 4.5 与 Haiku 4.5 在 adaptive 一列显示 400 error](../../../assets/images/blog/claude-code-adaptive-thinking-400-error-cover.png)

*Anthropic 文档里的「Thinking types by model」表格，2026 年 12 月 24 日截图：Opus 4.5、Haiku 4.5 的 `"adaptive"` 列是 `400 error`；4.7 及更新的模型在 `"enabled"` 列是 `400 error`。*

Claude Code 跑到一半突然甩出一行：

```text
API Error: 400 adaptive thinking is not supported on this model
```

它的意思很单一：这次请求带了 `thinking: {"type": "adaptive"}`，而真正接单的那个模型不接受这个值。这是请求结构错误，不是余额、额度或者 key 的问题——换 key、充值都不会好。按 Anthropic 官方说法，这个报错来自「只支持扩展思考（extended thinking）的模型」被要求做自适应思考，也就是 Claude 4.5 系列。要修就两条路：换一个支持 adaptive 的模型，或者让客户端别发这个字段。

## 哪些 Claude 模型会拒绝什么

Anthropic 的[思考配置参考页](https://platform.claude.com/docs/en/build-with-claude/thinking/reference/configuration#thinking-types-by-model)是按行列出每个模型接受的 `thinking.type`，不能按「代际」想当然：

| 模型 | `"adaptive"` | `"enabled"`（旧写法） |
|---|---|---|
| Opus 5.6 / Sonnet 5.6 | Adaptive | 400 error |
| Opus 5.5 / Sonnet 5.5 / Haiku 5.5 | Adaptive | 400 error |
| Opus 4.8 / Opus 4.7 | Adaptive | 400 error |
| Opus 4.6 / Sonnet 4.6 | Adaptive | Extended，已弃用 |
| **Opus 4.5 / Haiku 4.5** | **400 error** | Extended |

两种反向的坑并排存在：4.5 系列拒绝 `"adaptive"`，就是本文标题这句；4.7 及更新的模型则拒绝旧的 `"enabled"`，报 `"thinking.type.enabled" is not supported for this model. Use "thinking.type.adaptive" and "output_config.effort" to control thinking behavior.` 第二种是 Claude Code 版本太旧导致的，官方要求的版本线是：Opus 4.7 要 v2.1.111、Opus 4.8 要 v2.1.154、Sonnet 5 要 v2.1.197、Opus 5 要 v2.1.219、Opus 5.5 要 v2.1.280、Sonnet 5.5 要 v2.1.284，Opus 5.6 / Sonnet 5.6 要 v2.1.354 或更新。

## 为什么 Claude Code 会往不支持的模型发 adaptive

Claude Code 是按「它以为自己正在调用的模型」来选思考模式的。Anthropic 的[网关协议文档](https://code.claude.com/docs/en/llm-gateway-protocol)写得很清楚：对 Opus 4.6、Sonnet 4.6、Haiku 5.5、Fable 5 及更新模型，它会发 `thinking: {"type": "adaptive"}`；**它不认识的模型名（比如网关自己起的别名）会被当成当代模型处理，同样收到这个字段**。表面看起来很新的配置，也会因此吃 400：

1. **选中的就是 4.5 系列 ID。** `claude-sonnet-4-5`、`claude-opus-4-5`、`claude-haiku-4-5` 在很多中转上还能选到（Poixe 也还在列表里，见下文）。进会话先 `/status` 看实际模型，不对就 `/model` 换掉。
2. **中转把旧上游挂在新名字下面。** 协议文档给「adaptive reasoning」这条开出的药方就一句：升级上游。经过网关时，那个上游往往就是别人配置里的某个别名，指向的仍是 4.5 构建。
3. **客户端太旧 + 非标准模型名。** [2.1.76 的更新日志](https://code.claude.com/docs/en/changelog)原话：`Fixed "adaptive thinking is not supported on this model" error when using non-standard model strings`。从 v2.1.121 起，Claude Code 遇到这类 400 会自动换另一种 thinking 类型重试一次，并在本次会话内保持切换后的类型。
4. **WebSearch / WebFetch 的内部子调用。** Anthropic 的 [claude-code 仓库](https://github.com/anthropics/claude-code/issues)里有三个相关 issue：#89633（`WebSearch` 每次都吃这个 400，2026-08-25 提交，10-22 以 not planned 关闭）、#95497（同一天在两种模型上 WebSearch/WebFetch 都失败，09-19 提交，11-29 以 not planned 关闭）、#56984（用户用 `CLAUDE_CODE_EXTRA_BODY` 塞 thinking 配置当变通，结果 harness 把这个 body 透传给内部子请求，两个联网工具全挂，05-07 提交，09-07 关闭）。WebFetch 抓完页面要靠一个内部小快模型做摘要，那次调用有它自己的 thinking 配置。如果你发现普通对话正常、只有联网工具报错，就是这一类，换 `/model` 没用。

![Anthropic claude-code 仓库 issue 89633：WebSearch 工具报 adaptive thinking is not supported on this model，状态为 Closed as not planned](../../../assets/images/blog/claude-code-adaptive-thinking-400-error-2.png)

*claude-code 仓库的 issue #89633，2026 年 8 月 26 日提交，10 月 22 日以「not planned」关闭：只有 WebSearch 中招，切 `/model` 也清不掉。*

## 六种修复，按顺序试

1. **先确认会话当前用的是哪个模型。** `/status` 看解析结果；`/model claude-sonnet-5-6` 或 `/model claude-opus-5-6` 把模型钉死在中转实际提供的当代 ID 上（Anthropic 官方 API 上，v2.1.354+ 的 `opus`、`sonnet` 别名分别指向 Opus 5.6、Sonnet 5.6）。
2. **升级 CLI。** `claude update` 一次覆盖三件事：非标准模型名修复（v2.1.76）、自动换 thinking 类型重试（v2.1.121）、Opus/Sonnet 5.6 支持（v2.1.354）。如果你在 stable 通道，更新可能停在比这些更旧的稳定版，需要换到最新通道再更新。
3. **`CLAUDE_CODE_DISABLE_ADAPTIVE_THINKING=1`** —— 只对 Opus 4.6 / Sonnet 4.6 有效，作用是退回 `MAX_THINKING_TOKENS` 控制的固定预算。对 Fable、Sonnet 5 及更新、Haiku 5.5、Opus 4.7 及更新没有作用（它们永远走自适应）。4.6 时代的中转用这个正合适。
4. **`CLAUDE_CODE_DISABLE_THINKING=1`** —— 给「不接受 `thinking` 参数」的代理/网关用的兼容开关，主回合、子 agent、压缩摘要都不再带这个字段。默认就会思考的模型仍可能思考，这个开关只改客户端发出去的内容。
5. **把 `CLAUDE_CODE_EXTRA_BODY` 里的 `thinking` 去掉。** 如果你为了看思考摘要设过这个请求覆盖（就是 #56984 里那种变通），先拆掉再怪中转——harness 会把同一份 body 透传给 WebSearch/WebFetch 的子调用。
6. **给中转别名补 `modelOverrides` 映射。** 像 `my-proxy-claude` 这种别名，在设置里加一条 [`modelOverrides`](https://code.claude.com/docs/en/errors)，让 Claude Code 按背后真实模型的能力来发请求，而不是靠猜。自己写 API 调用的话规矩是：4.5 系列用 `thinking: {"type": "enabled", "budget_tokens": N}`；4.7 及更新用 `thinking: {"type": "adaptive"}` 加 `output_config.effort`，并且千万别给 adaptive 配 `budget_tokens`（会报 `thinking.adaptive.budget_tokens: Extra inputs are not permitted`）。

## 在 Poixe 这类中转上长什么样

`GET https://api.poixe.com/v1/models` 在 **2026 年 12 月 24 日返回 188 个模型 ID**，里面既有 `claude-opus-5-6`、`claude-sonnet-5-6`、`claude-opus-5-5`、`claude-sonnet-5-5`，也还挂着 `claude-opus-4-5`、`claude-sonnet-4-5`、`claude-haiku-4-5`。中转把模型名解析到旧 Claude 构建，正好就是协议文档点名的场景：客户端默认发 adaptive，上游只会扩展思考，回来的 400 里带着 `thinking` 字段名。

| 你选的模型 ID | 会怎样 |
|---|---|
| `claude-sonnet-5-6`、`claude-opus-5-6`、`claude-sonnet-5-5` | 接受 adaptive；发 `"enabled"` 会 400 |
| `claude-opus-4-5`、`claude-sonnet-4-5`、`claude-haiku-4-5` | 发 adaptive 可能就是这个 400 |
| `claude-opus-4-6`、`claude-sonnet-4-6` | 两种都收，扩展思考已弃用；`CLAUDE_CODE_DISABLE_ADAPTIVE_THINKING=1` 可用 |

Claude Code 走 Poixe 时，Anthropic Messages 端点是 `https://api.poixe.com`（没有 `/v1`），凭证放 `ANTHROPIC_AUTH_TOKEN` 或 `ANTHROPIC_API_KEY`，价格是官方价 8 折，$5 起充。400 本身不扣余额，但用同一个模型原样重试也不会好——要么换模型 ID，要么让客户端别再发这个字段。

## 参考来源

- Claude Platform Docs，[Thinking configuration — Thinking types by model](https://platform.claude.com/docs/en/build-with-claude/thinking/reference/configuration#thinking-types-by-model)、[Thinking troubleshooting](https://platform.claude.com/docs/en/build-with-claude/thinking-troubleshooting)（2026-12-24 读取）
- Claude Platform Docs，[API errors — Adaptive thinking not supported](https://platform.claude.com/docs/en/api/errors)（2026-12-24 读取）
- Claude Code Docs，[Connect Claude Code to an LLM gateway — gateway protocol](https://code.claude.com/docs/en/llm-gateway-protocol)（2026-12-24 读取）
- Claude Code Docs，[Environment variables](https://code.claude.com/docs/en/env-vars)、[Errors](https://code.claude.com/docs/en/errors)、[Model configuration](https://code.claude.com/docs/en/model-config)、[Changelog](https://code.claude.com/docs/en/changelog)（2026-12-24 读取）
- GitHub anthropics/claude-code issue [#89633](https://github.com/anthropics/claude-code/issues/89633)、[#95497](https://github.com/anthropics/claude-code/issues/95497)、[#56984](https://github.com/anthropics/claude-code/issues/56984)（状态与日期经 GitHub API 核对，2026-12-24）
- Poixe AI，`GET https://api.poixe.com/v1/models`（188 个 ID，2026-12-24 核对）与 [Pricing](https://poixe.com/pricing)
- 本站相关：[Claude Code API 报错排查](/blog/posts/zh/claude-code-api-error-fix/)、[Anthropic 兼容 API 端点](/blog/posts/zh/anthropic-compatible-api-endpoint/)
