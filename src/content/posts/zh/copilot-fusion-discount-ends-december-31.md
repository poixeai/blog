---
title: "GitHub Copilot Fusion 30% 折扣今天结束：1 月 1 日起同量贵 42.9%，逐模型账单与中转 8 折对比（2026-12-31）"
pubDatetime: 2026-12-30T21:10:00Z
modDatetime: 2026-12-30T21:10:00Z
description: "2026 年 12 月 31 日是 GitHub Copilot 付费计划在 Copilot Fusion 上享受模型费用 7 折的最后一天；1 月 1 日起同样用量按原价计费，贵 42.9%。Claude、GPT-6、Gemini、Grok 逐模型对比表，为什么一个 Fusion 任务不等于一次 API 调用，以及和 8 折中转的价格差什么时候开始反转。"
tags: [github-copilot, copilot-fusion, pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/copilot-fusion-discount-ends-cover.png"
---

![GitHub Docs「About GitHub Copilot Fusion」页面，顶部注明付费 Copilot 计划在 2026 年 12 月 31 日前使用 Copilot Fusion 可享模型费用 30% 折扣](../../../assets/images/blog/copilot-fusion-discount-ends-cover.png)

*GitHub Docs，2026-12-31 截图：Copilot Fusion 页面顶部的折扣提示（源码里带 expires 2026-12-31 注释）。*

今天（**2026 年 12 月 31 日**）是 GitHub Copilot 付费计划在 **Copilot Fusion** 上拿 **模型费用 30% 折扣**的最后一天。GitHub 官方文档写了两遍：页面顶部一条提示、Billing for Copilot Fusion 小节里再一条，两处源码都包着 `expires 2026-12-31` 注释。从 1 月 1 日起，Fusion 调用的每个模型都按标准价计费，不再打折。

同样的模型用量，这就是 **+42.9%**（1 ÷ 0.7 = 1.4286）。下面按模型算一遍，说清为什么一个 Fusion 任务不等于一次 API 调用，以及什么时候该拿 Poixe AI 这样的中转站来比价。

## 1 月 1 日到底变了什么

Copilot Fusion 是一个运行时路由 + 编排器：你在模型选择器里选 Fusion，再挑 effort 档（Standard / High / Max，少数场景有 Fast），它每一轮自行决定用单个模型回答，还是多个模型协作（cascade 或 critique）。**计费跟着模型走，不跟 Fusion 这个名字走**：官方原文是「调用它用到的每个模型，按该模型的标准价计费；Copilot Fusion 本身不单独收费」。Copilot 用量以 AI credits 结算，**1 AI credit = $0.01 美元**，每个计划先有包含额度，超出再按 token 单价收。

这次到期的只有一个东西：模型费用上的 30% 折扣。席位价格、包含额度、模型单价本身都没变。

## 逐模型账单：Fusion 今天 vs 明天 vs 8 折中转

单位是每 100 万 tokens、默认上下文档位。GitHub 一列来自官方定价表（2026-12-31 读取），Poixe 一列按 8.0 折平台折扣算（官方价 × 0.8，来自 `price_v2`）。

| 模型 | 官方原价（入 / 出） | Fusion 12/31 前（×0.7） | Fusion 1/1 起（×1.0） | Poixe 8 折（×0.8） |
| :--- | :--- | :--- | :--- | :--- |
| Claude Opus 5.6 | $4.00 / $20.00 | $2.80 / $14.00 | $4.00 / $20.00 | $3.20 / $16.00 |
| Claude Sonnet 5.6 | $2.00 / $10.00 | $1.40 / $7.00 | $2.00 / $10.00 | $1.60 / $8.00 |
| Claude Haiku 5.5 | $0.10 / $0.50 | $0.07 / $0.35 | $0.10 / $0.50 | $0.08 / $0.40 |
| GPT-6.3 Astra | $8.00 / $40.00 | $5.60 / $28.00 | $8.00 / $40.00 | $6.40 / $32.00 |
| GPT-6 Luna | $0.10 / $0.50 | $0.07 / $0.35 | $0.10 / $0.50 | $0.08 / $0.40 |
| Gemini 4 Neon | $3.00 / $15.00 | $2.10 / $10.50 | $3.00 / $15.00 | $2.40 / $12.00 |
| Gemini Helium | $1.50 / $7.50 | $1.05 / $5.25 | $1.50 / $7.50 | $1.20 / $6.00 |
| Grok 4.7 | $2.00 / $6.00 | $1.40 / $4.20 | $2.00 / $6.00 | $1.60 / $4.80 |

三句话读懂这张表：

- **今天**：Fusion 的 0.7× 原价比 8 折中转**每 token 便宜 12.5%**（0.7 对 0.8）。
- **1 月 1 日起**：Fusion 的 1.0× 原价比 8 折中转**贵 25%**，反过来就是中转便宜 20%。
- 反转发生在 0.7 这个系数上，模型单价没动：GitHub 表里的 Claude Opus 5.6（$4/$20）、GPT-6.3 Astra（$8/$40）、Gemini 4 Neon（$3/$15）、Grok 4.7（$2/$6）和各家官网一致。

## 为什么一个 Fusion 任务 ≠ 一次 API 调用

按 token 比价会同时高估和低估 Fusion：

- **可能更费 token**：Fusion High / Max 会走 cascade 或 critique，官方说「一个任务消耗的 AI credits 可能比 Fusion Standard 多」，一次提问背后可能是两三次模型调用。
- **也可能更省**：GitHub 说 Fusion 会尽量让主对话留在同一个模型上以复用缓存，审稿模型只拿需要的那部分上下文。Artificial Analysis 的 Coding Agent Index（2026-12-04）上，GitHub 报 Fusion Max **每任务 $4.13、7.7M tokens、30 分钟**，对比 Claude Code 配 Claude Opus 5.5（max）的 **$12.61、15.9M tokens、66 分钟**——少花约三分之二，token 约一半。
- **这些成本按原价 API 计算、不含促销折扣**（GitHub 自己的脚注）。也就是说 $4.13 本来就没算 30% 折扣，折扣取消并不改变这个对比。

结论：如果你用 Fusion Max 做长任务，取消折扣会让模型费用涨 42.9%，但每完成一个任务仍可能比走单个旗舰模型便宜；如果你主要用 Fusion Standard 做日常活，上面那张逐 token 表更接近你的真实账单。

不变的还有：付费计划的代码补全和 next edit suggestions 仍不计 AI credits；Adaptive effort 的自动代码审查也有 30% 折扣，同样到 12 月 31 日结束。

## 什么时候中转才是公平的对比

Copilot Fusion 和 API 中转不是一类产品：Copilot 打包的是 agent 运行环境、代码补全、代码审查、席位和 AI credits 额度；中转站按 token 卖模型调用。

当你的工作流是 API 优先——脚本、n8n、Claude Code、Codex CLI、自建 agent——中转才是等价比较。1 月 1 日的反转也只在这样的场景里生效：同一次 Claude Opus 5.6 或 GPT-6.3 Astra 调用，在 Poixe 上按原价 8 折收费，走 Fusion 从明天起按原价收费（直接在 Copilot 里选单个模型也是原价，因为折扣只给 Fusion）。

Poixe AI 截至 2026-12-31 的事实：`https://api.poixe.com/v1/models` 返回 **188 个模型 ID**；平台折扣 **8.0 折**（文档口径是「先按官方价计算，再应用平台折扣」，旧的等级体系已于 2026 年 12 月 8 日废除）；最低充值 **$5**，以美元记账，在线充值走 Stripe（支付渠道列有支付宝、微信）；Base URL：OpenAI 兼容客户端用 `https://api.poixe.com/v1`，Anthropic Messages 用 `https://api.poixe.com`（不带 `/v1`）；主接口有 **120 秒**强制超时，副接口（`api-eu-central-1-dc8.poixe.com`、`api-eu-central-1-dc15.poixe.com`）约 600 秒。

## 今晚之前值得做的五件事

1. 把本来想用 Fusion Max 跑的重任务今天跑完——High / Max 的多模型模式最能吃到这 30%。
2. 看一眼 Fusion 每个任务实际花了多少：时间线里能看到这一轮用了哪些模型。
3. 设一个 AI credits 预算（官方文档：把预算设为 $0 并打开「达到上限时停止使用」即可封顶超支）。
4. 如果你的活基本就是某一个模型，先把它的原价和 8 折中转比一遍。
5. 打算试中转，就用自己的提示词和仓库实测：token 单价只是账单的一行，缓存命中、超时和重试是另外几行。

![GitHub Blog：Copilot Fusion: #1 among coding agents, at one-third the cost，2026 年 12 月 7 日](../../../assets/images/blog/copilot-fusion-discount-ends-2.png)

*GitHub Blog，2026-12-31 截图：「Copilot Fusion: #1 among coding agents, at one-third the cost」（2026-12-07）。文中成本按原价 API 计算，不含促销折扣。*

## 参考来源

- [GitHub Docs — About GitHub Copilot Fusion](https://docs.github.com/en/copilot/concepts/models/copilot-fusion)（2026-12-31 读取原文；折扣提示与计费说明）
- [GitHub Docs — Models and pricing for GitHub Copilot](https://docs.github.com/en/copilot/reference/copilot-billing/models-and-pricing)（2026-12-31 读取；1 AI credit = $0.01）
- [GitHub Blog — Copilot Fusion: #1 among coding agents, at one-third the cost](https://blog.github.com/ai-and-ml/copilot-fusion-1-among-coding-agents-at-one-third-the-cost)（2026-12-07；AA Coding Agent Index 与 Terminal-Bench 4.1 数字；脚注注明按原价计算、不含促销）
- [GitHub Blog — How GitHub Copilot Fusion picks a model](https://github.blog/ai-and-ml/how-github-copilot-fusion-picks-a-model-and-other-questions-from-github-copilot-day/)（2026-12-17；Adaptive effort 自动代码审查 30% 折扣同到 2026-12-31）
- [Poixe Docs — 模型价格](https://docs.poixe.com/cn/docs/models-pricing/pricing.md)、[账单充值](https://docs.poixe.com/cn/docs/dashboard/top-up.md)、[接口地址](https://docs.poixe.com/cn/api-reference/introduction/base-url.md)（2026-12-31 读取）
- `https://api.poixe.com/v1/models`（188 个 ID）与 `https://backend.poixe.com/api/tool/price_v2`（8.0 折），2026-12-31 读取
- [Poixe AI 价格页](https://poixe.com/pricing)
