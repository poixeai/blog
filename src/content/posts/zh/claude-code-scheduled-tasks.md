---
title: "Claude Code 定时任务怎么设：Desktop 本地 cron、云端 routines 与 /loop 的区别"
pubDatetime: 2026-12-28T20:10:00Z
modDatetime: 2026-12-28T20:10:00Z
description: "Claude Code Desktop 1.1.5368+ 就能在自己机器上跑定时任务：6 种调度选项、cron 写法、错过运行的补跑规则、权限卡住怎么办，以及什么时候该用云端 routines 或 /loop。"
tags: [claude-code, scheduled-tasks, cron, desktop, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-scheduled-tasks-cover.png"
---

![Claude Code 文档页面「Schedule recurring tasks in Claude Code Desktop」，介绍本地任务与云端任务](../../../assets/images/blog/claude-code-scheduled-tasks-cover.png)

*Claude Code 官方文档：Schedule recurring tasks in Claude Code Desktop，截图于 2026-12-29。*

定时任务就是让 Claude Code 在指定时间自动开一个新会话：早上 9 点的代码审查、周一的依赖检查、每天下午整理合并了什么。官方给了三种做法，选错也是吐槽最多的地方：**Desktop 任务**只在 App 开着、电脑醒着时才会跑；**云端任务**（以前叫 routines）电脑关机也能跑；**`/loop`** 只活在你已经开着的会话里。

## 云端、Desktop、/loop 怎么选

![官方对比表：Cloud / Desktop / /loop 九行差异，含是否需要开机、是否需要开着会话、本地文件访问与最小间隔](../../../assets/images/blog/claude-code-scheduled-tasks-2.png)

*官方文档里的对比表，截图于 2026-12-29。*

| | 云端 | Desktop | `/loop` |
|---|---|---|---|
| 需要电脑开着 | 否 | 是 | 是 |
| 需要会话开着 | 否 | 否 | 是 |
| 能否读本地文件 | 否（全新 clone） | 能 | 能 |
| 权限提示 | 默认 auto mode | 每个任务可配 | 跟随当前会话 |
| 最小间隔 | 1 小时 | Claude 自己设可 1 分钟，表单里 1 小时 | 1 分钟 |

官方结论很直接：必须稳定跑、不依赖电脑的用云端；要读本地文件和工具的用 Desktop；会话里临时轮询用 `/loop`。

## 建一个本地定时任务

本地定时任务需要 **Claude Desktop 1.1.5368 及以上**。在 **Code** 标签页点侧边栏的 **Scheduled**（旧版叫 **Routines** → **New routine**），然后：

1. 点 **New task**；弹出 **Local / Cloud** 菜单就选 **Local**。
2. **Name** 填名字。Desktop 会转成小写连字符并作为磁盘文件夹名，所以不能重名。
3. **Instructions** 写每次要做什么。
4. 展开 **Advanced settings → General**，打开 **Only on this computer**。开关是灰的，说明还带着仓库或 GitHub 事件 / API 触发器——那就是云端任务了。
5. 选 **Local folder**（没选文件夹前 Create 点不了）。
6. 选 **schedule 预设**，再在输入框工具栏里选**权限模式**和**模型**。

也可以直接在本地会话里说：「每天早上 9 点做一次代码审查」会建一个循环任务；「明天下午 3 点提醒我检查部署」会建一个跑完自动停用的一次性任务。

## 六种调度选项与 cron 写法

打开 **Only on this computer** 后，Trigger 卡片只给 Hourly、Daily、Weekdays、Weekly。进任务的 **Edit** 表单（或整页表单）才多出 **Manual**（只有点 **Run now** 才跑，适合存一个常用提示词）和 **Custom**：

- cron 按**本地时间**计算，例如 `0 9 * * *`。
- 星期和月份要写**数字**，不认英文名；周日是 `0`，不是 `7`。
- 表单会拒掉**比每小时一次更频繁**的表达式。

Claude 自己不受这个限制：在会话里让它「每 30 分钟跑一次测试」，或者指定某个未来时刻跑一次，都可以。

## 到点之后到底发生什么

App 开着时，Desktop **每分钟检查一次**调度，到点就开一个**全新会话**，跟你手动开的会话互不影响。每个任务触发后会有一段固定的几分钟延迟，用来错开 API 流量（同一个任务每次偏移一致）。

App 没开、电脑睡了，就是跳过。**设置 → Desktop app → Keep computer awake** 可以防空闲休眠，但合上笔记本盖子照样睡。任务用的模型在你的套餐里需要 usage credits 时，Desktop 可能整轮跳过，连 **Run now** 也不执行，除非改模型或确认用 credits。

## 错过的运行只补一次

启动或唤醒时，Desktop 只回看**最近七天**：有错过就为**最近那一次**补跑**一个**会话，更早的丢弃。日更任务连漏六天，醒来也只跑一次。对时间敏感的提示词要自己写护栏：

> 「只审查今天的 commit；如果现在已过下午 5 点，就跳过审查，改为发一份漏掉内容的摘要。」

## 权限、卡住、历史记录

每个任务有自己的权限模式，`~/.claude/settings.json` 里的 `allow` 规则照旧生效。跑到一半卡在权限提示上，就去任务详情页的 **History** 点那次运行，在会话里回答。最省事的做法：建完先点一次 **Run now**，把提示逐个选「always allow」，之后大部分提示就跳过了；审批可在详情页 **Always allowed** 面板撤销。两个坑：

- 标了 `requiresUserInteraction` 的 MCP 工具每次调用都要确认，也没有 always-allow，用到它的任务每轮都会卡。
- 对文件编辑点「always allow」只会把**那一次**会话切到 **Accept edits**；想以后都自动编辑，直接把任务的权限模式设成 **Accept edits**。

History 里跳过的运行也会列出来并注明原因：电脑在睡、上一次还没跑完、或者别的定时任务正在跑。

## 任务在磁盘上的位置

删除任务会归档它创建的会话，但**文件夹留着**：`~/.claude/scheduled-tasks/<任务名>/SKILL.md`（设了 `CLAUDE_CONFIG_DIR` 则在 `scheduled-tasks/<任务名>/` 下）。文件是 YAML frontmatter 的 `name`、`description` 加正文提示词，改完下一轮生效。但**调度时间、文件夹、启用状态不在这个文件里**，要用 Edit 表单或直接跟 Claude 说。想让任务用 `update_scheduled_task` MCP 工具自己改日程，每次调用都得你批准。

## 选哪个模型，一天要花多少钱

组织在 managed settings 里指定了模型时，模型菜单会显示 **Default · Sonnet 4.6**（Desktop 读不到名字就显示 **Default · Set by admin**），保持 Default 就用组织的模型；App 打开时触发的补跑可能改用账号的运行时默认模型。

定时运行和普通会话一样按 token 计费。在 Poixe AI 上按 8.0 折后的价格：

| 模型 | 输入 / 百万 | 缓存命中输入 / 百万 | 输出 / 百万 |
|---|---|---|---|
| `claude-haiku-5-5` | $0.08 | $0.008 | $0.40 |
| `claude-sonnet-5-6` | $1.60 | $0.08 | $8.00 |
| `claude-opus-5-6` | $3.20 | $0.16 | $16.00 |

一天读 6 万输入、写 3 千输出的审查任务，用 `claude-sonnet-5-6` 约 **$0.12/天**（30 天 $3.60），用 `claude-haiku-5-5` 约 **$0.006/天**；前缀走缓存的话 Sonnet 能降到约 $0.03/天。价格读自 `backend.poixe.com/api/tool/price_v2`，2026-12-29 查询。

## 如果用中转跑 Claude Code

定时任务用的是 Desktop App 现有的凭据，接网关就两个变量：`ANTHROPIC_BASE_URL=https://api.poixe.com`（Anthropic 协议**不带 `/v1`**）加你的令牌。云端任务默认用 auto mode 权限，本地任务在中转下开 auto mode 前，建议先看[为什么会出现分类器提示与 2027 年 2 月 16 日的截止日期](https://poixeai.github.io/blog/posts/zh/claude-code-auto-mode-gateway/)和[怎么给分类器补上可信基础设施](https://poixeai.github.io/blog/posts/zh/claude-code-auto-mode-config/)。

## 参考来源

- Claude Code 文档：Schedule recurring tasks in Claude Code Desktop — https://code.claude.com/docs/en/desktop-scheduled-tasks
- Claude Code 文档：Automate work with scheduled tasks（云端）— https://code.claude.com/docs/en/routines · Run prompts on a schedule（`/loop`）— https://code.claude.com/docs/en/scheduled-tasks
- Claude Code 文档：Use Claude Code Desktop — https://code.claude.com/docs/en/desktop · Managed settings — https://code.claude.com/docs/en/managed-settings
- Poixe AI：价格 — https://poixe.com/pricing · `backend.poixe.com/api/tool/price_v2`（2026-12-29 查询）· Claude Code 接入 — https://docs.poixe.com/cn/use-cases/code/claude-code
