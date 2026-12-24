---
title: "Claude usage credits 是什么：按官方价计费、可以设上限、12 个月过期，Claude Code 的 /fast 为什么只扣它（2026 年 12 月）"
pubDatetime: 2026-12-24T11:15:00Z
modDatetime: 2026-12-24T11:15:00Z
description: "usage credits 是 Claude Pro / Max / Ultra 套餐的超额按量付费额度：按官方 API 价计费、可以设每月上限、2026 年 12 月 7 日之后买的 12 个月过期。讲清楚它在 Claude Code 里怎么用、/fast 为什么只从它扣钱，以及什么时候直接用 API key 更便宜。"
tags: [claude, usage-credits, claude-code, 价格, anthropic]
draft: false
ogImage: "../../../assets/images/blog/claude-usage-credits-cover.png"
---

![Claude 帮助中心文章「Manage usage credits for paid Claude plans」](../../../assets/images/blog/claude-usage-credits-cover.png)

Claude 的付费套餐都有一条硬线：每 5 小时重置一次的会话额度、每周额度，Max 和 Ultra 还额外有一个 Fable 的周额度。usage credits（超额用量额度）就是这条线的出口——一个可选的按量付费余额，用满套餐额度后接手，按官方 API 价计费。

它也是订阅里最容易被误读的部分，因为有两个名字很像的东西，实际互不相通。

## usage credits 是什么，不是什么

usage credits 只针对个人的 **Pro、Max、Ultra** 套餐（Team 和 Enterprise 有各自的版本）。打开开关之后，你撞上套餐上限时 Anthropic 不会打断你，而是继续按 API 标价接单。

它**不是** Max 和 Ultra 里那个「每月 API credits」——那是给 Claude Platform 用的。Claude 帮助中心写得很清楚：每月 API credits 不能抵扣 Claude、Claude Code 或 Claude Cowork 里的 usage credits。它也不算在订阅费里：usage credits 会作为额外费用单独出现在账单上。

## 底下那几层额度

| 项目 | 规则 |
|---|---|
| 会话额度 | 每 5 小时重置（多数付费套餐） |
| 每周额度 | 每周重置一次 |
| Ultra | 只有周额度——已验证的 Ultra 账号没有 5 小时限制 |
| Max / Ultra 的 Fable | 单独的周额度；Pro 上 Fable 要用 usage credits 付费 |

开着 usage credits 撞上限时，下一个请求直接走额度。你可能还会看到一瞬「即将达到上限」的提示，请求真的走到 credits 之后会变成 **「Now using credits」**。套餐本身的额度照常按周期重置，用量会一直继续，直到触到你设的每月支出上限，或者余额用完。

## 怎么开

1. claude.ai 里进 **Settings → Usage**。
2. 打开 **Usage credits** 开关，绑好支付方式。
3. 用 **Adjust limit** 设每月支出上限，或选「Set to unlimited」。
4. 点 **Buy usage credits** 买额度——确认前会显示这批额度的过期时间。
5. 可选开启 **auto-reload**（只在网页端；手机 App 能买额度、设上限，前提是当地支持内购）。

Claude Code 里的快捷命令是 `/usage-credits`，它会打开同一个设置页。注意它只在用 `/login` 登录 claude.ai 订阅时可用，用 API key 认证时没有这个命令。`/usage` 会多出一行 usage credits，显示本月已花多少、对照你设的上限；没设上限时显示 `Unlimited`。如果你撞上了支出上限但余额还有额度，在终端里跑 `/rate-limit-options` 就能调高或取消上限。

## 价格

usage credits 按 Anthropic 官方标价计费。下表左边是官方价，右边是 Poixe AI 的 8.0 折（缓存读取也一起折），价格核对日期 2026-12-24。

