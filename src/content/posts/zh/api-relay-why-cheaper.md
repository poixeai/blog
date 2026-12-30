---
title: "中转 API 为什么便宜？拆开 8 折价目表：折扣从哪来、什么照原价收（2026）"
pubDatetime: 2026-12-30T17:20:00Z
modDatetime: 2026-12-30T17:20:00Z
description: "中转 API 为什么比官方便宜？本文拆开一份公开的价格接口：1,389 行、8 个厂商、188 个模型名，每行都标 0.8 折。再列折扣的真实来源、哪些项目永远不打折（缓存写入、思考 token、图片模型），以及什么时候直连反而更便宜（Batch 5 折、DeepSeek 错峰 5 折）。"
tags: [api-gateway, pricing, llm-api, api-relay]
draft: false
ogImage: "../../../assets/images/blog/api-relay-why-cheaper-cover.png"
---

![Poixe AI 价格页：8.0 折徽章、划掉的原价与折后价](../../../assets/images/blog/api-relay-why-cheaper-cover.png)

*Poixe 价格页，2026-12-31 抓取：每行都标着划掉的原价、折后价和「8.0 折」徽章；带 free 徽章的行不收费。*

搜「中转 API 为什么便宜」，能看到各种传说：盗刷的 Key、订阅转卖、拿你的提示词去挖矿。这些确实存在，但正规的中转会把价格表公开出来，算一下就会发现很无聊：拿厂商官方价乘以 0.8。

下面拆开这份公开价格表：里面有什么、20% 的折扣能从哪来、哪些项目根本不打折，以及什么时候直连厂商反而更便宜。

## 公开价格表里有什么

`GET https://backend.poixe.com/api/tool/price_v2` 不需要鉴权，返回约 395 KB 的 JSON。**2026-12-31** 解析结果是：**1,389 行**，8 个厂商（chatgpt 900 行、claude 196、qwen 100、gemini 92、grok 34、kimi 25、doubao 24、deepseek 18），覆盖 **188 个不同的模型名**——和 `GET https://api.poixe.com/v1/models` 返回的 188 个 id 完全对得上。

每一行都带 `level_config: {"2000": 0.8}`。这个字段名是旧「等级体系」的遗留：Poixe 文档写明该体系已于 **2026 年 12 月 8 日**废除，统一改成「官方价格 + 平台折扣」。两个要注意的例外：1,389 行里有 **696 行标价 0/0/0**（只是列出来的渠道，并不在售，比如 `chatgpt/groq/gpt-5.4-mini`）；`cli2api` 渠道的行标的是 **0.6**，不是 0.8。

| 模型（default 渠道） | 官方原价 输入 / 输出（每 1M） | × 0.8 |
|---|---|---|
| gpt-5.4-mini | $0.75 / $4.50 | $0.60 / $3.60 |
| gpt-6.3-astra | $8.00 / $40.00 | $6.40 / $32.00 |
| claude-opus-5-6 | $4.00 / $20.00 | $3.20 / $16.00 |
| claude-sonnet-5-6 | $2.00 / $10.00 | $1.60 / $8.00 |
| gemini-4-carbon | $4.00 / $20.00 | $3.20 / $16.00 |
| gemini-4-neon | $3.00 / $15.00 | $2.40 / $12.00 |
| kimi-k3 | $2.94 / $14.71 | $2.35 / $11.77 |
| deepseek-flash | $0.2985 / $1.194 | $0.24 / $0.96 |

最后两行不是整数，这恰恰是线索：`kimi-k3` 列 $2.94 而不是 Moonshot 官方的 $3.00，`deepseek-flash` 列 $0.2985 而不是 DeepSeek 峰时的 $0.30。两者都是人民币价折算美元的结果，差 2% 和 0.5%——只有老老实实按别人价目表算账的中转，才会出现这种零头。

## 20% 的折扣从哪来

Poixe 文档把计费写成三步：按厂商官方单价算出官方费用 → 在官方费用上加平台折扣 → 从余额扣折后金额。折扣本身是定价策略，但能打折的空间，来自每家厂商自己价目表里本来就有东西：

![Poixe 文档：计费逻辑三步](../../../assets/images/blog/api-relay-why-cheaper-2.png)

*Poixe 文档「模型价格」页，2026-12-31 抓取：先算官方费用，再乘平台折扣，最后只扣折后金额。*

| 折扣来源 | 有据可查的例子 |
|---|---|
| 平台统一折扣 | 公开价格表里所有付费行 × 0.8；文档示例：$1 官价 → 实扣 $0.80 |
| Batch 批量接口 5 折 | OpenAI Batch API、Claude Message Batches、Gemini Batch API 都按 50% 计费 |
| 缓存读取 | Claude 缓存读 $0.20 vs 输入 $4（5%）；GPT-5.4-mini $0.075 vs $0.75（10%） |
| 错峰价 | DeepSeek 在 UTC 周一至周五 01:00–04:00、06:00–10:00 之外全部半价 |
| 区域/币种官价 | Kimi K3 人民币价折出 $2.94；DeepSeek 折出 $0.2985 |
| 订阅转 API 渠道 | `cli2api` 渠道部分模型标 0.6——把包月编程套餐桥接成 API |
| 免费模型 | 价格页有 free 徽章，站内免费专区口径约 106 个模型 |

