---
title: "AI API 网关和 API 中转站有什么区别？中转站是什么意思、怎么选（2026）"
pubDatetime: 2026-12-16T21:05:00Z
modDatetime: 2026-12-16T21:05:00Z
description: "「网关」和「中转站」中间都只隔一个网址，但一个是自己运维的基础设施，一个是买来就用的服务。四类接入方式对比、Anthropic 官方对 gateway 的定义、不在 Token 单价里的费用，以及充值前的五个问题。"
tags: [api-gateway, comparison, pricing, api-tips]
draft: false
ogImage: "../../../assets/images/blog/ai-api-gateway-vs-relay-cover.png"
---

![Claude Code 官方文档：Run Claude Code through a gateway](../../../assets/images/blog/ai-api-gateway-vs-relay-cover.png)

*截图：Anthropic 的 Claude Code 文档把 gateway 定义为「组织在 Claude Code 和模型厂商之间运行的代理」（2026-12-17 抓取）。*

搜「AI API 网关」，一页结果里能混着三种东西：托管型模型聚合站、要自己部署的代理软件、云厂商的观测工具。它们的共同点只有一个——都给你一个网址，把你的代码和模型厂商隔开。真正决定你账单的问题比这些名词简单：上游 Key 在谁手里、这东西是透传协议还是做协议转换、充进去的钱要手续费吗。

## 四类接入方式

| 方式 | 上游 Key 在谁手里 | 多了什么 | 你付什么 |
|---|---|---|---|
| 官方直连（OpenAI / Anthropic / Google 控制台） | 自己 | 你和 API 之间什么也没有 | 官方标价，每家一张账单 |
| 云平台（Amazon Bedrock、Google Cloud 的 Agent Platform、Microsoft Foundry） | 你的云账号 | 一张云账单、IAM、合规、地区选择 | 云平台报价 |
| 自建网关（LiteLLM、Claude Code Router、Claude apps gateway） | 你跑的那个网关 | 预算、日志、Key 轮换、换厂商、协议转换 | 上游成本 + 你的运维时间 |
| 聚合 / 中转站（OpenRouter、Poixe AI） | 平台 | 一个 Key 调多家厂商、免费额度或折扣、免部署 | 你在平台的余额 |

## Anthropic 说的 gateway 到底是什么

Claude Code 官方文档写得很直接：「网关是你的组织在 Claude Code 和模型提供方之间运行的代理。」文档列了网关的用途：凭据留在服务端、用量能按开发者归因、预算和速率限制在一处执行、每个请求都能审计、换厂商只改网关配置而不用动每台电脑。

再往下两段是这个设计的代价。网关会变成**你自己运营的基础设施**，而 Claude Code 每个版本都在加新能力，网关不把新字段转发过去，对应功能就坏。Anthropic 还划了条硬线：它「不背书、不维护、不审计第三方网关产品，也不支持通过任何网关把 Claude Code 路由到非 Claude 模型」。

所以：网关是为了「控制权」自己跑的东西，中转站是为了「不用跑任何东西」而买的服务。

## 中转站多给的东西

![BerriAI/litellm 的 GitHub 仓库页，65.2k star](../../../assets/images/blog/ai-api-gateway-vs-relay-2.png)

*截图：LiteLLM 的 GitHub 仓库（65.2k star，2026-12-17 抓取）。它把自己定位成 AI gateway，用 OpenAI 或厂商原生格式调 100+ LLM API，带成本追踪、护栏、负载均衡和日志。*

- **不用部署。** 一个 Key 覆盖整个模型目录：Poixe AI 的 `/v1/models` 在 2026-12-17 返回 **186 个模型**，其中约 **106 个**在每日额度内可以免费调用。
- **透传而不是转换。** Poixe 的协议文档写明系统**不会把一种协议翻译成另一种**——用 Chat Completions 调某个模型，走的就是该厂商官方的 Chat Completions 实现。它同时支持四种协议：OpenAI Chat Completions、OpenAI Responses、Anthropic Messages、Google Gemini Content。
- **比官方标价便宜。** 所有上架模型按官方美元价 **8.0 折**计费，预付余额 **$5 起充**。

