---
title: "Claude 用量翻倍到 1 月 3 日：12 月 24 日的额度重置别忘了，谁有资格、API 为什么不算（2026 年 12 月）"
pubDatetime: 2026-12-21T21:10:00Z
modDatetime: 2026-12-21T21:10:00Z
description: "2026 年 12 月 21 日至 2027 年 1 月 3 日，Claude Pro、Max、Ultra、Team 与按席位 Enterprise 套餐用量最多翻倍：用量只按一半计入 5 小时和每周限额。免费的额度重置（limit reset）必须在 12 月 24 日 23:59（太平洋时间）前用掉；活动不含 API、usage credits、Bedrock、Google Cloud 和 Microsoft Foundry；Fable 在 Pro 上仍走 credits。附时间表、资格表与 API 价格对照。"
tags: [claude, claude-code, claude-usage-limit, anthropic, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/claude-holiday-2x-usage-2026-cover.png"
---

![Claude 官方帮助中心 Holiday 2026 usage promotion 页面，显示 12 月 21 日至 1 月 3 日的时间与资格规则](../../../assets/images/blog/claude-holiday-2x-usage-2026-cover.png)

*Claude 官方帮助中心的 2026 假日用量促销页面（2026-12-22 截图）。[来源：support.claude.com](https://support.claude.com/en/articles/19096155-holiday-2026-usage-promotion)。*

如果你在搜「Claude 用量限额」「Claude 额度重置」，先说结论：**2026 年 12 月 21 日 11:00 至 2027 年 1 月 3 日 16:00（太平洋时间）**，符合条件的付费套餐用量最多翻倍，因为用量**只按一半**计入 5 小时和每周限额。老订阅用户大多还会获得**一次免费额度重置**，但必须在**太平洋时间 12 月 24 日 23:59 前**用掉——这是假期里最容易错过的截止时间。API 明确不在活动范围内。

## 关键时间（太平洋时间 vs 北京时间）

| 太平洋时间 | 北京时间 | 发生什么 |
|---|---|---|
| 12 月 21 日 10:00 | 12 月 22 日 02:00 | 资格分界线：账号或组织在此之前创建才算 |
| 12 月 21 日 11:00 | 12 月 22 日 03:00 | 2 倍用量开始（自动生效，无需报名） |
| 12 月 24 日 23:59 | 12 月 25 日 15:59 | 免费额度重置过期作废 |
| 2027 年 1 月 3 日 16:00 | 2027 年 1 月 4 日 08:00 | 用量恢复按原速度计数 |

## 「2 倍用量」到底怎么算

官方帮助页把机制写得很细，但很容易看错：

- 活动期间，你用的量**只按一半计入** 5 小时和每周限额，也就是同样的限额能撑两倍时间。
- 活动开始时**限额不会自动重置**。已经用掉的量仍留在用量条上，之后从那里开始按一半速度填充；如果你已经到顶，照常按原规则重置。
- **已验证的 Ultra 账号**本来就没有 5 小时限额，所以优惠只作用在每周限额上。
- 如果你开了 **usage credits**，到限额时系统可能不提供重置；仍可在网页、桌面或手机的 **Settings > Usage** 里查看。

## 谁有资格，谁被排除

| 套餐 | 2 倍到 1 月 3 日 | 免费重置（12 月 24 日前） | 说明 |
|---|---|---|---|
| Pro | 有 | 有 | Fable 仍走 usage credits |
| Max | 有 | 有 | Fable 同样减半；多 1 个访客通行证 |
| Ultra | 有 | 有 | 已验证 Ultra 只作用于每周限额；多 2 个通行证 |
| Team | 有 | 有，按分界线前新增的席位 | 高级席位 Fable 减半 |
| 按席位 Enterprise | 有 | 有，HIPAA 组织除外 | 高级席位 Fable 减半 |
| 免费版、按用量 Enterprise、HIPAA Enterprise、政府/公立学校/公立大学 Enterprise | 无 | 无 | 不参加 |

资格看的是**账号或组织创建时间**：个人账号（Pro / Max / Ultra）或 Team / Enterprise 组织必须在**太平洋时间 2026 年 12 月 21 日 10:00 之前**存在。满足这一条，即使在活动期间才订阅或加入也算。App Store 和 Google Play 订阅同样包含。

两个小字条款值得留意：在 Pro、Max、Ultra 之间切换不影响资格，但分界线之后转成 Team 套餐可能会失去优惠；另外 Anthropic 可能提前对新订阅者关闭活动，或排除被标记为疑似滥用的账号。

## 12 月 24 日的免费重置：清掉什么

免费**额度重置（limit reset）**只给在**太平洋时间 12 月 21 日 10:00 之前**开始的套餐和新增的席位，必须在**太平洋时间 12 月 24 日 23:59** 前使用，入口在网页、桌面、手机的 **Settings > Usage**。

使用后会同时清空 5 小时和每周的已用量（包括 Fable），且不会改变你原本的重置时间。它一旦过期就失效；HIPAA 组织没有；降级到更小套餐后无法使用；在 Team 套餐之间迁入迁出、或套餐到期后重新购买，都可能失去它。

## 2 倍用在哪：Claude Code 可以，API 不行

优惠跟着**套餐限额**走，所以覆盖网页、桌面、手机上的 Claude，**以及 Claude Code**。这大概是多数人真正关心的部分：假期里用订阅跑 Claude Code，同一条每周用量条能撑更久。

它**不适用**于：

- **API**，以及 usage credits 或其他 credits；
- 通过 **Amazon Bedrock、Claude Platform on AWS、Google Cloud、Microsoft Foundry** 使用 Claude 或 Claude Code 的情况。

## 关于 Fable：Pro 上仍要花 credits

如果你用 Fable（`claude-fable-5-2`，官方价 $8/$40），活动按席位区分：**Max、Ultra 以及 Team / 按席位 Enterprise 的高级席位**，Fable 用量同样减半；**Pro 和标准席位**上 Fable 仍然消耗 usage credits，而这部分 credits 不在活动范围内。

## 访客通行证和贴纸

订阅满 **31 天**、在网页端付款、且不在欧盟、英国、瑞士、挪威、冰岛、列支敦士登、韩国、巴西、以色列、印度、印尼扣费的 Max 用户多 **1 个访客通行证**，Ultra 多 **2 个**。每个通行证给一位从没付费过的朋友 7 天 Pro；对方之后付费，你能拿到 $10 usage credits（一年过期）。另外 Claude Code 的假日信里还有免费贴纸包，Pro / Max / Ultra / Team（含试用和新订阅）都能领，在 Brilliant 下单，截止 2027 年 1 月 3 日，送完为止。

## 如果 2 倍还是不够：走 API

最明显的缺口：年底赶工、每周限额先见顶时，2 倍优惠帮不上忙。API 完全不参与这个活动，因为 API 是按 Token 计费，不占套餐限额。Poixe AI 上所有在架模型按官方价乘 **0.8** 计费，**$5 起充**，2026-12-22 实测 `GET https://api.poixe.com/v1/models` 返回 **186 个模型 ID**（按官网免费页口径其中约 **106 个免费**）。

| Poixe 在架模型 | 官方价（输入 / 输出，每百万 Token） | Poixe 8 折后 | 缓存读取 |
|---|---|---|---|
| `claude-sonnet-5-5` | $2 / $10 | **$1.60 / $8.00** | $0.16 |
| `claude-opus-5-5` | $4 / $20 | **$3.20 / $16.00** | $0.16 |
| `claude-haiku-5-5` | $0.10 / $0.50 | **$0.08 / $0.40** | $0.008 |
| `claude-fable-5-2` | $8 / $40 | **$6.40 / $32.00** | $0.16 |

截至该日期，Poixe 模型列表里还没有 Claude Sonnet 5.6 和 Opus 5.6，现在能直接调的是 5.5 这一代。

Claude Code 用的 Anthropic 兼容入口是 `https://api.poixe.com`（**不带** `/v1`）：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=$POIXE_API_KEY
claude --model claude-sonnet-5-5
```

如果套餐限额在一周中间用满、重置也用掉了，这就是后备方案：同样的 Claude 模型，按 Token 计费，没有 5 小时和每周的条。2 倍优惠和重置都会在 1 月初结束，8 折不会。

![Claude 帮助页 How does it work / Where does it apply 两节，写明活动不适用于 API、usage credits，以及 Bedrock、Google Cloud、Microsoft Foundry](../../../assets/images/blog/claude-holiday-2x-usage-2026-2.png)

*官方帮助页「Where does it apply?」原文：It doesn't apply to the API, usage credits or other credits.*

## 参考来源

- [Claude Support：Holiday 2026 usage promotion](https://support.claude.com/en/articles/19096155-holiday-2026-usage-promotion)（资格、重置、访客通行证与 Fable 规则均引自此页）
- [Anthropic 公告：Claude Opus 5.6 与 Claude Sonnet 5.6](https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6)
- [Claude 限额重置说明](https://support.claude.com/en/articles/17007452-what-is-a-limit-reset)
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 `https://backend.poixe.com/api/tool/price_v2`（2026-12-22 查询）、[Poixe 价格页](https://poixe.com/pricing)
