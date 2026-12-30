---
title: "Claude API 数据留存：Opus 5.6 的 30 天规则、400 报错，以及谁还能拿到零留存 ZDR（2026 年 12 月）"
pubDatetime: 2026-12-30T04:20:00Z
modDatetime: 2026-12-30T04:20:00Z
description: "2026-12-21 Anthropic 把 Claude Opus 5.6 列为 Covered Model，prompt 和输出默认留存 30 天；旧的零留存（ZDR）协议不会自动覆盖它，不符合资格的请求直接返回 400 invalid_request_error。七个 Covered Model 清单、报错原文、按 workspace 打开 30 天留存的步骤、Claude Code 的规则，以及走中转时这套规则跟你有没有关系。"
tags: [claude, api-security, data-retention, anthropic, zero-data-retention]
draft: false
ogImage: "../../../assets/images/blog/claude-api-data-retention-cover.png"
---

![Claude Platform 文档里的 Covered Models 列表：Fable 5.x、Mythos 5.x 与 Opus 5.6](../../../assets/images/blog/claude-api-data-retention-cover.png)

*Claude Platform 文档（2026-12-30 截图）：需要 30 天留存的 Covered Model 清单，以及在零留存下使用它们的两种方式。*

如果你是因为升到 Opus 5.6 之后开始查 **Claude API 数据留存（data retention）** 的，先说结论：**2026 年 12 月 21 日**，Anthropic 把 **Claude Opus 5.6** 定为 **Covered Model**。这意味着发往 `claude-opus-5-6` 的提示词和输出默认要**留存至少 30 天**，而之前覆盖 Opus 5.5 的零留存（ZDR）协议**不会自动**覆盖它——不符合资格的 ZDR 组织直接收到 **400 `invalid_request_error`**，不是悄悄回退成「保留 30 天」。

