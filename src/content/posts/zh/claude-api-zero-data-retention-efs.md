---
title: "Claude API 也能零数据保留了：Anthropic 把 EFS ZDR 开放给平台方，保什么、不保什么"
pubDatetime: 2026-12-18T02:01:00Z
modDatetime: 2026-12-18T02:01:00Z
description: "2026 年 12 月 17 日 Anthropic 把 Enterprise Frontier Safeguards 的零数据保留（ZDR）开放给 Claude Platform 上的开发商，公测阶段即可对自己的合资格客户提供：Anthropic 和云厂商都不留存、无人工审阅、不用于训练。三项保证、两种存储模式、资格条件，以及走中转 API 的人要注意什么。"
tags: [claude, api-security, data-retention, anthropic]
draft: false
ogImage: "../../../assets/images/blog/claude-api-zero-data-retention-efs-cover.png"
---

![Anthropic 官方对比图：传统 ZDR 与 EFS ZDR 的区别](../../../assets/images/blog/claude-api-zero-data-retention-efs-cover.png)

*Anthropic 的对比图：传统 ZDR 靠分类器逐条筛查请求；EFS ZDR 多了一层跨请求的自动化安全监控。图片：Anthropic，2026 年 12 月。*

2026 年 12 月 17 日，Anthropic 宣布把 [Enterprise Frontier Safeguards](https://claude.com/resources/articles/zero-data-retention-with-enterprise-frontier-safeguards)（EFS）的零数据保留（ZDR）开放给 Claude Platform 上的开发商：**在平台上做产品的人，现在可以把 ZDR 提供给自己的合资格客户**，目前是公测。此前 EFS ZDR 只覆盖一家公司内部使用 Claude；Blitzy、Grok Build、Harvey 这类合作伙伴之前在私有测试里把它带给自己的用户。

这个变化对「把 Claude 塞进产品里卖」的人意义不小：你的客户通常没法自己跟 Anthropic 签合同，他们问「我们的数据去哪了」，以前回答只能停在你的隐私政策上；现在可以挂上 Anthropic 的保证。

## 三项保证

按官方公告，EFS ZDR 提供：

- **零数据保留。** Anthropic 和云厂商都不留存你客户的数据。存储方（你的客户或你的公司）自己配置访问策略和审计日志，并用自己的密钥加密安全数据。
- **Anthropic 和云厂商都不做人工审阅。** 只有自动化安全监控和存储方能访问存下来的输入输出。
- **绝不用你的数据训练。** 输入输出只用于自动化安全监控，不用于模型或分类器训练。

输入输出的存储由客户或开发商自己提供，数据写进去之后，Anthropic 和云厂商都不再留副本。

## 传统 ZDR 与 EFS ZDR 差在哪

ZDR 过去靠分类器逐条筛查单个请求是否滥用。Anthropic 的说法是：真正有组织的攻击往往拆成很多条查询，单看每一条都可能无害。EFS 加的第二层叫**自动化安全监控**，专门找跨请求的滥用模式。

关键在于这层监控从哪读数据。EFS 下它分析的数据完全存放在你的客户或你的公司控制的设施里，不在 Anthropic 那边。监控发现风险后会生成一个 **Safety Case**，交给存储方去审阅，而不是交给 Anthropic。

![EFS ZDR 架构图：产品调用 Claude，安全数据写进客户或开发商自己的云存储](../../../assets/images/blog/claude-api-zero-data-retention-efs-2.png)

*EFS ZDR 里数据放在哪。Anthropic 只收到安全通信记录和监控元数据（风险分数、策略类别、记录 ID、案件状态、会话 ID、Safety Case 回复），永远拿不到输入、输出或摘录。图片：Anthropic。*

## 两种存储模式

| 模式 | 谁存安全数据 | 谁审 Safety Case | 谁拥有 EFS ZDR |
|---|---|---|---|
| 你的客户管 | 客户自己的云账号 | 客户团队审；你只能看到案件本身 | 你的客户 |
| 你管 | 你公司的云账号 | 你团队代客户审，能看到被标记的输入输出 | 你的公司 |

两种模式下，存储方都是在自己的账号里用 Amazon S3 或 Google Cloud Storage，存储和请求费用照常由云厂商计。在 Amazon Bedrock 和 Claude on Google Cloud（Google 托管）上，官方说明内容全程留在云边界之内。

## User Profile：把不同客户分开

想只给部分客户开 ZDR，就要在每个代客户发出的请求里带上 **User Profile**。这是你自己分配的 ID，不必包含客户真名，也不是必填项。你标出哪些客户合资格，把他们的流量路由到 EFS 工作区。

官方给的理由是：如果依据使用政策需要处理滥用，有 User Profile 就能只限制某一个客户，而不是整个组织。公司内部自用 Claude 不需要它。

## 资格与可用范围

- **双方都要合资格。** 你的公司和你的客户都要通过资格审查，文档在 `platform.claude.com/docs/en/manage-claude/user-profiles/check-eligibility`。
- **还没资格的话**，这些客户可以先在默认数据保留政策下使用 Claude，也可以登记意向或联系客户经理。
- **目前在哪能用**（公测）：原生 Claude Platform、Claude Platform on AWS、Amazon Bedrock、Claude on Google Cloud；Microsoft Foundry「即将支持」。部署可通过 Accenture、KPMG、PwC 等咨询合作伙伴。
- **规模说法**：Anthropic 称 EFS 是和 100 多家客户一起打磨的，其中包含四分之一的《财富》100 强；并点名 Claude Fable 5.2 是可用 EFS 的前沿模型之一。

## 如果你是通过中转 API 调 Claude

EFS ZDR 是 Anthropic 与 Claude Platform 上公司之间的合同条款，不是 API 参数，也不是 API Key 上的一个开关。如果客户根本不和 Anthropic 发生关系、中间还隔着一层代理，链路就变成：客户 → 你的产品 → 中转平台 → Anthropic。

Poixe AI 这类聚合平台本身就站在最后一跳：一把 Key 可以调 Claude 模型（2026 年 12 月 18 日模型列表里的 185 个模型中包含 `claude-fable-5`、`claude-fable-5-1`、`claude-opus-5` 等），按官方价 8 折计费。但这种情形下的数据保留条款，等于中转平台自己的政策加上它和上游谈的条款。2026 年 12 月 18 日查过 Poixe 的文档，没有公布 ZDR 或数据保留方面的条款。所以真遇到必须 ZDR 的合同，还是走 Claude Platform 直连、开通合资格的 EFS 工作区，才有一份能交给对方法务看的文件；不需要这份文件的项目，用中转就行。

## 参考来源

- Anthropic — Offer zero data retention with Enterprise Frontier Safeguards to your eligible customers（2026-12-17）：https://claude.com/resources/articles/offer-zero-data-retention-with-enterprise-frontier-safeguards
- Anthropic — Zero data retention with Enterprise Frontier Safeguards（产品页）：https://claude.com/resources/articles/zero-data-retention-with-enterprise-frontier-safeguards
- Claude Platform 文档 — EFS 资格检查：https://platform.claude.com/docs/en/manage-claude/user-profiles/check-eligibility
- Claude Platform 文档 — EFS 配置：https://platform.claude.com/docs/en/manage-claude/enterprise-frontier-safeguards/platforms
- Anthropic — 受覆盖模型的数据保留做法：https://support.claude.com/en/articles/15425996-data-retention-practices-for-covered-models
- Poixe 文档：https://docs.poixe.com/ · Poixe 模型列表：https://api.poixe.com/v1/models（2026-12-18 核对）
