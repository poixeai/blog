---
title: "Higgsfield MCP 3.0 进 Claude 聊天：/anime、/3d、/use-roblox、/music 五个命令怎么用，怎么连"
pubDatetime: 2026-12-27T20:30:00Z
modDatetime: 2026-12-27T20:30:00Z
description: "2026 年 12 月 27 日 Higgsfield 发布 MCP 3.0：在 Claude 聊天里用 /anime、/3d、/use-roblox、/music、/sfx 做长番、3D 模型、Roblox 游戏和配乐音效。怎么加连接器（mcp.higgsfield.ai/mcp）、Claude Code 的安装命令、端点 OAuth 实测，以及按额度计费和生成前确认这套流程要知道的坑。"
tags: [higgsfield, mcp, claude, ai视频, claude-code]
draft: false
ogImage: "../../../assets/images/blog/higgsfield-mcp-3-0-claude-chat-cover.png"
---

![Higgsfield MCP 页面 Claude 标签页：在 claude.ai/customize/connectors 里填 mcp.higgsfield.ai/mcp，再点 Add Higgsfield to Claude](../../../assets/images/blog/higgsfield-mcp-3-0-claude-chat-cover.png)

*Higgsfield 的 MCP 页面，Claude 标签页：连接器就是一个填进 claude.ai/customize/connectors 的 URL。截图自 higgsfield.ai/mcp，2026-12-28。*

2026 年 **12 月 27 日**，Higgsfield 在 X 上发布 **MCP 3.0**，文案很短也很具体：「在 Claude 聊天里做电影、游戏和音乐。」列出的五个命令是 `/anime`（剧本变长篇动画）、`/3d`（照片变 3D 模型）、`/use-roblox`（搭 Roblox 游戏）、`/music` 和 `/sfx`（配乐与音效）。现在就能用，走的是 Higgsfield 从 4 月起一直在用的那个自定义连接器。

这是这个连接器 2026 年的第三个大版本——第三方记录里 1.0 是 4 月 28 日、2.0 是 11 月 18 日（当时的口号是「把整个创意工作室搬进 Claude Fable 5.2」）。3.0 的卖点从「生成一段素材」变成了「做出一个完整项目」：动画剧集、能玩的游戏、整套声音设计。

## 五个命令实际在做什么

一手描述是 Higgsfield 的 X 帖子；它的 MCP 页面把这些技能用更长的名字列了出来——`/anime-studio`、`/3d`、`/sfx`、`/short-drama`、`/meta-ads`——而且直接公开了每个技能背后的提示词：

| 命令 | 发布文案 | 技能提示词里的要求 |
|---|---|---|
| `/anime` | 剧本变长篇动画 | 先问清缺失设定，跨镜头保持角色设计一致，建议一个运镜和一个收尾画面，先给出分镜表和**预估额度消耗**，等用户确认再生成 |
| `/3d` | 照片变 3D 模型 | 先问用途（游戏、网页、3D 打印还是渲染）以及是否需要骨骼和动画，先展示设置和额度消耗 |
| `/use-roblox` | 搭 Roblox 游戏 | 在聊天里为 Roblox Studio 生成素材和游戏（详见 Roblox 专题页） |
| `/music` | 加配乐 | 给片段配音乐底 |
| `/sfx` | 加音效 | 把每个画面事件（撞击、移动、剪辑点、屏幕文字）对上精确帧的音效，保留原声并做混音母带 |

共同点是那道确认：每个技能都被要求先估算额度消耗、等批准再动手生成。一句聊天就能触发几分钟的视频渲染，这个闸门很有必要。

## 怎么连上

- **Claude（网页 / Mac / iOS）**：打开 `claude.ai/customize/connectors`，添加自定义连接器，取名 Higgsfield，粘贴 `https://mcp.higgsfield.ai/mcp`，然后 Connect 并用 Higgsfield 账号登录。页面也有预填好的一键「Add Higgsfield to Claude」链接。
- **Claude Code**：把设置提示词发给 Claude Code，它会依次执行 `npm i -g @higgsfield/cli`、`higgsfield auth login`、`npx skills add higgsfield-ai/skills`。CLI 装好、skills 到位后，在终端里就能要图要视频。
- **Claude Duet**：个人菜单 → Settings → Plugins → Add custom connector，URL 同上。
- **ChatGPT**：打开 `chatgpt.com/plugins`，搜索 Higgsfield，点 Add 登录，然后在聊天里 `@Higgsfield`。

