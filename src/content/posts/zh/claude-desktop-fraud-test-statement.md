---
title: "Anthropic 首次书面回应 Umber Finch：不到 10% 的个人账号、12 月 15–27 日，手机端也有类似代码"
pubDatetime: 2026-12-29T12:55:00Z
modDatetime: 2026-12-29T12:55:00Z
description: "Claude 帮助中心 2026-12-29 发布的文章说：Claude Desktop 的防欺诈测试从 12 月 15 日跑到 27 日，覆盖不到 10% 的 Free/Pro/Max/Ultra 账号，从未在 Team、Enterprise、API 账号或终端的 Claude Code 上运行；iOS 与 Android App 里也有类似测试的代码。"
tags: [anthropic, claude, claude-desktop, privacy]
draft: false
ogImage: "../../../assets/images/blog/claude-desktop-fraud-test-statement-cover.png"
---

![Claude 帮助中心文章《Removing a fraud prevention test from Claude》（2026-12-29 更新）：测试覆盖不到 10% 的 Free/Pro/Max/Ultra 账号，代码范围超出测试所需](../../../assets/images/blog/claude-desktop-fraud-test-statement-cover.png)

*Anthropic 自己给出的说法（2026-12-29）：不到 10% 的个人账号、12 月 15–27 日、没有读聊天，代码"broader than the test required"。图片来源：Claude 帮助中心（support.claude.com），2026-12-29 截图。*

