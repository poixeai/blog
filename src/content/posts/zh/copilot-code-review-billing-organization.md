---
title: "GitHub Copilot code review 账单 12 月 30 日起默认记到组织名下：一次 review 花多少 AI Credits、去哪改设置、12 月 31 日到期的 Adaptive 7 折（2026 年 12 月）"
pubDatetime: 2026-12-29T23:20:00Z
modDatetime: 2026-12-29T23:20:00Z
description: "Copilot Business 或 Enterprise 组织如果从没保存过计费选择，持付费 Copilot 许可的成员发起的 code review 从 2026 年 12 月 30 日起默认记到仓库所属组织名下。本文给出策略原名、每次 review 的 AI Credits 估算（Lite 平均 $0.25、Balanced $1.50、Max $10）、归属规则，以及 12 月 31 日到期的 Adaptive 30% 折扣。"
tags: [github-copilot, billing, ai-credits, code-review, github]
draft: false
ogImage: "../../../assets/images/blog/copilot-code-review-billing-organization-cover.png"
---

![GitHub changelog 2026-11-25：Copilot code review 计费将从 2026 年 12 月 30 日起默认记到组织名下](../../../assets/images/blog/copilot-code-review-billing-organization-cover.png)

*GitHub 2026 年 11 月 25 日的 changelog 原文：those reviews will be billed to your organization starting December 30, 2026。*

如果你的组织或企业用的是 **Copilot Business / Enterprise**，又从来没手动保存过 code review 的计费选择，那么 **2026 年 12 月 30 日**起默认值已经变了：持付费 Copilot 许可的成员发起的 review，现在记到仓库所属组织名下，而不是扣成员自己的 Copilot 额度。GitHub 11 月 25 日就公告了，宽限期到今天结束。之前已经明确选了 **Member** 或 **Organization** 的，不受影响。

这笔钱不是固定费用，而是 GitHub AI Credits；每次 review 烧多少，取决于一个大多数团队根本没看过的档位——review effort level。

## 默认翻转之后，谁付钱

| 已保存的计费选择 | 2026-12-30 起谁付 |
|---|---|
| 未保存 | **仓库所属组织**（新默认值） |
| Member | 成员自己的 Copilot 额度（不变） |
| Organization | 组织（不变） |
| 未开启 AI Credits 付费、有账单锁定、没有可计费客户 | 一律设为 **Member** |
| 企业统一管理该策略 | 由企业 owner 决定，不是组织管理员 |
| 没有 Copilot 许可的成员 | 另一项独立设置，不变 |

组织计费必须先开启 AI Credits 付费，预算则可选。GitHub 自己在 changelog 里写了一句要念两遍的话：这个改动「可能增加组织的支出」。

## 设置到底在哪个菜单

组织 **Settings → Copilot → Policies →「Choose how members with a Copilot license are billed」**。官方文档对三个选项的原文：

- **Default** — 记到组织；只有管理员从未保存过选择时才显示这一项。
- **Member** — 用成员自己的 Copilot 额度。文档还补了一句关键的话：成员额度用尽，这次 code review 直接失败。
- **Organization** — 记到仓库所属组织。

另外还有一项 **「Default review effort level」** 策略，控制自动 review 的默认档位（企业可设、组织可设、仓库管理员可对单个仓库覆盖），默认是 Balanced。

## 一次 review 到底多少钱

GitHub 一切都按 AI Credits 计价：**1 AI Credit = $0.01 美元**。code review 的文档直接给了每档估算：

| Review 档位 | 单次典型区间 | 平均 |
|---|---|---|
| Lite | $0.05 – $1 | **$0.25** |
| Balanced（默认） | $0.25 – $5 | **$1.50** |
| Max | $1.50 – $25 | **$10** |

![GitHub 文档 Estimated consumption：Lite $0.05–$1 平均 $0.25；Balanced $0.25–$5 平均 $1.50；Max $1.50–$25 平均 $10](../../../assets/images/blog/copilot-code-review-billing-organization-2.png)

*GitHub Docs「agentic code review」页里的 Estimated consumption 表，2026-12-30 截图。*

这三个数字之外，还有三件被排除或被藏起来的事：

- **GitHub Actions 分钟数。** review 的 agentic 部分跑在 Actions runner 上：私有仓库消耗 Actions 分钟，公开仓库免费，自托管 runner 不计分钟。
- **PR 大小和自定义指令。** 消耗随 PR 体积和仓库里的 custom instructions 上升，大 PR 可以整段跑出区间。
- **模型不公开。** Copilot code review 自动选模型、不披露、不支持切换，甚至可能用组织 Models 页面里没启用的模型（那个页面只管 Copilot Chat）。别的 Copilot 功能可以查单价，这里查不到。

