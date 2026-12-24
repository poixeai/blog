---
title: "Claude Code 手机版怎么用：Claude App 的 Code 标签、Remote Control，以及 Devin 新出的 iOS 版（2026 年 12 月）"
pubDatetime: 2026-12-24T07:20:00Z
modDatetime: 2026-12-24T07:20:00Z
description: "Claude Code 手机可以用吗？官方没有独立的 Claude Code 手机 App，Claude Code 装在 Claude App 的 Code 标签里：要么开云端会话，要么用 Remote Control 连回自己电脑上的会话。两者都要 claude.ai 账号，而且只要 ANTHROPIC_BASE_URL 不是 api.anthropic.com，Claude Code 就会直接关掉 Remote Control，中转折腾的 API Key 都用不了。12 月 22 日 Cognition 又加了一个选项：Devin 的 iPhone/iPad App，免费下载，iOS 26 起，App 内订阅 Pro $25.99、Max $259.99 每月。"
tags: [claude-code, claude-app, iphone, remote-control, devin]
draft: false
ogImage: "../../../assets/images/blog/claude-code-on-iphone-cover.png"
---

![Devin Mobile 官方宣传图：Devin 上架 App Store，手机里是 Oncall bot 的对话和一个 PR 卡片](../../../assets/images/blog/claude-code-on-iphone-cover.png)

*Cognition 官方 Devin Mobile 宣传图（devin.ai/mobile），2026 年 12 月 24 日截取：这个 App 在 12 月 22 日正式上架 App Store。*

搜「Claude Code 手机版」的人多半会发现：Anthropic 并没有一个叫 Claude Code 的手机 App——这不是名字藏得深，而是真没有。手机上的 Claude Code 指的是 **Claude App 里的 Code 标签**（iOS / Android）：要么开一个跑在 Anthropic 云端的会话，要么用 **Remote Control** 把手机接到自己电脑上那个正在跑的会话。2026 年 12 月 22 日又多了一个竞品选项：Cognition 的 **Devin** 上架了 iPhone / iPad 版，免费下载。下面说清每种方式实际跑在哪儿，以及有一个设置直接决定你能不能这么用。

## 手机上跑 Agent 的三种方式

| 方式 | 代码跑在哪 | 需要什么 | 价格 |
|---|---|---|---|
| Claude App → **Code** 标签 | Anthropic 托管的云机器 | claude.ai 账号、连好 GitHub | 含在 Pro / Max / Ultra / Team 里；Enterprise 需带 Claude Code 席位 |
| Claude App → **Remote Control** | 你自己的电脑（本地文件、MCP 服务器） | claude.ai 登录、电脑别休眠且 Claude Code 或 Desktop 在跑 | 同上，含在订阅里 |
| **Devin iOS**（2026-12-22 上架） | Devin 的云端电脑 | Devin 账号、iOS 26 或 iPadOS 26 | App 免费；App 内 Pro $25.99/月、Max $259.99/月（网页 $20 / $200） |

Google 的 [Antigravity 手机 App](/blog/posts/zh/antigravity-mobile-app/)（12 月 21 日）跟第一行是近亲：Android 14 和 iOS 26 上跑远程 Agent 和 Remote Control 配对。

![Claude Code on mobile 文档页：Code 标签、/mobile 二维码提示，以及云端会话和 Remote Control 不能用 API Key 的说明](../../../assets/images/blog/claude-code-on-iphone-2.png)

*Anthropic「Claude Code on mobile」文档页，2026 年 12 月 24 日截图：第 2 步就是坑——云端会话和 Remote Control 用 API Key 或第三方 provider 都连不上。*

## Anthropic 官方这套东西到底怎么用

