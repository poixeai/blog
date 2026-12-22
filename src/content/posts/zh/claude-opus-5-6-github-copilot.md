---
title: "GitHub Copilot 里的 Claude Opus 5.6 / Sonnet 5.6 怎么用：哪些套餐能用、企业为什么默认关闭、按原价计费（2026 年 12 月）"
pubDatetime: 2026-12-22T20:05:00Z
modDatetime: 2026-12-22T20:05:00Z
description: "GitHub Copilot 在 2026 年 12 月 21 日上线 Claude Opus 5.6 和 Claude Sonnet 5.6：Opus 5.6 只开放给 Pro+、Max、Business、Enterprise，Business/Enterprise 默认关闭要管理员手动开，计费按 Anthropic 官方原价走按量计费。附套餐对照表、数据保留规则、Copilot 的每百万 Token 价格，以及 Poixe AI 8 折后的同价对比。"
tags: [github-copilot, claude-opus-5-6, claude-sonnet-5-6, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-opus-5-6-github-copilot-cover.png"
---

![GitHub 官方公告配图：Copilot 模型选择器里的 Claude Opus 5.6 和 Claude Sonnet 5.6](../../../assets/images/blog/claude-opus-5-6-github-copilot-cover.png)

*GitHub 2026 年 12 月 21 日公告的配图：Copilot 的模型选择器，停在 Claude Opus 5.6 上。*

**Claude Opus 5.6 和 Claude Sonnet 5.6 已经在 GitHub Copilot 里正式可用。** 不过这次不是「一起开放」：GitHub 12 月 21 日的更新说明里，两个模型能用的套餐不一样，Opus 5.6 在 Business / Enterprise 里默认是关的，而且计费按 Anthropic 官方原价走按量计费，不是算在座位费里。下面把套餐、管理员要点的开关、以及「同样的模型 ID，哪里更便宜」一次说清。

## 哪些 Copilot 套餐能选到 5.6

| 模型 | Copilot Pro | Copilot Pro+ | Copilot Max | Copilot Business | Copilot Enterprise |
|---|---|---|---|---|---|
| Claude Opus 5.6 | — | ✓ | ✓ | ✓ | ✓ |
| Claude Sonnet 5.6 | ✓ | ✓ | ✓ | ✓ | ✓ |

官方文档写得很直白：Copilot Free 和 Student 只能通过自动模型选择（auto model selection）用到模型，所以免费档的选择器里看不到这两个 5.6。GitHub 说推送是逐步的，模型会出现在 VS Code、Visual Studio、Copilot CLI、Copilot cloud agent、GitHub Copilot app、github.com、GitHub Mobile、JetBrains IDE、Xcode、Eclipse 的模型选择器里。

![GitHub changelog 页面截图（2026 年 12 月 23 日）：两个模型 GA，Opus 5.6 默认要求数据保留](../../../assets/images/blog/claude-opus-5-6-github-copilot-2.png)

*GitHub 更新说明页面，2026 年 12 月 23 日截取：两个模型 GA；Opus 5.6 默认要求数据保留。*

## Business / Enterprise 管理员：Opus 5.6 默认关闭

这条最容易被忽略。对 Copilot Business 和 Enterprise，**除非企业已经获批零数据保留（ZDR），否则 Claude Opus 5.6 默认关闭**。要打开，管理员得先看数据保留说明，再到 Copilot 设置里启用 Claude Opus 5.6 的策略。GitHub 给的原因是：不带 ZDR 使用 Opus 5.6 时，Anthropic 会保留提示词和输出，用于运行安全分类器；这些数据不会用来训练 Anthropic 的模型。

ZDR 不能自助开通。GitHub Support 既不能判断资格也不能帮你打开，企业要找自己的 GitHub 客户团队申请；就算批了，管理员仍然要手动启用 Opus 5.6 策略。Sonnet 5.6 没有这层特殊待遇，它走普通的默认模型启用逻辑——除非管理员关了全局默认或单独关掉它，否则会自动出现。

## Copilot 怎么收费

GitHub 的公告说两个模型按**官方价、走按量计费**（usage-based billing），细节在「Models and pricing」文档里。那份文档定义 1 AI credit = $0.01，价格表直接照抄 Anthropic 的价目：

| 模型 | 输入 / 百万 Token | 缓存读 / 百万 Token | 缓存写 / 百万 Token | 输出 / 百万 Token |
|---|---|---|---|---|
| Claude Opus 5.6 | $4.00 | $0.20 | $5.00 | $20.00 |
| Claude Sonnet 5.6 | $2.00 | $0.10 | $2.50 | $10.00 |

Token 单价没有加价，但也没有折扣。文档里关于旧版「请求倍率」的说明还补了一句：留在旧版年度套餐上的用户拿不到新模型，所以旧的「1 个 premium request 乘几倍」的算法对 5.6 不适用。

## 同样的模型 ID，8 折在中转这边

Copilot 里这两个模型就是 Anthropic 官方原价。按官方价再打平台折扣的中转，同样的模型 ID 会更便宜：在 [Poixe AI](https://poixe.com/pricing)，价格接口里 `claude-opus-5-6` 的官方价 $4/$20 带一个 `0.8` 的乘数，`claude-sonnet-5-6` 的 $2/$10 也一样。

| 模型 | Copilot / Anthropic 官方价 | Poixe AI 8 折 | 差价 |
|---|---|---|---|
| Claude Opus 5.6（输入 / 输出） | $4.00 / $20.00 | **$3.20 / $16.00** | 省 20% |
| Claude Sonnet 5.6（输入 / 输出） | $2.00 / $10.00 | **$1.60 / $8.00** | 省 20% |
| Claude Opus 5.6 缓存读 | $0.20 | **$0.16** | 省 20% |
| Claude Sonnet 5.6 缓存读 | $0.10 | **$0.08** | 省 20% |

单位：美元 / 百万 Token，2026 年 12 月 22 日核价；当天 Poixe 的模型列表返回 188 个不重复 ID，两个 5.6 的 ID 都在。Claude Code 走 Anthropic 兼容端点，base URL 不带 `/v1`：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-opus-5-6
```

OpenAI 格式的请求走 `https://api.poixe.com/v1/chat/completions`，起充 $5，官方文档也给了 Claude Code 的配置步骤。有一个限制在哪条路上都一样：30 天数据保留是 Anthropic 对模型本身的要求，不随客户端改变，零数据保留的组织不能指望中转绕过它。

## 该怎么选

如果团队本来就在用 Copilot、套餐在 Pro+ 及以上，5.6 就是选择器里多出来的两个选项，直接用；用 Opus 跑长任务时留意 Token 用量，毕竟 Opus 5.6 的输入输出单价是 Sonnet 5.6 的两倍，而且它自检更多、Token 也更多。如果本来就是按 Token 付费，那同样的 ID 打 8 折、一个 Key 覆盖 188 个模型，这笔账值得算。比不了的是管理成本：给 Business 组织开 Opus 5.6 是一个合规策略决定，不是账单问题。

## 参考来源

- GitHub Changelog, Claude Opus 5.6 and Claude Sonnet 5.6 in GitHub Copilot（2026-12-21）：https://blog.github.com/changelog/2026-12-21-claude-opus-5-6-and-claude-sonnet-5-6-in-github-copilot/
- GitHub Docs, Supported AI models in GitHub Copilot：https://docs.github.com/en/copilot/reference/ai-models/supported-models
- GitHub Docs, Models and pricing for GitHub Copilot：https://docs.github.com/en/copilot/reference/copilot-billing/models-and-pricing
- GitHub Docs, Model multipliers for annual plans (legacy)：https://docs.github.com/en/copilot/reference/copilot-billing/request-based-billing-legacy/model-multipliers-for-annual-plans
- Anthropic, Claude Opus 5.6 and Claude Sonnet 5.6 发布页：https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6
- Poixe AI 模型列表（2026-12-22 查，188 个 ID）：https://api.poixe.com/v1/models
- Poixe AI 价格页：https://poixe.com/pricing
- Poixe 文档，Claude Code 配置：https://docs.poixe.com/cn/use-cases/code/claude-code
