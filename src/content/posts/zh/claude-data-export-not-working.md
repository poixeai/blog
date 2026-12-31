---
title: "Claude 数据导出怎么操作：链接 24 小时就过期、只下到一个 manifest.json、收不到邮件怎么办（2026 年 12 月）"
pubDatetime: 2026-12-31T11:20:00Z
modDatetime: 2026-12-31T11:20:00Z
description: "Claude 的「导出数据」按钮在 Settings > Privacy，只有网页版和 Claude Desktop 有，iOS/Android 上没有。邮件里的下载链接 24 小时过期且可能只能下一次；大账号可能只收到一个 2KB 的 manifest.json 加好几个 ZIP；注销前不导出，新聊天可能就漏了。附上导出包含什么、常见失败怎么处理，以及和「隐私请求」的区别。"
tags: [claude, data-export, privacy, how-to]
draft: false
ogImage: "../../../assets/images/blog/claude-data-export-cover.png"
---

![Declaude：在浏览器里生成一封发给 Anthropic 隐私团队的记录保留请求邮件，询问账号是否在 12 月 15–27 日的 Umber Finch 检测范围内](../../../assets/images/blog/claude-data-export-cover.png)

*Declaude（declauding.org）生成发给 `privacy@anthropic.com` 的保留记录邮件，只由访客自己发送。截图时间 2026-12-31。*

Anthropic 说正在删除 **Umber Finch** 设备检测期间收集的数据——这项检测 2026 年 12 月 15 日到 27 日跑在 Claude Desktop 里；12 月 30 日，加州北区联邦法院也收到了针对这项检测的集体诉讼起诉状。两件事叠加，很多人第一反应是去点那个按钮：**导出数据**。然后不少人回来说「不好用」——收不到邮件、链接已经过期，或者下载下来只有一个 2KB 的 `manifest.json`。

下面这些说法都出自 Anthropic 自己的帮助文档，加上它没写清楚的那部分。

## 按钮在哪，哪里没有

个人版 **Free、Pro、Max、Ultra** 用户，在**网页版或 Claude Desktop** 里进 **[Settings > Privacy](https://claude.ai/settings/data-privacy-controls)**，点「Export data」即可。Anthropic 写得很明确：**iOS、Android 版不能导出**——手机上找不到按钮不是 bug。

**Team / Enterprise** 要先由组织 Owner 打开「Allow members to export their own data」，成员才看得到按钮。Primary Owner 在个人设置里根本看不到这个按钮，得从 **Organization settings > Data and privacy** 导出整个组织的数据。

## 导出里有什么、没什么

| 包含 | 不包含 |
|---|---|
| 对话历史和账号用户数据 | 你上传的原始文件 |
| 你分享过的语音录音 | Artifact 的正文、文件、保存的数据、评论、历史版本 |
| Claude Duet 聊天、working notes、定时任务（Pro/Max/Ultra） | Personal Finance 面板（暂未纳入） |
| 月度回顾（有少数例外） | 已删除的 artifact，以及 2026 年 9 月 16 日前生成的旧版 artifact |

Artifact 在导出里只是**链接**，不是副本。Anthropic 还正在把 artifact 的保存数据从导出里移除，所以你能拿到什么取决于这个改动什么时候推到你账号。要留档就趁现在打开 artifact 自己导出或下载——账号关闭后这些链接就打不开了。

## 「导出失败」的五种情况

**1. 链接 24 小时过期，可能只能下一次。** 邮件发到你账号绑定的邮箱，下载时必须登录着这个账号。收到就马上存。过期了就重新导一次；如果这封邮件是账号正在注销时发出的，就不能重来，Anthropic 的说法是尽快联系客服——数据删掉之后导出也补不了。

**2. 只下到一个 `manifest.json`。** 这不是失败。打开它，里面是各个数据文件的链接。保持同一账号登录状态，**一次只开一个链接**，等这个文件下完再开下一个。

**3. 两个 ZIP 互相覆盖。** 账号大的话会收到好几个 ZIP，新一点的聊天可能在单独那个包里。每个 ZIP 解到**各自的文件夹**；Anthropic 提醒同名文件会互相覆盖。新聊天里的长工具结果也可能被缩短。

**4. 先导出再注销。** 账号关闭时补发的那个导出包可能缺新聊天或消息。顺序是：先导出、存好、再取消或注销。关闭时发的导出也不包含 artifact 副本。

**5. 想导到另一个账号。** 不行。导出不能导进另一个个人 Claude 账号，Anthropic 也不支持个人账号之间迁移数据。Team/Enterprise 成员不用导出就能把工作带进组织工作区，前提是个人号和组织号用同一个邮箱。

## 导出 ≠ 隐私请求

导出是给你自己的一份拷贝；隐私请求是要求 Anthropic **书面回答**几个问题。`declauding.org`（一个纯浏览器端的小工具）做的是后者：选国家、美国用户选州，再选「Preserve my records」或「Export & cancel」，它会生成一封发给 **privacy@anthropic.com** 的邮件，问你账号或设备是否在 12 月 15–27 日的检测范围内、保留了哪些记录、保留多久、有没有已经删掉的部分。页面说明草稿在本地生成、只有你自己发送，而且单独一封保留请求不构成诉讼持有令（litigation hold），要拿到书面回复才算。

发之前可以先看一条事实：Anthropic 说这项检测落在使用 Claude Desktop 的 **不到 10%** 的 Free/Pro/Max/Ultra 账号上，**从未在 Team、Enterprise、API 账号和终端里的 Claude Code 上运行**。也就是说，如果你只是通过 API 中转（比如 Poixe AI 上的 `claude-opus-5-6`、`claude-sonnet-5-6` 等 `claude-*` 模型，走 `https://api.poixe.com` 的 Anthropic Messages 端点）调用 Claude，这项设备检测跟你的账号无关。

12 月 30 日在北加联邦法院立案的集体诉讼（*Boswell et al. v. Anthropic, PBC*，案号 3:26-cv-17205）要的也是把这份记录留存下来。它目前只是起诉状，不是判决：还没有认定集体，也没有任何事实认定。

## 参考来源

- Anthropic，[Export your Claude data](https://support.claude.com/en/articles/9450526-export-your-claude-data)（Claude 帮助中心，页面更新于 2026-12-23）
- Anthropic，[Removing a fraud prevention test from Claude](https://support.claude.com/en/articles/19289096-removing-a-fraud-prevention-test-from-claude)（更新于 2026-12-29）
- Declaude，[Request your Claude data](https://declauding.org/)（访问于 2026-12-31）
- Hall Attorneys，[Boswell et al. v. Anthropic, PBC, No. 3:26-cv-17205](https://www.hallattorneys.com/dockets/anthropic)（起诉状 2026-12-30 提交，ECF No. 1）
- Anthropic，[Privacy Policy](https://www.anthropic.com/legal/privacy)（§ 4 隐私权请求流程）
- Poixe AI，[`/v1/models`](https://api.poixe.com/v1/models)（模型 ID 核对于 2026-12-31；Poixe 上的 Claude 模型走 `https://api.poixe.com` 的 Anthropic Messages 端点，不带 `/v1`）