## 不在 Token 单价里的费用

| | OpenRouter | Poixe AI |
|---|---|---|
| 模型接口返回的模型数 | 473 个 ID（含 `:batch` 变体） | 186 个 |
| Token 价格 | 按厂商标价透传 | 官方标价 × 0.8 |
| 充值手续费 | 刷卡 5.5%（最低 $0.80）；加密货币 5% | 文档未列；$5 起充 |
| 免费额度 | 没有常驻免费额度 | 约 106 个免费模型，有每日额度 |
| 协议 | OpenAI 兼容 | 四种协议，不做转换 |

快照时间：两家的模型接口均在 2026-12-16 读取。OpenRouter 上刷卡充 $100 实际要付 $105.50——比较时得把「标价 + 充值金额的 5.5%」合起来看。另外这比较要**逐模型看**：12 月 16 日那次快照里，`deepseek/deepseek-v4-pro` 在 OpenRouter 上的报价低于 Poixe 的折后价，而 GPT、Claude、Gemini 系列普遍贵 20%。所以别信「某家全线最便宜」，拿你真正要跑的那个模型去比。

## 两个运营问题：超时和半路断掉的请求

中转站多了一跳，这一跳会砍请求。Poixe 的主入口套了 Cloudflare，**硬上限 120 秒**——跨过它的长 Agent 任务返回的是一张 HTML 页面而不是 JSON。它的直连和备用节点没有这个上限，节点可用率看 status.poixe.com。另外超时的响应还能用 Recoveries API 找回，不至于白扣钱。自建网关没有 CDN 的 120 秒限制，但超时策略就得你自己配。

## 选之前问五个问题

1. **上游 Key 在谁手里？** 合规要求 Key 必须留在自己账号里，中转站直接出局。
2. **透传还是转换？** 文档里找协议表，再实测你真在用的那条路——比如 Claude Code 要用带 `cache_control` 的 `POST /v1/messages`。
3. **充钱本身要多少钱？** 刷卡手续费和起充门槛，会活得比任何 Token 折扣都久。
4. **到 120 秒时会发生什么？** 长编程会话最先撞上限，备用接口要提前知道。
5. **能不能看到逐条请求日志？** 余额和按 Key 的请求日志，都应该在控制台里查得到。

## 你该用哪个

- **五个人以上的团队、要控预算、要审计** → 自己跑网关（或上云平台），前端统一成 Anthropic Messages 一种协议。
- **一个人或小团队、想用多家模型、要免费额度和更低标价** → 中转站，配置就是一个 Base URL 加一个 Key。
- **想让 Claude Code 跑 GPT、Gemini、DeepSeek 或本地模型** → 网关和中转站单独都解决不了，要再加一层协议转换，见[Claude Code proxy 配置指南](https://poixeai.github.io/blog/posts/zh/claude-code-proxy-vs-relay/)。

## 参考来源

- Anthropic — Claude Code 文档，Run Claude Code through a gateway：https://code.claude.com/docs/en/gateways
- Anthropic — Claude Code 文档，Other LLM gateways：https://code.claude.com/docs/en/llm-gateway
- LiteLLM 仓库：https://github.com/BerriAI/litellm
- OpenRouter — 费用 FAQ：https://openrouter.ai/docs/faq
- OpenRouter — 模型接口（473 个模型，2026-12-16 快照）：https://openrouter.ai/api/v1/models
- Poixe AI — 文本接口协议兼容性：https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe AI — 接口地址（Base URL）：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI 价格：https://poixe.com/pricing
- Poixe AI 免费模型：https://poixe.com/products/free
- 模型列表：https://api.poixe.com/v1/models（186 个模型，2026-12-17 核对）
