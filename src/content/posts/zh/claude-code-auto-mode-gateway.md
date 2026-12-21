---
title: "Claude Code 自动模式走中转网关：提示 session isn't eligible 的原因，和 2027 年 2 月 16 日截止日"
pubDatetime: 2026-12-21T16:10:00Z
modDatetime: 2026-12-21T16:10:00Z
description: "用中转 API（ANTHROPIC_BASE_URL）跑 Claude Code 自动模式，为什么会看到「this session isn't eligible」？服务器端检查、/status 怎么查、网关必须原样转发的 anthropic-beta / safeguards / safeguard_results，以及 2027-02-16 18:00 UTC 停用本地回退的版本要求清单。"
tags: [claude-code, api-gateway, llm-gateway, troubleshooting, anthropic]
draft: false
ogImage: "../../../assets/images/blog/claude-code-auto-mode-gateway-cover.png"
---

![Anthropic 更新日志「Auto mode changes on February 16, 2027」，2026-12-18 发布，列出 Claude Code 2.1.345、网关透传和 runner 要求](../../../assets/images/blog/claude-code-auto-mode-gateway-cover.png)

*Anthropic 更新日志，2026-12-18 发布：2027 年 2 月 16 日起，自动模式必须走服务器端安全检查。截图于 2026-12-21。*

用 Claude Code 接中转（任何 `ANTHROPIC_BASE_URL` 网关，包括 Poixe），又开着自动模式的话，这行提示值得多看两眼：

```text
We're changing auto mode to no longer charge for classifier requests in Claude Code. However, this session isn't eligible.
```

意思是：服务器没有在审查你这个会话的动作，Claude Code 退回自己发分类器请求，按正常 Token 计费。这个本地回退有截止日期：**2027 年 2 月 16 日 18:00 UTC**。下面说清这句话的含义、十秒自检方法，以及你的中转要转发什么才能保住自动模式。

## 服务器端检查 vs Claude Code 自己的分类器

自动模式下，分类器会在执行前审查有风险的动作（shell 命令、网络请求）。它可能在两个地方跑：

| | 服务器端检查 | Claude Code 自己的分类器 |
|---|---|---|
| 怎么跑 | 搭在该会话的模型请求里 | 本地另发分类器请求 |
| 模型 | 服务器决定 | 默认 Claude Sonnet 5 |
| 计费 | 含在会话请求里 | 按 Token 计费，`/usage` 里按模型可见 |
| 谁会有 | API Key 账号、网关、云厂商，陆续推送 | 服务器检查没覆盖到会话时的回退 |

Pro、Max、Ultra、Team 订阅计划永远不会看到这条提示；它出现在按 API Key / Console 计费的会话里，最常见的原因是路径上有一层 LLM 网关或代理。

## 用 /status 查会话状态

在 Claude Code 里跑 `/status`，看 **Auto mode server** 那一行：`Enabled` 表示服务器在审查；`Disabled` 表示已经退回本地分类器。

另外两个核对方式：

- 终端里 `/usage` 的 **Usage by model** 能看到分类器的模型（默认 Claude Sonnet 5）。
- OpenTelemetry：cost/token 指标过滤 `query_source=auxiliary`；`api_request` 事件过滤 `query_source=auto_mode`（需 Claude Code 2.1.349+）。

![Claude Code 文档「Make the session eligible」：网关要原样转发 anthropic-beta 头和 safeguards 字段，响应里保留 safeguard_results](../../../assets/images/blog/claude-code-auto-mode-gateway-2.png)

*Anthropic 给网关的两条要求。code.claude.com 文档截图，2026-12-21。*

## 网关必须透传什么

自动模式的服务器审查是一对字段一起走的，网关砍掉任何一半都会失效：

