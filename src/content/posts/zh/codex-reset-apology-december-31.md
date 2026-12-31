---
title: "OpenAI Codex 负责人为 12 月的限流反复道歉：又一次额度重置已排在 12 月 31 日（2026-12）"
pubDatetime: 2026-12-31T08:28:00Z
modDatetime: 2026-12-31T08:28:00Z
description: "12 月 31 日 04:13 UTC，OpenAI Codex 负责人 Thibault Sottiaux 发帖道歉：承认 12 月的额度重置是「人按的按钮」，那个人就是他；也承认上次说「今年最后一次重置」时，下一次其实早就排好了，结尾一句「See you tomorrow」。本文整理 UTC 时间线、哪些确认了哪些没确认，以及官方文档里五小时窗、周限额和 API Key 计费的原文。"
tags: [codex, openai, rate-limits, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/codex-reset-apology-december-31-cover.png"
---

![codex-reset.com 追踪站，2026-12-31：上次全局重置 31 小时前，最新信号引用的是 Tibo 的道歉帖](../../../assets/images/blog/codex-reset-apology-december-31-cover.png)

*第三方追踪站 codex-reset.com 在 2026-12-31 的截图：上次全局重置显示为 31 小时前（12 月 30 日 09:37 GMT+8），最新一条信号是这则道歉帖。图：codex-reset.com 页面截图。*

OpenAI 负责 Codex 的 Thibault「Tibo」Sottiaux（@thsottiaux）12 月 31 日公开发帖道歉，承认 12 月这一轮使用额度重置的沟通「应该更透明」，也承认：在他宣布所谓「今年最后一次重置」的时候，下一次重置其实已经排进了日程。

帖子发于 **12 月 31 日 04:13 UTC**。到 08:05 UTC，它在 X 上约有 270 万浏览、3.75 万赞（数据来自 fxtwitter API 查帖子 `2138488687654748540`）。

## 帖子里说了什么

> 「I want to say that we're sorry. The amount of stuff we shipped in December is something we should have been way more transparent about. … We gave you 3X the usage on Astra. I then noticed that number was going down as you used it and intervened on several occasions.」

对打算围绕 Codex 排期的人来说，真正有信息量的是这两句：

> 「Humans here decide when to reset your rate limits. In this particular case, that human was me. Having reviewed the logs, I can confirm the rate limit worked exactly as intended until I disabled it.」

> 「In the interest of full transparency, at the time of announcing the last reset of the year, I had already scheduled another one. See you tomorrow.」

「See you tomorrow」发于太平洋时间 12 月 30 日 20:13，按他自己时区算，下一次重置是 **12 月 31 日（太平洋时间）**。一个半小时后（05:36 UTC）他回复网友又重复了一遍：「Tomorrow = Reset」。

## 12 月这轮的时间线（UTC）

| 时间（UTC） | 帖子 / 事件 |
|---|---|
| 12-29 00:58 | 回复：「We will reset again tomorrow」 |
| 12-30 00:08 | 「OK. We're going, will be propagated by 6pm PST. Last one for a bit, make it count and happy holidays to you all.」 |
| 12-30 ~01:37 | 重置生效（追踪站记录；codex-reset.com 把这次列为最近一次全局重置） |
| 12-31 00:10 | 回复：「Not today, not today」 |
| 12-31 04:13 | 道歉帖，结尾「See you tomorrow.」 |
| 12-31 05:36 | 回复：「Tomorrow = Reset」 |

他后来说的「今年最后一次」，就是 12 月 30 日那一条。注意它说的是「几点几分完成推送」，不是某个固定的产品机制：12 月这些重置全都是在 X 上临时宣布的。两家第三方追踪站的统计口径也不一样——codex-reset.com 记了 70 次全局重置、平均约 1.3 天一次；opentherank 记了 84 次、中位间隔 2.8 天。

## 确认了 vs 没确认

确认了的：有道歉帖；重置是人决定的、没有固定时刻表；宣布上一次时下一次已经排好；OpenAI 公布的价目和限额没有变化。

截至 12 月 31 日 08:20 UTC **没确认**的：具体几点、哪些套餐/账号适用、这一次清的是五小时窗、周限额还是两者都清。有追踪站列了「1 月 1 日 08:00 UTC」这个时间点，但 OpenAI 和 Tibo 都没给过这个时间，只能当猜测看；把概率写成数字的站（比如「周四结束前 93%」）是在给承诺建模，不是引述官方截止线。

## 官方文档里的限额原文

以下来自 OpenAI 官方 Codex 定价文档（2026-12-31 核对）：

- Plus、Pro、Business 的额度由 ChatGPT 与 Codex **共用**。Instant 的普通文字回复不计入；切到更高推理或生成图片的那一步会计入。剩余额度和重置时间看 **Settings → Usage**。
- 官方给的估算口径是「Plus 与 Standard Business 每五小时周期可发的本地消息数」，并写明「**Pro 目前没有五小时限制**」；此外「周限额也可能适用」。
- 撞到限额时，Plus 和 Pro 可以自动使用账户里已有的 credits；不改套餐也能单独买 credits。
- **用 API Key 的会话走单独的 API 计价，不占用 ChatGPT 的额度**，原文还说「所有用户都可以用 API Key 额外跑本地会话，按标准 API 价格计费」。

最后这一条就是重置拖到 1 月时的逃生口：同样的活，用 API Key 跑。

![OpenAI Codex 定价文档，2026-12-31 截：共用额度说明、Settings → Usage、credits 与 API Key 单独计费](../../../assets/images/blog/codex-reset-apology-december-31-2.png)

*2026-12-31 截的 OpenAI 官方 Codex 定价页：ChatGPT/Codex 共用额度、Settings → Usage、API Key 单独计价。图：learn.chatgpt.com/docs/pricing。*

## 换 API Key 跑一个小时要多少钱

不想把排期押在「某位负责人今天按没按按钮」上，API 这条路是按量计价、完全可预测的。Poixe AI 在 2026-12-31 的价目里，`gpt-6.3-astra` 官方标价是 **输入 $8 / 输出 $40 每百万 token**，缓存读取 $0.40；平台统一打 0.8 折（价格页上的 8.0 折徽章），折后 **$6.40 / $32 每百万 token**。

Codex CLI 支持 OpenAI 兼容的 model provider，切成 API Key 会话只是改一份配置，不是重写项目。代价也真实存在：订阅额度是包月制，API 是按 token 计费，一个很长的 agent 会话可能比一个月 Plus 还贵。关键是这个选择存在——而且不用等「明天」准时到。

## 参考来源

- Tibo（@thsottiaux）X 道歉帖，2026-12-31 04:13 UTC：https://x.com/thsottiaux/status/2138488687654748540 （互动数据经 fxtwitter API 于 08:05 UTC 查询；同文镜像：https://tiboreset.com/X-posts/2026-12-31）
- 相关帖子：12-30 00:08 UTC https://x.com/thsottiaux/status/2138086935554113935；12-31 00:10 UTC https://x.com/thsottiaux/status/2138427656140116438；12-31 05:36 UTC https://x.com/thsottiaux/status/2138509638547222619
- OpenAI Codex 定价 / 使用限额：https://learn.chatgpt.com/docs/pricing
- 第三方重置追踪站（与 OpenAI 无关）：https://codex-reset.com/ 、https://si-reset.com/codex
- Poixe AI 价目：`chatgpt/default/gpt-6.3-astra`（`price_config` $8 / $0.4 / $40，`level_config` 0.8），https://backend.poixe.com/api/tool/price_v2 于 2026-12-31 查询；折扣说明见 https://docs.poixe.com/cn/docs/models-pricing/pricing 与 https://poixe.com/pricing
