---
title: "Claude Pro 有 API key 吗？Pro / Max / Ultra 的 API 额度、领取方法与 3 个坑（2026 年 12 月）"
pubDatetime: 2026-12-30T05:35:00Z
modDatetime: 2026-12-30T05:35:00Z
description: "没有。Anthropic 帮助中心原文：Pro（$20/月，年付 $17/月）不包含 Claude Console 的 API 用量。Max 每月送 $100 API 额度、Ultra $200、Team 标准席 $20（合并上限 $500），而且这些额度都不给 Claude Code 用。领取步骤、过期规则，以及 $100 按 8.0 折能买多少 Opus 5.6 token。"
tags: [claude, api-key, claude-code, api-pricing, anthropic]
draft: false
ogImage: "../../../assets/images/blog/claude-pro-api-cover.png"
---

![Claude 帮助中心「What is the Pro plan?」页面](../../../assets/images/blog/claude-pro-api-cover.png)

*Anthropic 帮助中心「What is the Pro plan?」原文（2026-12-30 截取）。Key benefits 下方的 Note 就是多数人漏看的那句：「The Pro plan does not include API usage through the Claude Console.」*

**Claude Pro 有 API key 吗？**没有。Pro 是 $20/月（年付折合 $17/月），买的是聊天用量、高峰期优先访问和 Claude Code 使用权，不含任何 API 用量，也不发 API key。Anthropic 帮助中心的原话是：「The Pro plan does not include API usage through the Claude Console.」想要 API，就得单独开 Console 账号、单独按量付费。

不过问题没这么简单：不同档位待遇不同，带额度的档位有领取条件，而大家最想用额度付的那个东西——Claude Code——被明确排除在外。

## 各档位到底含什么

| 档位 | 月费（USD） | 每月 Claude API 额度 | Claude Code |
|---|---|---|---|
| Free | $0 | 无 | 无 |
| Pro | $20（年付 $17） | 无 | 有，走套餐用量限制 |
| Max | $100 | **$100** | 有 |
| Ultra | $200 | **$200** | 有 |
| Team | 按席位 | **标准席 $20 / 高级席 $100**，合并后上限 $500 | 有 |

Max 和 Ultra 是改过名的：Max 原名 Max 5x，Ultra 原名 Max 20x（Anthropic 的 Ultra 帮助页写着「The Max 20x plan is now called the Ultra plan」）。Free、Pro、Enterprise 三个档位不在赠送额度之列。

API key 在 **Claude Console**（`platform.claude.com`）里创建，它和 claude.ai 账号是两个独立产品：可以用同一个邮箱注册，但账号独立运作，API 费用单独结算。

![Claude Platform 文档：Max / Ultra / Team 的每月 API 额度](../../../assets/images/blog/claude-pro-api-2.png)

*Claude Platform 文档页（2026-12-30 截取）：额度覆盖 Claude API、Managed Agents、Agent SDK 和 Playground，不覆盖 Claude Code。*

## 每月额度覆盖什么、不覆盖什么

| 产品 | 能否用月度额度支付 |
|---|---|
| Claude API、Managed Agents、Agent SDK、Playground | 可以 |
| **Claude Code** | **不可以** |
| Claude 应用里的额外用量 | 不可以 |
| Bedrock / Google Cloud / Microsoft Foundry 上的 Claude | 不可以 |

领取和保留条件：

- **资格**：Max、Ultra、Team；新订阅要等 7 天。
- **领取**：claude.ai → Settings > Billing（Team 在 Organization settings > Billing）→ API credits → 关联一个 Console 组织。Console 侧需要 Admin 或 Billing 权限。
- **一对一绑定**：一个套餐只能绑一个组织，一个组织只能接一个套餐；改绑要找客服。
- **过期**：每个计费周期结束就清零，不结转。额度在 Console 账单页的「Promotional credits」里能看到。
- **等级**：绑定组织至少升到 Start 档，月额度超过 $200 的升到 Build 档。

### 第一个坑：额度不能付 Claude Code

如果组织里只有这笔赠送额度，又把 Claude Code 指向它的 API key，会直接报：