注意这份清单里没有「盗」。一个中转按量进货、把异步任务排进 Batch、把缓存命中率维持住、再打 20% 平台折扣，就是在做很薄的零售毛利，不需要犯罪。

## 什么照原价收（折扣打不掉的溢价）

折扣乘在官方费用上，所以厂商加价的部分一分都不会少：

- **缓存写入。** Claude Opus 5.6 的缓存写入 5 分钟 TTL 标 $5/1M（输入的 1.25 倍）、1 小时标 $8（2 倍）；打 0.8 折之后是 $4.00 和 $6.40，仍然是普通输入 token 的倍数。
- **思考 token。** Gemini 4 Carbon 的推理 token 按下输出价计费，一个带 3,000 思考 token 的「便宜」回答其实是三倍价钱。
- **2027 年 1 月 12 日起 Gemini 缓存写入**按基础输入价 1.25 倍计费、默认 5 分钟 TTL——用 Google 系模型的人会多一行新账单。
- **图片、视频模型。** 它们不是按 token 算。Poixe 的计费行里会多出「图像输出（每百万 Token）」这一项，或者干脆按张、按秒计费，所以「8 折」并不是总价。
- **厂商按次收费的工具。** DeepSeek 的 Search / Fetch API 按 $0.75 / 1000 次计费，这种单位按它自己的价走。

## 算一笔账：8 折真是最便宜吗？

一个 10M 输入 / 2M 输出的任务，三种买法：

| 模型 | 官方原价 | 中转 8 折 | 厂商 Batch（−50%） |
|---|---|---|---|
| gpt-5.4-mini | $16.50 | $13.20 | $8.25 |
| claude-sonnet-5-6 | $40.00 | $32.00 | $20.00 |
| claude-opus-5-6 | $80.00 | $64.00 | $40.00 |
| gemini-4-carbon | $80.00 | $64.00 | $40.00 |
| deepseek-flash（峰时） | $5.40 | $4.30 | $2.70 |

最容易被忽略的是 Batch 那一列。任务如果能等 24 小时，厂商自己的 Batch 接口 5 折，每一行都比中转的 8 折便宜。DeepSeek 也一样：直连错峰价 $0.15 / $0.60，只有中转价目表所基于的峰时价一半——同样这个任务 $2.70 对 $4.30。

所以老实点的结论是：**中转的 8 折是给同步请求的便利折扣，不是地板价。** 你得到的是便宜 20%、一张美元账单、支持支付宝充值（$5 起）。但如果能用 Batch、能排错峰、能把缓存命中率做上去，厂商自己的折扣更大。

## 自己怎么验一份中转价目表

1. `curl -s https://backend.poixe.com/api/tool/price_v2 | head -c 2000`——连公开价格接口都没有的站，本身就是一条信息。
2. 拿原价列和厂商官网价格页对一遍：差 2% 通常是汇率，差 50% 是另一种商业模式。
3. 乘以折扣后，发一条真实请求，看响应里的 `usage` 对不对得上。
4. 标价 0 的行要分辨：通常是「列出来但不在售」的渠道，不是免费模型。
5. 看价格表是否区分厂商。Poixe 是区分的：同一个模型名可以有 `openai` 行和 `openrouter` 行、价格不同，`default` 会在其中做路由。

## 红灯

- **前沿模型长期 0.4 折甚至更低，又没有 Batch / 错峰的说法。** 差价总得有来源：转卖订阅、转卖账号、或者泄漏的 Key。Anthropic 条款明确禁止转售服务、禁止用输出训练竞品，执法落到发起调用的那个账号上。
- **没有公开价目表、没有按模型的折扣字段。** 你没法验证自己按什么价被收费。
- **换模型。** 收 `claude-opus-5-6` 的钱、路由到便宜模型——响应的 `model` 字段和指纹检测是你唯一的证据。

## 参考来源

- [Poixe AI 价格接口（公开 JSON）](https://backend.poixe.com/api/tool/price_v2) — 2026-12-31 解析：1,389 行、8 厂商、188 个模型名、`level_config` 0.8 / cli2api 0.6
- [Poixe AI 价格页](https://poixe.com/pricing) 与 [Poixe 文档 — 模型价格](https://docs.poixe.com/cn/docs/models-pricing/pricing) — 三步计费、等级体系 2026-12-08 废除
- [Poixe 模型列表](https://api.poixe.com/v1/models) — 188 个 id，2026-12-31
- [Anthropic — Pricing](https://platform.claude.com/docs/en/about-claude/pricing) — 缓存写入 1.25 倍 / 2 倍
- [OpenAI — API pricing](https://developers.openai.com/api/docs/pricing) 与 [Batch API](https://developers.openai.com/api/docs/guides/batch)
- [Anthropic — Batch processing](https://platform.claude.com/docs/en/build-with-claude/batch-processing)
- [Google — Gemini API pricing](https://ai.google.dev/gemini-api/docs/pricing) 与 [Batch API](https://ai.google.dev/gemini-api/docs/batch-api)
- [DeepSeek — Models & Pricing](https://api-docs.deepseek.com/quick_start/pricing) — 峰时/错峰价，2026-12-31 核对
- [Anthropic — Commercial Terms of Service](https://www.anthropic.com/legal/commercial-terms) — D.4 使用限制
