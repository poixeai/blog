---
title: "Claude Duet 今天对 Team 套餐默认开启：它会自己开工，但这些事还得问你"
pubDatetime: 2026-12-17T18:25:00Z
modDatetime: 2026-12-17T18:25:00Z
description: "Claude Duet 12 月 10 日结束研究预览，12 月 17 日起对 Team 组织默认开启（除非管理员提前关掉）。它自己会做什么、管理员开关在哪、哪些事仍然要审批、怎么消耗你的套餐额度，一次说清。"
tags: [claude-duet, anthropic, ai-agents, product-update]
draft: false
ogImage: "../../../assets/images/blog/claude-duet-team-plans-cover.png"
---

![Claude Duet 产品页：Make room for your best work](../../../assets/images/blog/claude-duet-team-plans-cover.png)

*claude.com/product/claude-duet 产品页，右侧是 Claude Duet 里的晨间简报界面。截图 2026-12-17。*

今天（2026 年 12 月 17 日）是 Team 管理员等的日子，也可能是他们头疼的日子：**Claude Duet 从今天起对所有支持国家的 Team 套餐默认开启**，除非组织 Owner 事先选了「Keep disabled」。Anthropic 的文档把开关放在 **Organization settings → Products → Claude Duet**，Owner 之前也可以提前打开。

Duet 本身在 12 月 10 日结束研究预览，取消候补，面向 Pro、Max、Ultra、Team 套餐，覆盖 150 多个国家。它的卖点不太一样：不是一个等你开口的聊天框，而是会自己检查已连接的应用、在你开口前先开工，而且因为跑在云端的一台「自己的电脑」上，你关掉 App 它也能继续干。

## 不用你开口，它自己会做的事

- **晨间简报**：每天发一份当天安排和优先事项的摘要，还能顺手把第一步做掉，比如先把回复草稿写出来。
- **定时巡查**：每隔几小时过一遍已连接的应用，推动卡住的活，追一追没回音的线程。
- **共享的 Tasks 页**：你可以加任务或接受它建议的任务；任务完成或需要你拍板时，它会在主线程里说。
- **大活儿直接给文件**：要一份调研简报、财务模型、幻灯片或看板，成品会出现在 **Make** 页。
- **频道与语音**：一个主线程加若干独立频道（共用同一份记忆），还能发语音消息。
- **云端浏览器**：没有 connector 的网站，它用自带浏览器去点，你随时可以接手；Mac 上可选开 computer use，或给它指定的文件只读权限。
- **提醒和例行任务**：「每周五下午 3 点，把这周我答应的事列出来」这种话是支持的。

## 哪些事它仍然要问你

Anthropic 承认预览版打断得太频繁，正式版在开始处理邮件、日历、文档类工作前，**询问频率降低了大约三分之一**；真要你决定时，会附上它的建议，方便你快速拍板。

边界写得很直白：

| 动作 | 会先问吗 |
|---|---|
| 发邮件、下单付款 | 会 |
| 支付和删除 | 一定先问 |
| 日常邮件、日历、文档工作 | 比预览版少问约三分之一 |
| 你自己设的定时任务 | 不一定，可能直接跑 |
| 买卖证券、账户间转账 | 就算你批准也不行 |

你还可以给它常设规则，比如允许它在某个 Slack 频道直接发进展而不问。Anthropic 自己也说「没有哪种防御是完美的」。凭据方面，官方称延续 Claude Managed Agents 的设计，它不会直接看到你的密码或登录 token。

## Duet 现在管到 Claude Code 头上

对开发者最相关的一点：可以从 Duet App 里直接开一个项目或 **Claude Code 会话**，并指定它能读什么、能操作什么。Duet 给你的 Claude Code 会话和项目发消息时不用每次都弹权限卡片，由 Auto mode 逐个检查；官方说涉及重要动作时仍会问你。

## 它烧的是你的套餐额度

Duet 不单独计费。帮助中心说它沿用你的账号设置和套餐用量上限；价格页写得更直接：网页、桌面、App **以及 Claude Code** 的活动都从同一个额度池里扣。多数账号按滚动 5 小时窗口重置，付费套餐再叠加每周上限。没有固定消息条数，耗得快不快，取决于用的模型、任务长度和调用的功能。

包含 Duet 的付费档位（2026-12-17 查自 anthropic.com/pricing）：Pro 每月 $20（按年付 $17），Max 每月 $100 或 $200，Ultra 每月 $200。

## 暂时用不上的几类人

- **免费版**：不行，需要 Pro、Max、Ultra 或 Team。
- **账单地址在 EEA、英国或瑞士**：暂不可用，官方说正在推进。
- **Enterprise**：仅限私测，需通过客户经理或销售申请。
- **Team 组织**：只有 Owner 没关掉才可用——而今天正是这个开关生效的日子。

## 参考来源

- Anthropic — Work has a new rhythm with Claude Duet（2026-12-10）: https://claude.com/resources/articles/claude-duet-waitlist-lifted
- Anthropic — Introducing Claude Duet: https://claude.com/resources/articles/claude-duet
- Anthropic — Claude Duet 产品页: https://claude.com/product/claude-duet
- Claude 帮助中心 — Get started with Claude Duet: https://support.claude.com/en/articles/17631495-get-started-with-claude-duet
- Anthropic — Pricing: https://www.anthropic.com/pricing
