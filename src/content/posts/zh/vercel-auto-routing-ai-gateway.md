---
title: "Vercel AI Gateway 自动路由公测：传 vercel/auto 让网关替你挑模型，但不支持自带 Key（2026-12）"
pubDatetime: 2026-12-27T06:30:00Z
modDatetime: 2026-12-27T06:30:00Z
description: "12 月 26 日 Vercel AI Gateway 的 Auto Routing 进入公测：请求里写 model: vercel/auto，先由 vercel/decision 把请求分成 Light / Standard / Advanced / Frontier 四档，再挑排名最高的模型来答。不收路由费，但每次决策是一次单独计费的请求，分类器超时只有 1.5 秒，而且不支持自带 Key。"
tags: [ai-gateway, vercel, api-gateway, routing, pricing]
draft: false
ogImage: "../../../assets/images/blog/vercel-auto-routing-ai-gateway-cover.png"
---

![Vercel 官方公告封面：Auto Routing is now available on AI Gateway，请求分发到 Gemini、Claude、Kimi 与 OpenAI](../../../assets/images/blog/vercel-auto-routing-ai-gateway-cover.png)

*图：Vercel 公告《Auto Routing is now available on AI Gateway》官方封面，2026-12-26 发布。*

**2026 年 12 月 26 日**，Vercel 把 AI Gateway 的 **Auto Routing** 推到了公测。用法是不再写具体模型名，而是发 `"model": "vercel/auto"`，由网关替你挑一个目标模型：先有一个小分类模型给这次请求评难度，再按排名把请求发出去。对应的文档页最后更新于 12 月 23 日，公告晚三天。

路由这回事不新鲜（OpenRouter、LiteLLM 都有），但这套实现的细节值得看一眼再决定要不要把编程 Agent 的流量切过去。

## 四个难度档位

分类器是网关里的 `vercel/decision`，它输出请求落在每一档的概率，网关再拿这个评分去给候选模型排序。

| 档位 | 官方示例任务 |
| :--- | :--- |
| Light | 单步机械活：重命名变量、改拼写、查一个事实 |
| Standard | 一个写清楚的函数、简单的 bug 修复、总结给定文本 |
| Advanced | 多文件改动、信息不全时的调试、方案取舍 |
| Frontier | 并发 bug、架构决策、研究级数学、跨多个来源的金融/法务/税务分析 |

`vercel/decision` 自己不会回答你的问题。它读最近一条用户消息加上塞得下的近期上下文（消息很长就看开头和结尾），工具调用之后还会给你的原始需求和助手最后的方案留位置——所以一句「继续吧」是按它批准的那件事来评难度，而不是按这三个字。如果没东西可读（比如只有一段 system prompt），就不发起决策调用。

排序还有几条经验规则：便宜模型只要能覆盖这一档难度就不选贵的；Frontier 概率越高，价格权重越低；几个候选差不多时，降级中的 provider 会被排后。

![Vercel 文档 AI Gateway Auto Routing 页：「The decision model rates the request」与四档表格](../../../assets/images/blog/vercel-auto-routing-ai-gateway-2.png)

*图：vercel.com/docs → AI Gateway → Models & Providers → Auto Routing，2026-12-27 截图。*

## 路由到底怎么计费

没有订阅费，也没有路由附加费。但一次 `vercel/auto` 调用**最多按两个标准请求计费**：

- **决策调用**（发生的时候），按决策模型的 per-token 价，在日志里记为一条 `vercel/decision`、provider 为 `vercel` 的独立请求；
- **被路由的请求**，按实际服务的模型和 provider 的标准价。

而且只要决策调用跑了就计费：哪怕会话缓存还热、最后没换模型，哪怕它超过 **1.5 秒** 的截止时间才返回答案。超时、失败、没有合规 provider、没有用户文本可读时，网关用一个「偏向 Standard」的固定难度估计来排序。文档也列了不发起决策调用的情形（热会话里的工具结果轮次、复用会话内已存的评分、过滤后不足两个候选等）。

中途切换模型时，网关还会给下一个请求附一段约 **100 输入 token** 的说明（按你的 prompt 计费），告诉新模型「已经切过了」；JSON 输出、强制工具调用和 provider 侧存的会话会跳过这段。

## 会话亲和：中转用户熟悉的那套

