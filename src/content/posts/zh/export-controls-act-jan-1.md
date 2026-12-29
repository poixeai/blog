---
title: "《出口管制现代化法案》1 月 1 日自动生效：特朗普拒签但放行，Blackwell 继续禁售中国"
pubDatetime: 2026-12-29T14:15:00Z
modDatetime: 2026-12-29T14:15:00Z
description: "2026 年 12 月 27 日特朗普在 Truth Social 表示不会签署 S.6088《出口管制现代化法案》，但也不否决。法案 12 月 21 日送到白宫，按 10 天规则（不含周日）将在 2027 年 1 月 1 日自动成为法律。法案要求什么、没管什么、哪些日期要记住。"
tags: [export-controls, ai-chips, nvidia, policy]
draft: false
ogImage: "../../../assets/images/blog/export-controls-act-jan-1-cover.jpg"
---

![CES 2025 上黄仁勋站在 RTX Blackwell 发布会大屏前](../../../assets/images/blog/export-controls-act-jan-1-cover.jpg)

*CES 2025 上黄仁勋发布 Blackwell 架构。图：Wikimedia Commons，CC0。（发布会这块是消费级 RTX，被禁售的是数据中心 Blackwell。）*

**2026 年 12 月 27 日（周日）**，特朗普在 Truth Social 上表态：他不会签署《Export Controls Modernization Act of 2026》（2026 年出口管制现代化法案，S.6088），但也不会否决。按美国规则，法案送到白宫后 10 天内（不计周日）不签不否，自动成为法律——所以这部芯片法案将在 **2027 年 1 月 1 日无需签字直接生效**。

> "I am not going to sign the Export Controls Modernization Act of 2026 because it is not necessary, and does serious damage to our relationship with China… I will allow this misguided legislation to move forward, but will not sign it."

这是对[我们 12 月 23 日那篇](/blog/posts/zh/ai-chip-export-controls-kimi-ascend/)（众议院 331-0 通过当天）的跟进。这一周变化的是日历，不是条文。

## 决定结果的几个日期

| 日期 | 发生了什么 |
|---|---|
| 2026-12-20 | 参议院无异议通过 |
| 2026-12-21 | 众议院 331-0 通过，法案送交总统（congress.gov 口径） |
| 2026-12-24 | 特朗普对 NBC 说"会签"（"can cause lots of problems, but I'm going to sign it"） |
| 2026-12-27 | 在 Truth Social 反悔：不签、也不否决 |
| 2027-01-01 | 10 天规则到期，自动成为法律 |

据 AP 报道，Nvidia 芯片流向中国的丑闻让国会两党对商务部长 Lutnick 极为不满，出口管制条款随后从更大的国防法案里拆出来单独表决。

## 法案要求什么

- **Blackwell 不得卖给中国**：法案直接禁止向中国出售 Nvidia 更先进的 Blackwell 芯片。
- **卖之前先通知国会**：某些芯片获批卖往中国时，行政部门必须通知国会。
- **出口芯片要能被定位**：出口的芯片需要带位置验证技术，或有其他防止转用的手段（AP 对文本的解读）。
- **提高违规罚则**。
- **拉上盟友**：联邦机构必须与盟友更紧密协作，防止半导体制造设备流向特定国家。
- **收窄审批权限**：CNBC 称法案限制了政府批准先进 AI 芯片对华销售的裁量空间。

中国政府此前已抗议该法案并警告反制（AP）。法案不溯及既往，真正的定义——哪些算"某些芯片"、什么算"位置验证"——要等商务部写细则。

## 它没有做什么

- **跟 API 访问无关**。法案管的是硬件出口，不涉及模型权重、托管 API，也不涉及你手里的 OpenAI / Anthropic / Google API Key。12 月 29 日和 12 月 22 日相比，[Poixe AI 定价页](https://poixe.com/pricing)上没有任何一行变了。
- **没有点名型号清单**。文本里没有逐个列 GPU SKU，边界交给商务部规则。
- **不会立刻改 token 价**。出口管制是通过几个季度后的算力供给起作用。要排 Q1 的 API 预算，这部法律今天不动任何每百万 token 的挂牌价。
- **不是否决**。否决会把法案退回国会；特朗普选了"不签不放"的路径，等于让支持者拿到法律又不背否决表决。

## 如果你真的要在国内买算力

国内团队真正要盯的不是这条联邦法律本身，而是后面的三件事：商务部怎么写细则、转售渠道查得多严、以及国产替代（Kimi 说 K3.2 Flash 适配的华为昇腾 950DT、平头哥真武 M890）追得多快。芯片禁售不等于不让调 API，但会改变哪些模型在国内服务起来最便宜。这条链条我们在[12 月 23 日的稿子](/blog/posts/zh/ai-chip-export-controls-kimi-ascend/)里已经拆过。

接下来值得看：法案正式文本、商务部细则时间表、以及中方警告的反制会不会落到可量化的地方（稀土安排、通关摩擦、采购规则）。

## 参考来源

- [AP：Trump says he won't sign chips export control bill but it can become law without him（2026-12-27）](https://apnews.com/article/trump-china-chips-nvidia-controls-c71d4ef00d5decd2a4ab04734edd265d)
- [NBC News：Trump won't sign AI chip export bill unanimously passed by Congress（2026-12-27）](https://www.nbcnews.com/politics/white-house/trump-wont-sign-ai-chip-export-bill-unanimously-passed-cong-rcna616142)
- [CNBC：Trump to let export-control bill become law without his signature（2026-12-27）](https://www.cnbc.com/2026/12/27/trump-chip-export-control-bill.html)
- [BBC：Trump says he will not sign bill that puts tight limits on AI chip exports（2026-12-27）](https://www.bbc.co.uk/news/articles/cr4ggw79p2qvo)
- [SiliconANGLE：Trump flip-flops on chip export bill（2026-12-27）](https://siliconangle.com/2026/12/27/trump-flip-flops-on-chip-export-bill-says-he-wont-sign-it-after-all-but-will-allow-it-to-become-law)
- [Congress.gov：S.6088, Export Controls Modernization Act of 2026](https://www.congress.gov/bill/119th-congress/senate-bill/6088)
- [Poixe AI 定价](https://poixe.com/pricing)
