---
title: "Claude 能替你登录网站了：Saved logins 怎么开，两种模式差别在哪"
pubDatetime: 2026-12-23T04:25:00Z
modDatetime: 2026-12-23T04:25:00Z
description: "Claude 上线 saved logins（保存网站登录）：beta 仅限美国 Pro/Max/Ultra，支持 passkey 逐次批准或 Always allow，密码 90 天过期、云浏览器最多保持 7 天登录。"
tags: [claude, anthropic, browser-automation, ai-agents]
draft: false
ogImage: "../../../assets/images/blog/claude-saved-logins-cover.jpg"
---

![Claude 询问是否用已保存的登录凭证登录](../../../assets/images/blog/claude-saved-logins-cover.jpg)

以前让 Claude 用浏览器干活，碰到要登录的网站就卡住了，得你自己去输账号密码。这周 Anthropic 开始推送 **saved logins**：把一个网站的账号密码存一次，之后 Claude 的浏览器就能自己登录。

功能 12 月 18 日进了 Claude 官方 changelog，12 月 22 日 Claude 官方 X 账号发帖宣布扩大推送——截稿时 1.1 万多赞、约 80 万浏览。不过它目前仍卡在套餐、平台和地区上，下面把实际上线的内容讲清楚。

## 谁能用

saved logins 处于 **beta**，正在向**美国**的 **Pro、Max、Ultra** 订阅用户逐步推送。可用范围包括 Claude 网页版、Mac 版（macOS 15 及以上）、iOS 版以及 Claude Duet（Duet 的 Android App 除外）。

它跑在云浏览器和 Claude for Mac 内置浏览器里。**暂不支持** Claude for Android、Claude for Windows，也不支持 Chrome 里的 Claude。

## 能存什么

账号和密码，每个网站一条。密码直接填进网站的登录页，密码框对 Claude 隐藏——但如果网站自己把密码显示在页面上，Claude 是能看到的。存进去的密码不能查看也不能导出，Anthropic 也明说了它不替代你的密码管理器。不少银行和单点登录（SSO）服务商存不了，站点不支持时干脆不会出现保存选项。

## 保存流程

1. 让 Claude 去做一件需要登录的事。
2. 登录卡片弹出后，打开表单填账号密码。
3. 勾选“Save for next time”，点 Continue。
4. 选“Ask every time”还是“Always allow”。
5. 点“Save and sign in”或“Always allow and sign in”。

如果网站拒绝了密码，Claude 可能会把刚存的那条删掉。

## 两种模式，风险完全不同

| | Ask every time（默认） | Always allow |
| --- | --- | --- |
| 登录 | 每次登录都要你用 passkey 批准 | Claude 可以不问直接登录 |
| 存储方式 | 用你的 passkey 加密并锁定 | 用 Anthropic 持有的密钥加密 |
| 弄丢 passkey | 必须重新输密码 | Claude 还能继续用这条登录 |
| 定时任务 | 每次登录都要你批准 | 每个任务首次批准一次即可 |

![Claude 帮助中心里的两种登录权限对照表](../../../assets/images/blog/claude-saved-logins-2.png)

两种模式下 Anthropic 都能看到网站和用户名，用户名用 Anthropic 持有的密钥加密；所有已存密码在存储和传输时都用 AES-256-GCM 加密。“Ask every time”会再加一把锁：密码另有一层加密，密钥由你的 passkey 解锁，Anthropic 拿不到。要紧的账号就保持这个模式。

## 几个要记住的数字

- **90 天**：已存密码从最后一次保存起 90 天后过期，两种模式都一样。网站和用户名会留在列表里直到你手动删除，密码过期后下次登录要重新输。
- **7 天**：云浏览器在某网站上的登录状态，最多保持到最后一次在 Claude 对话或 Cowork 里使用之后的 7 天。Claude Duet 能保持更久，Mac 内置浏览器则会在之后使用这台电脑时保持登录。
- **约 45 天**：“Always allow”的登录用定时任务时，如果你编辑了任务或登录项、退出所有设备、或约 45 天没用 Claude，会重新要求批准。
- **约 3 周**：被删除、替换或过期的密码，可能还留在加密备份里最多约三周。

由这些数字能推出两个习惯。其一，删除对话只清掉那个对话的云浏览器，不会让别处退出登录，也不会删掉已存的登录项——要退出得主动说“退出登录”，或者去 **Settings > Capabilities > Saved logins** 删除。其二，人在美国以外时看不到也管理不了 saved logins，但你之前批准过的定时任务会继续自动登录。

## “Always allow”到底该不该开

开了“Always allow”，Claude 可以不经确认直接以你的身份在该网站操作，定时任务更是能在你不在时自己登进去。对周期性任务这是全部意义所在，也正是银行、邮箱、医疗类账号别开它的理由。开启前 Anthropic 要你重新登录 Claude 确认本人；登录项设为 Always allow 或被删除都会发邮件提醒；官方推荐用 1Password 或 Apple Passwords 存 passkey（Google 的 passkey 只在 Chrome 里能用）。

如果收到不认识的活动邮件：去 Settings > Account 点“Log out of all devices”，删掉该登录项，然后到那个网站改密码。

## 如果你是用 API 自己搭

saved logins 属于 Claude 的消费端 App，API 里没有。如果想把 Claude 接进自己的浏览器或文档流程，模型这半边其实最简单：在 [Poixe](https://poixe.com) 用一把 OpenAI 兼容的 key 访问 `https://api.poixe.com/v1` 就能调到 Claude 和全站模型——12 月 23 日实查 188 个模型，大部分按标价 8 折、部分 6 折，5 美元起充。接口说明见[文档](https://docs.poixe.com)，价格见[价格页](https://poixe.com/pricing)。

## 参考来源

- 官方：[Save logins so Claude can sign in for you — Claude Help Center](https://support.claude.com/en/articles/19073289-save-logins-so-claude-can-sign-in-for-you)（2026 年 12 月 22 日更新）
- 官方：[Saved logins for Claude's browser tasks — Claude changelog](https://claude.com/changelog/saved-logins-for-browser-tasks)（2026 年 12 月 18 日）
- 官方：[Claude 官方 X，2026 年 12 月 22 日](https://x.com/claudeai/status/2135407515081064800)
- 官方：[Poixe API 模型列表](https://api.poixe.com/v1/models) 与 `backend.poixe.com/api/tool/price_v2` 快照，2026 年 12 月 23 日查询
