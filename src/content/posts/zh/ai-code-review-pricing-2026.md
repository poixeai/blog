---
title: "AI 代码审查多少钱：CodeRabbit、Greptile、Copilot 与自建 API Key 四种方案的真实单价（2026 年 12 月）"
pubDatetime: 2026-12-22T16:20:00Z
modDatetime: 2026-12-22T16:20:00Z
description: "Anthropic 说 96.4% 的合并变更已经由 Agent 提交，审查成了跟着涨的那笔账。这里按 2026 年 12 月 23 日各厂商官方页面核过的价格：CodeRabbit（1 Carrot = $1 每次 review）、Greptile（$1 一个 credit，Base review 1 credit）、GitHub Copilot 代码审查（Lite $0.25 / Balanced $1.50 / Max $10 平均值）以及用自建 API Key 跑 Claude Code 的 /security-review，并算出每开发者每月 20 个 PR 要花多少钱。"
tags: [ai-code-review, coderabbit, greptile, github-copilot, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/ai-code-review-pricing-2026-cover.png"
---

![CodeRabbit 官方横幅：You scaled code gen. We scale code trust.](../../../assets/images/blog/ai-code-review-pricing-2026-cover.png)

*CodeRabbit 自己给这个问题打的广告：代码生成已经放量，审查没有（coderabbit.ai）。*

AI 写代码这件事基本定局了，但总得有人读。Anthropic 在 2026 年 12 月 21 日给了个数字：**11 月 30 日，它主代码库合并变更里有 96.4% 是内部 Agent 提交的**。审查这笔账跟着一起涨。搜索结果里主要就四种方案，计费方式分三类。下面每个价格都是 **2026 年 12 月 23 日**从厂商自己的定价页或文档里读的。

## 四种方案，今天页面上的价格

| 方案 | 怎么计费 | 公开单价 | 免费额度 |
|---|---|---|---|
| **GitHub Copilot 代码审查** | 每次 review 扣 AI credits，另加 GitHub Actions 分钟数 | 1 AI credit = $0.01。每次 review 平均：**Lite $0.25**（区间 $0.05–$1）、**Balanced $1.50**（$0.25–$5，当前默认）、**Max $10**（$1.50–$25）。区间和平均值都是 GitHub 自己给的估计 | Copilot 套餐内的 AI credits 额度 |
| **Greptile** | credits，$1 一个，Pro 没有座位费 | Pro：**Lite 0.25、Base 1、Plus 3、Apex 10、Auto ≈1.5** credits 一次 review。Core：**$100/月**，单人，Lite review 不限次 | 100 个免费 credits（两周）；合规开源项目免费；Pre-Series A 初创 6 个月每月 500 credits |
| **CodeRabbit** | Carrot，1 Carrot = $1 | **Essentials 每次 review 1 Carrot，Advanced 3 Carrots。** Essentials 一次最多算 25 个文件（26 个文件 = 2 Carrots），Advanced 50 个。没用完的 Carrot 不结转 | 公开仓库（开源）免费；14 天试用；CLI 有限量免费 |
| **Claude Code + 自己的 Key** | 按 Token 计费 | 没有按次费：`/security-review` 加官方 GitHub Action，按模型 Token 价算（见下表） | 看你的网关有多少免费模型 |

![Greptile 官方定价页的卡片图](../../../assets/images/blog/ai-code-review-pricing-2026-2.png)

*Greptile 定价页的卡片图，2026 年 12 月 23 日截取：Pro 按 $1 一个 credit 计费、无座位费，Core 是 $100/月的单人方案。*

厂商页面上有两个细节比看起来更重要：

- **Greptile 的 credit 表就是你的全部账单。** Apex 10 credits 就是一次 $10 的 review；所有大改动都走 Apex 的团队，账单是走 Base 的 10 倍。另外在 Pro 或 Core 上用 ChatGPT 账号登录，符合条件的 credit 费用打 2 折（官方写明 80% off）。
- **CodeRabbit 的公开页已经改成了按次扣 Carrot。** 2026 年 10–11 月发的第三方对比文里还写着 **$24 / $48 / $72 每位开发者每月**（年付，Essentials / Team / Advanced）的座位价。真要走座位价，签之前让对方书面确认——现在的页面写的是 Carrot 按次消耗的条款。

## 同一个团队、同一个量：每人每月 20 个 PR

假设一个 PR 审一次、用厂商给的平均单价，每人每月 20 个 PR 的账是这样的（以下是我们按上面公开单价自己算的）：

| 方案 | 每次 review | 1 人 20 PR | 20 人 |
|---|---|---|---|
| Copilot Lite | $0.25 | $5 | $100 |
| Greptile Base（Pro） | $1.00 | $20 | $400 |
| CodeRabbit Essentials | $1.00 | $20 | $400 |
| Copilot Balanced（默认） | $1.50 | $30 | $600 |
| Greptile Auto | ≈$1.50 | $30 | $600 |
| CodeRabbit Advanced | $3.00 | $60 | $1,200 |
| Copilot Max | $10.00 | $200 | $4,000 |

同样这些数还能读出三个平衡点：Greptile 的 $1 Base review，只在一位开发者每月少于 24 个 PR 时才比 CodeRabbit Essentials 的 $24 座位便宜；Greptile Core 的 $100/月不限 Lite 是**单人**方案，不是团队方案；Copilot 的默认档 Balanced 是中档里最贵的一档——Lite 每次便宜 6 倍，Max 贵 6.7 倍。

## 自建：一次审查要烧多少 Token

Claude Code 内置 `/security-review` 做按需检查，也有 GitHub Action（`anthropics/claude-code-security-review`）自动审每个 PR。个人付费套餐和按量付费的 API Console 账号都能用。换成自己的 Key，成本就是 Token：

| 方式 | 假设每次用量 | Sonnet 5.6 官方价 | Sonnet 5.6 走 Poixe（8 折） |
|---|---|---|---|
| 只扫一遍 diff | 输入 10 万，缓存命中 70%，输出 4 千 | $0.11 | $0.09 |
| Agent 自行翻仓库 | 输入 100 万，缓存命中 70%，输出 8 千 | $0.75 | $0.60 |

Token 数是我们设的假设，不是厂商数字；第二行大致是 Agent 自己开文件、跑测试、反复改的用量。按第一行算，每人每月 20 次大约 $1.70，比 $1 一次的方案便宜约 12 倍；到第二行差距缩到对比 Copilot Balanced 约 2.5 倍，而且 prompt、Action 接线、误报、调优的时间都得你自己出。

## 这个季度改动的细则

- **Copilot 的默认力度 2027 年 1 月 14 日从 Balanced 改成 Adaptive**，Adaptive 遇到难 PR 会自己挑 Max。想留在 Balanced，要在 review effort 设置里明确选。
- **Copilot 的估计不含 GitHub Actions 分钟数**。Agent 式审查在收集上下文和调工具时要消耗 Actions 分钟，私有仓库要单独付。
- **Adaptive 力度的自动 Copilot 审查到 2026 年 12 月 31 日打 7 折**（GitHub 12 月 15 日 changelog）。手动触发、Lite、Balanced、Max 都不在范围内。
- **CodeRabbit 默认审完 5 个 commit 就暂停自动复审**。每个新 commit 的复审是一次新计费，团队可以调高这个上限——账单也跟着涨。
- **同一份活儿各家算法不一样**：GitHub 是按次加 Actions 分钟，Greptile 和 CodeRabbit 是按次乘档位，Copilot Lite 是固定估计值。看着是固定价的工具，在 Agent 一天开 60 个 PR 的月份，未必比 credit 制便宜。

## 怎么选，一句话版

- **单人或小团队、每人每月不到 20 个 PR：** Greptile Pro 的 credits（先用 100 个免费的，Base 1 credit），或者自建——一次 $0.09 很难被打败。
- **本来就在付 Copilot 的 GitHub 团队：** 把力度显式设成 Lite（平均 $0.25 那条道），顺便盯 Actions 分钟数。
- **开发者多、PR 量大：** CodeRabbit 的报价里座位价还在，按次 Carrot 只有 PR 长期在 25 个文件以内才划算。
- **要自托管或企业管控：** 这三家里只有 Greptile Enterprise 的定价页写了自托管、SSO 和 GitHub Enterprise Server。

走自建的话，一把 Key 两个协议都能用：Anthropic Messages 入口是 `https://api.poixe.com`（不带 `/v1`），OpenAI 兼容入口是 `https://api.poixe.com/v1`。按 2026 年 12 月 22 日的 [Poixe AI](https://poixe.com/pricing) 价格表，Sonnet 5.6 每百万输入 $1.60、输出 $8，Opus 5.6 是 $3.20 / $16，$5 起充。

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=sk-...      # 你的 Poixe API Key
claude                                   # 进去后运行：/security-review
```

## 参考来源

- GitHub Docs, "Agentic code review"（每次 review 的 AI credits 估计与力度档位）: https://docs.github.com/copilot/concepts/agents/code-review
- GitHub Docs, "Models and pricing for GitHub Copilot"（1 AI credit = $0.01）: https://docs.github.com/copilot/reference/copilot-billing/models-and-pricing
- GitHub Changelog, "Copilot code review: Max, Adaptive, security scans generally available, new 30% off discount"（2026-12-15）: https://blog.github.com/changelog/2026-12-15-copilot-code-review-max-adaptive-security-scans-and-holiday-discount
- Greptile 定价页（各产品 credit 消耗、Core 方案、初创与开源条款，2026-12-23 读取）: https://www.greptile.com/pricing
- CodeRabbit 定价页（Carrot 按次、每次文件上限、FAQ，2026-12-23 读取）: https://www.coderabbit.ai/pricing · https://docs.coderabbit.ai/management/plans
- Claude Help Center, "Automated security reviews in Claude Code"（`/security-review`、GitHub Action、可用范围）: https://support.claude.com/en/articles/11932705-automated-security-reviews-in-claude-code
- Anthropic, "How AI is changing AI research"（96.4% 合并变更，2026-12-21）: https://www.anthropic.com/research/ai-changing-ai-research
- Sulat, "Boris Cherny on the software singularity, checked against the data"（2026-12-22）: https://news.sulat.com/2026/12/22/cherny-software-singularity/
- Poixe AI 价格与文档（价格快照 2026-12-22）: https://poixe.com/pricing · https://docs.poixe.com
