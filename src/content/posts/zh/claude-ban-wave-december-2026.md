---
title: "Claude 12 月封号潮：官方承认误伤，上半年 1140 万账号被封、申诉推翻率约 10.6%（2026）"
pubDatetime: 2026-12-17T07:05:00Z
modDatetime: 2026-12-17T07:05:00Z
description: "Claude 12 月封号波及付费用户，Claude Code 团队成员 Lydia Hallie 承认部分正常账号被误伤。本文整理 Anthropic 透明度中心的官方封禁与申诉数字、那位被解封的 Ultra 老用户，以及账号被封后真正该做的事。"
tags: [claude, account, api-gateway, security]
draft: false
ogImage: "../../../assets/images/blog/claude-ban-wave-december-2026-cover.png"
---

![Anthropic 透明度中心 System Trust and Reporting 页面截图（2026 年 1–6 月：封禁 11.4 million、申诉 398k、推翻 42k），截于 2026-12-17](../../../assets/images/blog/claude-ban-wave-december-2026-cover.png)

*Anthropic 透明度中心 System Trust and Reporting 页面，截于 2026-12-17。图中数据区间为 2026 年 1–6 月：封禁 1140 万个账号、申诉 39.8 万、申诉推翻 4.2 万。*

这一轮 Claude 封号，付费用户也没躲过去。12 月 16 日，Claude Code 团队成员 Lydia Hallie 在 X 上说明：最近封号变多，是因为 Anthropic 在加大打击滥用的力度——包括转卖访问权限的号农场、大规模模型蒸馏、网络攻击、从不支持的国家使用 Claude，以及为了绕开之前封禁而新注册的账号。她同时承认，**有些正常账号也被一起误伤**，并建议受影响的人用原来被封的账号登录 `claude.ai/restricted` 提交申诉，而不是新开一个号。

最后这一点最该记住：被封后再注册新号，本身就在这轮打击范围内。

## 官方自己的数字

Anthropic 每半年在透明度中心公布一次执法数据。最新页面（最后更新 2026 年 7 月 23 日）给出的是 2026 年 1–6 月：

| 指标（2026 年 1–6 月） | 官方数字 | 按数字计算 |
| --- | --- | --- |
| 封禁账号 | 1140 万 | — |
| 申诉 | 39.8 万 | 约占封禁数 3.5% |
| 申诉推翻 | 4.2 万 | 约占申诉 10.6%，占全部封禁约 0.37% |

有两点要注意。第一，这是 7 月发布的**上半年**数字，不是 12 月这波的统计；这轮到底误伤了多少人，官方没有公布。第二，透明度页面没有按原因、产品或地区拆分，1140 万里包含大量号农场和垃圾账号，不能当成普通单个用户的封禁概率。

页面还写明：被封用户仍然可以登录 `claude.ai` 导出数据或删除账号；申诉表单则必须登录被封账号才能打开。

## 那个被解封的 Ultra 老用户

据 X 上的帖子，长期 Ultra 订阅用户 `leo`（@synthwavedd）12 月 15 日在做 Fable 常规测试时被封，他自己说从 Claude 只能通过 Slack 使用的时期就开始用了。这条帖子拿到几千赞和几百条同病回复。按他的说法，收到的通知写着经仔细审查决定不恢复账号，属于最终决定、不能再申诉、客服也不处理。

帖子传开后，据 X 上流传的截图和讨论，一名 Anthropic 员工在评论区回复：账号已经解封，抱歉。这是员工在社交平台的留言，不是官方政策；但它和那封“最终决定”的邮件放在一起，反差太大，所以另一条热帖把它总结成“普通人的最终决定，有影响力的人集赞秒解封”。

X 上也有用户（@aura_uniiiii）猜测 Lydia 都亲自出面说明了，后面封号力度可能会减轻；回复里多数人并不乐观。Anthropic 并没有宣布政策有任何变化。

## 账号被封了，该做什么

1. **别开新号绕过封禁。** 这轮打击的对象里明确包括“为绕开旧封禁新开的账号”。
2. **用被封的账号登录 `claude.ai/restricted`**，在同一个受限页面上填申诉表单。同一屏也提供导出数据、删除账号的入口，Free、Pro、Max、Ultra 都能用，不需要先联系客服。
3. **自己账号没事、但所属组织被 hold**：登录后会列出每个被暂停的组织，点 “Request a review”。
4. **只是收到警告、觉得是误判**：帮助页给的邮箱是 `usersafety@anthropic.com`，附上账号信息。
5. **别指望发帖爆火。** 上面的快速解封靠的是几千赞；普通人能走的是申诉表单。帮助页也提示，近期回复速度比平时慢。

另外，支持地区政策（2026 年 11 月 12 日生效）没有变；任何以绕过地区限制或规避封禁为前提的做法，都不在可行选项里。

![Claude 官方帮助中心 Safeguards warnings and appeals 页面截图（含申诉入口与必须登录提示），截于 2026-12-17](../../../assets/images/blog/claude-ban-wave-december-2026-2.png)

*Claude 官方帮助中心 “Safeguards warnings and appeals” 页面，截于 2026-12-17：申诉按钮在受限页面上，且必须用被封账号登录才能打开。*

## 把 API 用量和订阅账号分开

如果丢掉一个 claude.ai 账号会让你整个编程工作流停摆，务实的做法是：把工作流里的 API 部分，从订阅账号上挪开。Claude Code、Codex CLI 和大多数编辑器都支持自定义 Base URL + API Key，订阅号和 API 调用可以放在两个互不影响的篮子里。

比如 Poixe AI（[poixe.com](https://poixe.com)）用一把 API Key 同时提供 Anthropic Messages、OpenAI Chat Completions 和 OpenAI Responses 三种协议，186 个模型，官方价 8.0 折，5 美元起充，约 106 个模型带每日免费额度。OpenAI 兼容客户端用 `https://api.poixe.com/v1`，Anthropic 协议客户端用 `https://api.poixe.com`（不带 `/v1`）；文档在 [docs.poixe.com](https://docs.poixe.com)，实时模型列表在 [api.poixe.com/v1/models](https://api.poixe.com/v1/models)。这不能消除封号，但至少能让你的生产流程不绑在某一个个人账号上。

## 参考来源

- Lydia Hallie 12 月 16 日表态与报道：[TokenPost](https://www.tokenpost.com/news/regulation/76994) · [BeInCrypto](https://beincrypto.com/anthropic-claude-account-bans/) · [Digg](https://digg.com/tech/5jtuf7j5)
- Anthropic 透明度中心 — System Trust and Reporting（2026-07-23 更新）：https://anthropic.com/transparency/system-trust-reporting
- Claude Help Center — Safeguards warnings and appeals（2026-10-31）：https://support.claude.com/en/articles/8241253-safeguards-warnings-and-appeals
- X 帖子：@KahuangJ https://x.com/KahuangJ/status/2133414551110488568 · @NFT_Chen https://x.com/NFT_Chen/status/2133356213178159320 · @synthwavedd https://x.com/synthwavedd/status/2133234949780394325 · @aura_uniiiii https://x.com/aura_uniiiii/status/2133403295544975539
- Poixe AI 价格与模型：https://poixe.com/pricing · https://api.poixe.com/v1/models（2026-12-17 核对）