[Claude Code 手机端文档](https://code.claude.com/docs/en/mobile)不长：

- 在会话里敲 `/mobile`（或 `/ios`、`/android`），终端会打出一个指向 `claude.ai/mobile` 的二维码，扫开就是对应商店。或者直接装 Claude App，点 **Code**。
- **云端会话**会把 GitHub 仓库拉到 Anthropic 的基础设施上跑，关掉笔记本它也继续干。**Remote Control** 则把执行留在自己机器上：电脑上跑 `claude remote-control`，再在 App 的 **Devices** 里挑那个会话。文件、MCP 服务器、路径都在本地，App 里加的图片和附件也会送到本地会话。
- 长任务跑完或 Claude 需要你拍板时会有推送通知；也可以直接在提示里要一句——文档里的例子是 `notify me when the tests finish`。
- 还能用链接预填：`https://claude.ai/code/new?repo=acme/web-gateway&mode=plan&q=Find%20why%20the%20deploy%20failed`。`model` 参数需要 iOS App 1.261109+ 或 Android 1.261118+。
- 限制：`/resume` 这类纯本地命令在 App 里用不了，也不能在 App 里选 Bypass permissions。云端会话可选 Accept edits、Plan、Auto；Remote Control 可选 Manual、Accept edits、Plan、Auto。

比功能更关键的是门槛。Anthropic 的功能表里，云端会话在 Pro、Max、Ultra、Team 和 Enterprise（带 Claude Code 席位）都打了勾；Remote Control 在前四档可用，Team / Enterprise 需 Owner 先打开开关。

## 中转用户必须知道的坑

Anthropic 文档里有两句话，基本把 API Key 方案排除了，下载前先看一眼：

1. 「云端会话和 Remote Control 需要 claude.ai 账号，所以用 Anthropic Console 的 API Key 连不上，从 Amazon Bedrock 这类第三方 provider 也连不上。」
2. 「只要 `ANTHROPIC_BASE_URL` 指向的不是 `api.anthropic.com`，Claude Code 就会关掉 Remote Control 这类功能，网关那边转发得再完整也没用。」

也就是说，如果你的 Claude Code 走的是中转 Key——比如 Poixe 的 Anthropic 端点 `https://api.poixe.com` 加 `ANTHROPIC_AUTH_TOKEN`，官方价 8 折、$5 起充——Code 标签是看不到那个会话的。这是账号功能，跟你用哪个模型、多少钱无关。这种配置下手机还能用的只有：SSH 登到跑 Claude Code 的那台机器；或者 **Channels**（研究预览）——把 Telegram、Discord、iMessage 的消息推进正在运行的会话。不过 Channels 要求 Anthropic 自家认证（claude.ai 登录或 Console API Key），中转 Key 两样都不是。

## Devin 的 iPhone App 多了什么

Cognition 在 **2026 年 12 月 22 日**正式放出 Devin 的 iPhone / iPad 版，此前从 9 月 28 日起是排队内测（TechCrunch）。Apple 的列表显示版本 1.0.1、更新于 12 月 22 日，免费下载、最低 iOS 26.0，截稿时 5.0 分（14 个评分）。

它本质是 Devin 云端电脑的遥控器，不是本地运行时：

- 打字或说话就能开一个会话，App 关掉后 Devin 照样在云上构建、测试。
- 会话需要你决定时推送通知；**Needs** 区把 Devin Bots 等你拍板的事项（附 PR）集中起来，Devin 还能自己 review 并合并 PR。
- **Devin Voice**：实时语音会话，官方文档里的用法是走路、通勤时聊需求、交代工作。
- Android 版正在 Google Play 开放测试，而且按 Cognition 的说法，是 Devin 自己的一个 bot 写的。

价格里有「手机税」：App 内购是 **Pro $25.99/月、Max $259.99/月**，官网 [devin.ai/pricing](https://devin.ai/pricing) 上是 $20 和 $200，TechCrunch 把差价归因于 App Store 抽成。另外 Devin 的套餐对比里 **Devin Bots 只在 Max 和 Teams 有**（Teams 是 $80/月、最多 100 人），所以更便宜的 Pro 虽然能用手机 App，但拿不到那支常驻 bot 团队。背景数字：Cognition 估值 780 亿美元，年化收入跑过 14 亿美元（TechCrunch）。

## 怎么选

- **有 Claude 订阅：** 装 Claude App，点 Code，不用再花钱。
- **需要本地文件或 MCP：** 用 Remote Control，电脑保持开机。
- **想要云端 PR bot + 路上语音：** Devin Max，先跟 Claude 订阅比下价。
- **Claude Code 走中转 API Key：** Code 标签用不了，退而求其次用 SSH 或 Channels。

## 参考来源

- Claude Code Docs，[Claude Code on mobile](https://code.claude.com/docs/en/mobile)、[Remote Control](https://code.claude.com/docs/en/remote-control)、[Feature availability](https://code.claude.com/docs/en/feature-availability)、[Channels](https://code.claude.com/docs/en/channels)（2026-12-24 读取）
- Apple App Store，[Devin 页面](https://apps.apple.com/us/app/devin/id6803634474)与 iTunes Lookup API（id 6803634474：版本 1.0.1，2026-12-22 发布，最低 iOS 26.0，2026-12-24 查询）
- TechCrunch，[Cognition brings its AI coding agent Devin to iPhone and iPad](https://techcrunch.com/2026/12/22/cognition-brings-its-ai-coding-agent-devin-to-iphone-and-ipad/)（2026-12-22）
- Cognition，[Devin Mobile](https://devin.ai/mobile)、[Plans and pricing](https://devin.ai/pricing)（2026-12-24 读取）
- Poixe AI，[Pricing](https://poixe.com/pricing) 与 `GET https://api.poixe.com/v1/models`（2026-12-24 核对）
- 本站相关：[Google Antigravity 手机 App](/blog/posts/zh/antigravity-mobile-app/)、[不订阅也能用 Claude Code](/blog/posts/zh/claude-code-without-subscription/)
