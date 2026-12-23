---
title: "Mistral API 价格 2026：免费层已经没了（402 报错 2314）、Mistral 5 Nano $0.105 起，还有那个 $3 解数学题的故事"
pubDatetime: 2026-12-23T02:20:00Z
modDatetime: 2026-12-23T02:20:00Z
description: "2026-12-23 核对的 Mistral API 价格：Mistral 5 Nano $0.105/$0.3、Mistral 5 Flash $0.21/$0.6（每百万 token），Discovery 团队说的「四个 Erdős 问题不到 3 美元」，以及为什么免费账号调 API 直接 402（code 2314）。"
tags: [mistral, api-pricing, api-gateway, model-launch]
draft: false
ogImage: "../../../assets/images/blog/mistral-api-pricing-cover.png"
---

![Mistral Discovery：AI for Science & Science for AI. Open to all.](../../../assets/images/blog/mistral-api-pricing-cover.png)

*Mistral 12 月 22 日发布的 Mistral Discovery 公告配图。*

12 月 22 日，Mistral 宣布成立 [Mistral Discovery](https://mistral.ai/news/mistral-discovery/)：一个十来个人的研究团队，说要做「Bell Labs 精神」的开放科学，合作方名单里有 CNRS、INRIA、CERN、ASML、三星。公告里的数字很适合传播——Mistral 5 Nano 在一台学生笔记本上解出了四个 Erdős 问题，花了不到 3 美元；Mistral 5 Flash 在今年 IMO 拿了 42/42 满分，花费不到 1 美元，而 Claude Fable 5 是 51 美元。

这些数字值得一看，但开发者真正会搜的问题它没回答：Mistral API 现在多少钱？有免费额度吗？值不值得换过去？下面按 Mistral 官方文档 12 月 23 日的原文核一遍。

## Mistral API 现在什么价

官方有两张表有用：[定价页](https://docs.mistral.ai/inference/pricing)（USD/EUR，每百万 token，分 Standard / Batch / Priority 三档）和[模型对比页](https://docs.mistral.ai/inference/model-selection)（上下文、许可证、状态）。Standard 档、全局端点、美元价：

| 模型 | 输入 | 缓存输入 | 输出 | 上下文 | 状态 |
| --- | --- | --- | --- | --- | --- |
| Mistral 5 Nano | $0.105 | $0.0125 | $0.30 | 1M | Public Preview |
| Mistral 5 Flash | $0.21 | $0.025 | $0.60 | 1M | Public Preview |
| Mistral Small 4 | $0.15 | – | $0.60 | – | GA |
| Mistral Large 4 | $0.70 | $0.07 | $2.10 | 1M | GA |
| Ministral 3（3B / 8B / 14B） | $0.10 / $0.15 / $0.20 | – | $0.10 / $0.15 / $0.20 | – | GA |
| Magistral Small / Medium | $0.50 / $2.00 | – | $1.50 / $5.00 | – | GA |

两个容易忽略的点：定价页有个「Regional inference (+10%)」开关，选 EU 区域推理要加一成；另外这张表已经不只有 Mistral 自家模型——DeepSeek V4.1 Flash 1017 卖 $0.30 输入 / $0.007 缓存 / $1.20 输出，GLM 5.3 Flash $0.15 / $0.03 / $0.50，GLM 5.3 和 GLM-5.4 都是 $1.40 / $4.40。La Plateforme 现在是个混合货架。

![Mistral 官方文档定价表，2026-12-23](../../../assets/images/blog/mistral-api-pricing-2.png)

*docs.mistral.ai 的 Generalist models 表格，2026-12-23 截图：前两行就是 Mistral 5 Nano 和 Flash。*

## Mistral API 有免费额度吗？没有，调一次就 402

这就是 2024 年那套说法还在被引用的地方。官方[用量与速率限制](https://docs.mistral.ai/admin/billing-usage/usage-limits)写得很直白：Free 模式只有 Vibe 和 Studio 的月度试用额度，**没有 API 用量**。你可以在 Studio 里建 API Key，但所有 chat completion 都会返回 HTTP `402`、错误码 `2314`，直到你开通预付费余额的 pay-as-you-go，或者升级到 Pro / Max / Team。

计费规则（出自[订阅页](https://docs.mistral.ai/admin/billing-usage/subscriptions)）：

- Pro、Max、Team 含 API 用量；Max 的 API 月度额度是 Pro 的 5 倍，但速率限制和 Pro 一样。
- 含的月度额度每月重置；用完以后只有开了 pay-as-you-go 且预付费余额够，才会继续扣费。
- 第三方编程工具、harness 的调用算进 API 额度，不算 Vibe。
- 速率限制（每分钟 token 数、每秒请求数）按模型给，在 Admin Panel › API › Rate limits 里看。

所以「mistral api free tier limits」一句话就能答完：没有免费 API 层，要么买带月度的付费计划，要么充预付费余额。

## Discovery 那些数字说明了什么、没说明什么

公告里的结果（都是 Mistral 自己跑的评测）：

- **四个 Erdős 问题**：Mistral 5 Nano 在笔记本上给出四个解，总花费不到 3 美元。
- **IMO 42/42**：Mistral 5 Flash 和 Claude Fable 5 都满分，Flash 不到 1 美元，Claude 是 51 美元；Nano 用约 2 美元过了 29 分的金牌线。
- **Putnam（12 月 5 日）**：Nano 和 Flash 都是 12 题过 11 题（Nano 的 C2、Flash 的 D3 有小错）。
- **榜单**：Mistral 5 Flash 和 Nano 在 CritPt、RiemannBench、BrokenArXiv、MathArena 上是开源权重第一梯队，CritPt 和 RiemannBench 上超过了 Claude Fable 5.1，体积大约只有 Kimi K3.1 的七分之一。
- **团队与伙伴**：约 12 名科学家，和 École Polytechnique 出了两篇物理论文（arXiv:2612.08449、arXiv:2612.15105），和 CERN 签了意向书要做基于模拟 LHC 对撞数据的模型，另有 ASML、三星的合作项目。

坑在哪：这些成绩全是公司自测——沙盒、无联网、无工具、由另一个前沿模型打分，污染检测是 Mistral 自己描述的方法，外部没有复核过；两个 Mistral 5 模型状态还写着 Public Preview，前一版发布说明里的许可是「修改版 MIT」而不是标准 MIT。

## 只想要便宜 token 的话

Poixe AI 没有 Mistral 模型——2026-12-23 10:00 CST 的 `/v1/models` 快照是 188 个 ID，里面没有 Mistral。所以你要 `mistral-5-flash` 这个具体模型，只能去 La Plateforme 按上表买。如果只是要便宜模型写代码或批量处理文本，不挑厂商，同一天 Poixe 上常年 8.0 折（原价 × 0.8）的价格是这样：

| Poixe 上的模型 | 原价 输入 / 输出 | 8.0 折后（输入 / 输出） | 缓存输入 |
| --- | --- | --- | --- |
| DeepSeek V4 Flash | $0.2985 / $1.1940 | $0.2388 / $0.9552 | $0.0048 |
| Kimi K2.7 Code | $0.96 / $3.97 | $0.768 / $3.176 | $0.152 |
| Qwen3 Coder 480B | $0.82 / $3.28 | $0.656 / $2.624 | – |
| Doubao Seed 1.6 | $0.11 / $1.10 | $0.088 / $0.880 | – |
| Claude Haiku 5.5 | $0.10 / $0.50 | $0.08 / $0.40 | $0.008 |
| GPT-6 Luna | $0.10 / $0.50 | $0.08 / $0.40 | $0.008 |
| Gemini 3.5 Flash Lite | $0.30 / $2.50 | $0.24 / $2.00 | $0.024 |

单位都是每百万 token。base URL 是 `https://api.poixe.com/v1`，5 美元起充，Claude / Gemini 另有原生端点（Anthropic Messages 是 `https://api.poixe.com`，不带 `/v1`）。DeepSeek V4 Flash 折后 $0.2388 的输入价和 Mistral 5 Flash 的 $0.21 基本同一档；Claude Haiku 5.5 和 GPT-6 Luna 的 $0.08 更接近 Mistral 5 Nano 的 $0.105。也就是说，Discovery 这个故事的重点不是「Mistral 把价格打下来了」，而是「一个百万 token 只要一毛钱的模型，现在能解出来的数学题以前能上新闻」。

对 12 月 22 日更靠谱的总结大概是：不是 Mistral 抄了谁的后路，而是这个小模型的价格档位被要求干以前只有头部模型才干得动的活。迁移前先看两件事：价格表和 Preview 标签。

## 参考来源

- [Mistral Discovery: Frontier AI in the hands of scientists（2026-12-22）](https://mistral.ai/news/mistral-discovery/)
- [Mistral Docs: Pricing](https://docs.mistral.ai/inference/pricing)
- [Mistral Docs: Compare models](https://docs.mistral.ai/inference/model-selection)
- [Mistral Docs: Usage and rate limits](https://docs.mistral.ai/admin/billing-usage/usage-limits)
- [Mistral Docs: Subscription](https://docs.mistral.ai/admin/billing-usage/subscriptions)
- [Poixe AI 定价](https://poixe.com/pricing)