附加项：开启 **Secret Protection AI Scan** 后每次扫描再加 2–10 个 AI Credits（$0.02–$0.10），按文件向上取整、每 MiB 2 个 Credit。**Adaptive** 档位让 Copilot 在你设的上限内自己选 Lite/Balanced/Max——这就接上了下一段。

## 那个 30% 折扣 12 月 31 日到期

到 **2026 年 12 月 31 日**为止，用 **Adaptive** 档位跑的自动 Copilot code review 享受 **30% 折扣**；2027 年 1 月 1 日起按上表原价结算。所以这周的顺序是：12 月 30 日付款人默认变成组织，第二天唯一针对自动 review 的折扣到期。

换算一下量级：按每位开发者每月 20 个 PR、Balanced 平均 $1.50 算，是 **每人每月 $30**；一个 20 人的组织约 **每月 $600**，这还没算 Actions 分钟、个别 Max 档（平均 $10 一次）和 secret 扫描。

## 折成 token 是多少（如果你自己跑）

因为 review 模型不公开，只能比 token 等价量。按 Poixe AI 上 `claude-opus-5-6` 的 8 折价 **$3.20 / $16**（每百万 token，缓存 $0.16；2026-12-30 查 `price_v2`）：

| 单次 review（平均值） | 等价 Opus 5.6 输入 token | 等价 Opus 5.6 输出 token |
|---|---|---|
| Lite，$0.25 | 78,125 | 15,625 |
| Balanced，$1.50 | 468,750 | 93,750 |
| Max，$10 | 3,125,000 | 625,000 |

换 `claude-sonnet-5-6`（$1.60 / $8），$1.50 的 Balanced 平均相当于 93.75 万输入或 18.75 万输出 token。想用自己指定的模型、自己的 Key、可预测的单次价格，就自己跑 review——四家方案和 token 账在 [AI code review 价格对比 2026](https://poixeai.github.io/blog/posts/zh/ai-code-review-pricing-2026/) 里。

## 五分钟自查

1. 打开组织 **Settings → Copilot → Policies**，找到「Choose how members with a Copilot license are billed」。没保存过选择，就是 12 月 30 日起走组织计费。
2. 想「成员额度用完就停」，选 **Member**；想不断档（包括每次 push 的自动 review），选 **Organization**。
3. 看一眼 **Default review effort level**：Balanced 平均 $1.50，Lite 平均 $0.25，Max $10。
4. 组织付钱就设 **预算**：组织预算、成本中心预算或企业支出上限用尽时，code review 会和其它 AI Credits 功能一起被挡住。
5. 找钱花在哪：账单 usage report 按 `workflow_path` 过滤 `dynamic/agents/copilot-pull-request-reviewer`；Actions 指标按 `copilot-pull-request-reviewer` workflow 过滤。
6. 记住归属规则：自动 review 记 PR 作者，手动请求记请求人，Copilot cloud agent 写的 PR 先记人类 co-author、不行才记组织，其它 bot 的 PR 直接记组织。
7. 如果还替**没有** Copilot 许可的成员开了 code review：那项设置不变，他们没有月度额度，消耗直接记组织为 additional usage，不进任何个人预算。

## 参考来源

- [Copilot code review billing will default to the organization — GitHub Changelog，2026-11-25](https://github.blog/changelog/2026-11-25-copilot-code-review-billing-will-default-to-the-organization/)
- [Models and pricing for GitHub Copilot — GitHub Docs](https://docs.github.com/en/copilot/reference/copilot-billing/models-and-pricing)（1 AI credit = $0.01；code review 是模型不公开的例外）
- [Agentic code review — GitHub Docs](https://docs.github.com/en/copilot/concepts/agent-capabilities/agent-powered-workflows-and-operations/code-review)（Estimated consumption、12 月 31 日前的 30% Adaptive 折扣、归属、预算、Secret Protection 扫描）
- [Configuring code review by GitHub Copilot — GitHub Docs](https://docs.github.com/en/copilot/how-tos/copilot-on-github/set-up-copilot/configure-code-review)（策略原名与选项说明）
- [GitHub Copilot code review will start consuming GitHub Actions minutes on June 1, 2026 — GitHub Changelog](https://blog.github.com/changelog/2026-04-27-github-copilot-code-review-will-start-consuming-github-actions-minutes-on-june-1-2026/)
- [Poixe AI 价格（`price_v2`）与 `/v1/models`，2026-12-30 查询](https://poixe.com/pricing)
