---
title: "Codex credits 是什么：1 个积分值 4 美分、各模型费率表，以及 12 月 31 日到期的 62,500 积分（2026）"
pubDatetime: 2026-12-30T03:30:00Z
modDatetime: 2026-12-30T03:30:00Z
description: "OpenAI 的 Codex 积分费率正好是 API 原价的 25 倍，所以 1 个积分等于 $0.04 的 token。这里整理常用模型的 Standard 费率表、Fast / Ultrafast 倍率、积分过期规则，以及 9 月那批 Pro 200 一次性 62,500 积分（12 月 31 日到期）该怎么看。"
tags: [codex, credits, openai, api-pricing, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/codex-credits-expire-december-31-cover.png"
---

![OpenAI 定价页 Token rates 表：各模型每百万 token 的积分费率，2026-12-30 截取](../../../assets/images/blog/codex-credits-expire-december-31-cover.png)

*OpenAI 官方 Pricing 页的 Token rates 一节，2026-12-30 截取：Standard 速度下各模型每百万 token 消耗多少积分。*

「Codex credits」是你套餐额度用完时，Settings > Usage 里开始动的那个数。这周不少人都在查它：9 月 30 日发给老 $200「Pro 200」订阅用户的一次性 62,500 积分，到期日就是 2026 年 12 月 31 日。下面把单位是什么、换算成多少钱、在哪里看，一次说清。

## 1 个积分 = $0.04 的 API 原价

拿 Standard 费率表用积分除以 API 原价：GPT-6.3 Astra 每百万输入 token 200 积分、官方价 $8 → 25 倍；GPT-6.2 Sol 是 50 积分、$2 → 25 倍；GPT-6 Luna 是 2.5 积分、$0.10 → 25 倍。缓存输入和输出的比例一样。所以换算很干净：

**1 个积分 = $0.04 的原价 token。** 62,500 积分 = $2,500，正好等于 9 月通知里写的「$2,500 USD value」。这只是价值标尺，不是购买价——积分的实际美元成本取决于你的套餐或协议。

官方给的算法很朴素：每类 token 数量乘以费率，加起来除以一百万。它自己在 GPT-6.2 Sol 上的例子是：10,000 个未缓存输入 = 0.5 积分，1,000 个输出 = 0.25 积分，合计 0.75 积分。用这个模型跑一个典型 Codex 任务约 2–15 积分。

## Standard 费率表

每百万 token 的积分，Standard 速度。**Codex 积分计费没有单独的缓存写入费**，这点和直接调 API 不一样。

| 模型 | 输入 | 缓存输入 | 输出 |
|---|---|---|---|
| GPT-6.3 Astra | 200 | 10 | 1,000 |
| GPT-6.2 Astra | 200 | 10 | 1,000 |
| GPT-6 Astra | 250 | 25 | 1,250 |
| GPT-6.2 Sol | 50 | 2.5 | 250 |
| GPT-6.1 Sol | 50 | 2.5 | 250 |
| GPT-6.1 Terra | 25 | 1.25 | 125 |
| GPT-6 Luna | 2.5 | 0.25 | 12.5 |
| GPT-5.3-Codex | 43.75 | 4.375 | 350 |

对照表下方 OpenAI 列的美元按量价：GPT-6.3 Astra 与 GPT-6.2 Astra 每百万输入 / 缓存 / 输出是 $8 / $0.40 / $40；GPT-6.2 Sol 是 $2 / $0.10 / $10。

## Fast 和 Ultrafast：同一个表，翻倍烧

速度模式才是积分杀手。倍率都相对 Standard，「Credits / PAYG」指已购积分和企业按量付费。

| 模式 | 模型 | 套餐额度 | Credits / PAYG |
|---|---|---|---|
| Fast | GPT-6.3 Astra、GPT-6.2 Astra、GPT-6.2 Sol | 2× | 2× |
| Fast | GPT-6.1 Sol、GPT-6.1 Terra、GPT-6 Astra、GPT-6 Sol、GPT-6 Luna | 2.5× | 2× |
| Ultrafast | GPT-6.2 Astra、GPT-6.2 Sol | 6× | 2027-02-28 前 3×，之后 6× |
| Ultrafast | GPT-6 Astra、GPT-6.1 Sol | 8× | 6× |

一个容易漏掉的脚注：ChatGPT Business 上，Fast 在 2026-12-31 之前按 Standard 费率计。

## 在哪看，用完会怎样

- **查看**：ChatGPT 的 Settings > Usage、Codex 应用的 Usage & Billing、[Codex 用量面板](https://chatgpt.com/codex/settings/usage)，或者 Codex CLI 会话里敲 `/status`。
- **扣费顺序**：先扣套餐额度（Plus 是 5 小时 + 每周；Pro 只有每周、没有 5 小时限制；Business Standard 两个都有）。用完之后，Plus 和 Pro 上的符合条件请求可以自动花你已有的积分，或者自己再买。
- **等重置时**：ChatGPT 里 Instant 的纯文字对话仍然不限。
- **有效期**：购买的积分自购买起 12 个月到期——2026-11-13 之后在日本买的按 180 天——没用完不结转。促销积分按活动条款，所以下面这批才要留意。

## 12 月 31 日到期的 62,500 积分

这批积分来自 2026-09-30 发给老 $200「Pro 200」订阅者的单独通知，当时还宣布下调 Pro 200 的 Work 和 Codex 额度。订阅者在 Hacker News 上贴出的邮件原文是：一次性赠送 62,500 使用积分（价值 $2,500），会出现在 Settings > Usage，2026 年 12 月 31 日到期。

有两件事别搞混。第一，OpenAI **10 月取消了 Pro 200 的额度下调**；这笔补偿是针对一个没落地的改动，第三方核对的说法是它在你套餐额度用完后才开始扣。第二，**OpenAI 公开帮助页里没有 62,500 这个数字**，只有「促销积分看活动条款」的表述。所以能确认的只有你自己账号的 Settings > Usage（或 Codex 应用的 Usage & Billing）。如果那里还有余额，它就是个不用就作废的资金池，适合拿来跑本来会撞周额度的活。

## 另一条路：用 API Key，不碰积分

积分只存在于 ChatGPT 和 Codex 套餐里。用 API Key 跑 Codex CLI 则按 token 走 [API 价格](https://developers.openai.com/api/docs/pricing)——没有套餐额度、没有赠送、也没有过期这回事，模型清单还是同一批。

Poixe 上是原价打 0.8 倍（价格页的「8.0 折」），单位美元 / 百万输入、缓存、输出，2026-12-30 核对：

| 模型 | API 原价 | Poixe 8.0 折 |
|---|---|---|
| GPT-6.3 Astra | 8.00 / 0.40 / 40.00 | 6.40 / 0.32 / 32.00 |
| GPT-6.2 Sol | 2.00 / 0.10 / 10.00 | 1.60 / 0.08 / 8.00 |
| GPT-5.3-Codex | 1.75 / 0.175 / 14.00 | 1.40 / 0.14 / 11.20 |
| GPT-6 Luna | 0.10 / 0.01 / 0.50 | 0.08 / 0.008 / 0.40 |

上面那个 0.75 积分的例子，按 API 原价是 $0.03，Poixe 上 $0.024；而且和积分计费不同，Poixe 的价格表还单列了缓存写入价（GPT-6.3 Astra：原价 $10 / 百万，8 折后 $8.00）。2026-12-30 实测 Poixe `/v1/models` 有 188 个 ID，$5 起充，模型 ID 是裸名（`gpt-6.3-astra`、`gpt-6.2-sol`），改配置就两行。

怎么选看手里有什么：已经在付 Pro 且 62,500 积分还在，就趁 31 日前花掉，反正不额外花钱；如果是自己掏钱充值，积分按原价计费，同样的 token 用 API Key 走中转便宜 20%，而且过期规则也不一样。

## 参考来源

- OpenAI Help Center — [ChatGPT rate card for Plus, Pro, and Business](https://help.openai.com/en/articles/12642688-chatgpt-rate-card-for-plus-pro-and-business)（积分费率、无缓存写入费、官方换算例子、「Do credits expire or roll over?」）
- OpenAI — [Codex pricing / Pricing](https://developers.openai.com/codex/pricing)、[learn.chatgpt.com/docs/pricing](https://learn.chatgpt.com/docs/pricing)（Standard 积分费率、美元费率、速度倍率、套餐）
- OpenAI — [Fast and Ultrafast modes](https://developers.openai.com/codex/agent-configuration/speed)（可用范围与 Pro 档规则）
- Hacker News — [订阅者贴出的 9 月 30 日 Pro 200 通知原文](https://news.ycombinator.com/item?id=49901067)（62,500 积分、$2,500 价值、2026-12-31 到期）
- LATENT — [One Codex grant of 62,500 credits expires December 31, 2026](https://latent.tokyo/en/articles/2026-09-30-codex-62500-credits)（2026-12-18 更新；套餐额度用完后才扣）
- Poixe AI — [价格页](https://poixe.com/pricing) 与 `https://backend.poixe.com/api/tool/price_v2`（原价 + 0.8 倍率、缓存写入价；2026-12-30 查）；`/v1/models`（188 个 ID）