`vercel/auto` 默认开启自动缓存，并把一段对话钉在给它服务的模型和 provider 上，让后续请求复用那边的热缓存，而不是为了一份几万 token 的上下文换一家重新付钱。缓存热的时候只允许往**更强**的模型走，不会往下调；工具结果轮次直接留在原模型、不调分类器；缓存过期之后才重新评级，这时才可能掉到便宜的档。传 `sessionId` 或 `x-session-id` 头可以分组会话，设 `sessionAffinity: false` 就每次都重新评。

这跟 Poixe 文档里的**缓存亲和路由**是同一个问题——把同一用户的请求钉在同一个渠道上，让上游缓存能持续命中。机制不同，原因一样：按次路由的网关得为它刚制造的缓存未命中买单。

## 可以用大白话指挥它

在消息里直接说就行，任何语言都认，在 Claude Code 这类客户端里也一样：「用你最聪明的模型」「换成便宜点的模型」「回到自动」。但你**不能点名某个具体模型**，只能升一档、降一档、跳到最强，或者重新自动排序。带 session ID 时这个选择会一直保留，直到你说换回去。

每个决策都是可见的：`providerMetadata.gateway.routing.canonicalSlug` 和 `finalProvider` 写明谁答的，`router.candidates` 给出计划尝试顺序，`decision.outcome` 是 `rated` / `pin` / `skipped` / `timeout` / `unavailable` / `failed` 之一。每次决策调用在日志里是独立一条 `vercel/decision` 请求，带自己的用量和费用。

## 它做不到的事

- **不支持自带 Key（BYOK）**。Auto Routing 用的是 Vercel 自己的 provider 凭据；你没法把中转账号的 key 塞进去。
- **只支持文本 HTTP 请求**。非语言请求返回 400；批处理任务和 WebSocket 不支持。
- **需要 AI SDK 6 及以上**（AI SDK 5 发 `vercel/auto` 会被拒）。
- **候选名单不能自己改**。团队的白名单只能收窄范围；名单本身由 Vercel 维护，随新模型发布变动。目前网关模型页列出的目标是 Gemini 4 Neon、GPT-6.2 Sol、Gemini Helium。
- **可路由的 provider 以 Vercel 的 subprocessor 名单为限**，且决策调用只跑在承诺零数据保留、不拿 prompt 训练的供应商上。

## 固定模型 ID 与自动路由

| | `vercel/auto` | 中转站固定 ID（如 `api.poixe.com`） |
| :--- | :--- | :--- |
| 选模型 | 分类器每次请求决定 | 自己选，`/v1/models` 上 188 个 ID |
| 每轮计费 | 1 次路由请求 + 1 次决策调用 | 1 次请求 |
| 价格 | 标准 per-token，无附加费 | 官方价 8.0 折，$5 起充 |
| 可复现性 | 候选名单随新模型更新 | 同一 ID 直到厂商退役 |
| 自带 Key | 不支持 | 用自己账号的 key |
| provider 故障 | 沿排名回退下一个 | 返回 `503 model_overloaded`，自己重试 |

Vercel 自己的建议其实最实在：prompt 难度起伏大、又不想自己维护路由逻辑，就用 `vercel/auto`；需要每次都用同一个模型（评测、可复现输出、某个模型独有的功能）就直接调模型。

公测阶段、响应体里看不到的第二笔计费、再加不支持 BYOK——稳妥的做法是先拿一小部分流量，盯住 `decision.outcome` 和 `vercel/decision` 这两行花费，再决定要不要把整个 Agent 的循环搬上去。

## 参考来源

- Vercel Changelog《Auto Routing is now available on AI Gateway》（2026-12-26）：https://vercel.com/changelog/auto-routing-now-available-on-ai-gateway
- Vercel Docs，AI Gateway → Auto Routing（档位、计费、限制、路由元数据）：https://vercel.com/docs/ai-gateway/models-and-providers/auto-routing
- Vercel AI Gateway 模型页 `vercel/auto`：https://vercel.com/ai-gateway/models/vercel/auto
- Poixe Docs，提示词缓存（缓存亲和性路由）：https://docs.poixe.com/cn/api-reference/introduction/prompt-caching
- Poixe 模型列表（188 个 ID）：https://api.poixe.com/v1/models（2026-12-27 核对）
