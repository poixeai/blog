---
title: "Claude Managed Agents 价格怎么算：每小时 $0.08 运行费叠加 token，附算例和更省的接法（2026）"
pubDatetime: 2026-12-28T00:00:00Z
modDatetime: 2026-12-28T00:00:00Z
description: "Claude Managed Agents 是双计量：token 按模型原价，再加 $0.08/小时的 session 运行时长，只在 running 状态计费。官方算例、Haiku 上 86% 账单是运行费、8 小时任务 56%，以及同批 token 走 Poixe AI 8 折的对比。"
tags: [claude, managed-agents, api-pricing, anthropic, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/claude-managed-agents-pricing-cover.png"
---

![claude.com 上的 Claude Managed Agents 产品页，截于 2026-12-28](../../../assets/images/blog/claude-managed-agents-pricing-cover.png)

*claude.com/platform/claude-managed-agents，截于 2026-12-28。产品页把价格放在 FAQ 里：$0.08 每小时会话运行时间，再加 token 费。*

如果你在算 **Claude Managed Agents** 要多少钱，容易踩坑的不是 token 单价，而是第二个计量表：Anthropic 对 Managed Agents 会话是**两个维度同时收费**——所有 token 按模型原价，**外加 $0.08/小时的会话运行时间**。下面用官方定价页（2026-12-28 读取）的原话和算例把账算清，包括运行费占账单大头的情况。

## 两个计量项

| 收费项 | 价格 | 说明 |
|---|---|---|
| Token | 模型原价（Opus 5.6 $4/$20、Sonnet 5.6 $2/$10、Haiku 5.5 $0.10/$0.50，每百万输入/输出） | 提示缓存倍率原样适用 |
| Session 运行时间 | **$0.08 / 会话小时**，精确到毫秒 | 只在会话状态为 `running` 时累计 |
| Web search | $10 / 1,000 次搜索 | 与 Messages API 的工具同价 |
| Fast mode | 当 agent 的 `model.speed` 设为 `"fast"` 时按高价 | Opus 5.6 为 $8 / $40 |
| 数据驻留 | 当 `model.inference_geo` 固定为 `"us"` 时 token 乘 1.1 | 与 Messages API 一致 |

有两个 Messages API 折扣在这里**不适用**：一是 Batch 折扣——会话是有状态、交互式的，没有 batch 模式；二是云平台定价——Managed Agents 不在合作运营的云上卖，亚马逊 Bedrock 是例外（那里由 AWS 计费，Anthropic 这张表不适用）。自建版（整个服务跑在你自己的基础设施上）是联系销售报价，不是标价。

## 运行费到底怎么算

官方文档写得很细：运行时间**只在会话状态是 `running` 时累计**；处于 `idle`（等你下一条消息或等工具审批）、`rescheduling`、`terminated` 的时间都不计。但有一个例外对做审批流的 agent 很关键：带异步工具的会话，即使某个工具调用在等你确认，只要还有别的工作在跑，会话仍算 `running`，所以免费的等待时间没看上去那么多。另外，session 运行时间已经取代了旧的 code execution 容器小时计费，不会两头收。

![Claude Platform 定价文档 Session runtime 一节：$0.08 每小时和 $0.58 的算例](../../../assets/images/blog/claude-managed-agents-pricing-2.png)

*platform.claude.com/docs/en/about-claude/pricing，截于 2026-12-28：运行费 SKU、只在 `running` 时计费的规则，以及官方的 Opus 5.6 $0.58 算例。*

## 算例：官方账单 vs 同批 token 走 Poixe AI

Anthropic 官方算例是一个 1 小时的 Opus 5.6 编程会话，50,000 输入 + 15,000 输出：输入 $0.20 + 输出 $0.30 + 运行 $0.08 = **$0.58**。同一条流量走 Poixe AI 的 Claude Messages 接口，按平台 8.0 折（输入 $3.20 / 输出 $16 每百万）是 **$0.40**，因为没有运行费这一项：

| 会话 | Anthropic Managed Agents | 同批 token 走 Poixe AI（8 折） | 运行费占比 |
|---|---|---|---|
| Opus 5.6，1 小时，50k 入 / 15k 出 | $0.58 | $0.40 | 14% |
| Sonnet 5.6，1 小时，50k 入 / 15k 出 | $0.33 | $0.20 | 24% |
| Haiku 5.5，1 小时，50k 入 / 15k 出 | $0.0925 | $0.010 | **86%** |
| Sonnet 5.6，8 小时，100k 入 / 30k 出 | $1.14 | $0.40 | **56%** |

第 3、4 行才是重点。Haiku 5.5 的 token 只要 $0.0125，运行费 $0.08，是 token 的 6 倍、占账单 86%。长会话按 Sonnet 算，大约跑到 4 小时，运行费就追上 token 费了。也就是说 Managed Agents 的账是按钟点算的，不只是按模型算——这和大多数人算 API 预算的习惯正好相反。

提示缓存能压低 token 那一边，压不了运行费。官方第二个算例：同一小时 Opus 5.6，50,000 输入里有 40,000 是缓存读取，合计 **$0.428**（非缓存输入 $0.04 + 缓存读取 $0.008 + 输出 $0.30 + 运行 $0.08）。同形状走 Poixe AI（缓存读取是折后输入价的 5%）：$0.032 + $0.0064 + $0.24 = **$0.2784**。

## 什么时候这 $0.08 值

Managed Agents 卖的是托管 harness、沙箱和事件历史，$0.08/小时买的是“不用自己运维这一套”。对长时间挂着的异步任务、以及想省掉沙箱/转录存储/工具审批的团队，这钱花得值。有三种常见情况不值：

- **便宜模型上的高频短任务**：Haiku 价位下，运行费就是账单（见上表）。
- **批处理型工作**：没有 Batch 折扣，本来能打五折的异步 token 费没了。
- **需要 ZDR 或 HIPAA 的场景**：Managed Agents 明确两者都不支持；会话是有状态的，转录会一直存到你删。

另一条路是自建循环，只用 Messages API——Claude Code、Agent SDK 或自己的 runner，只付 token 费。走 Poixe AI 就是 `ANTHROPIC_BASE_URL=https://api.poixe.com`（Anthropic 端点不带 `/v1`），2026-12-28 有 188 个模型 ID、8.0 折、$5 起充。预算前要先知道：Poixe 不代理 Managed Agents 端点，`POST /v1/sessions` 和 `POST /v1/agents` 都返回 `404 page not found`（2026-12-28 实测），harness 得是自己的。

## 动手前先对几项

- 所有 Managed Agents 端点都要带 `managed-agents-2026-04-01` beta 头（REST 示例里还有 `anthropic-version: 2026-10-21`）。
- 速率按组织算：创建类端点（`/v1/agents`、`/v1/sessions`、`/v1/environments`）300 次/分钟，读类 1,200 次/分钟。
- 会话可以设预算，`session.usage` 事件会回报累计用量和已跟踪花费——这是唯一能拦住时钟失控的闸。

## 参考来源

- [Claude Platform 文档：Pricing — Claude Managed Agents pricing](https://platform.claude.com/docs/en/about-claude/pricing#claude-managed-agents-pricing) — 两个计量项、$0.08/会话小时、两个官方算例、不适用的折扣（2026-12-28 读取）
- [Claude Platform 文档：Claude Managed Agents overview](https://platform.claude.com/docs/en/managed-agents/overview) — beta 头、支持模型、ZDR/HIPAA 状态、端点
- [Claude Platform 文档：Managed Agents reference](https://platform.claude.com/docs/en/managed-agents/reference) — 速率限制、`session.usage` 事件
- [Claude Platform 文档：Start a session](https://platform.claude.com/docs/en/managed-agents/sessions) — cURL 示例里的 `anthropic-version` 与 beta 头
- [Poixe AI 价格接口](https://backend.poixe.com/api/tool/price_v2) 与 [模型列表](https://api.poixe.com/v1/models) — 2026-12-28 查询 Claude 价格与 188 个 ID；[poixe.com/pricing](https://poixe.com/pricing)
