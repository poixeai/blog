---
title: "Things 3.26 支持 MCP：Claude Code / Codex CLI 直接读写你的待办（公测）"
pubDatetime: 2026-12-25T14:20:00Z
modDatetime: 2026-12-25T14:20:00Z
description: "Things 3.26（2026-12-22 发布）带两个 MCP 服务器公测：Mac 本地服务器能读写全部待办和项目，云端服务器只给 ChatGPT / Claude / Grok 加待办。附两条安装命令、两个服务器能干什么、以及本地/云端怎么选。"
tags: [mcp, things, claude-code, codex-cli]
draft: false
ogImage: "../../../assets/images/blog/things-3-26-mcp-cover.jpg"
---

![Things MCP 公测的官方配图（Cultured Code）](../../../assets/images/blog/things-3-26-mcp-cover.jpg)

*Cultured Code 为 Things MCP 公测发布的官方配图，2026 年 12 月。*

Cultured Code 在 **2026-12-22 推出 Things 3.26**，开始公测 Model Context Protocol 支持。这是主流待办 App 里第一个第一方 MCP 服务器，而且确实有点用：AI 助手可以帮你清 Inbox、建带分组的项目、改期、标完成。它其实有两个服务器，选错了就是「怎么什么都不能干」。

## 两个服务器，分工完全不同

| | 本地 MCP 服务器 | 云端 MCP 服务器 |
|---|---|---|
| 跑在哪 | Mac 上的 Things 3.26 里 | Things Cloud |
| 能做什么 | 新建/修改/排期/完成待办；建带标题的项目；读取并处理任意列表；改 Things 设置 | 只能新建待办和项目（录入） |
| 能读已有数据 | 能 | 不能 |
| 从哪用 | Mac 上的 AI 应用 | ChatGPT、Claude、Grok —— iPhone、iPad、网页都行 |
| 配置 | 每个 AI 应用一条命令 | 在 Things Cloud 账号里配一次 |

本地服务器是主力，云端那个故意做得很窄：只负责你不在 Mac 前的时候往里加东西，问它「我 Inbox 里有什么」是做不到的。

## 配置：Claude Code 或 Codex CLI 一条命令

把 Mac 版 Things 更新到 3.26，然后：

```bash
# Claude Code
claude mcp add --scope user things -- /Applications/Things3.app/Contents/MacOS/thingscli mcp

# Codex CLI
codex mcp add things -- /Applications/Things3.app/Contents/MacOS/thingscli mcp
```

Codex 那条命令同时会让 ChatGPT 桌面版也能用本地服务器。其他 MCP 客户端就用同一个二进制加 `mcp` 参数：`/Applications/Things3.app/Contents/MacOS/thingscli mcp`。

![Things 官方支持页面：Using AI Apps with Things (Beta)](../../../assets/images/blog/things-3-26-mcp-2.png)

*Things 支持页面把两个服务器讲了一遍，还提供一段可以直接贴给 AI 应用、让它自己完成配置的提示词。*

云端服务器要先把所有设备的 Things 都升到 3.26，然后在 [Things Cloud 账号设置](https://culturedcode.com/things/3/account/)里走一遍流程，配一次就会出现在你所有设备上的支持应用里。目前支持页面只列了 ChatGPT、Claude 和 Grok 三家，并且提醒 Grok 那边连接不稳定、要去 grok.com 网页上配置而不是在 App 里配。

## 一个容易忽略的点：MCP 在本地，模型不一定

MCP 的工具调用发生在客户端所在的机器上，所以 Things 服务器跟哪家模型无关。如果你用 Claude Code 或 Codex CLI 接的是 OpenAI / Anthropic 兼容网关而不是官方订阅——比如 Poixe AI 的文档里写的就是 [用 `ANTHROPIC_BASE_URL=https://api.poixe.com` 跑 Claude Code](https://docs.poixe.com/en/use-cases/code/claude-code)——Things 的工具行为完全一样，因为 CLI 在本地执行工具，只把结果发给接话的那个端点。变的是你的待办内容最终被哪家服务看到。

## 实际能干什么

- **一句话清 Inbox。**「把我 Inbox 里的东西过一遍，属于 Q1 规划项目的归进去，剩下的排到下周一。」本地服务器能读所有列表、也能改，这是官方演示的用法。
- **计划一改，批量重排。**项目推迟一个月意味着十几条待办要改期，现在一句话的事。
- **聊天聊出一个项目。**「把刚才讨论的变成一个项目，带分组和待办」，两个服务器都能做。
- **手机上随手记。**云端服务器唯一的职责，对「周五提醒我续护照」这种场景够用。

## 隐私：说清楚代价

所有 AI 连接默认是关的，开启后可以在 Things Cloud 设置里查看和撤销。但一旦开启，AI 服务商就能读到你待办和项目的内容，模型取回的内容会成为对话历史存在服务商的服务器上。本地服务器模式下，服务商看到的是你问到的部分，不是整个数据库——前提是你没让它「全读一遍」。

Cultured Code 还提醒第三方 MCP 服务器有风险：如果你用过不安全的接入方式又遇到崩溃，可能需要从备份恢复。建议就用内置的 `thingscli` 或云端那个。

## 公测阶段的心理预期

- 本地服务器只有 Mac 版 Things 3.26 有，Linux / Windows 就别想了。
- 云端服务器读不了已有数据，所以手机上问「我今天有什么事」不行。
- 云端服务器要所有设备都升到 3.26 才能配。
- 这是公测，而且发布时间正好在同月 Things 拿下 App Store 年度 Mac App 之后。遇到粗糙的地方请报给 Cultured Code，不是报给模型。

## 参考来源

- [Hi There MCP — Things Blog](https://culturedcode.com/things/blog/2026/12/hi-there-mcp/)，Cultured Code，2026-12-22
- [Using AI Apps with Things (Beta) — Things Support](https://culturedcode.com/things/support/articles/8842121/)：安装命令、版本要求、隐私说明
- [Things Cloud 账号设置](https://culturedcode.com/things/3/account/)：撤销 AI 连接
- [App Store Award 2026 — Things Blog](https://culturedcode.com/things/blog/2026/12/app-store-award-2026/)，2026-12-10，年度 Mac App
