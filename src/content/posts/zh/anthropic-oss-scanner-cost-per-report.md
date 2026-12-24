---
title: "Anthropic OSS Scanner 两个月花掉 870 万美元 API 费：85,077 份报告换来 21,337 个补丁，平均一份 $79"
pubDatetime: 2026-12-24T06:40:00Z
modDatetime: 2026-12-24T06:40:00Z
description: "Anthropic Frontier Red Team 于 2026 年 12 月 22 日公布 OSS Scanner 上线头两个月的数据：594 个项目报名，累计发出 85,077 份漏洞报告，截至 12 月 15 日维护者修掉 21,337 个问题（25%），API 用量估算 870 万美元——平均每份报告 $79，每个高危/严重问题 $550。本文拆解这组数字、补丁率只有 25% 的水分在哪，以及 84% 报告自带补丁的含金量。"
tags: [anthropic, open-source, security, api-cost, ai-agents]
draft: false
ogImage: "../../../assets/images/blog/anthropic-oss-scanner-cost-per-report-cover.jpg"
---

![Anthropic OSS Scanner 报告的官方头图：峡谷风景上叠着网格、绿色扫描线与深色方块](../../../assets/images/blog/anthropic-oss-scanner-cost-per-report-cover.jpg)

*Anthropic Frontier Red Team《OSS Scanner: Early results and updates》官方头图，2026 年 12 月 22 日。*

Anthropic Frontier Red Team 在 2026 年 12 月 22 日公布了 **OSS Scanner** 上线头两个月的首份报告。这个工具免费、自愿报名，用 Anthropic 最强的模型扫开源代码库，把漏洞报告和附带的修复补丁打包发给维护者。做安全之外的人也该看一眼，因为它罕见地把 API 账单算得很清楚。

截至 2026 年 12 月 15 日，OSS Scanner 向 **594 个报名项目**发出 **85,077 份报告**，维护者修掉了其中 **21,337 个**（25%），API 用量估算约 **870 万美元**。

## 两个月成绩单

| 指标 | 数字 |
|---|---|
| 报名项目 | 594 |
| 已发报告（截至 12-15） | 85,077 |
| 已修补问题 | 21,337（25%） |
| 高危 / 严重问题 | 12,253（14%） |
| 高危 / 严重已修补 | 4,378（36%） |
| 报告批次 | 827 个（每批平均 103 个 bug） |
| 修复中位时间 | 全部 6.4 天，高危/严重 4.7 天 |
| API 用量估算 | $8.7M，另有数万美元服务器成本 |
| 平均成本 | 每份报告 $79；每个高危/严重问题 $550 |

作为对照，Anthropic 之前的人工协同披露（CVD）项目在 2026 年 4 月到 10 月初人工验证了 1,338 个漏洞，至少 496 个被修补（约 37%）。而 OSS Scanner 10 月 15 日发出首批报告后，两周内的累计补丁数就超过了人工项目此前半年的总和。

![Anthropic OSS Scanner 报告图 1：OSS Scanner 与 CVD 的累计报告数、修补数对比](../../../assets/images/blog/anthropic-oss-scanner-cost-per-report-2.png)

*报告中的图 1：橙色为 OSS Scanner，截至 12 月 15 日报告 85,077 个、修掉 21,337 个；蓝色为人工 CVD 项目，报告 5,279 个、修补 1,424 个。*

## 870 万美元花在哪

827 个报告包平均每包含 103 个 bug、API 费用约 **$8,200**；95% 的包在 2–308 个 bug 之间，费用 $190–$22,000 不等。Anthropic 说这笔钱由 Defender Advantage Fund 出（维护者免费），另外还有数万美元的服务器成本。脚注说明 870 万包含仍在进行中的扫描和依赖风险通知，所以直接拿 870 万除以 85,077 会得到约 $102，而不是官方口径的 $79。

换个分母更好理解：

- 每份送达的报告：**$79**（Anthropic 口径）。
- 每个高危/严重问题：**$550**。
- 每个真正被修掉的问题：用总额除以 21,337 约为 **$408**（我们的算术，不是官方数字）。
- 每个报告包：两个月扫描 594 个项目的平均值为 **$8,200**。

Anthropic 承认这套流程完全没做成本优化：每个漏洞要过"十几个阶段"，包括验证发现、生成并验证补丁、重写报告、去重、统一严重级别评级。报告称这些成本还有下降空间。扫描器本身也在快速迭代：同一批代码库，上线时找到 369 个问题，11 月版 584 个（+58%），12 月版 734 个（+26%）；同一版本对同一代码跑两次，结果大约有 11% 的波动。