![Higgsfield MCP 官方封面图：Higgsfield MCP in ChatGPT & Claude，Available now at higgsfield.ai](../../../assets/images/blog/higgsfield-mcp-3-0-claude-chat-2.png)

*Higgsfield 为 MCP 连接器做的官方封面图。来源：higgsfield.ai/mcp。*

## 不留账号也能看到的端点形态

这个连接器不是粘 API Key 的那种。2026-12-28 直接对 `https://mcp.higgsfield.ai/mcp` 发一条 JSON-RPC `initialize`，返回的是 **401 Unauthorized**，并带：

```
www-authenticate: Bearer resource_metadata="https://mcp.higgsfield.ai/.well-known/oauth-protected-resource/mcp",
  scope="openid email offline_access"
```

元数据里写着授权服务器是 `https://higgsfield.ai/_clerk`，支持 authorization-code PKCE，潜在客户端列了 `anthropic`、`claude`、`claude-ai`、`claude-code`、`openclaw`、`hermes`。翻译一下：一个藏在 Clerk 后面的标准 OAuth MCP 服务器，生成费用记在你登录的 Higgsfield 账号上。

## 花什么钱，哪里可能翻车

- **烧的是 Higgsfield 额度。** 没有免费的 API Key，MCP 也没有单独的价目页；技能会在生成前展示预估额度消耗并等确认。Higgsfield 自己的博客说平台有 40+ 个图像、视频、音频模型，站点目前挂着 70% OFF 的促销。
- **Roblox 不是一键。** Roblox Studio 专题页的 FAQ 写得很清楚：需要 Roblox Studio 和 Higgsfield 账号；要让技能读写你的场景，还要装本地 bridge，并挂一个已登录的 agent——OpenAI Codex 或 Claude Code。
- **产品还在滚动迭代。** 3.0 的发布就是一条 X 帖子，不是更新日志，Higgsfield 也没说 2.0 到 3.0 底层改了什么。帖子下面至少有一条回复在吐槽生成反复失败（"mine got failed 6 times"），赶 deadline 之前要留意。
- **版本日期来自第三方。** 上面 1.0、2.0 的日期出自一份 newsletter 和一本 handbook，不是 Higgsfield 官方；命令和连接器 URL 则是在 Higgsfield 自己页面上核实过的部分。

## 谁该用

已经在付 Higgsfield 订阅的人，MCP 3.0 相当于把 Claude 变成了它的前台：不用切标签页，也不用下载素材再上传。真正有意思的是动画和 Roblox 那两个命令——它们要串联多次生成、还要让 agent 跨镜头保持角色一致，这正好是聊天模型擅长调度的活。只要一张图的话，还是用网页版，连接器加的是流程，不是新模型。

## 参考来源

- [Higgsfield AI 的 X 帖，2026-12-27](https://x.com/higgsfield_ai/status/2137247790925578361) — MCP 3.0 发布
- [Higgsfield MCP 页面](https://higgsfield.ai/mcp) 与 [Higgsfield for Roblox Studio](https://higgsfield.ai/roblox-studio-intro) — 接入步骤、技能提示词、FAQ（2026-12-28 读取）
- [`https://mcp.higgsfield.ai/.well-known/oauth-protected-resource/mcp`](https://mcp.higgsfield.ai/.well-known/oauth-protected-resource/mcp) — OAuth 元数据与 `initialize` 的 401 响应
- [How to Generate AI Videos in Claude With the Higgsfield MCP Connector](https://higgsfield.ai/blog/Generate-AI-Videos-From-Claude-with-Higgsfield-MCP)
- [The Reel Stack — Higgsfield MCP 2.0 lands in Claude](https://thereelstack.com/lab/higgsfield-mcp-2-0-claude-hyperframes-avatar-6-studio-0-9-69) 与 [handbook.reopt.ai — What Is Higgsfield MCP](https://handbook.reopt.ai/en/books/higgsfield-mcp-master/overview) — 版本日期
- [Superobserver 日报，2026-12-27](https://superobserver.ai/digest/digest-2026-12-27/)