The Information 在 [12 月 29 日](https://www.theinformation.com/articles/anthropics-new-data-policy-opus-model-sparks-backlash)报道说，这条政策引起了企业客户抱怨：一些软件公司对自家客户承诺过「不留存」，现在一升级模型就打破了承诺。下面按官方文档逐条拆。

## 哪些模型要留 30 天

[Covered Models 支持页](https://support.claude.com/en/articles/15425695-covered-models)列了七个模型，政策自 **2026 年 6 月 9 日**起生效，每个模型按被点名的日期加入：

| 模型 | 列入日期 | 状态 |
|---|---|---|
| **Claude Opus 5.6** | 2026-12-21 | 正式可用 |
| Claude Mythos 5.2 | 2026-11-09 | 限量可用 |
| Claude Fable 5.2 | 2026-11-09 | 正式可用 |
| Claude Mythos 5.1 | 2026-08-31 | 限量可用 |
| Claude Fable 5.1 | 2026-08-31 | 正式可用 |
| Claude Mythos 5 | 2026-06-09 | 限量可用 |
| Claude Fable 5 | 2026-06-09 | 正式可用 |

其余模型（Opus 5.5、Sonnet 5.6、Sonnet 5.5 及更早）照旧按你现有的协议和留存设置走。Opus 5.6 是第一个被列进去的 Opus，所以比之前 Fable / Mythos 几次上线动静都大。

## 「留 30 天」到底留什么

来自 [Covered Models 留存政策](https://support.claude.com/en/articles/15425996-data-retention-practices-for-covered-models)：

- **最低 30 天**。提示词和输出会保留，30 天后自动删除——除非被自动化风控系统标记，或法律要求保留。
- **被标记的会话最多留 2 年**。[API 留存文档](https://platform.claude.com/docs/en/manage-claude/api-and-data-retention)写明，即便有 ZDR 或 HIPAA 安排也适用。
- **未经明确许可不用于训练**。官方反复强调商业数据不会用于训练模型。
- **默认自动审查**。人工审查只走受控通道（比如被风控标记之后），由少量授权审核员执行，每次访问都有日志。
- **规则跟着模型走，不跟产品走**：Claude API、Claude Platform on AWS、Claude 应用、Amazon Bedrock、Google Cloud Agent Platform、Microsoft Foundry 都适用。

## 你会看到的 400 报错

在 Claude API 上，组织或 workspace 的留存设置不满足要求时，请求会被拒：

```json
{
  "type": "error",
  "error": {
    "type": "invalid_request_error",
    "message": "In order to access this model, your organization or workspace must have data retention enabled."
  }
}
```

Claude Mythos 系列返回的是 **404 `not_found_error`**；404 也可能是你根本没权限，所以先找客户经理确认权限再开留存。在 Amazon Bedrock 和 Google Cloud 上，不满足条件时请求会报错，直到你在 Bedrock 打开数据保留、或在 Google Cloud 按区域打开数据共享。

## 谁不受影响

- **消费者套餐**：Claude Free / Pro / Max / Ultra 不变，包括这些订阅下的 Claude Code。
- **标准 API 组织**：如果你的 Claude API 组织本来就是标准留存条款，已经满足 30 天要求，什么都不用配。
- **留在旧模型的 ZDR 组织**：Legacy ZDR 在 Opus 5.5 及更早上照旧有效。

## 想在 Opus 5.6 上继续用 ZDR，只有两条路

而且两条都要先经过 Anthropic 同意。

**1. Legacy ZDR 资格认定。** 官方说法是：符合条件的企业在资格被确认、并接受相关条款后，可以在 Opus 5.6 上继续用 Legacy ZDR，限于**自用**和**用户无法直接给 Claude 发 prompt 的产品**：

| 你的情况 | 要做的事 |
|---|---|
| 有客户经理 | 直接问是否具备资格；做「用户可发 prompt」的产品要先接受 Platform Zero Data Retention 条款 |
| 你把 Claude 包装成产品卖给客户 | 由客户经理确认资格；非 promptable 产品不用额外签条款 |
| 没有客户经理 | 在 Verification Portal 提交申请——不是每个申请都会过 |

**2. Enterprise Frontier Safeguards（EFS）ZDR。** 公测中：客户把 30 天的留存数据放到自己控制的云存储里，由 Anthropic 的自动化系统监测滥用。注意 EFS 不属于 HIPAA 范畴，workspace 别塞 PHI。

## 只需要 Opus 5.6、能接受 30 天留存的组织

有 Legacy ZDR 的组织可以**按 workspace** 打开留存：打开 `platform.claude.com/data-controls/retention`，顶部下拉选 workspace，选 **Standard data retention**（部分已批 EFS 的组织里这个选项叫 **Anthropic managed**），接受条款并保存，刷新确认即可。

文档里有两个坑：

- 这个开关管的是**该 workspace 发出的所有模型请求**，不只是 Covered Model。你在主 workspace 一开，那里调 Opus 5.5、Sonnet 的请求也一起被留存。最好专门为 Opus 5.6 建一个 workspace。
- 没选 workspace 的请求会落到**默认 workspace**。在那里开了留存，这些请求也会被留；如果控制台提示默认 workspace 的留存由组织级统一管理，就换一个 workspace。

![在 Claude Console 里给 workspace 打开 30 天留存的三个步骤](../../../assets/images/blog/claude-api-data-retention-2.png)

*API 留存文档「Enable 30-day retention for a workspace」一节的 Console 路径和步骤（2026-12-30 截图）。*

## Claude Code 的情况

Claude Code 有两种独立的 ZDR 安排：用商业组织的**按量 API Key** 时，组织有 Claude API 的 Legacy ZDR 就能覆盖——但现有协议同样要重新对照 Opus 5.6（它现在是大多数套餐的默认模型）；在 **Claude Enterprise** 上，Claude Code 有自己的 ZDR 方案，需要 Anthropic 单独开通，后台管理设置里打不开。组织没资格用某个 Covered Model 时，`/model` 里会显示禁用，服务端也会直接拒绝。唯一不变的细节：开了 metrics logging 的，使用统计这类生产力数据不受 ZDR 保护、可能被留存。

## 走中转，这套规则一样落不到你头上

这也是本站读者最关心的部分。如果你是通过 [Poixe AI](https://poixe.com/pricing) 这样的 API 中转调用 Claude，真正打到 Anthropic 的请求是用**中转运营方的 Anthropic 组织**发出去的，不是你的组织。你自己签的 ZDR 协议跟这条请求没有关系，你在 Console 里也没有 workspace 可以给自己打开 30 天开关——最终适用哪套留存，取决于运营方组织的配置。

顺带说价格：Poixe 上 `claude-opus-5-6` 按 8.0 折计价，**输入 $3.20 / 输出 $16.00 每百万 token**，缓存读取 $0.16，$5 起充，Anthropic 兼容端点 `https://api.poixe.com`（不带 `/v1`）。纯比成本它是最便宜的试法；但如果你的合同里写着「不得留存」，中转没法替你签这个承诺——那就走官方 API 确认 ZDR、或者用 EFS、或者先留在 Opus 5.5。

## 政策措辞改过一次

Anthropic 12 月 21 日发布 changelog 时标题是「Claude Opus 5.6 requires data retention by default」，12 月 22 日更新后改成现在的 [Claude Opus 5.6 and data retention](https://claude.com/changelog/claude-opus-5-6-data-retention)，开头先讲谁不受影响。[CASRAI 对存档版本的比对](https://casrai.org/news/claude-opus-5-6-zero-data-retention-30-days-health-records-2026)记录了这次改动。但技术文档的措辞没有变软：仍然写「并非所有有 Legacy ZDR 协议的组织都具备在 ZDR 下使用 Opus 5.6 的资格」。

## 这周可以做的事

- 把假设「有 ZDR」的 Claude 调用链过一遍，在配置和网关默认值里 grep `claude-opus-5-6`。
- 走标准 API 条款的：不用动，已满足。
- 有 Legacy ZDR 又要上 Opus 5.6 的：先问客户经理（或在 Verification Portal 申请），过渡期把模型钉在 Opus 5.5。
- 走中转的：把留存当成运营方的政策，不是你的。

## 参考来源

- Anthropic，[API and data retention](https://platform.claude.com/docs/en/manage-claude/api-and-data-retention)（2026-12-30 读）
- Anthropic 支持页，[Covered Models](https://support.claude.com/en/articles/15425695-covered-models)、[Data retention practices for Covered Models](https://support.claude.com/en/articles/15425996-data-retention-practices-for-covered-models)
- Anthropic，[Claude Opus 5.6 and data retention](https://claude.com/changelog/claude-opus-5-6-data-retention)（12-21 发布，12-22 更新）
- Claude Code 文档，[Zero data retention](https://code.claude.com/docs/en/zero-data-retention)
- The Information，[Anthropic's New Data Policy for Opus Model Sparks Backlash](https://www.theinformation.com/articles/anthropics-new-data-policy-opus-model-sparks-backlash)（2026-12-29，付费墙，转引 TMCnet 摘要）
- CASRAI，[Zero data retention no longer automatic on Claude Opus 5.6](https://casrai.org/news/claude-opus-5-6-zero-data-retention-30-days-health-records-2026)（第三方存档比对）
- Poixe AI [价格页](https://poixe.com/pricing)、`price_v2` 与 `/v1/models`（188 个模型 ID，2026-12-30 核对）
