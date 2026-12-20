---
title: "Gemini 4 Neon API 价格：官方 $3/$15，Poixe 8 折后 $2.40/$12，附调用示例（2026）"
pubDatetime: 2026-12-20T09:15:00Z
modDatetime: 2026-12-20T09:15:00Z
description: "Gemini 4 Neon（gemini-4-neon）官方价：输入 $3 / 输出 $15 每百万 Token，无免费额度，只支持隐式缓存。走 Poixe 同一模型 ID 按官方价 8 折扣费：$2.40 / $12.00，一个 Key 186 个模型。含各档价格表、算例与 curl。"
tags: [gemini, google, 价格, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/gemini-4-neon-api-pricing-cover.png"
---

![Gemini 4 Neon 官方发布图：霓虹灯招牌（Google）](../../../assets/images/blog/gemini-4-neon-api-pricing-cover.png)

*Google 为 Gemini 4 Neon 做的发布图，2026-11-18 公布（blog.google）。*

Gemini 4 Neon（`gemini-4-neon`）是 Gemini 4 家族里的中间档：2026 年 11 月 18 日发布，定位在 Gemini Hydrogen 和 Gemini Carbon 之间，默认 `high` 思考等级，并且和 Hydrogen 一起是仅有的两个支持 `xhigh` 的 Gemini 4 模型。Google 的官方价是 **输入 $3、输出 $15（每百万 Token）**，只走付费档。下面把各档价格、算例、怎么调用，以及在 Poixe 上同一模型 ID 的实际扣费一次讲清。

## Google 官方价：Gemini 4 Neon 各档

| 档位 | 输入 / 百万 | 缓存命中 / 百万 | 输出 / 百万 |
|---|---|---|---|
| Standard | $3.00 | $0.15 | $15.00 |
| Batch | $1.50 | $0.075 | $7.50 |
| Flex | $1.50 | $0.075 | $7.50 |
| Priority | $5.40 | $0.27 | $27.00 |
| Contributor（邀请制） | $1.50 | $0.075 | $7.50 |

比单价更要紧的三件事：

- **输出价含思考 Token。** Neon 默认 `high` 思考，回答看着短，账单可能是另外两倍三倍。想省钱先降 thinking level，别先砍 `max_output_tokens`。
- **没有免费额度。** Google 价格页上 Neon 每一行 Free Tier 都写着 Not available；消费者只能在 Google AI Pro / Ultra 里用。
- **只有隐式缓存。** 缓存命中 $0.15 / 百万（相当于 95% 折扣），但不支持显式 `cachedContents`，也就不用另外算缓存存储费。

Batch 和 Flex 是标准价的一半，Priority 是 1.8 倍；Contributor 是邀请制 5 折，代价是 Google 可以用你的提示词训练。

![Google Gemini Neon 官方定价页截图](../../../assets/images/blog/gemini-4-neon-api-pricing-2.png)

*Google 定价页的 Gemini Neon 一节（截图于 2026-12-20）：输入 $3.00、输出 $15.00、缓存输入 $0.15，免费档 Not available。*

## Poixe 上的价格：输入 $2.40、输出 $12.00

Poixe 的计费文档写得明白：先用厂商官方价算出官方成本，再乘平台折扣，最后从美元余额里扣。2026-12-20 付费模型的平台折扣是 **8.0 折（× 0.8）**：

| 项目 | Google 官方价 | Poixe（× 0.8） |
|---|---|---|
| 输入 / 百万 | $3.00 | **$2.40** |
| 缓存命中 / 百万 | $0.15 | **$0.12** |
| 输出 / 百万 | $15.00 | **$12.00** |

Poixe 价格接口里 `gemini-4-neon` 只有一条「标准」行。Batch、Flex、Priority 是 Google 直连的档位，Poixe 这一行按标准价算。充值 $5 起，同一个 Key 能调 186 个模型（2026-12-20 `/v1/models` 实测 186 个 ID）。

和同家族比一比：

| 模型 | Google 官方 输入 / 输出 | Poixe 输入 / 输出 | Google 免费档 |
|---|---|---|---|
| Gemini 4 Carbon | $4 / $20 | $3.20 / $16.00 | 无 |
| Gemini 4 Neon | $3 / $15 | $2.40 / $12.00 | 无 |
| Gemini Helium | $1.50 / $7.50 | $1.20 / $6.00 | 免费 |
| Gemini 4 Hydrogen | $1.50 / $7.50 | $1.20 / $6.00 | 免费 |

Neon 的输入输出单价都比 Carbon 便宜 25%，是 Helium 的两倍。

## 一次请求到底花多少钱

算例：100 万新输入 Token + 20 万输出 Token，不用缓存。

- Google 官方：$3.00 + 0.2 × $15.00 = **$6.00**
- Poixe：$2.40 + 0.2 × $12.00 = **$4.80**

同样请求，100 万输入全部命中隐式缓存：

- Google 官方：$0.15 + 0.2 × $15.00 = **$3.15**
- Poixe：$0.12 + 0.2 × $12.00 = **$2.52**

注意那 20 万输出里含思考 Token，开 `xhigh` 长思考会比这个算例贵。

## Gemini 4 Neon 有免费额度吗？

没有。Google 免费档每一格都是 Not available，而且官方特别注明「处理的每个 Token 都计费」，包括思考 Token 和开 grounding 时的工具系统提示。Poixe 免费页写着「57%+ 模型免费」，但 Neon 在 Poixe 也是付费行——8 折是折扣，不是白送额度。

## 在 Poixe 上怎么调用 gemini-4-neon

Poixe 一个域名支持四种文本协议，不做协议转换。原生 Gemini 走 Gemini Content 协议：

```bash
curl "https://api.poixe.com/v1beta/models/gemini-4-neon:generateContent" \
  -H "x-goog-api-key: $POIXE_API_KEY" \
  -H 'Content-Type: application/json' \
  -X POST \
  -d '{"contents":[{"parts":[{"text":"用两句话解释 Batch 计价。"}]}]}'
```

如果你的客户端只认 OpenAI 写法，同一个模型 ID 也能走 `https://api.poixe.com/v1/chat/completions`。Neon 默认 `high`，可用 `low` / `medium` / `high` / `xhigh`，思考 Token 按输出计费并在 usage 里单独列出。

## 换模型前要知道的规格

- **上下文：** 输入、思考、输出共用一个 1,048,576 Token 窗口；同步输出上限 65,536，更长要靠 `background` 或客户端续写（long decode）。
- **输入：** 文本、图片、视频、音频、PDF 和 Office 文档；输出只有文本——不能生成图片、音频，也没有 Live API。
- **能力：** 代码执行、函数调用、结构化输出、搜索/地图 grounding、computer use、文件搜索都支持；不支持显式上下文缓存。
- **Google 自己给的数字：** Artificial Analysis 智能指数 `xhigh` 下 61 分（Google 称总榜第 3）、Vals Index 第 2（70.9%），默认 `high` 下每任务成本比 Carbon 低 32%。
- **迁移：** 请求结构和其它 Gemini 4 一样，改模型 ID 就换过来了。

## 参考来源

- [Introducing Gemini 4 Neon](https://blog.google/innovation-and-ai/models-and-research/gemini-models/introducing-gemini-4-neon/) — Google，2026-11-18
- [Gemini API 定价页 — Gemini Neon](https://ai.google.dev/gemini-api/docs/pricing#gemini-4-neon) — 2026-12-20 查
- [Gemini 4 Neon 模型页](https://ai.google.dev/gemini-api/docs/models/gemini-4-neon)、[What's new in Gemini Neon](https://ai.google.dev/gemini-api/docs/whats-new-gemini-4-neon) — 2026-12-20 查
- [Poixe 文档 — 模型价格](https://docs.poixe.com/cn/docs/models-pricing/pricing)、[Google Gemini Content 协议](https://docs.poixe.com/cn/api-reference/text-api/google-gemini-content/overview)
- 2026-12-20 实测：`GET https://api.poixe.com/v1/models` → 186 个 ID；价格接口 `gemini/default/gemini-4-neon` = 3 / 0.15 / 15，折扣 0.8
