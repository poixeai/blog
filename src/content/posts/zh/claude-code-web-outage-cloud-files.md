---
title: "Claude Code 网页版 12-27 故障：云端会话文件可能丢失或损坏，官方要求检查 10:40–11:30 UTC 的会话并保留旧会话"
pubDatetime: 2026-12-27T17:40:00Z
modDatetime: 2026-12-27T17:40:00Z
description: "Anthropic 状态页 2026-12-27 11:21 UTC 报告「部分 Claude Code on the web 与 Claude Cowork 会话无响应」，13:14 UTC 标记解决。解决公告说部分云端会话里的文件可能缺失或损坏，要求用户检查 10:40–11:30 UTC 之间用过的会话、聊天和项目线程，在新会话里继续，但不要删除或归档旧会话。这里整理时间线、10 分钟自查清单，以及为什么本地 Claude Code 和 API Key 路线不在这批基础设施上。"
tags: [claude-code, outage, data-loss, claude-cowork, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/claude-code-web-outage-cloud-files-cover.png"
---

![Claude Status 事故页：Some Claude Code on the web and Claude Cowork sessions unresponsive](../../../assets/images/blog/claude-code-web-outage-cloud-files-cover.png)

*截图：status.claude.com 事故报告，2026-12-28 01:05 CST 抓取。*

Anthropic 状态页在 **2026-12-27 11:21 UTC** 开了一个事故：「Some Claude Code on the web and Claude Cowork sessions unresponsive」。13:14 UTC 标记解决。两个时间点之间，措辞从「正在调查」变成了「部分云端会话文件可能缺失或损坏」。

那天上午用过浏览器里的 Claude Code、项目线程或 Claude Cowork 的人，在清理会话历史之前先看这篇。

## 官方公布的时间线

| 时间（12-27，UTC） | 阶段 | 页面说了什么 |
|---|---|---|
| 11:21 | Investigating | 部分已有的 Claude Code on the web 与 Claude Cowork 会话变得无响应 |
| 11:37 | Monitoring | 「上游云服务商的问题正在恢复」；部分云端会话的近期文件可能缺失或损坏 |
| 12:13 | Update | 会话恢复正常；「10:54 至 11:30 UTC 之间活跃的一小部分会话」可能文件缺失或损坏，包括之后写入的文件 |
| 13:14 | Resolved | 已解决；请检查 02:40 PT / 10:40 UTC 至 03:30 PT / 11:30 UTC 期间用过的会话、聊天与项目线程 |

「This incident affected: Claude Code and Claude Cowork.」页面给出的原因是**上游云服务商**的问题，没有点名供应商；受影响会话数量也只写了「a small share」（一小部分）。

## 官方要求你做的四件事

解决公告很短，但很具体：

1. **检查文件**：12-27 当天 **02:40 PT / 10:40 UTC 至 03:30 PT / 11:30 UTC** 之间用过的会话、聊天和项目线程。
2. **看之后写入的文件**：12:13 的更新说，损坏不只限于故障窗口内创建的文件。
3. 发现文件缺失或损坏，**在新会话里继续**。
4. **不要删除或归档旧会话。**

最后一条最容易被顺手做错：事故后马上整理会话历史，等于把证据（大概率也是唯一剩下的一份）删掉。先留着。

## 这批会话在哪，哪些不在

状态页写的是「Claude Code on the web」和「Claude Cowork」，不是「Claude Code」。这个区分很重要，文档把边界写得很清楚：「A cloud session is a Claude Code session that runs on cloud infrastructure. By default it runs on infrastructure Anthropic manages.」（云端会话是跑在云基础设施上的 Claude Code 会话，默认跑在 Anthropic 管理的基础设施上。）

![Claude Code 文档「Use Claude Code in the cloud」页面](../../../assets/images/blog/claude-code-web-outage-cloud-files-2.png)

*截图：code.claude.com/docs/en/claude-code-on-the-web，2026-12-28 01:05 CST 抓取。*

云端会话对 Pro、Max、Ultra、Team 套餐开放（Enterprise 需要包含 Claude Code 的席位），入口有五个：

- **浏览器**：claude.ai/code，也就是 Claude Code on the web；
- **手机**：Claude App 里的 Code 标签页；
- **桌面端**：环境选择器里选 **Cloud**；
- **终端**：`claude --cloud`；
- **云端定时任务**。

终端、IDE 或桌面端里选了 **Local** 的会话跑在你自己的机器上，改的文件就在你的工作目录里。用 API Key 跑的 Claude Code 也一样——包括接 Poixe 这类中转，因为这条路上没有 Anthropic 管理的云端会话。文档另外说明：云端会话计入你套餐的用量额度，云端 VM 不单独收费。

12-28 01:11 CST 的实测：`POST https://api.poixe.com/v1/messages`，模型 `claude-sonnet-5-5`，一个单词的提示词，3.6 秒返回 HTTP 200，API 这条路当时是通的。这个模型在 Poixe 折后的价格是每百万 token $1.60 / $8.00（官方价乘 0.8）。

## 10 分钟自查清单

- 打开 claude.ai/code，把 12-27 10:40–11:30 UTC 之间碰过的会话和项目线程列出来。
- 逐个打开它写过的文件，和分支 / PR 的状态对一遍。云端会话会克隆 GitHub 仓库并可以推送分支，已经 push 上去的东西是安全的。
- 看一眼会话的 `git status` 和 diff 视图，文档里有「diff 视图里文件缺失」的排查条目。
- 文件没了或被截断：开一个**新**会话，让它按 diff、PR 或剩余文件把工作重建出来。
- 只存在于云端会话里的东西，先拷出来；旧会话按官方要求留着，别删也别归档。

## 一句话的预防

push 过的提交能扛住会话故障，没提交的云端文件不一定。文档说云端 VM 会克隆你当前目录的 GitHub 远端、当前分支，「所以本地有提交就先 push」。云端长任务，push 得比感觉上更勤一点；实在不能丢的活，用 **Local** 会话加 API Key，文件放在自己硬盘上。

## 参考来源

- [Claude Status — Some Claude Code on the web and Claude Cowork sessions unresponsive](https://status.claude.com/incidents/vvbkfxvwkx5m)（2026-12-27，2026-12-28 读取）
- [Claude Code 文档 — Use Claude Code in the cloud](https://code.claude.com/docs/en/claude-code-on-the-web)（云端会话定义、入口、`--cloud` 行为）
- Poixe AI：2026-12-28 01:11 CST 实测 `POST https://api.poixe.com/v1/messages`、`claude-sonnet-5-5`，3.6 秒 HTTP 200；价格行 `claude/anthropic/claude-sonnet-5-5`（官方 $2 / $10，× 0.8）
- [Poixe 文档 — 接口地址](https://docs.poixe.com/cn/api-reference/introduction/base-url)、[模型价格](https://docs.poixe.com/cn/docs/models-pricing/pricing)
