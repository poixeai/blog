---
title: "Claude Code channels 怎么用：把 Telegram、Discord、iMessage 消息推进正在跑的会话（附两个坑）"
pubDatetime: 2026-12-28T16:15:00Z
modDatetime: 2026-12-28T16:15:00Z
description: "Claude Code channels 是往已开会话里推事件的 MCP 服务器。Telegram / Discord / iMessage 三个插件的安装、配对与白名单流程，以及让渠道静默失效的两个设置：feature flag 拉取和只有网关令牌没有 API key。"
tags: [claude-code, channels, mcp, plugins, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-channels-cover.png"
---

![Claude Code 文档：Supported channels 与 Telegram 接入步骤](../../../assets/images/blog/claude-code-channels-cover.png)

*文档的 Telegram 标签页：建 bot、装插件、配 token。截图自 code.claude.com/docs/en/channels，2026-12-28。*

Claude Code 的「远程」功能大多要么新起一个云端会话，要么等你主动去问。**channels** 两者都不是：它是一类 MCP 服务器，把事件直接推进你已经开着的那个会话里——手机发条消息，或者 CI 抛个 webhook，落到的地方是 Claude 还记得你刚才在调什么的那个终端。这是研究预览功能，而真正会踩的坑不是大家以为的那些。

## 一个 channel 到底是什么

channel 是跟会话并排跑的 MCP 服务器，并且能沿同一条管道回话。官方插件有 Telegram、Discord、iMessage 三个；另外有个叫 `fakechat` 的本地演示频道，在 `http://localhost:8787` 起一个聊天界面，不用任何凭据，是看清这套东西最快的办法。

接真实平台前要知道两件事：

- **事件只在会话开着的时候到达。** 没有队列、没有云端兜底。要常开就把它挂在后台进程或常驻终端里。
- **终端里看不到回复正文。** 终端只打印收到的这一行（`← fakechat · web: what's in my working directory?`）和一个类似 "sent" 的工具调用确认；模型那边收到的是 `<channel source="plugin:fakechat:fakechat">` 事件，回答通过频道的 `reply` 工具发回聊天窗口。

每个频道插件都要装 [Bun](https://bun.sh)，预置插件本身就是 Bun 脚本。

![Claude Code 文档：How channels compare 对比表](../../../assets/images/blog/claude-code-channels-2.png)

*Cloud sessions、Claude Tag、普通 MCP、Remote Control 与 channels 的区别：只有 channels 是往"已经在跑的本地会话"里推外部事件。截图自 code.claude.com/docs/en/channels，2026-12-28。*

## 三个平台怎么装

| 频道 | 先准备 | 安装 | 配对 / 白名单 |
| --- | --- | --- | --- |
| Telegram | BotFather 建 bot（`/newbot`）拿 token | `/plugin install telegram@claude-plugins-official` | 给 bot 发条消息，再 `/telegram:access pair <code>`，然后 `/telegram:access policy allowlist` |
| Discord | bot token、打开 **Message Content Intent**、按文档权限邀请进服务器 | `/plugin install discord@claude-plugins-official` | 私聊 bot，再 `/discord:access pair <code>`，然后 `/discord:access policy allowlist` |
| iMessage | macOS、给终端开完全磁盘访问 | `/plugin install imessage@claude-plugins-official` | 给自己发消息（自动跳过验证）；加人用 `/imessage:access allow +155****4567` |

Telegram 全流程：`/telegram:configure <token>`（写到 `~/.claude/channels/telegram/.env`，也可以在 shell 里设 `TELEGRAM_BOT_TOKEN`），退出，然后用下面这行重启：

```bash
claude --channels plugin:telegram@claude-plugins-official
```

接着随便给 bot 发条消息，用它回的配对码执行 `/telegram:access pair <code>`。bot 不回话，八成是 Claude Code 没带 `--channels` 在跑——频道不在线，bot 没法回。`--channels` 可以空格分隔传多个插件。

## 两个坑：装上了，但消息不进来

**1. 必须保持 feature flag 拉取开启。** channels 是 flag 门控的。设了 `CLAUDE_CODE_DISABLE_FEATURE_FLAGS`、`DISABLE_TELEMETRY`、`DO_NOT_TRACK`、`CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC` 其中之一，或者在第三方 provider（Bedrock、Google Cloud Agent Platform、Microsoft Foundry）、Claude apps gateway 会话里、VS Code 关掉 telemetry 的会话里，Claude Code 就不去拉 flag，channels 直接不可用（同一份清单还会关掉 Remote Control、MCP events、`/ship`、`/notifications` 等一堆命令）。很多中转教程会教你 `export CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1`——这一行就是这个功能失效的原因。

**2. 只有网关令牌、没有 API key 时，没凭据去拉 flag。** 文档写得很直白：用 `ANTHROPIC_AUTH_TOKEN` 且没有 API key，同时 `ANTHROPIC_BASE_URL` 指向非 Anthropic 主机时，Claude Code 没有可以用来拉 flag 的凭据。走第三方中转的话，把 `ANTHROPIC_API_KEY` 也配上（不要只给 auth token）；另外装完插件后的第一个会话本来就可能拿不到新 flag，重启一次即可。

还有两个细节：`--channels` 只认白名单里的插件，写在 `.mcp.json` 里不算数——传了不在白名单的东西，Claude Code 正常启动、MCP 工具也能用，但频道不会注册，启动提示会说明原因；管理员可以用 `allowedChannelPlugins` 替换白名单，空数组等于全封，想连 `--dangerously-load-development-channels`（本地调试用）一起封，就把 `channelsEnabled` 留着不设，而不是设成 `true`。另外，预览阶段 `--channels` 和 `--dangerously-load-development-channels` 都不会出现在 `claude --help` 里，但照常可用。

Team / Enterprise 用 claude.ai 登录时默认是关的：需要 Owner 在「Organization settings → Claude Code → Channels」里打开，或在 managed settings 里设 `channelsEnabled: true`；用 Console API key 的 Console 组织默认允许，除非部署了 managed settings。Pro、Max、Ultra 个人订阅不需要额外开关。

## 人不在电脑前时的权限

Claude 撞上权限提示而终端没人时，会话就停在那里等。声明了 permission-relay 能力的频道可以把提示转发到你的聊天窗口，让你远程批准或拒绝——这也意味着白名单里的人都能批准你会话里的工具调用，所以白名单务必只留自己。无人值守可以用 `-p`，它会禁用需要终端输入的工具（多选提问、plan 模式确认），让会话不会卡住；`--dangerously-skip-permissions` 有，但只适合你信得过的环境。

## 走中转到底行不行

channels 本身不多花 token：每条进来的消息就是一次普通对话加一次 `reply` 工具调用，按正常请求计费。Anthropic 的原话是 channels「需要 claude.ai 或 Console API key 的 Anthropic 认证，且不支持 Amazon Bedrock、Google Cloud Agent Platform、Microsoft Foundry」；第三方中转的 key 算不算，文档没写，只能当未验证而不是承诺。能确定的是上面那条 flag 条件：`ANTHROPIC_BASE_URL=https://api.poixe.com`（不带 `/v1`）配 `ANTHROPIC_API_KEY`、不要设那几个 `DISABLE_*` 变量、重启一次。Poixe 的 Anthropic 兼容流量按厂商官方价 8 折计费，最低 $5 起充，`GET https://api.poixe.com/v1/models` 在 2026-12-28 返回 188 个模型 ID。

## 参考来源

- Claude Code 文档：Push events into a running session with channels — https://code.claude.com/docs/en/channels
- Claude Code 文档：Channels reference — https://code.claude.com/docs/en/channels-reference
- Claude Code 文档：Environment variables（features that need feature-flag fetching）— https://code.claude.com/docs/en/env-vars
- Claude Code 文档：Managed settings — https://code.claude.com/docs/en/managed-settings
- Poixe AI：https://poixe.com/pricing · 文档 https://docs.poixe.com · 模型列表 `GET https://api.poixe.com/v1/models`（188 个，查询于 2026-12-28）
