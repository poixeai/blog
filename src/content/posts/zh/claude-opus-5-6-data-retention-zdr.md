---
title: "Claude Opus 5.6 要求留 30 天数据：签了 ZDR 的公司还剩哪些例外（2026 年 12 月）"
pubDatetime: 2026-12-31T12:30:00Z
modDatetime: 2026-12-31T12:30:00Z
description: "Anthropic 在 12 月 21 日发布 Claude Opus 5.6 时，把它加进了 Covered Models：提示词和输出默认保留 30 天，除非你的组织符合零数据留存（ZDR）的豁免条件。这篇把规则本身、调用会遇到的 400 报错、Legacy ZDR 与 EFS 的差别、以及 Bedrock / Google Cloud 上的开关都讲清楚。"
tags: [anthropic, claude, api, compliance]
draft: false
ogImage: "../../../assets/images/blog/claude-opus-5-6-data-retention-zdr-cover.png"
---

![Anthropic 官方文档：Covered Models 要求 30 天数据留存](../../../assets/images/blog/claude-opus-5-6-data-retention-zdr-cover.png)

*Anthropic 文档「API and data retention」里的 Model-specific data retention requirements 一节，截图于 2026 年 12 月 31 日。*

12 月 30 日，The Decoder 的标题是[《Anthropic limits Zero Data Retention for businesses using Claude Opus 5.6》](https://the-decoder.com/anthropic-limits-zero-data-retention-for-businesses-using-claude-opus-5-6)。规则本身比这篇报道早九天：**Claude Opus 5.6 在 12 月 21 日发布时**，更新日志的发布公告里就带了一句——「Claude Opus 5.6 要求 30 天数据留存，除非你的组织有资格在零数据留存（ZDR）下使用它」。

所以这不是本周新宣布的政策，也不是「ZDR 没了」。这是一份按模型列的名单，Anthropic 称里面的模型为 **Covered Models**，目前只有这几条：

- Claude Fable 5.2、Claude Fable 5.1、Claude Fable 5
- Claude Mythos 5.2、Claude Mythos 5.1、Claude Mythos 5
- **Claude Opus 5.6**

Claude Opus 5.5 不在名单里，这也是为什么所有讲这件事的文章最后都补一句「或者留在 5.5」。

## 谁真的受影响

只有本来就有零数据留存协议的组织，以及那些在云平台上需要手动打开留存开关的人。Anthropic 文档写得很直白：**「使用标准数据留存的 Claude API 组织已经满足 30 天要求」**。也就是说多数按量付费的 API key 完全感觉不到变化——报错只会出现在一个签了 ZDR 的组织去调 `claude-opus-5-6` 的时候。

![Anthropic Opus 5.6 迁移指南：30-day data retention is required, except for eligible organizations](../../../assets/images/blog/claude-opus-5-6-data-retention-zdr-2.png)

*Opus 5.6 迁移指南里「30-day data retention is required, except for eligible organizations」一节，截图于 2026 年 12 月 31 日。*

| 你的安排 | 能不能调 Opus 5.6 | 要做什么 |
| --- | --- | --- |
| 标准数据留存 | 能 | 什么都不用改 |
| Enterprise Frontier Safeguards（EFS）ZDR，beta | 能 | 开通 EFS，30 天的安全数据落在你自己的云存储桶里 |
| Legacy ZDR，且确认有资格 | 能 | 让客户团队确认资格（如果你的产品允许终端用户直接提示模型，还要接受 Platform ZDR 条款） |
| Legacy ZDR，没资格 | 只有打开留存才能调 | 给某一个 workspace 打开 30 天留存，或者继续用 Opus 5.5 |

## 会看到的报错

在 Claude API 上，不满足要求的请求会返回 400：

```json
{
  "type": "error",
  "error": {
    "type": "invalid_request_error",
    "message": "In order to access this model, your organization or workspace must have data retention enabled."
  }
}
```

Mythos 系列不一样，返回的是 **404 `not_found_error`**——而 404 也可能只是你没有该模型权限。文档建议先找客户团队确认权限，再去打开留存，不然就是在查错方向。

## 那 30 天里到底留什么

留存政策最初是为 Fable 和 Mythos 写的，2026 年 6 月 9 日生效，Opus 5.6 是被加进去的。凡是被归于 Covered Model 的请求，提示词和输出保留 30 天，作用是让分类器能跨多条请求看整体——文档举的例子是 Best-of-N 越狱（几百条只改一点的提示词）和持续多日的滥用。自动系统标记之后，一小批授权员工可以查看日志，每次访问都会写进审查员改不了的操作记录。30 天后数据自动删除，被标记的或法律要求保留的除外（被标记内容最多留 2 年）。文档里还有一句常被忽略：「留存的数据**绝不会**在你没有明确许可的情况下用于模型训练。」

两个常见的坑：

- **这个开关是按 workspace 生效的，而且覆盖该 workspace 里的所有模型**，不只 Covered Models。为了用 Opus 5.6 打开 30 天留存后，必须留在 Legacy ZDR 下的业务要放在另一个 workspace 里。
- **默认 workspace 也会被覆盖。** 不选 workspace 就登录的 App 会回落到默认 workspace，在那里打开留存，这些请求也会一并留存。

## 云平台上是另一套开关

在 Amazon Bedrock 上，如果数据留存是关的、账号或项目也没确认 ZDR，调 Opus 5.6 会**直接报错，直到你把留存打开**——而且之前为别的模型（比如 Fable）开的留存，同样会作用到 Opus 5.6。在 Claude Models on Google Cloud（Google managed）上，请求会返回 **403**，直到开启数据共享；获批以 ZDR 使用该模型的项目除外。Claude in Microsoft Foundry 的留存设置则在 Foundry 那边，不在 Anthropic Console。

还有一条硬提醒：**别把 PHI 发到 EFS 的 workspace。** EFS 不是 HIPAA 合格服务，不在你的 BAA 覆盖范围内。要带着 PHI 用 Opus 5.6，需要单独配置 HIPAA-ready 组织。

## 只是想试一试 Opus 5.6

普通按量付费的 key 什么都不用改。官方标价是输入每百万 token 4 美元、输出每百万 token 20 美元（[更新日志](https://platform.claude.com/docs/en/release-notes/overview)）。在 [Poixe AI](https://poixe.com/pricing) 上，同一个模型以 `claude-opus-5-6` 上线，8 折后约 3.2 美元输入、16 美元输出每百万 token，缓存读取 0.16 美元；`/v1/models` 里此时有 188 个模型 ID（2026 年 12 月 31 日核对），$5 起充，一个 key 走 `https://api.poixe.com/v1`。

对企业采购者多说一句：ZDR 是你所在组织和 Anthropic 之间的协议，按组织开通，不会随着流量走。如果你们签的合同里写了 ZDR 承诺，在把一个允许终端用户直接提示的产品接到 Opus 5.6 之前，最好先跟客户团队确认哪一套安排覆盖你实际走的这条链路。这些 400 里最常见的错不是少配了一个参数，而是默认「2025 年签的 ZDR 协议会自动覆盖 2026 年 12 月发布的模型」。

## 参考来源

- [Claude Platform 更新日志，2026 年 12 月 21 日](https://platform.claude.com/docs/en/release-notes/overview) — Opus 5.6 发布、$4 / $20 每百万 token、30 天留存要求
- [API and data retention — Model-specific data retention requirements](https://platform.claude.com/docs/en/manage-claude/api-and-data-retention#model-specific-data-retention-requirements) — Covered Models 名单、400 报错内容、Legacy ZDR 资格、workspace 级开关
- [Claude Opus 5.6 迁移指南 — 30-day data retention is required](https://platform.claude.com/docs/en/models/opus-5-6/migration-guide#data-retention) — 各安排分别要做什么、Bedrock 与 Google Cloud 的行为
- [Data retention practices for Covered Models](https://privacy.claude.com/en/articles/15425996-data-retention-practices-for-covered-models) — 政策 2026 年 6 月 9 日生效、30 天、自动删除、被标记内容最多 2 年
- [Enterprise Frontier Safeguards 概览](https://platform.claude.com/docs/en/manage-claude/enterprise-frontier-safeguards/overview) — EFS ZDR、Sealed Safety Data 存在你自己的桶里、不属于 HIPAA 合格服务
- [The Decoder，2026 年 12 月 30 日](https://the-decoder.com/anthropic-limits-zero-data-retention-for-businesses-using-claude-opus-5-6) — 让「ZDR 结束」这个说法传开的报道，以及 Anthropic 解释为什么要留存的引文
- Poixe AI：2026 年 12 月 31 日核对 `https://api.poixe.com/v1/models` 与 `https://backend.poixe.com/api/tool/price_v2` —— `claude-opus-5-6` 输入 $4 / 缓存 $0.2 / 输出 $20 每百万 token，折扣系数 0.8（8 折）