- **请求**：原样转发 `anthropic-beta` 头（当前审查值 `dangerous-tool-use-2026-09-03`），保留 `safeguards` 请求体字段。不要按名字白名单过滤 beta 值——每个版本都在变。
- **响应**：原样返回响应和流式事件，保留 `safeguard_results`，不要改写 tool-use ID。如果网关截断响应或改写结果，你看到的不是这条提示，而是「没有裁决」的拒绝。
- **必须路由到 Claude 模型**。Anthropic 不支持在非 Claude 模型上做服务器端检查。如果你的「Claude Code」其实是经网关跑 DeepSeek、GLM 或 Qwen，自动模式已经是倒计时状态。

`/status` 显示 `Disabled`，就把上面两条发给服务商，请他们原样透传；修好后，删掉 `CLAUDE_CODE_AUTO_MODE_SERVER=0` 和 `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1`（如果你设过），然后**重启 Claude Code**——`/clear` 不够。在提示上按回车也不能让后续的审批弹窗消失。

说实话的一点：我们没法从外部验证某家中转（包括 Poixe）是否已经透传 `safeguards` 和 `safeguard_results`，这需要带有效 Token 的 Claude Code 会话实测。跑 `/status` 看那一行就是答案。用 Claude Code 写 Poixe 仍然是 `ANTHROPIC_BASE_URL=https://api.poixe.com`（Anthropic Messages 不带 `/v1`）加 API Key，模型 ID 用 `claude-sonnet-5-5`、`claude-opus-5-5` 或 `claude-haiku-5-5`。

## 2027 年 2 月 16 日：版本要求清单

从 **2027-02-16 18:00 UTC** 起，Claude Code 2.1.345 及以后的版本不再发本地回退请求。按 Anthropic 更新日志，各组件最低版本：

| 组件 | 最低版本 |
|---|---|
| Claude Code（CLI、`claude -p`） | 2.1.345 |
| Claude Desktop | 19.9903.1 |
| Agent SDK — TypeScript / Python | 0.3.345 / 0.2.192 |
| GitHub Actions | `@v1` 或 v1.0.298+ |
| 自托管 runner | 2.1.345+，并删掉 `CLAUDE_CODE_AUTO_MODE_SERVER=0` |

「问服务器」这件事本身就需要 2.1.271+（订阅计划）、2.1.278+（Enterprise / API Key 账号和网关后）、2.1.281+（Agent SDK 和桌面端）。截止日后还在旧版本上，会看到权限提示、拒绝，或者请求报错。

当天起的变化：交互式会话退回审批弹窗；`-p` 脚本、后台会话、Desktop 例程和 Agent SDK 会直接**拒绝**自动模式原本要检查的动作。非 Claude 模型、或网关没透传那一对字段的会话，再也拿不回服务器检查。

## 现在到明年 2 月要做什么

1. 把所有跑 Claude Code 的地方升到 2.1.345+：电脑、CI、自托管 runner。
2. 在中转后开一个会话跑 `/status`。`Auto mode server` 是 `Disabled` 就找服务商提透传需求。
3. 修好之前，切到 Manual 或 Accept edits 模式；`-p` 任务加 `dontAsk` 模式和白名单，CI 才不会断。
4. 如果主接口的 Cloudflare 120 秒超时影响长任务，继续用副接口（`api-eu-central-1-dc8.poixe.com`，约 600 秒）。

自动模式不会消失，消失的是它下面那层本地安全网。把 `anthropic-beta`、`safeguards`、`safeguard_results` 原样透传的中转，不会受影响。

## 参考来源

- Anthropic 更新日志「Auto mode changes on February 16, 2027」（2026-12-18）：https://claude.com/changelog/auto-mode-changes-february-16
- Claude Code 文档「Auto mode classifier request charges」：https://code.claude.com/docs/en/auto-mode-classifier-billing
- Claude Code 文档「Permission modes — server-side classifier review」与默认分类器模型：https://code.claude.com/docs/en/permission-modes
- Claude Code 文档「LLM gateway protocol — feature pass-through」：https://code.claude.com/docs/en/llm-gateway-protocol
- Poixe 文档 Claude Code 配置：https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe 文档 base URL 与端点：https://docs.poixe.com/cn/api-reference/introduction/base-url
