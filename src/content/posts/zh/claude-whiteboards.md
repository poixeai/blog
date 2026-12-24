---
title: "Claude Whiteboards 白板上线全套餐（含免费版）：怎么用、3,000 个元素上限和企业版 1 月 6 日开关（2026 年 12 月）"
pubDatetime: 2026-12-24T10:15:00Z
modDatetime: 2026-12-24T10:15:00Z
description: "Claude Whiteboards 12 月 17 日转正式版，正在推送给 Free、Pro、Max、Ultra、Team、Enterprise。白板能做什么、3,000 个元素和 3.5MB 的上限、免费版不能分享、企业版 1 月 6 日默认开启怎么关。"
tags: [claude, whiteboards, ai-apps, product-news]
draft: false
ogImage: "../../../assets/images/blog/claude-whiteboards-cover.png"
---

![Claude 更新日志：Claude Whiteboards is now generally available，2026 年 12 月 17 日](../../../assets/images/blog/claude-whiteboards-cover.png)

*Anthropic 更新日志，2026 年 12 月 17 日：Whiteboards 结束测试，推送到所有套餐，免费版也在内。来源：claude.com/changelog，2026-12-24 抓取。*

Claude Whiteboards（白板）——你和团队边聊边让 Claude 把想法画在同一块画布上的功能——已在 **2026 年 12 月 17 日**转正式版，正在推送给 **Free、Pro、Max、Ultra、Team、Enterprise**，覆盖网页、Claude Desktop 和 Claude Mobile。一句话讲完就是上面这样。真正有用的是：白板能干什么、免费版缺什么、管理员 1 月前要确认哪几项。

## 白板到底是什么

白板是一种 artifact：你、你的团队和 Claude 共同编辑一块画布。Claude 按你的描述用形状、箭头和分区画出来，板上任何人都能重新摆放。它适用的时机是「答案还不存在」的时候——规划一次发布、摆出几个带取舍的选项、做一次复盘。等结构定下来，让 Claude 把白板转成文档或演示（doc / deck）。

每块白板都保存在 **Artifacts** 标签页里。

## 怎么开始

官方给了三条路，其中两条比找按钮快：

- **在任意对话里直接说**：「Start a whiteboard to plan our product launch」「Put the options for this decision on a whiteboard, with the trade-offs of each」「Map this process on a whiteboard from start to finish」。
- **从 Artifacts 标签页进入**：打开 Artifacts，选标着 Whiteboard 的磁贴，描述或口述你要梳理的内容。
- **语音听写**：对着白板旁边的聊天框念一段乱七八糟的计划，Claude 会把相关的想法分组、把步骤排好、把有依赖的连起来。

白板建好之后，好用的都是对话式操作：让 Claude 按主题重新分组或改成时间线，问「两步之间缺了什么」，右键空白处选 **Comment on an area…** 画个框圈出局部再提问。Claude 会读整块白板，也能用那个对话里挂着的连接应用、联网搜索和文件。

![Claude 帮助中心白板页：可用性说明、免费版限制与白板工作原理](../../../assets/images/blog/claude-whiteboards-2.png)

*帮助中心这段可用性说明是最该先看的：能不能给某个班级或组织用，答案都在这里。来源：support.claude.com，2026-12-24 抓取。*

## 一起改，以及把白板带出去

板上所有人都实时编辑，还能跟着队友在画布上跑。分享是显式动作：打开白板点 **Share**，按邮箱邀请——组织外的人被邀请也能加入，Team 和 Enterprise 套餐需要先打开 Organization settings > Artifacts 里的 **Email invitations outside your organization**。

真正省时间的是出口：让 Claude 把白板转成 doc 或 deck，用 **Send to** 发到 Lucid、Miro 或 Zoho Vani，或者点 Share → Export → PNG。白板里可以加图片和视频，但不能从文件导入一块现成的白板。白板也和其他 Claude 工作一样，计入套餐的用量额度。

## 值得先知道的限制

| 限制 | 说明 |
|---|---|
| 白板大小 | 最多 **3,000 个元素**（箭头也算），内容约 **3.5MB** |
| 免费版 | 白板私有，不能按链接或邀请分享 |
| 「Ask Claude」 | 网页和 Desktop 的工具栏上有；Claude Mobile 没有，要用聊天框提问 |
| 外部受邀者 | 大多数从组织外邀请进来的人没有「Ask Claude」 |
| 数据合规 | HIPAA-ready 配置不可用；Claude for Teachers 目前没有 |

工程师团队还要多看一眼：如果组织给 Claude Code 配了零数据留存（ZDR），Whiteboards 只在 chat 和 Cowork 里可用，不受 ZDR 覆盖，在 Claude Code 里完全不可用。

## 管理员在 2027 年 1 月 6 日前要确认的

- **Team**：默认开启。不想用就在 **Organization settings > Artifacts** 里关掉。
- **Enterprise**：符合条件的组织默认在 **2027 年 1 月 6 日**开启（除非 Owner/Primary Owner 已经存过设置）。从 **12 月 18 日**起，Owner 可以在同一个设置页选 **Keep disabled**。
- **CMEK 与全组织 ZDR**：默认关闭。
- **K-12 条款与混合部署**：不可用。
- **Claude for Teachers**：还没有。

## 用 API 的人注意一条

Whiteboards 是 Claude 应用侧的 artifact，不是 API 产品：官方帮助页只写了 claude.ai、Claude Desktop 和 Claude Mobile，没有任何模型 API Key 能开的东西。如果你的团队只能通过 API 网关（比如 [Poixe AI](https://poixe.com/pricing)，2026-12-24 列表里有 188 个模型 ID、106 个免费，付费按官方价 8.0 折、$5 起充）用 Claude，那白板不会出现在你的工作流里，最后仍然是在对话里让模型输出 Mermaid 或结构图。这也是判断一份 Claude 订阅值不值的一个角度：白板、Artifacts 这类共享画布都在订阅那一侧。

## 参考来源

- Claude 更新日志「Claude Whiteboards is now generally available」（2026-12-17）：https://claude.com/changelog/claude-whiteboards-is-now-generally-available
- Claude 更新日志「Claude Whiteboards is now available in beta」（2026 年 11 月）：https://claude.com/changelog/claude-whiteboards-beta
- Claude 帮助中心「Get started with Claude Whiteboards」：https://support.claude.com/en/articles/18324319-get-started-with-claude-whiteboards
- Anthropic 文章「Claude Whiteboards, Claude Sheets, and Claude Data」：https://claude.com/resources/articles/sheets-whiteboards-data
- Poixe AI 价格与模型列表（8.0 折、188 个模型、106 个免费，2026-12-24）：https://poixe.com/pricing · https://api.poixe.com/v1/models
