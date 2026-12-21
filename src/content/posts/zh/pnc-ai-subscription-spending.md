---
title: "PNC 数据：约 6% 美国家庭付费订阅 AI，Claude 用户月均 $45、ChatGPT 用户 $22（2026）"
pubDatetime: 2026-12-21T16:10:00Z
modDatetime: 2026-12-21T16:10:00Z
description: "PNC Economics Research 2026 年 12 月消费者报告：AI 订阅支出同比 +175%，约 6% 家庭至少订阅一项，ChatGPT 占订阅金额 57%、Claude 占 23%，Claude 订阅者月均 $45 vs ChatGPT $22。再算一笔账：同样的 $45 换成 API 在 Poixe AI 8 折下能跑多少 Token。"
tags: [ai-subscriptions, pricing, claude, chatgpt, industry]
draft: false
ogImage: "../../../assets/images/blog/pnc-ai-subscription-spending-cover.png"
---

![PNC Economics Research 图表：按厂商划分的付费 AI 订阅家庭占比，2026 年 11 月 ChatGPT 4.4%、Gemini 1.1%、Claude 0.9%、Grok 0.2%](../../../assets/images/blog/pnc-ai-subscription-spending-cover.png)

*PNC Economics Research《Consumer Health Check》2026 年 12 月，Figure 11：PNC 样本家庭中为各 AI 厂商付费的比例（非全国代表性数据）。*

美国人为聊天机器人付的钱，现在已经能被银行卡流水看见了。PNC Economics Research 的 **2026 年 12 月 Consumer Health Check**（标题「From shopping carts to chatbots」）给出数据：11 月 **AI 订阅支出同比 +175%**，约 **6% 的受追踪家庭至少为一项 AI 订阅付费**，PNC 估计这个比例大约每 11 个月翻一倍。

报告作者是 PNC 经济分析主管 Brian LeBlanc，数据来自 2019 年 1 月起固定抽样的一批 PNC 存款客户，看的是 PNC 借记卡和信用卡流水。不是全国调查，但这是少有的、能看到普通家庭每月到底为 AI 掏多少钱的一手数据。

## 报告里的数字

| 指标（2026 年 11 月） | 数值 |
|---|---|
| AI 订阅支出同比 | +175% |
| 至少付一个 AI 订阅的家庭占比 | 约 6% |
| 翻倍周期 | 约 11 个月 |
| 付费家庭平均月支出 | $29（一年前 $25） |
| 付费家庭年化支出 | $348（一年前 $300） |
| 付费家庭占比：ChatGPT / Gemini / Claude | 72% / 18% / 15% |
| 订阅总金额占比：ChatGPT / Claude / Gemini / 其他 | 57% / 23% / 13% / 2.5% |
| 订阅者平均月支出 | Claude $45，ChatGPT $22 |

家庭占比加起来超过 100%，因为有些家庭同时订了两三家。PNC 还给了样本全体家庭口径：ChatGPT 4.4%、Gemini 1.1%、Claude 0.9%、Grok 0.2%。

![PNC Economics Research 图表：有付费 AI 订阅的家庭占比，2023 年 0.4%、2025 年 1.3%、2026 年 2.6%，2026 年 11 月 6.1%](../../../assets/images/blog/pnc-ai-subscription-spending-2.png)

*同一份报告的 Figure 9：有付费 AI 订阅的 PNC 家庭占比，2026 年 11 月为 6.1%。*

$45 对 $22 这个差距是重点。PNC 的解读是：Claude 订户里付高于标准 $20/月套餐的人更多——也就是重度写代码、跑 Agent 的那批用户；ChatGPT 用户基数大得多，大多停在标准档。按金额算，ChatGPT 拿走 57%，Claude 用五分之一的家庭拿到 23%。

## 这些数据的盲区

PNC 自己写明了：通过 App Store、Google Play、运营商话费或非 PNC 卡扣款的订阅，在数据里看不全，所以 6% 的比例和总金额大概率被低估。银行建议看趋势和厂商相对变化，别把绝对值当国家标准。另外 72/18/15 是「付费家庭」口径，57/23/13 是「金额」口径，$22 和 $45 也来自卡流水，不是用量统计。

## 同样 $45，换成 API 能跑多少

订阅是包月座位，API Key 是水表。按 Poixe AI **2026-12-21** 的价格快照（level 2000 = 0.8，也就是官方价 8.0 折），按 90% 输入 / 10% 输出的比例——大致是写代码和聊天的流量形状——同样 $45 能买到的 Token：

| 模型 | 官方价 输入 / 输出（每百万） | Poixe 8 折 输入 / 输出 | 每百万混合 Token 成本 | $45 能买混合 Token | $22 能买混合 Token |
|---|---|---|---|---|---|
| `claude-opus-5-5` | $4 / $20 | $3.20 / $16.00 | $4.48 | 10.0M | 4.9M |
| `claude-sonnet-5-5` | $2 / $10 | $1.60 / $8.00 | $2.24 | 20.1M | 9.8M |
| `claude-haiku-5-5`（提示 ≤100K） | $0.10 / $0.50 | $0.08 / $0.40 | $0.112 | 401M | 196M |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 | $8.96 | 5.0M | 2.5M |
| `gpt-6-luna` | $0.10 / $0.50 | $0.08 / $0.40 | $0.112 | 401M | 196M |
| `gemini-4-neon` | $3 / $15 | $2.40 / $12.00 | $3.36 | 13.4M | 6.5M |
| `deepseek-flash` | $0.30 / $1.19 | $0.24 / $0.95 | $0.31 | 145M | 71M |

换句话说，Claude 订户平均那 $45，在 Opus 5.5 上是 1000 万混合 Token，在 Sonnet 5.5 上是 2000 万，在 Haiku 5.5 上约 4 亿。算多还是算少，完全看你干什么：跑一星期 Agent 写代码，Token 是以百万、千万计地烧；每天聊几句，水表基本不动。

## 什么时候还是订阅划算

- **每天在官方 App 里重度用。** 订阅捆绑了桌面端、手机端、记忆、项目和宽松额度；Anthropic 的 API 没有免费层，最低充值 $5。
- **图个确定性。** $20 一个月不会吓到你，忘关的 Agent 循环会。
- **一个座位一个人。** PNC 的数据里前三家加起来 105%，说明不少家庭已经在为两份订阅付钱。

按量付费更适合：用得零散；一个 Key 要调多家模型（Poixe 上有 186 个模型 ID、约 106 个免费，$5 起充，Chat Completions / Responses / Anthropic Messages 三协议同一个 Key，`https://api.poixe.com/v1`，Anthropic Messages 基址是 `https://api.poixe.com`）；或者需要给花费设上限。如果你的 AI 账单已经是卡上固定一行 $45，不妨拿同等工作量对比一个月 API 账单再决定。

## 参考来源

- PNC Economics Research《Consumer Health Check》2026 年 12 月「From shopping carts to chatbots」：https://www.pnc.com/en/about-pnc/media/economic-reports/consumer-health-check/consumer-health-check-2026-december.html
- Anthropic Claude 定价（API 无免费层、最低 $5）：https://platform.claude.com/docs/en/about-claude/pricing
- Poixe AI 价格页：https://poixe.com/pricing
- Poixe 文档：https://docs.poixe.com/cn
- Poixe 价格接口快照，2026-12-21（`price_config` × `level_config` 0.8）