```text
Credit balance too low · Add funds: https://platform.claude.com/spending/billing
```

用套餐本身登录 Claude Code，走的才是套餐用量限制。这笔钱是给 API 应用、Managed Agents、Agent SDK 和 Playground 的。另外别和 **usage credits** 混淆——那是付费套餐另外买的按量余额，用来顶 Claude 应用里的额外用量，按 API 标准价计费，和 API 额度是两本账。

## $100 额度能买多少 token

官方列表价来自 Claude Platform 价格页；右两列是按 Poixe AI 的官方价 8.0 折算的：

| 模型 | 列表价 输入/输出（每百万 token） | 8.0 折 | $100 额度可买输出 token（列表价） | 按 8.0 折 |
|---|---|---|---|---|
| Opus 5.6 | $4 / $20 | $3.20 / $16 | 5.0M | 6.25M |
| Sonnet 5.6 | $2 / $10 | $1.60 / $8 | 10.0M | 12.5M |
| Haiku 5.5 | $0.10 / $0.50 | $0.08 / $0.40 | 200M | 250M |

缓存读取同样是 5% 的比例：Opus 5.6 列表价 $0.20、8.0 折 $0.16；Sonnet 5.6 $0.10 / $0.08。一次 5 万输入、1.5 万输出的编码会话，Opus 5.6 按列表价是 $0.50，8.0 折是 $0.40——也就是说 $100 按列表价能跑 200 次，走中转能跑 250 次。

## 想要一个 API key，有三条路

1. **Console 预付费**：不用订阅，在 `platform.claude.com` 建 key、充额度，按列表价付费。
2. **套餐额度**：Max 每周期 $100、Ultra $200。适合本来就在付费的人，但要接受 7 天等待、不结转、不给 Claude Code 用。
3. **中转**：Poixe AI 在 `https://api.poixe.com` 提供 Anthropic Messages 协议（注意不带 `/v1`），OpenAI 兼容的 Chat Completions 在 `https://api.poixe.com/v1`，按官方价 8.0 折计费，$5 起充；一个 key 覆盖全站目录（2026-12-30 拉 `/v1/models` 为 188 个模型 ID）。Claude Code 只需两行环境变量：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=<your-poixe-token>
```

**速答**：Pro 账号不能当 API key 用（Console 是独立账号）；Max 的 $100 额度不能付 Claude Code；额度不结转；额度不能用在 Bedrock 或 Google Cloud 上，只能在绑定的 Console 组织里走 Claude API。如果你本来就要按量买 token，Pro 那 $20 换不到任何 API 额度——同样 $20 按 8.0 折可以买 2.5M 的 Sonnet 5.6 输出 token。

## 参考来源

- Claude 帮助中心，[What is the Pro plan?](https://support.claude.com/en/articles/8325606-what-is-the-pro-plan)（2026-12-30 访问）
- Claude 帮助中心，[Why is Claude API usage billed separately from my paid Claude plan?](https://support.claude.com/en/articles/9876003-why-is-claude-api-usage-billed-separately-from-my-paid-claude-plan)
- Claude 帮助中心，[Can I have a Claude account and a Console account?](https://support.claude.com/en/articles/8987223-can-i-have-a-claude-account-and-a-console-account)
- Claude 帮助中心，[Monthly API credits for Max, Ultra, and Team plans](https://support.claude.com/en/articles/17154008-monthly-api-credits-for-max-ultra-and-team-plans)
- Claude 帮助中心，[What is the Ultra plan?](https://support.claude.com/en/articles/17728952-what-is-the-ultra-plan)
- Claude Platform 文档，[API credits for Max, Ultra, and Team plans](https://platform.claude.com/docs/en/about-claude/api-credits-for-subscribers)
- Anthropic，[Claude 定价页](https://claude.com/pricing)
- Poixe AI，[价格页](https://poixe.com/pricing) 与 [文档](https://docs.poixe.com/) — 官方价 8.0 折、$5 起充、三协议；`/v1/models` 于 2026-12-30 拉取（188 个 ID）
