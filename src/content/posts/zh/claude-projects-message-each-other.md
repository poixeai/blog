---
title: "Claude Projects 之间可以互发消息了：Beta 怎么用、谁能用、怎么关掉（2026 年 12 月）"
pubDatetime: 2026-12-24T08:35:00Z
modDatetime: 2026-12-24T08:35:00Z
description: "Anthropic 12 月 22 日更新日志上线了跨项目消息：一个 Claude Project 可以直接问另一个项目，把答案带回当前对话。Beta 版，Pro / Max / Ultra 可用，首次发送要授权（Allow once / Always allow），设置里一个开关就能关掉。这条功能不是什么、以及用之前要知道的坑。"
tags: [claude-code, claude-app, claude-projects, beta]
draft: false
ogImage: "../../../assets/images/blog/claude-projects-message-each-other-cover.jpg"
---

![Claude 应用截图：Website launch 项目向 Newsletter 项目提问](../../../assets/images/blog/claude-projects-message-each-other-cover.jpg)

*Anthropic 12 月 23 日公告里的演示画面：在 **Website launch** 项目里，用户让 Claude 去问 **Newsletter** 项目。*

你在 Claude 里建了不止一个 Project 的话，现在可以让一个项目给你的其他项目发消息。Anthropic 在 **2026 年 12 月 22 日**把这条更新挂上了 changelog，先以 Beta 形式开放给 **Pro、Max、Ultra** 套餐，Claude Devs 账号第二天发了演示。用处不复杂：每个项目各管各的上下文，想要别处的结论，不用复制粘贴，直接让 Claude 去问。

下面按官方文档和更新日志说清楚：怎么用、谁能用、哪里容易踩坑。

## 一眼看完

| 项目 | 更新日志的说法 |
|---|---|
| 功能 | 一个项目向另一个项目发消息，并把回复带回来 |
| 状态 | Beta，「测试期间可能变化」 |
| 套餐 | Pro、Max、Ultra（账号类型：Individual） |
| 在哪用 | Claude 应用里：[claude.ai/code](https://claude.ai/code)、桌面端 Code 标签页、手机 App |
| 首次发送 | Claude 会把要发的消息给你看，选 **Allow once**、**Always allow** 或 **Deny** |
| 关掉 | Project settings → General → 关闭「Let this project and other projects message each other」 |

![Anthropic 更新日志页面截图：Projects can now message each other，日期 2026 年 12 月 22 日](../../../assets/images/blog/claude-projects-message-each-other-2.png)

*12 月 24 日截的更新日志原文。*

## 怎么用

没有新按钮。就在当前的项目对话里说清楚要发什么、发给哪个项目。官方文档给的三个例子：

- 「Tell my Payments API project that the v2 endpoint is live」
- 「Ask my Docs site project which pages still mention the old endpoint」
- 「Send this stack trace to my Mobile app project and ask for a fix」

另一个项目里的 Claude 回复后，答复会出现在你发消息的这个对话里，不用切过去翻。注意项目对话本身是协调者（Project coordinator）：哪些活要开线程、开几条由它决定，它看到的是各条线程汇报回来的结果，不是每一步操作。

## 授权是按「两个项目」来的

某个项目第一次给另一个项目发消息时，Claude 会先把要发出的内容给你看，选项有三个：**Allow once**（只发这一次）、**Always allow**（从此这两个项目可以互发）、**Deny**（不发）。选 Always allow 之后，同一对项目之间就不用逐条审批了。

## 怎么关掉

在 [claude.ai/code](https://claude.ai/code) 或桌面端打开 **Project settings → General**，关闭 **Let this project and other projects message each other**。文档里特意写了一句副作用：这也会清掉该项目之前设置的 **Always allow**。也就是说以后重新打开这个开关，首次发送还得再确认一次。

## 这条功能不是什么

有三处容易搞混。

**不是 claude.ai 里那个老版 Projects。** 官方文档把 claude.ai 聊天和 Cowork 里的老版叫 classic projects——它只把对话和参考文件打包，没有线程。这次能互发消息的 Projects 是带「项目对话 + 并行线程」的新版，目前是公开测试。

**Team / Enterprise 暂时没有。** Projects 本身在 Pro、Max、Ultra、Team、Enterprise 都能用，但项目之间互发消息只写了 Pro、Max、Ultra，更新日志的账号类型标的是 **Individual**。

**不是 API 功能。** 项目里的线程是云端会话（cloud session），需要 claude.ai 账号；要改代码还得连上 GitHub 账号。本地 Claude Code 用中转 key，或者把 `ANTHROPIC_BASE_URL` 指到第三方，都不会解锁这套东西。

## 用之前要知道的坑

- **还在逐步放开。** Pro、Max、Ultra 上 Projects 是分批开放的。侧边栏（或 **More** 菜单）里没有 Projects 入口的，官方指路是去 `claude.com/form/projects` 排队。
- **吃套餐额度，而且项目比单会话消耗快。** 官方成本页原话：用 Project 会比单会话更早撞上用量上限，Pro 套餐尤其明显。项目对话、跑着的线程、盯着 PR 的线程都在花额度。
- **云端线程不继承你本机的配置。** 它们会读仓库里的 `CLAUDE.md` 以及项目的 instructions 和 memory，但不读仓库的 `.mcp.json`、`.claude/settings.json` 里的 hooks、权限规则和 `env`。
- **一切都是 Beta。** 更新日志写明测试期行为可能变化，文档页也把 Projects 标为 public beta。

## 想直接在终端里跑 Claude 模型的另一条路

跨项目消息长在 Claude 应用里，花的是 claude.ai 订阅额度。另一个办法是用 API key 走 Anthropic 兼容接口跑 Claude Code——按 token 计费，不占订阅窗口。在 [Poixe AI](https://poixe.com/pricing) 上，Anthropic 协议的 Base URL 就是裸域名，不带 `/v1`：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=$POIXE_API_KEY
claude --model claude-sonnet-5-6
```

2026 年 12 月 24 日查 `GET https://api.poixe.com/v1/models` 共 188 个模型 ID，`claude-opus-5-6`、`claude-sonnet-5-6` 都在里面；文档还标了主域名走 Cloudflare、长任务有 120 秒超时，备用节点看 Base URL 那一页。两条路的取舍很清楚：Projects 这类工作区功能随订阅来，API key 给你模型本身，但不带外围那套。

## 一句话结论

同时挂着好几个 Claude 项目的人，直接在对话里点名让它去问，首次点 **Always allow** 就行；不想让两边来往，去 Project settings 里那个开关关掉。现阶段是 Beta、只对个人套餐开，而且比单会话更费额度。

## 参考来源

- Anthropic 更新日志 — Projects can now message each other（2026 年 12 月 22 日）：https://claude.com/changelog/projects-can-message-each-other
- Claude Code 文档 — Let Claude coordinate ongoing work with Projects（Message another project 一节）：https://code.claude.com/docs/en/claude-projects#message-another-project
- Claude Code 文档 — Usage and cost：https://code.claude.com/docs/en/claude-projects#usage-and-cost
- Claude 帮助中心 — What are projects：https://support.claude.com/en/articles/9517075-what-are-projects
- Claude Devs 公告帖（2026 年 12 月 23 日）：https://x.com/ClaudeDevs/status/2135828462955081861
- Poixe 文档 — 文本接口协议兼容性：https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe 文档 — 接口地址（Base URL）：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI 价格页：https://poixe.com/pricing
- 模型列表：https://api.poixe.com/v1/models（查于 2026-12-24）
