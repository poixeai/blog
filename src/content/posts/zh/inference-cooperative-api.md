---
title: "Inference Cooperative：$5 会费 + 每月 $15 额度的合作社 AI API，OpenAI 兼容、只跑开源权重（2026）"
pubDatetime: 2026-12-25T21:10:00Z
modDatetime: 2026-12-25T21:10:00Z
description: "inference.coop 在 2026-12-25 登上 Hacker News（73 分）。会员按 $5/月起自愿缴会费，每人每月统一 $15 额度，聊天和 OpenAI 兼容 API（gateway.inference.coop/v1）共用。它多少钱、有哪些模型、隐私到底靠什么、和按量计费的网关比差在哪，一次说清。"
tags: [inference-cooperative, api-gateway, open-weights, privacy, pricing]
draft: false
ogImage: "../../../assets/images/blog/inference-cooperative-api-cover.jpg"
---

![Inference Cooperative 首页：$5 起弹性会费、每月 $15 额度、聊天和 API，2026 年 12 月 26 日截图](../../../assets/images/blog/inference-cooperative-api-cover.jpg)

*inference.coop 首页（2026-12-26 截图）：$5/月起弹性会费，所有会员同样每月 $15 额度，一人一票。*

12 月 25 日，一个叫 **Inference Cooperative** 的站点以「AI under users' control」上了 Hacker News，拿到 73 分。它不是又一个 OpenRouter 克隆，而是一个合作社：会员按弹性档位缴会费，聊天和 API 共用一份每月额度，还能投票决定这个组织怎么运转。

下面说清它到底承诺了什么、多少钱、有哪些坑。

## 它是什么

合作社 2026 年 9 月上线，源于 Metagov 的「Collective Governance for AI」研究。创始人是 **Nathan Schneider**（Social.coop、Start.coop 联合创始人，科罗拉多大学博尔德分校媒体研究副教授），财务由非营利组织 Metagov 托管，会费通过 Open Collective 收。2026 年 10 月会员通过了第一份章程，并约定会员数超过 250 人后重新设计治理结构。openDemocracy 在 12 月 11 日发过一篇报道。

产品刻意做得很小：一个聊天、一个 OpenAI 兼容的 API 网关、一个会员面板、一个 Matrix 服务器和一个论坛。

## 钱怎么算：会费、额度、加油包

| 项目 | 条款 |
|---|---|
| 会员费 | 弹性档，**$5/月起**，在 Open Collective 自选金额 |
| 每月额度 | **每月 $15 使用额度**，所有会员一样，聊天和 API 共用；按加入日期翻月重置 |
| 加油包（credit pack） | 一次性购买，永不过期、可结转，额度用完才扣 |
| 停缴会费 | 邮件提醒 → 7 天宽限期额度不变 → 之后暂停访问，但账号、数据、API Key、未花完的额度都保留 |
| 访客 | 会员可以送朋友 $2 额度和 60 天 |
| 定价依据 | 「使用额度按合作社付给供应商的成本计价」，会费超出用量的部分覆盖合作社开支 |

这张表有两个诚实解读。第一，$5 会费换 $15 额度不等于长期 3 倍折扣——官方明说额度按自身成本计，用量上来后费率要改，怎么改由会员一起定。第二，这是**订阅制**不是按量付费：这个月只用了 $2 API，也照样要交至少 $5。

![Inference Cooperative 文档的定价页：会费、每月额度、停缴条款，2026 年 12 月 26 日截图](../../../assets/images/blog/inference-cooperative-api-2.jpg)

*文档定价页：$5/月起会费、每月 $15 额度、7 天宽限期。*

## API 长什么样

- Base URL：`https://gateway.inference.coop/v1`
- 鉴权：bearer key（`sk-…` 开头），会员面板里创建
- 形态：OpenAI chat completions，任何 OpenAI 兼容客户端都能用
- 别名：`deepseek-flash-green`、`glm-flash-green`、`deepseek-flash-tee`、`glm-tee`（供应商换模型时由合作社重新指向，配置不用改）

除聊天外还有两类接口。`POST /v1/systemone`（Metis，GreenPT）和 `POST /v1/systemone/regolo`（Clef-Flash，Regolo）是决策模型，收一组状态和结构化问题、返回概率；只按 input token 计费（€0.12、€0.15 每百万），**不能**用 OpenAI SDK 的 `chat.completions` 调。embedding 在 `/v1/embeddings`，生图在 `/v1/images/generations`（`regolo/qwen-image`）。

## 模型和 $15 能买到多少

