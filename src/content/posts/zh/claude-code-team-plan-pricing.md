---
title: "Claude Code Team 计划多少钱：$25 / $125 一席、1.25x 与 6.25x 额度，还有 1 月 3 日结束的翻倍（2027）"
pubDatetime: 2026-12-28T04:12:00Z
modDatetime: 2026-12-28T04:12:00Z
description: "Claude Code 跟着 Claude Team 的每一个席位走。$25 标准席和 $125 高级席到底买到什么、1.25x 和 6.25x 的倍数怎么读、2–150 人的限制，以及什么时候 $5 起的 API Key 更省钱。"
tags: [claude-code, claude, pricing, teams, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-team-plan-pricing-cover.png"
---

![Claude 定价页 Team & Enterprise 标签：标准席按年 $20/席/月（按月 $25），高级席 $100（按月 $125），Enterprise $20/席/月起再按 API 价计用量](../../../assets/images/blog/claude-code-team-plan-pricing-cover.png)

*claude.com/pricing，Team & Enterprise 标签，2026-12-28 截图。价格不含税，且按地区浮动。*

Claude Code 没有单独的「团队版」。它跟着 Claude Team 的每一个席位走，而 Team 席位分两档：$25 和 $125 一个月，额度只用一个「相当于 Pro 的几倍」来描述。所以真正要弄清的就三件事：倍数怎么算、一个干活的开发者该买哪档、什么时候按 Token 付费的 API Key 更省。下面的数字取自 Anthropic 定价页和帮助中心，2026-12-28 核对。

## 带 Claude Code 的套餐一览

| 套餐 | 按月 | 按年（折合每月） | 单次会话额度 | 每月 API 额度 |
|---|---|---|---|---|
| Pro | $20 | $17 | 1x（基准） | — |
| Max | $100 | 不提供 | 5x Pro | $100 |
| Ultra | $200 | 不提供 | 每周 10x Pro，验证后无 5 小时限制 | $200 |
| Team 标准席 | $25 | $20 | 1.25x Pro | 组织共享，最高 $500/月 |
| Team 高级席 | $125 | $100 | 6.25x Pro | 组织共享，最高 $500/月 |
| Enterprise | — | $20/席 + 按 API 价计用量 | 未公布 | — |

Team 面向 2–150 人的组织，最少 2 人，可以在同一个组织里混买两种席位。Max 和 Ultra 只能按月付。Enterprise 多了角色权限、SCIM、审计日志、合规 API 和 HIPAA，但按年收席位费、最少 20 席，而且所有用量再按 API 价格另算。

## 1.25x 和 6.25x 是怎么来的

倍数只写在帮助中心：**标准席包含 1.25x Pro 的单次会话额度**，**高级席是 6.25x**，两者都另有跨全部模型的每周额度。定价页上那句「比标准席多 5 倍用量」就是 6.25 除以 1.25。

比倍数更该看清的是三条限制：

- **额度属于人，不属于团队。** 一个人撞上限不影响别人，没用完的额度也不能转给同事。
- **有些 Team 组织还带共享的每日/每周上限**，管的是全团队总用量。团队撞到共享上限时，个人额度还剩也得等重置。
- **每周额度在账号固定的重置时间清零**，不是从你第一条消息起算 5 小时。下一次重置时间在 Settings → Usage 里看。

![Claude 帮助中心：标准席是 Pro 单次会话额度的 1.25x，高级席是 6.25x](../../../assets/images/blog/claude-code-team-plan-pricing-2.png)

*Claude Help Center「What is the Team plan?」，2026-12-28 截图。*

## 没人明说的一点：每单位用量多少钱

把价格除以倍数，所有套餐落在同一个数上。Anthropic 卖的不是量的折扣，而是起点。

| 套餐 | 月付价 ÷ 倍数 | 年付价 ÷ 倍数 |
|---|---|---|
| Pro | $20.00 每 1x | $17.00 每 1x |
| Max | $20.00 每 1x | — |
| Ultra | $20.00 每 1x | — |
| Team 标准席 | $20.00 每 1x | **$16.00 每 1x** |
| Team 高级席 | $20.00 每 1x | **$16.00 每 1x** |

也就是说，$125 的高级席按单位用量算并不比 $100 的 Max 亏，都是 $20 每 1x，只是外面套了管理功能。Team 真正卖给团队的是集中账单、SSO、域名验证、用量分析、组织级 Skills 部署，以及 Google Drive、Gmail、Calendar、GitHub、Microsoft 365、Slack 的连接器。Anthropic 还写明 Team 内容默认不用于训练，组织可共享最多 $500/月的 Claude Platform API 额度。

但要注意最后这一条：这 $500 是平台 API 额度，不是 Claude Code 的预算。它不能拿去充「usage credits」——后者是管理员另开的一份按 API 原价预付的余额，带支出上限，两者不通。

## 五个人怎么算

- 5 个标准席月付：**$125** → 合计 6.25x Pro，每人 1.25x。
- 5 个标准席年付：**$100/月** → 同样额度，便宜 20%。
- 4 标准 + 1 高级月付：**$225** → 合计 8.75x，其中一人 6.25x。
- 5 个 Max 月付：**$500** → 合计 25x，一人一份，外加每月 $500 的 API 额度。

合计看着漂亮，但意义有限，因为重度用户借不到轻度用户的额度。如果团队里某个人每周都撞上限，做法是给那个人换高级席（或 5x 的 Max），而不是给团队多买几个标准席。

单个人需求超过 6.25x 之后，每 1x 的单价就不是唯一问题了：Max 到 6.25x 这边已经是 Team 高级席的天花板，再往上就是 $200 的 Ultra（每周 10x，验证账号无 5 小时限制）。

## 1 月 3 日之前的翻倍

从 2026 年 12 月 21 日太平洋时间 11:00 到 **2027 年 1 月 3 日太平洋时间 16:00**，Pro、Max、Ultra、Team 和按席位计费的 Enterprise 用量按一半计入 5 小时和每周额度。要求组织在 12 月 21 日 10:00（PT）前已创建。API 和 usage credits 不参与；Team 席位上只有高级席的 Fable 也按一半计。1 月 3 日一过，同样的活会吃掉两倍额度。

## 什么时候不值得买席位

**一个人用、或者断断续续用。** Team 最少 2 席，最便宜的 Team 入口是每月 $50 换 2.5x Pro。一个人写代码是阵发性的，通常 Max（$100，5x）或者干脆按 Token 付费更合适。

**用量波峰明显。** Claude Code 走中转是按 Token 计费，不按 5 小时窗口。Poixe AI 上 Claude Opus 5.6 是每百万 Token 输入 $3.20 / 输出 $16.00（官方价 $4 / $20，8.0 折），Sonnet 5.6 是 $1.60 / $8.00，Haiku 5.5 是 $0.08 / $0.40，缓存命中同样打 8 折。$5 起充，Anthropic Messages 协议的基础地址是 `https://api.poixe.com`（不带 `/v1`）。2026-12-28 当天 `/v1/models` 列出 188 个 ID。

我们自己这一个月测 Claude Code 的账单，一个活跃日平均在 API 上花掉约 $13——照这个数，$100 的 Max 席位大约 8 个活跃日就回本，前提是 5x Pro 的额度确实盖得住你的会话。小团队比较稳妥的搭配是：每人一个 Team 席位吃日常工作量，再备一把中转 Key 当溢出，别让谁在等重置的时候干停。

## 六个容易踩的坑

1. **价格按地区浮动。** 同一个定价页我们截了两次：2026-12-24 显示 Pro $22、Max $110、Ultra $220；2026-12-28 是 $20 / $100 / $200。做预算前先看自己账单页的币种和税。
2. **每月 API 额度 ≠ Claude Code 额度。** 那是给 Claude Platform 用的。
3. **标准席上 Fable 只能花 usage credits。** 高级席才有每周额度的 50%。
4. **150 席是上限。** 超了只能转 Enterprise：20 席起、按年、另按 API 价计用量。
5. **只有 Team 年付能做到每 1x $16**，而年付意味着一次付清。
6. **Team 的管理功能其实不多。** 角色权限、SCIM、审计日志、自定义数据保留在 Anthropic 自己的对比表里都是 Enterprise 才有的。

## 参考来源

- Claude 定价页：https://claude.com/pricing（2026-12-28 截图）
- Claude 帮助中心「What is the Team plan?」：https://support.claude.com/en/articles/9266767-what-is-the-claude-team-plan
- Claude 帮助中心「Holiday 2026 usage promotion」：https://support.claude.com/en/articles/19096155-holiday-2026-usage-promotion
- Claude 帮助中心 用量与长度限制：https://support.claude.com/en/articles/11647753-how-do-usage-and-length-limits-work
- Poixe AI 模型列表与价格：https://api.poixe.com/v1/models · https://backend.poixe.com/api/tool/price_v2（2026-12-28）
- Poixe AI 文档：https://docs.poixe.com
