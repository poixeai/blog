---
title: "Claude Code 跨会话消息怎么用：会话互相传话、入站设置，以及 API Key 够不到的那一步"
pubDatetime: 2026-12-28T17:10:00Z
modDatetime: 2026-12-28T17:10:00Z
description: "Claude Code 的跨会话消息（cross-session messaging）让一个会话给另一个会话写消息，v2.1.224+ 默认开启。怎么发、@ 怎么指定会话、crossSessionInbound 的 accept/hold/refuse 三个值、为什么中转 API Key 只能触达本机会话，以及会踩到的几个上限。"
tags: [claude-code, multi-session, parallel-agents, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-cross-session-messaging-cover.png"
---

![Claude Code 官方文档：Message your other Claude Code sessions 与版本要求](../../../assets/images/blog/claude-code-cross-session-messaging-cover.png)

*code.claude.com/docs/en/cross-session-messaging 页面，2026-12-29 截图。首屏就是版本要求那一条。*

开着两个终端：一个在重构表结构，另一个还在按旧字段写查询。等你发现时往往已经过了好几轮，只能在两个窗口之间来回粘贴解释。跨会话消息（cross-session messaging）省掉的就是这一步——A 会话里的 Claude 直接给 B 会话里的 Claude 写一条消息，B 那边自己接上。

官方文档标题是「Message your other Claude Code sessions」，版本够新就默认开着，不需要任何开关。

## 是什么，不是什么

- 要求 macOS / Linux（含 WSL 2 里的 Linux）**v2.1.224 以上**，原生 Windows **v2.1.234 以上**；满足版本的会话默认开启。
- 消息是**一个 Claude 写给另一个 Claude 的纯文本**，永远不含发送方的对话历史或文件。要搬上下文，用 resume session。
- 背后是 `ListAgents`（找目标）和 `SendMessage`（发送）两个工具，但这两个不是你手动调的，是 Claude 调的，有时它自己判断需要就发。

本机会话之间的消息，在所有 provider 上都能用，包括 Amazon Bedrock、Claude Platform on AWS、Google Cloud Agent Platform、Microsoft Foundry，以及关掉了 feature-flag fetching 的会话——但这类会话需要 **v2.1.248 以上**。跨机器和云端会话是另一回事，下面单说。

## 怎么发一条

用自然语言说，让 Claude 自己组织内容：

```text
Ask the session running in my other terminal whether the migration finished
```

也可以在提示里用 `@` 指定目标：输入 `@` 加会话名前几个字母，从候选里选（需要 **v2.1.232+**）。名字带空格或符号就用引号，写成 `@"release notes"`。云端会话和其他机器上的会话，要等 Claude 列过一次「本机之外」的会话之后才会出现在候选列表里。

想确认 Claude 能看到谁，运行 `/list-agents`（别名 `/peers`）：里面按类列出 subagent、当前会话的 agent team 队友、本机其他会话（含后台会话）、连接 Remote Control 时的云端会话，以及其他机器上的 Remote Control 会话。连着 Remote Control 时，列表会隐藏一部分本机细节（工作目录、无法归到人名的会话名）。

## 对方会看到什么

消息在对方会话的一个 turn 内、两次工具调用之间送达；对方空闲时则用它开一个新 turn。到达的是纯文本，消息里写 `@文件` 不会附带文件，但 Claude 仍然可以用自己的工具去打开那个路径。

你在会话里看到的是一行灰色的预览，例如 `› Message from @api-worker: Schema migration finished (ctrl+o to expand)`。`Ctrl+O` 打开 transcript 看全文，`--verbose` 直接铺开全文；对方正忙时，这条消息会显示在「Waiting to be delivered」下（v2.1.309+）。

最容易被忽略的成本点：**送达之后，这条消息和你手输的一条 prompt 一样计入用量。**

## 入站控制：accept、hold、refuse

![Claude Code 文档：crossSessionInbound 的 accept / hold / refuse 表格](../../../assets/images/blog/claude-code-cross-session-messaging-2.png)

*crossSessionInbound 是三个值，不是布尔。2026-12-29 截图。*

`crossSessionInbound` 决定一个会话怎么处理来自你其他会话的消息：

| 值 | 行为 |
| --- | --- |
| `accept` | 每条都交给 Claude |
| `hold` | 只提示不投递；之后若生效的是 `accept`，会把攥着的补投 |
| `refuse` | 每条都丢掉，不投递 |

可以写在 `~/.claude/settings.json`，也可以在 `/config` 的 **Messages from your other sessions** 这一行里选（v2.1.232+）。`/config crossSessionInbound=value` 这种简写会被拒绝。

没有显式值的时候，默认规则按两个会话的权限模式算：对方（接收方）是要弹权限确认的那类，消息就投递，只有发送方属于「跳过权限」那一类时才需要你批；接收方本身跳过权限时，消息一律先攥着，只有发送方也跳过才放行。交互式终端里、bypass 权限可用时，plan 模式算作跳过；`auto`、`acceptEdits`、`dontAsk` 算作要确认的那类。

被攥住的消息在终端里会弹审批框（Approve / Deny），默认 `dialogExpiry` 是 5 分钟。`-p` 会话弹不出来，Desktop 应用也弹不出来，所以那边的消息到点就过期；`dialogExpiry: "never"` 可以一直留着。最多攥 **100 条**，超了丢最旧的。

两条安全边界始终成立：来自其他会话的消息永远不能替你批准权限请求；消息正文里写的命令（比如 `/compact`）只是文本，不会被执行。

## 消息能走到哪里

| 目标 | 路径 |
| --- | --- |
| 本机会话 | 每会话一个 socket（macOS/Linux）或命名管道（原生 Windows），不经过 Anthropic 服务器 |
| 你另一台机器上的会话 | 经过 Anthropic 服务器，走那台机器的 Remote Control 连接 |
| 云端会话 | 经过 Anthropic 服务器，直接到云端会话 |

边界是硬的：容器里的会话和宿主机上的会话互相够不到；同一台电脑上 WSL 2 会话和原生 Windows 会话也互相够不到。同一个容器里的两个会话可以互发。云端会话不能用 `SendMessage` 回话，要去 claude.ai/code 看它的 transcript。

## API Key 能用到哪一步

跨机器那一半依赖 Remote Control，而 Remote Control 要求会话当前的身份是 **claude.ai 登录**。Anthropic 文档说得很直接：用 API Key，或者跑在 Bedrock、Google Cloud Agent Platform、Microsoft Foundry、Claude Platform on AWS 上的会话，找不到那些会话。

所以走中转时——`ANTHROPIC_BASE_URL=https://api.poixe.com`（Anthropic 协议，不带 `/v1`）加 `ANTHROPIC_AUTH_TOKEN`——你拿到的是「本机会话」这一半。这已经是最实用的部分：同一台机器上的并行 worktree，或者跑着的 `-p` 长任务。

用预付费网关跑这个功能，有两点要记住：

- **消息是计费的。** 两个会话慢慢来回，可能在你没插手的情况下发出几千条，每条送达都按 prompt 计费。
- **可以从脚本往会话里投消息。** `/status` 的 `Peer address` 行显示这个会话自己的收件地址（`uds:...`），hook 里对应 `CLAUDE_CODE_MESSAGING_SOCKET` 和 `CLAUDE_CODE_MESSAGING_TOKEN`。原生 Windows 第一行必须是 `{"type":"auth","token":"<token>"}`，macOS/Linux 可省略。Poixe 这边是按官方价 8 折（`price_v2` 的 `level_config` 2000 → 0.8）、USD 余额扣费，2026-12-29 查询 `/v1/models` 有 188 个模型 ID。

## 关掉它

- 只拒收：`crossSessionInbound: "refuse"`。
- 收发都关：给 `SendMessage` 和 `ListAgents` 加权限 deny 规则。
- 只允许本机：`isolatePeerMachines: true`，消息离开本机前必须经你批准，`bypassPermissions` 也不绕过。
- 组织层面，写进 managed settings：

```json
{
  "permissions": { "deny": ["SendMessage", "ListAgents"] },
  "crossSessionInbound": "refuse"
}
```

拒收的会话在 `/status` 上看不出变化，要确认得去看它实际生效的 settings 文件。

## 会踩到的上限

只支持纯文本；agent team 的协议消息不会跨会话。发往本机会话的消息，序列化后超过大约一百万字符会被拒。连发太快会在发送方就被拒，接收方会对重复消息限流，最多排 50 条等 Claude 读。如果某个会话提示 "Not delivered: this session keeps answering other sessions"，在那个会话里敲一条 prompt 就恢复发送。

## 参考来源

- Claude Code 文档：Message your other Claude Code sessions — https://code.claude.com/docs/en/cross-session-messaging
- Claude Code 文档：settings reference（`crossSessionInbound`、`isolatePeerMachines`、`dialogExpiry`）— https://code.claude.com/docs/en/settings-reference
- Claude Code 文档：Remote Control（要求）— https://code.claude.com/docs/en/remote-control
- Claude Code 文档：Managed settings — https://code.claude.com/docs/en/managed-settings
- Poixe AI：https://poixe.com/pricing · 文档 https://docs.poixe.com · `GET https://api.poixe.com/v1/models`（2026-12-29 查询 188 个 ID）· `price_v2` `level_config` 2000 → 0.8