Claude Desktop 里的 umber-finch 检查被公开两天后，Anthropic 把自己的说法写了下来。Claude 帮助中心 **2026-12-29** 发布文章 [Removing a fraud prevention test from Claude](https://support.claude.com/en/articles/19289096-removing-a-fraud-prevention-test-from-claude)：测试从 **12 月 15 日**跑到 **27 日**，覆盖使用桌面端的 **不到 10% 的 Free、Pro、Max、Ultra 账号**，从未在 Team 或 Enterprise 套餐、API 账号、终端里的 Claude Code 上运行，没有读聊天和文档，现在已经全部关闭，收集到的数据正在删除。

在这之前，公开记录全部来自外部：12 月 27 日 @WildVariable01 在 X 上发的 128 项清单、LiteLoaderCC 的分析（153 次本地系统查询、一份 136 字段的报告），以及 Anthropic 简介里写着 Claude Code 的 Addy Osmani 的一条回复——他说这是抓账号农场（account farm）的测试，已经关掉。当时 Anthropic 没有单独的声明。这篇文章就是那份声明，而且补上了外部分析证明不了的部分：覆盖了多少账号、哪些套餐、收集了哪几类数据、哪些版本能移除代码。12 月 29 日这篇声明在 Hacker News 上是 **785 分、573 条评论**，同一份 48 小时榜单上，之前那条 umber-finch 帖是 3,021 分。

## Anthropic 现在给出的说法

| 项目 | Anthropic 的表述（2026-12-29） |
|---|---|
| 测试时间 | 2026 年 12 月 15–27 日 |
| 覆盖范围 | 使用 Claude Desktop 的 Free、Pro、Max、Ultra 账号中"less than 10%"，没有给绝对数量 |
| 明确没跑的 | Team 与 Enterprise、API 账号、终端里的 Claude Code、第三方安装的 Claude、Claude for Government；在工作电脑上登录个人套餐的人可能被包含 |
| 当前状态 | 对所有用户关闭；测试数据正在删除；更新 App 即可移除代码 |
| 修复版本 | stable **20.3155.2**；latest 渠道 **20.9373.0** 及以上；staggered **19.39161.8** 及以上 |
| 手机端 | iOS 与 Android App "also included code related to a similar test"，同样已关闭、数据正在删除，移除代码的更新还没到 |
| 官方说法里的动机 | 近几个月账号滥用激增，包括批量注册假账号转卖给被封禁或所在地区不支持的用户 |

## 那句承认问题的表述

外界对 umber-finch 的技术质疑从来不只是"有检查"，而是代码的能力超出了它实际发送的字段。Anthropic 现在自己承认了这一点：

> "While our intention was only to gather limited data that would help us prevent abuse, this code was broader than the test required, and could have allowed for access to data that we did not collect. We will find ways to be more transparent with users when conducting similar tests in the future."

翻成中文：本意只收集有限数据，但这段代码的范围超出了测试所需，并且可能访问到"我们并没有收集"的数据；以后做类似测试会更透明。这是承认代码设计过宽，加上一句承诺。文章没有说明是哪项能力超出了范围，也没有回答有没有账号因此被封禁或停用——这个外界最关心的问题，文中没有提。

## 收集了什么，以及它说没收集什么

![Claude 帮助中心列出的测试数据类别、"What we did not collect" 一句，以及 FAQ 里的 12 月 15–27 日窗口与版本号](../../../assets/images/blog/claude-desktop-fraud-test-statement-2.png)

*帮助中心列出的数据类别、"没有读你的聊天"声明，以及带测试窗口和版本号的 FAQ。图片来源：Claude 帮助中心，2026-12-29 截图。*

文章按设备列出七类：

- **设备标识**：机器 ID、硬件序列号、安全芯片（TPM）里的公钥；在电脑上哈希后才随报告发出，唯一例外是 App 自己生成的一个公钥，官方说存储前也做了哈希。
- **硬件**：处理器、内存、显卡、磁盘型号。
- **系统与安全设置**：系统版本、磁盘加密状态、杀毒软件状态。
- **网络设置**：连接类型，包括是否在用 VPN 或代理。
- **区域设置**：时区、语言、国家。
- **设备属性**：是否被远程访问，或由雇主/学校管理。
- **特定工具**：是否装有某些工具，例如用来伪装设备的工具。

它说没收集的：聊天、文档、任何你键入的内容。FAQ 还补了一条：这项检查无法控制设备。

## 该做什么，以及还没回答什么

- **更新 Claude Desktop**：除 Linux 和组织统一管理更新的设备外会自动更新。Linux 用 apt 安装的跑 `sudo apt update && sudo apt upgrade`；公司管的找 IT；其它情况去 claude.ai/download。去掉代码的版本：stable 20.3155.2、latest 20.9373.0+、staggered 19.39161.8+。
- **不需要申请删除数据**：官方说正在删除，除法律要求保留的有限情形外。
- **磁盘上有个 Umber Finch 文件不代表被收集**：官方说那是 App 向服务器请求是否运行检查时创建的，早于任何收集动作。
- **手机端还要等更新**：iOS 和 Android 里有"类似测试的代码"，同样关闭，但官方没给移动端的时间表，也没列移动端的数据类别。
- **仍未回答**：覆盖账号的绝对数量；这项检查有没有导致过封号；具体是哪项能力让代码"超出测试所需"。

## 如果你只用 API 调 Claude

排除名单对开发者更有意义：API 账号、终端里的 Claude Code、Team/Enterprise 套餐、第三方部署都没有跑过这项测试。按 token 计费的 API key 不会运行 Claude Desktop 的这段代码——代码在桌面客户端里，不在模型端点里。

在 Poixe AI 上只走 API 的话，Anthropic 兼容入口是 `https://api.poixe.com`（请求头 `X-Api-Key`）；2026-12-29 查看时模型列表有 **188 个模型 ID**，按标价的 **0.8 折**计费，**$5 起充**。这和本文说的桌面端是两套东西，这段代码没有出现在里面。

## 参考来源

- Anthropic，Claude 帮助中心《Removing a fraud prevention test from Claude》，2026-12-29 发布：https://support.claude.com/en/articles/19289096-removing-a-fraud-prevention-test-from-claude
- LiteLoaderCC，umber-finch 设备检查结论与字段参考（2026-12-25）：https://github.com/LiteLoaderCC/LiteloaderCC/blob/main/docs/device-check-umber-finch-conclusions.md · https://github.com/LiteLoaderCC/LiteloaderCC/blob/main/docs/field-reference.md
- @WildVariable01 原帖，2026-12-27：https://x.com/WildVariable01/status/2137028909870858703
- Addy Osmani 的回复，2026-12-27：https://x.com/addyosmani/status/2137276318526148657
- Hacker News 48 小时高分榜（本文 785 分 / 573 评论；早先那条 3,021 分 / 792 评论），2026-12-29 查看：https://news.ycombinator.com/best
- Poixe AI 模型列表与价格页，2026-12-29 查看：https://api.poixe.com/v1/models · https://poixe.com/pricing