所有模型都是开源权重，由三家供应商提供：**Tinfoil**（硬件 enclave / TEE、端到端加密、可远程证明）、**GreenPT**（欧盟、靠政策承诺保护隐私、100% 可再生能源）、**Regolo**（意大利、政策 + 零数据保留、100% 可再生能源）。价格是每百万 token 的 输入 / 输出 / 缓存命中：

| 模型 | 供应商 | 价格 |
|---|---|---|
| `greenpt/deepseek-v4.1-flash` | GreenPT | €0.36 / €1.45 / €0.04 |
| `tinfoil/deepseek-v4-1-flash` | Tinfoil（TEE） | $0.60 / $1.45 / $0.01 |
| `greenpt/glm-5.3-flash` | GreenPT | €0.11 / €0.44 / €0.022 |
| `greenpt/glm-5.3` | GreenPT | €1.10 / €4.40 / €0.275 |
| `tinfoil/glm-5.3` | Tinfoil（TEE） | $1.80 / $5.75 / $0.45 |
| `greenpt/kimi-k3.1-pro` | GreenPT | €2.16 / €10.80 / €0.24 |
| `tinfoil/gpt-oss-120b` | Tinfoil（TEE） | $0.15 / $0.60 / — |
| `regolo/gemma4-31b` | Regolo | €0.40 / €0.60 / — |

按 `tinfoil/deepseek-v4-1-flash` 的价，$15 额度大约是 2,500 万 input token 或 1,034 万 output token。欧元标价按欧洲央行每日汇率折美元，所以美元成本会跟着汇率动。

隐私部分文档写得比多数厂商细：API 路径只存用量记录（模型、token 数、费用、哪个 key），不存 prompt 和回复；聊天界面会保存对话。再往上一层取决于供应商——TEE 是架构级保护，GreenPT 是政策承诺，Regolo 多了零数据保留。

## 哪些场景不合适

- **不兼容 Anthropic 协议。** 文档写得很直接：协议要选「OpenAI compatible」，**不是**「Anthropic」也不是「Responses」。Claude Code 说的是 Anthropic Messages API，想用得在前面加一层转换。
- **没有服务端工具。** 和所有自建栈一样，托管类服务端工具不在范围内。
- **模型少。** 聊天模型十来个，全是开源权重，没有 Claude、GPT-6 或 Gemini 旗舰。
- **没有第三方基准。** 网关的吞吐和质量还没有公开实测，$15 是额度承诺，不是性能承诺。
- **本文没买 key**：以上全部来自合作社自己的文档、定价页和章程，2026-12-26 核对。

## 和按量计费网关的对比

| | Inference Cooperative | Poixe AI |
|---|---|---|
| 付费方式 | $5/月起会费 → 每月 $15 额度 | $5 起充值，按量付费 |
| 协议 | 只有 OpenAI 兼容 | OpenAI `/v1`、Anthropic `https://api.poixe.com`（无 `/v1`）、Gemini 原生 |
| Claude Code | 需要中间层 | 直接可用 |
| 模型 | 约 12 个开源权重聊天模型 | 188 个模型 ID，约 106 个免费（12-26 核对） |
| 价格 | 按合作社成本，欧元折美元 | 标价 8 折，比如 `claude-sonnet-5-6` 和开源模型同一张账单 |
| 特点 | 一人一票、TEE 与绿电路线 | 覆盖广、Anthropic 入口、折扣和免费档 |

如果你在意算力跑在哪、由谁治理，平时主要用开源权重模型，合作社更对路。如果需要 Claude 或 Gemini 档位、要 Anthropic 协议入口，或者不想到月底只用了几块钱还交 $5，托管网关依然更省事——两者也可以并用：OpenAI 兼容的工具指向当下更便宜的那边就行。

## 参考来源

- [Inference Cooperative 官网](https://inference.coop/)
- [文档：API 接入](https://docs.inference.coop/guides/api-access/) · [价格](https://docs.inference.coop/guides/pricing/) · [模型列表](https://docs.inference.coop/guides/models/) · [背景](https://docs.inference.coop/background/)
- [Hacker News 2026-12-25：Inference Cooperative is AI under users' control](https://news.ycombinator.com/front?day=2026-12-25)
- [openDemocracy 2026-12-11：Can co-ops save AI from our tech overlords?](https://www.opendemocracy.net/bedroom-datacentres-chinese-models-can-co-ops-save-ai-from-our-tech-overlords/)
- [Poixe AI 价格页](https://poixe.com/pricing) · [Poixe 文档](https://docs.poixe.com) · `https://api.poixe.com/v1/models`（2026-12-26）