## 不太好看的那一半：四分之三的报告还挂着

25% 的修补率从哪个方向看都是个话题。这些报告不经人工复核就发出，报告本身也列出了几处软肋：

- **自愿报名带来的自选择。** 主动报名的维护者本来更可能处理报告，Anthropic 自己也说这可能把修补率抬高。上线前人工 CVD 的修补率在 28%–35% 之间，现在是 35%，但盘子大了很多。
- **量太大，志愿者扛不住。** 有维护者反馈首批报告对小型志愿团队来说太多、报告太长。现在 Anthropic 会在多数问题被处理前暂停该项目的扫描，也允许设置严重级别下限。
- **严重级别只是估算。** 外部专家在 186 个确认问题上和扫描器的评级一致率是 78%，40 处分歧里有 38 处只差一级。维护者在约 1,600 条公告里把 3.5% 的发现标成"不是 bug"；被评论的报告里不到 5% 引来抱怨。12 月对 100 个高危/严重发现的复核判定 99 个达到披露门槛（剩下那 1 个是真漏洞，只是已经公开过）。
- **补丁还只是初稿。** 85,077 份报告里，71,199 份（84%）至少带一个经过 Claude 验证的补丁。已合并的补丁里 17% 原样使用，49% 轻微改动（改文档、变量名），34% 被重写或换成维护者自己的。Anthropic 统计 Claude 补丁合入后 14 天内回滚率 0.2%，维护者自己写的是 2.3%；85% 的 Claude 补丁修好了问题且没引入新问题，维护者补丁则是 62%——不过他们也承认存在选择偏差（难修的 bug 维护者更爱自己写）。另外 Claude 补丁更短：中位数 27 行 vs 45 行。
- **也有模型比人更耐心的例子。** 人类漏洞研究者曾告诉 Anthropic，OpenBSD `fork` 里一个竞态条件看起来无法利用。Claude Mythos Preview 在 48 小时后把它做成了本地提权利用，默认安装下 1/5 次能拿到 root。这既是机器愿意在枯燥 bug 上磨时间的好处，也说明人类的"不可利用"判断不一定靠谱。

## 新功能和自己跑的成本

新功能包括：以私有 GitHub Security Advisory 形式投递发现、依赖风险通知、通过 `project.yaml` 自定义报告和补丁写作规范、严重级别下限、"无发现"通知，以及暂停扫描。配置走 `github.com/anthropics/oss-scanner` 的 PR，公开站点在 `red.anthropic.com/oss-scanner`。

想按同样思路自己扫一遍，成本主要取决于模型单价和流水线长度。Poixe 12 月 24 日快照（188 个模型，官方价 8 折，$5 起充）里 Claude 的价格：

| 模型 | 官方价 输入 / 缓存 / 输出 | Poixe 8 折 |
|---|---|---|
| `claude-mythos-5-1` | $10 / $0.25 / $50 | $8 / $0.20 / $40 |
| `claude-opus-5-6` | $4 / $0.20 / $20 | $3.20 / $0.16 / $16 |

Anthropic 没公布扫描器具体用哪个模型。只做算术的话，同样 870 万美元的 API 用量按 0.8 倍折算大约是 696 万美元——这不是任何报价，只是说明 $79/份里有很大一块是官方标价。对多数维护者来说更实际的结论是：报告免费、84% 自带补丁，但审阅仍要花人的时间，小项目恰恰缺的就是这个。

## 参考来源

- Anthropic Frontier Red Team，[OSS Scanner: Early results and updates](https://www.anthropic.com/research/oss-scanner-dec-2026)（2026-12-22 发布，2026-12-24 读取）
- Anthropic，[OSS Scanner](https://red.anthropic.com/oss-scanner) 与 [anthropics/oss-scanner GitHub 仓库](https://github.com/anthropics/oss-scanner)
- WIRED，[There's Good News and Bad News in Anthropic's New Open-Source Patch Report](https://www.wired.com/story/theres-good-news-and-bad-news-in-anthropics-new-open-source-patch-report)（2026-12）
- Poixe AI，`GET https://api.poixe.com/v1/models`、`POST https://backend.poixe.com/api/tool/price_v2` 与 [价格页](https://poixe.com/pricing)（2026-12-24 核对）
- 本站相关：[Claude Code 安全审查插件](/blog/posts/zh/claude-code-security-review-plugin/)
