---
title: "前沿模型开始「邀请制」：OpenAI 和 Anthropic 被曝兜售上亿美元的非公开模型访问权（2026 年 12 月）"
pubDatetime: 2026-12-22T12:45:00Z
modDatetime: 2026-12-22T12:45:00Z
description: "Axios 2026 年 12 月 21 日报道，OpenAI 与 Anthropic 正在向部分合作方推销尚未公开发布的前沿模型访问权，部分谈判规模达九位数。报道说了什么、OpenAI 怎么回应，以及普通开发者今天还能按 8 折调用的公开模型。"
tags: [openai, anthropic, frontier-models, ai-policy, poixe]
draft: false
ogImage: "../../../assets/images/blog/frontier-access-nine-figure-cover.jpg"
---

![OpenAI CEO Sam Altman 在会议上发言](../../../assets/images/blog/frontier-access-nine-figure-cover.jpg)

*OpenAI CEO Sam Altman。照片：TechCrunch / James Tamim，CC BY 2.0，来自 Wikimedia Commons。*

**最强的模型，可能永远不会有一张公开价目表。** Axios 在 2026 年 12 月 21 日报道，OpenAI 和 Anthropic 都在向特定合作方推销「尚未公开发布」的前沿模型访问权，其中一些谈判的规模是九位数（上亿美元）；报道还说，部分被推销的企业觉得这些提议带着胁迫味道。路透社同日跟进了这条消息。

## 报道到底说了什么

- Axios 援引知情人士：两家实验室都在兜售具有强大新能力的未发布模型访问权。部分潜在合作涉及九位数的交易，但结构是定制的，因合作方和用途而异。
- 一位被 OpenAI 接触的潜在客户说，这个报价带着隐含的警告——竞争对手可能出钱拿到同样的权限。另有被访者形容这像是「向开发勒索软件的黑客购买勒索软件防护」。
- OpenAI 对 Axios 的回应是：公司「让 AI 被广泛使用的承诺没有改变」，Voyager 只是让合作方更早用到过去只会留在内部的模型。
- 支持这些安排的人则说，这就是一份正常的商业报价，合作方可以拒绝。

## 事件中心：Voyager 计划

OpenAI 在同一天（12 月 21 日）推出 [Voyager](https://openai.com/index/voyager/)：一个邀请制的合作伙伴计划，向经过审核的机构开放前沿能力，第一个模型是 GPT-Ada。首批点名合作方包括 AMD、Shopify、Epic Games、Higgsfield 和 Diode Computers。

按印度《今日印度》对 Axios 报道的转述，合作方会按具体用途审核，包括芯片设计和 AI 基础设施；在部分案例里，OpenAI 的研究员会替合作方做内部实验，提供所谓「全新的」能力。GPT-Ada 没有公开的 API ID、没有公布价格，也没有面向大众的开放日期。

同一天 OpenAI 还向 Daybreak Red 安全客户发布了 GPT-6.2 Cyber（也通过 Amazon Bedrock 提供）。LiteLLM 的价格文件把它列在每百万 Token 输入 $40 / 输出 $200——同样按 Token 计价，只是设了门槛。

![Anthropic CEO Dario Amodei 在 TechCrunch Disrupt 2023 上](../../../assets/images/blog/frontier-access-nine-figure-2.jpg)

*Anthropic CEO Dario Amodei。照片：UK Prime Minister's Office，CC BY 2.0，来自 Wikimedia Commons。*

## 今天还能公开调用的模型

对不签九位数合同的人，这一代模型的公开版仍然在卖。在 Poixe 上就是官方价再打 8 折：

| 模型 | Poixe 模型 ID | 官方价 输入 / 输出（每百万 Token） | Poixe 8 折价 |
|---|---|---|---|
| Claude Opus 5.6 | `claude-opus-5-6` | $4.00 / $20.00 | **$3.20 / $16.00** |
| GPT-6.3 Astra | `gpt-6.3-astra` | $8.00 / $40.00 | **$6.40 / $32.00** |
| Claude Sonnet 5.6 | `claude-sonnet-5-6` | $2.00 / $10.00 | **$1.60 / $8.00** |
| Gemini Helium | `gemini-helium` | $1.50 / $7.50 | **$1.20 / $6.00** |

2026 年 12 月 22 日查 Poixe 模型列表共 188 个 ID，上面四个都在里面。另一头，SubQ Savant 1.5 已上线，$0.10 / $0.50 每百万 Token、400 万上下文；月之暗面 12 月 21 日公布的 Kimi K3.2 Flash 报价 $0.30 / $1.20，但 API 说「未来几周」才开放。

## 与其慌，不如盯三件事

1. **前沿层面，入口正在取代价目表。** GPT-Ada 连可调用的 API ID 都没有，门槛是一纸合同而不是一张价格表——想进去只能走采购。
2. **能力限制也在往公开模型上砌。** Claude Opus 5.6 已经把预训练研究的请求转给旧模型处理，在 Anthropic 自家 API 上有 30 天数据保留要求，而且 5.6 两款模型都拒绝「关闭思考」的请求。所谓「公开」模型能替你干什么，越来越由政策决定。
3. **便宜那一端还在变便宜。** Sonnet 5.6 输入 $1.60、Helium $1.20、Savant $0.10。按任务算的成本掉得很快，对日常工作来说，前沿邀请函很少是瓶颈。

反面也要说清楚：Axios 的报道来自匿名信源，没有任何交易被宣布，结构也被描述为「定制化磋商」，OpenAI 还否认了策略转向。九位数的「讨论」在有人签字之前，只是一种谈判姿态。

## 落到实操

如果你手上的活一台 100 万上下文、每百万 Token $1 到 $16 的模型就能干，这周的消息没有拿走任何东西——公开 ID 用一个 API key 就能调，而且 effort 档位对你的账单影响比你在哪个层级更大。如果你需要的是 GPT-Ada 那种东西，这个季度刷卡买不到。真正值得为 2027 年盯的趋势，是市场分裂成「公开层」和「议价层」，而不是某个模型的单价。

## 参考来源

- Axios：SCOOP: OpenAI, Anthropic float multi-million dollar deals for unreleased frontier AI（2026-12-21）：https://www.axios.com/2026/12/21/scoop-openai-anthropic-deals-unreleased-models
- Reuters：OpenAI, Anthropic float selling access to unreleased models in multi-million-dollar deals（2026-12-21）：https://www.reuters.com/business/openai-anthropic-float-selling-access-unreleased-models-multi-million-dollar-2026-12-21
- India Today：OpenAI is selling unreleased AI models in multi-million dollar deals, report says（2026-12-22）：https://www.indiatoday.in/technology/news/story/openai-anthropic-unreleased-frontier-ai-models-nine-figure-deals-3066399-2026-12-22
- OpenAI Voyager 计划：https://openai.com/index/voyager/
- Anthropic Claude Opus 5.6 / Sonnet 5.6 公告：https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6
- LiteLLM 2026 年 12 月新增模型（GPT-6.2 Cyber $40/$200）：https://models.litellm.ai/new-models/2026-12
- Moonshot AI Kimi K3.2 Flash：https://www.kimi.com/en/blog/kimi-k3-2-flash
- Poixe AI 模型列表（2026-12-22 查，188 个 ID）：https://api.poixe.com/v1/models
- Poixe AI 价格页：https://poixe.com/pricing