| 模型 | 官方 输入 / 输出 | 缓存读取 | Poixe AI 输入 / 输出 |
|---|---|---|---|
| Claude Opus 5.6 | $4 / $20 | $0.20 | $3.20 / $16.00 |
| Claude Sonnet 5.6 | $2 / $10 | $0.10 | $1.60 / $8.00 |
| Claude Haiku 5.5 | $0.10 / $0.50 | $0.01 | $0.08 / $0.40 |
| Claude Fable 5.2 | $8 / $40 | $0.20 | $6.40 / $32.00 |

单位都是每百万 token。最后一列不是 Anthropic 给的折扣，而是另一个接入口。

![Claude 个人套餐定价页：Free、Pro 每月 $22、Max $110、Ultra $220，Pro 卡片上写着「Fable, paid with usage credits」](../../../assets/images/blog/claude-usage-credits-2.png)

*claude.com/pricing，截图于 2026-12-24：Pro 月付 $22（年付折合 $18.34/月）、Max $110、Ultra $220。只有 Pro 卡片提到 usage credits；Max 和 Ultra 每月那 $100／$200 API credits 不能拿来抵扣它。*

## Claude Code 的 fast mode 为什么只扣 usage credits

fast mode（`/fast`）把每 token 单价翻倍，换最多 2.5 倍的速度。官方文档写明：在订阅套餐上，fast mode **只从 usage credits 扣费**——即使套餐本身的额度还没用完，`/fast` 也是直接吃 credits 余额。没开 usage credits 时，`/fast` 会回一句「Fast mode requires usage credits」。

文档里还有第二个坑：新的终端、VS Code 和 Agent SDK 会话会先跑在 Opus 5.5 的 fast mode 价上，直到你手动选 Opus 5.6；而选了 Opus 5.6 之后，它以标准速度运行，但 `/fast` 仍然显示 **ON**。所以如果你在意 fast mode，先确认当前模型，别默认开关在替你做决定。（完整的 fast mode 价格表和「fast 与 standard 各自一套缓存」的坑，见我们之前的 [Fast mode API 定价](https://poixeai.github.io/blog/posts/zh/fast-mode-api-pricing-2026/)。）

## 过期与退款

- **过期**：**2026 年 12 月 7 日**（含）之后买的额度，购买后 12 个月过期——一次性购买、额包和 auto-reload 都一样；之前买的不设过期。
- **退款**：买了不退，退订或删账号也不退。例外是 Anthropic 直接卖的额度：原地升级到 Team、把个人账号并入组织、或者用 Start fresh 关闭账号时会退。
- **退订**：余额留在账号里，但只有套餐有效时才能用。
- **删除账号**：剩余额度作废。

## 什么时候直接用 API key 更便宜

Claude Code 用 API key 跑，就没有订阅、也就没有 usage credits，更没有被 5 小时节奏卡住的问题。走 Poixe AI 这类中转按 token 付费，8.0 折，$5 起充：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
```

临界点很好算。用 Sonnet 5.6，一个月 3000 万输入加 500 万输出 token，官方标价是 $110（正好一个 Max 档），在 Poixe AI 8.0 折是 **$88**。如果你每个月既交 Max 又经常往 usage credits 里充值，那部分溢出改成 API token 更便宜。如果你很少碰到上限、还会用 Claude 聊天、Projects 或 Cowork，订阅更值——记得设个支出上限，别让超额账单突然砸过来。

## 参考来源

- Claude 帮助中心，Manage usage credits for paid Claude plans：https://support.claude.com/en/articles/12429409-extra-usage-for-paid-claude-plans
- Claude Code 文档，Manage costs effectively（/usage、/usage-credits、/rate-limit-options）：https://code.claude.com/docs/en/costs
- Claude Code 文档，Speed up responses with fast mode：https://code.claude.com/docs/en/fast-mode
- Claude 定价页，核对日期 2026-12-24：https://claude.com/pricing
- Anthropic，Claude pricing reference：https://platform.claude.com/docs/en/about-claude/pricing
- Poixe AI，Claude Code 接入文档：https://docs.poixe.com/en/use-cases/code/claude-code
- Poixe AI 价格页（8.0 折、$5 起充）：https://poixe.com/pricing
