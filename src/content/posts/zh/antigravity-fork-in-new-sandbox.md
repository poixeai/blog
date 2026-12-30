---
title: "Google Antigravity 可以一键 Fork 云端会话了：Fork in New Sandbox、MCP Apps 和插件同步（2026-12）"
pubDatetime: 2026-12-30T16:10:00Z
modDatetime: 2026-12-30T16:10:00Z
description: "2026 年 12 月 29 日 Google Antigravity 账号宣布四项更新：Web 端 Remote Agents 可点 Fork in New Sandbox 复制一个正在跑的云端会话，MCP Apps 让远端网页对话里直接显示实时面板和工具界面，Marketplace 插件在桌面端和 Web 端双向同步，桌面端还加了增强版文件查看器。谁能用、文档为什么还没更新、配额怎么算，一次说清。"
tags: [antigravity, google, remote-agents, mcp, coding-agent]
draft: false
ogImage: "../../../assets/images/blog/antigravity-fork-in-new-sandbox-cover.png"
---

![Antigravity 官方更新日志 v2.43.0：增强版文件查看器、自定义主题、Remote Agents 向所有个人套餐开放](../../../assets/images/blog/antigravity-fork-in-new-sandbox-cover.png)

*Antigravity 官方更新日志，截于 2026-12-31。v2.43.0（2026 年 12 月 22 日）已经包含四项更新里的三块：增强版文件查看器、桌面端与 Remote Agents 的插件同步、Remote Agents 向所有个人 Google 账号套餐开放。*

Google 的 Antigravity 官方账号在 **2026 年 12 月 29 日** 宣布了四项更新，指向同一个问题：跑在 Google 云端的 Remote Agent 会话，应该和本地会话一样好分支、好检查、好扩展。四项里有三项只面向个人 Google 账号，增强版文件查看器额外覆盖 Workspace 和 Enterprise。

## 这次更新了什么

| 更新 | 位置 | 作用 |
|---|---|---|
| **Fork in New Sandbox** | Antigravity Web（Remote Agents） | 把一个正在运行的远端会话复制到新的沙箱，未完成的代码和文件原样保留，两个 agent 可以并行试不同方案 |
| **交互式 MCP Apps** | 远端网页对话和侧边栏 | 接入的 MCP 工具直接渲染实时面板、预览和工具界面，不再是一堆 JSON 或纯文本 |
| **插件同步** | Antigravity 桌面端 ↔ Web | 安装并登录一次，安装、启用、停用、卸载双向同步；带 hooks 的插件在桌面端会暂停等待本地审核 |
| **增强版文件查看器** | Antigravity 桌面端 | 在侧边栏预览远端 agent 产出的文件——HTML、图表、表格、Markdown、notebook、图片、SVG、CSV/TSV，带 Preview/Raw 切换 |

## Fork in New Sandbox：复制的是什么

在 Web 端打开一个远端会话，点 **Fork in New Sandbox**，Antigravity 会在新的云沙箱里生成一份全新副本。副本保留了你正在改的代码和文件，所以原会话和 fork 可以同时对同一任务试两种做法，互不覆盖。

这是本地已有功能的云端版本。本地会话 fork 在 **v2.39.0（2026 年 12 月 8 日）** 上线：桌面端可以从任意一个已完成的 agent 轮次、会话标题栏或左侧列表 fork，并选择 **Fork in Current Folder** 或 **Fork in New Git Worktree**（后者会在同一仓库里新建 worktree，并把已暂存、未暂存和未跟踪的改动一并复制过去）。CLI 侧对应的是 `/fork`（别名 `/branch`），`agy acp` 在 v1.5.28 加了按轮次的会话 fork。

## MCP Apps：从打印 JSON 到看面板

