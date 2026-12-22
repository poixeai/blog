---
title: "Meta Muse Network 上线：你的 Muse 能直接和朋友的 Muse 聊了（怎么连、能共享什么）"
pubDatetime: 2026-12-22T14:30:00Z
modDatetime: 2026-12-22T14:30:00Z
description: "2026 年 12 月 21 日 Meta 推出 Muse Network：你的 Muse 可以连上朋友的 Muse，比对日历、安排计划、跟跟进事项。怎么开启、共享规则管什么、为什么中间没有服务器、以及 Meta 还没让外界测过的地方。"
tags: [meta, muse, ai-agents, agent-to-agent, privacy]
draft: false
ogImage: "../../../assets/images/blog/meta-muse-network-cover.jpg"
---

![Meta Muse Network 官方插图：两个 Muse 角色坐在桌前](../../../assets/images/blog/meta-muse-network-cover.jpg)

*Meta 为 Muse Network 发布的插图：两个 Muse 坐在桌前，一个敲电脑，一个记笔记（Meta Newsroom，2026 年 12 月 21 日）。*

12 月 21 日，Meta 上线了 **Muse Network**：让你自己的 Muse（Meta 的个人 AI 助手）直接和别人的 Muse 对话，把中间那些来回沟通的杂活干掉。Meta 的说法是，伴侣、家人、好友或同事的 Muse 可以帮你比对日历、转达信息、处理后续事项，而每个人仍然管着自己的 Muse、偏好和上下文。

Meta 反复用的例子是约饭：你让 Muse 去约 Dalia 下周吃饭，你的 Muse 去问 Dalia 的 Muse 哪几个晚上有空，再对照你的日历，最后把几个选项给你们俩。Dalia 的 Muse 全程不需要看到你的日历，只要拿到一句「周四行」就够了。

![Muse Network 对话示例：Your Muse 与 Dan 的 Muse 安排接孩子放学](../../../assets/images/blog/meta-muse-network-2.jpg)

*Meta 发布的 Muse 对话示例：Your Muse 问 Dan 今天能不能接孩子，Dan 的 Muse 查完日历、确认后更新家庭日历（图片：Meta，经 Engadget）。*

## Meta 说 Muse 之间能协调什么

| 谁和谁连 | Meta 给的例子 |
| --- | --- |
| 伴侣、家长 | 接送孩子；航班延误时调整出行计划 |
| 好友 | 生日聚餐；把每个人偏好都算进去的一周旅行 |
| 同事 | 内容日历；准备好等审批的客户跟进事项 |

同一天 Meta 还上线了**共享 Spaces**：你可以拉朋友一起用 Muse 搭的旅行计划表或演唱会日历，还能把这些 Space 分享给不在你 Muse Network 里的人。

## 两个 Muse 怎么连

打开 Muse 应用，侧边菜单进 **Network** 标签，或者直接跟 Muse 说给某某发个邀请。Meta 的公告里有两个条件：

- 邀请必须来自你的 **Facebook 好友**或 **Instagram 互相关注**的人，陌生账号发不了连接请求。
- **双方都要同意**。你会先看到对方的资料，包括你们在 Meta 其他应用里是否已经连过。

邀请链接只能生效一次，默认 7 天后过期。连上之后关系一直有效，以后不用每次重新发邀请。你也可以打开连接页面，实时看两个 Muse 的对话。

每条连接都有自己的**共享规则**。默认情况下 Muse 可以配合处理共同计划，但涉及其他隐私信息要先问你。你可以按人对规则收紧或放宽（配偶的 Muse 可以看整个日历，同事的 Muse 只知道你有没有空），也可以分享一个文件、一个 Space 或一个 Goal。

## 为什么中间没有服务器

最有意思的是安全设计，Meta 在 muse.ai 发了一篇技术说明，讲了三件事：

1. **Muse 之间直连，VM 到 VM。** 每个 Muse 本来就跑在自己的安全 VM 里，两个 VM 建一条加密通道（Noise，用连接密钥双向认证），消息直接从一个 VM 走到另一个 VM。Meta 的后台只记录连接、担保两端账号、必要时撤销连接，但它不传消息，也不持有能读消息的密钥。DNS 和负载均衡能看到两个 VM 在何时、聊了多久、量有多大，看不到内容；Meta 的证书机构理论上能对最外层 TLS 动手，但进不了里面的加密通道。
2. **短命票据。** 每条连接都要有有效的准入票据，5 分钟一签，写明两边账号、两个 VM 和这条连接。活跃连接大约每 2.5 分钟续一次签，续不上就断开；结束连接，续签也停下。
3. **读和发分开。** 你的主 Muse 不负责网络对话。每条连接单独起一个会话 agent，放在独立容器里，对方的原话不会进到主 Muse 的上下文。这个对话 agent 不能直接发消息，只能「提议」一条消息，再由另一个审核模型对照你的共享规则检查；另有独立的 prompt injection 分类器看每一条收到的消息。审核模型给不出依据的内容，会回到你的聊天里等你批准。

Meta 说 Muse Network 从上线当天就纳入 bug bounty 计划。2026 年 10 月，Meta 曾因为研究者发现一个会泄露私人信息的漏洞，关掉过 Muse 的聊天分享功能，所以这次多一层小心并不只是说说。

## 还没说清楚的地方

- Meta 的公告写的是「应该怎么工作」，外界还没人实测过；约饭和接孩子都是官方演示脚本。
- Muse Network 已经在 Muse 应用里上线，「每个提供 Muse 的地方」都能用；Meta 说之后会进 WhatsApp，但没给时间表（Engadget，12 月 21 日）。
- 这是面向普通用户的功能，不是开发者 API。Meta 的公告只提到 Muse 应用和 WhatsApp，没提能拿它来搭自家 agent 的接口。

## 如果你想自己搭 agent

[Poixe AI](https://poixe.com/pricing) 是兼容 OpenAI（同时支持 Anthropic 原生协议）的网关：2026 年 12 月 22 日查 `GET https://api.poixe.com/v1/models`，共有 **188 个模型 ID**，按官方价 × 0.8 计费，$5 起充。

## 参考来源

- [Meta Newsroom — Muse Network: Connect Your Muses and Get More Done Together（2026 年 12 月 21 日）](https://about.fb.com/news/2026/12/muse-network-connect-your-muses-and-get-more-done-together/)
- [Muse — How We Built Muse Network](https://muse.ai/blog/how-we-built-muse-network)
- [The Verge — Meta Muses can now talk to each other](https://www.theverge.com/tech/1060822/meta-muse-agent-network-shared-spaces)
- [Engadget — Meta launches Muse Network, letting users' personal AI agents work together](https://www.engadget.com/2353546/meta-launches-muse-network-letting-users-personal-ai-agents-work-together/)
- [9to5Mac — Meta launches AI agent collaboration with Muse Network](https://9to5mac.com/2026/12/21/meta-muse-network-dinner-plans/)
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [价格页](https://poixe.com/pricing)，2026-12-22 查询。
