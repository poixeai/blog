---
title: "Vercel Token Pass 解析：$5/月最多换 $100 Token，8 个开源模型，但 5 小时窗口是坑（2026 年 12 月）"
pubDatetime: 2026-12-19T14:05:00Z
modDatetime: 2026-12-19T14:05:00Z
description: "Vercel Token Pass 2026-12-18 改版定档：$5/月最多 $100 标价额度、$20 Plus 无限时窗，仅 8 个开源模型，每 5 小时只能花 20%，额度月底清零，附模型价格表、回退扣费机制与 Poixe 对比。"
tags: [vercel, ai-gateway, pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/vercel-token-pass-cover.png"
---

![Vercel Token Pass now starts at $5 for up to $100 in tokens](../../../assets/images/blog/vercel-token-pass-cover.png)

*Vercel 2026 年 12 月 18 日发布的 Token Pass 改版宣传图（Vercel Changelog）。*

2026 年 12 月 18 日，Vercel 把 **Token Pass** 改成两档月付订阅，Hobby 和 Pro 团队都能买：**$5/月，最多抵扣 $100 的标价用量**；**$20/月（Token Pass Plus）最多 $200，而且没有时间窗口限制**。老套餐不再对新用户开放。

表面看是"5 美元换 100 美元"的 20 倍生意，但细节比标题复杂：只覆盖 8 个开源模型，不同模型有不同倍率，$5 档还被一个固定的 5 小时窗口卡着花。

## Token Pass 到底是什么

Token Pass 是 Vercel 按团队、按月卖的一种额度包，用于通过 AI Gateway 调用"精选开源模型"（featured open-weight models），实际由一家叫 Wafer 的服务商提供。任何接入 AI Gateway 的编程 Agent 或应用都能用——官方点名 fx、Pi、Cline、Command Code 和 AI SDK 应用，文档里也有 Claude Code、Codex、OpenCode 的配置说明。

| 项目 | Token Pass（$5/月） | Token Pass Plus（$20/月） |
|---|---|---|
| 月度额度 | 最多 $100 标价用量（按模型不同） | 最多 $200 标价用量 |
| 5 小时窗口 | 固定窗口，每次最多用月度额度的 20%，从首次请求起算 | 无 5 小时限制 |
| 额度有效期 | 每个计费周期结束清零，不结转 | 同左 |
| 数据处理 | 零数据保留（ZDR） | 零数据保留 |
| 适用团队 | Hobby、Pro | Hobby、Pro |

![Vercel Token Pass 文档的 At a glance 表格：两档价格、5 小时限制和 8 个精选模型](../../../assets/images/blog/vercel-token-pass-2.png)

*Vercel 官方文档 vercel.com/docs/ai-gateway/token-pass 的 At a glance 表格（2026-12-19 截图）。*

首月费用按剩余天数折算；Enterprise 团队不能订阅；取消在计费周期结束时生效，不退款。

## 八个模型，$5 各自能换多少

Token Pass 先用模型标价计算请求成本，再乘以档位倍率，所以"最多 $100"对每个模型都不是同一个数。

| 精选模型（ID） | 标价（输入 / 缓存 / 输出，每百万 Token） | $5 档可抵 | 每 5 小时窗口上限 |
|---|---|---|---|
| GLM 5.3（`zai/glm-5.3`） | $1.40 / $0.26 / $4.40 | $100 | $20 |
| DeepSeek V4.1 Flash（`deepseek/deepseek-v4.1-flash`、1017、1214） | $0.15 / $0.003 / $0.60 | $50 | $10 |
| Kimi K3.1 Pro（`moonshotai/kimi-k3.1-pro`） | $2.00 / $0.20 / $10.00 | $25 | $5 |
| Kimi K3（`moonshotai/kimi-k3`） | $3.00 / $0.30 / $15.00 | $25 | $5 |
| Amazon Ergo 1.0（`amazon/ergo-1.0`） | $1.00 / $0.03 / $3.00 | $25 | $5 |
| GLM 5.3 Flash（`zai/glm-5.3-flash`） | $0.15 / $0.03 / $0.50 | $25 | $5 |

额度是一个共享池：在 GLM 5.3 和 Kimi 之间混用，就是同一个预算按不同倍率扣。Token Pass Plus 每项翻倍到 $200 标价，且没有 5 小时窗口。

## 坑一：$5 档的 5 小时窗口

$5 档不让你一下午烧完 $100。官方规则是：一个固定的 5 小时窗口（没有活跃窗口时，从你第一笔精选模型请求开始计时）最多只能支取月度额度的 **20%**。对 GLM 5.3 来说每个窗口 $20 标价用量，对 DeepSeek V4.1 Flash 是 $10。

跑编程 Agent 的下午很容易撞上这个限制。重置按时间走，Token Pass 标签页显示 UTC 重置时间，`Retry-After` 响应头会给出等待秒数。不想被卡就上 $20 的 Plus 档。

## 坑二：普通 Key 会回退扣你的 AI Gateway 余额

到限额之后会发生什么，取决于你用的 Key 类型：

- **标准 AI Gateway Key、OIDC token 或 Vercel 账号登录：** 请求会回退到正常 provider 链继续服务，但按上游价格从你团队的 AI Gateway credits 扣钱。不想被意外扣费，就别用这类 Key 跑 Token Pass。
- **Token Pass 专用 Key：** 严格封顶。撞到 5 小时限回 `429`，月度额度用完回 `403`，调用非精选模型也回 `403`——不回退、不多扣钱。创建时在 Advanced Configuration 打开 **Restrict to Token Pass only**，或用 `vercel ai-gateway api-keys create --token-pass`。

想要硬封顶就用专用 Key，代价是它也只能用这 8 个模型：非精选模型、图片/视频/音频/嵌入模型，以及精选模型的"fast 变体"，Token Pass 一概不覆盖。

另外，Token Pass 自带零数据保留（ZDR）；额度没用完时，Vercel 免掉团队级 ZDR 那项 $0.10 / 1,000 请求的费用。但回退到其它 provider 的请求默认不保证 ZDR，除非团队开了全局 ZDR 强制。

## 圣诞捆绑：$10 拿 Pro + Token Pass 首月

12 月 18 日还有一条单独的 Changelog：**$10 拿 Pro + Token Pass 的首月**，包含最多 $100 Token 额度、$20 月度基础设施抵扣额，以及一个首年免费域名。活动从太平洋时间 2026-12-18 13:30 到 2027-01-03 23:59，限两个产品都未用过的团队，之后按 $25/月自动续费，不取消就会一直收。Token 额度只适用于 Token Pass 的精选模型。

## Token Pass 和 Poixe AI 这类按量中转怎么选

Token Pass 是订阅制、额度月底清零、模型固定；Poixe AI 是按量计费、$5 起充、覆盖各大厂商、官方价 8 折。两边 2026-12-19 核对口径如下：

| | Vercel Token Pass | Poixe AI |
|---|---|---|
| 计费方式 | 每团队 $5 或 $20/月，月度重置 | 按量计费，$5 起充 |
| 额度有效期 | 每个计费周期清零 | 余额充值制 |
| 模型范围 | 8 个精选开源模型 | 186 个（2026-12-19），含 Claude、GPT、Gemini、Grok、Qwen、DeepSeek、Kimi |
| 免费模型 | 无 | 约 106 个免费模型 |
| 前沿模型（Claude / GPT / Gemini） | 不覆盖 | 覆盖，官方价 × 0.8 |
| 硬封顶 | 只有 Token Pass 专用 Key 可以 | 充多少花多少 |
| 数据策略 | 零数据保留 | 标准网关转发 |

如果你主力就是 GLM 5.3、DeepSeek V4.1 Flash 或 Kimi K3.1 Pro，想要一份可预期的月账单，$5 换最高 $100 标价额度很难不动心——前提是每次 5 小时窗口别超 20%，或者直接付 $20。如果你需要一个 Key 跑 Claude、GPT、Gemini 全家桶，或者受不了月底清零的额度，Token Pass 替代不了按量中转。

## 参考来源

- [Vercel Changelog — Token Pass now starts at $5 for up to $100 in tokens](https://vercel.com/changelog/token-pass-now-starts-at-5-for-up-to-100-in-tokens)（2026-12-18）
- [Vercel Changelog — Holiday bundle: $10 for Pro and Token Pass](https://vercel.com/changelog/holiday-bundle-10-for-pro-and-token-pass)（活动时间与续费价格）
- [Vercel Docs — Vercel Token Pass](https://vercel.com/docs/ai-gateway/token-pass)（档位、5 小时窗口、各模型可抵额度、标价、ZDR、FAQ；页面更新于 2026-12-17，2026-12-19 核对）
- [Vercel Docs — Token Pass Models and Routing](https://vercel.com/docs/ai-gateway/token-pass/models-and-routing)（路由、回退、专用 Key、403/429 错误）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [Poixe 价格页](https://poixe.com/pricing)（186 个模型、约 106 个免费、8 折、$5 起充；2026-12-19 核对）
- 本站相关：[Gemini Helium 每任务成本](/blog/posts/zh/gemini-helium-cost-per-task/)、[最便宜的编程 LLM API](/blog/posts/zh/cheapest-llm-api-for-coding/)、[OpenRouter vs Poixe AI](/blog/posts/zh/openrouter-vs-poixe-ai-2026/)