[MCP Apps](https://antigravity.google/docs/mcp-apps/) 是 Model Context Protocol 的扩展：一个工具可以在纯文本结果之外，附带一个交互式 HTML 界面（`ui://`）。Antigravity 实现了开放的 `io.modelcontextprotocol/ui` 规范，并增加了自家的 `com.google.antigravity/ui` 入口，支持聊天内嵌卡片、侧边栏、整页和自定义文件查看器四种位置。

MCP App 支持在 **v2.34.0（2026 年 11 月 20 日）** 进入 Antigravity 桌面端；12 月 29 日这次把同一套视图带进了 **Web 端的远端 agent**：接入的工具可以在对话和侧边栏里显示发布看板、部署卡片或图表，而不是一屏 JSON。没有 UI 的客户端（CLI、IDE 扩展）仍然把同一工具当普通文本工具调用，所以官方要求 MCP 服务作者在 `structuredContent` 之外同时返回可读文本。

## 插件同步和一个审核卡点

在 Marketplace 里安装并登录一次插件，桌面端和 Web 端远端 agent 之间就会保持同步，卸载也会同步。有一个保护措施：带 **hooks** 的插件在桌面端激活前会暂停，等你在本地审核。官方更新日志 **v2.43.0（2026 年 12 月 22 日）** 把插件同步、`/theme` 自定义主题插件和增强版文件查看器列在同一条里。

## 谁能用，要花多少钱

- **可用范围：** 四项更新已经对个人 Google 账号在 Web 端和最新版 Antigravity 桌面端开放。增强版文件查看器在桌面端也对 Workspace 和 Enterprise 计划开放。
- **所有个人套餐都能用 Remote Agents：** 自 v2.43.0（2026 年 12 月 22 日）起。含 Free 和 Google AI Plus，这两档是 **每周** 限流，只能用 **Gemini Helium 和 Gemini Hydrogen**。
- **付费档：** Google AI Pro / Ultra 配额 **每 5 小时** 刷新一次（可到更高的每周上限），解锁 Gemini Neon、Carbon、Helium、Hydrogen 等前沿模型和付费第三方模型，还能购买 AI credits 顶超额用量。
- **工作账号：** 标准 Google Workspace 订阅不含 Antigravity 用量和更高额度，需要走 Gemini Team、Workspace 预付费或 Gemini Enterprise。

Google 至今没有公布 Free 和 AI Plus 每周配额的具体 token 或提示次数，套餐页只说额度取决于每次提示让 agent 干多少活。

![Antigravity 文档 Fork conversations 页面，提示框写着 fork 只支持本地会话](../../../assets/images/blog/antigravity-fork-in-new-sandbox-2.png)

*Fork 功能的文档页，截于 2026-12-31：提示框里仍写着桌面端 fork 和 CLI 的 `/fork`「只在本地会话可用，远端会话暂不支持」。*

## Fork 之前要留意的三件事

1. **文档没跟上公告。** 截至 2026 年 12 月 31 日，`antigravity.google/docs/fork/` 的提示框还写着 fork 只支持本地、远端会话不支持；而 12 月 29 日的公告已经宣布 Web 端上线 Fork in New Sandbox。以 Web 上的按钮为准，等文档更新。
2. **fork 出来的是第二个 agent，花的是同一份额度。** 两个分支都从你的套餐配额里扣，而且复制的未完成改动意味两边都可能改到同一批文件。fork 适合对比两种方案，不适合拿来把每周额度翻倍。
3. **带 hooks 的插件要人工过一遍。** 同步过来带 hooks 的插件会在桌面端等你审核。先看清 hooks 到底跑什么再批准；插件同步之后，它依然是在你机器上执行的代码。

## 每周额度用完了怎么办

Antigravity 的配额不是按量计费的 API 账单。免费周额度用完时，同样的 Gemini 模型在别处是按 token 卖的：**Gemini Helium** 在 [Poixe AI](https://poixe.com/pricing) 上的模型 ID 是 `gemini-helium`，每百万输入/输出 token **$1.20 / $6.00**（比 Google 官方 $1.50 / $7.50 便宜 20%），一个 Key 能调到 **188 个模型 ID**（2026-12-31 核对），最低充值 **$5**。调用走 OpenAI 兼容的 `https://api.poixe.com/v1/chat/completions`，或者 Gemini 原生 `https://api.poixe.com/v1beta/models/gemini-helium:generateContent` 配 `x-goog-api-key` 请求头。这条路径和 Antigravity 的套餐配额是分开的，适合自己写的脚本和 agent，不能插进云端 agent 里当额度用。

**一句话结论：** Antigravity 的远端会话现在可以像本地一样分支，MCP 工具也能画界面而不是倒 JSON——但远端 fork 只有 Web 端、文档还没写，分支会双倍消耗额度，而且配额规则目前只有付费档能核对到具体数字。

## 参考来源

- Antigravity Changelog（v2.43.1 12-24、v2.43.0 12-22、v2.39.0 12-08、v2.34.0 11-20，2026）：https://antigravity.google/docs/changelog/
- Antigravity Docs, "Fork conversations"：https://antigravity.google/docs/fork/
- Antigravity Docs, "MCP Apps (interactive UI)"：https://antigravity.google/docs/mcp-apps/
- Antigravity Docs, "Plans and AI credits"：https://antigravity.google/docs/plans/
- Antigravity 官方 X 帖（2026-12-29 四项更新）：https://x.com/antigravity/status/2138005673271075090
- TestingCatalog, "Google adds remote forking and plugin sync to Antigravity"（2026-12-29）：https://www.testingcatalog.com/google-adds-remote-forking-and-plugin-sync-to-antigravity
- The Independent AI, "Google Antigravity lets you fork agent sessions"（2026-12-30）：https://theindependentai.com/news/2026-12-30/google-antigravity-lets-fork-agent-sessions
- Poixe AI 价格页与 `/v1/models`（188 个模型 ID，2026-12-31）：https://poixe.com/pricing
