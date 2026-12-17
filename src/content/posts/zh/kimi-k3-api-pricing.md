---
title: "Kimi K3 API 价格与接入：$3/$15 每百万 tokens，8 折后多少钱，K2 系列年底下线（2026）"
pubDatetime: 2026-12-17T08:15:00Z
modDatetime: 2026-12-17T08:15:00Z
description: "Kimi K3 API 官方价 $3.00 输入 / $15.00 输出每百万 tokens，缓存命中 $0.30，1,048,576 上下文；K3.1 Pro 是 $2/$10。K2 系列（k2.7-code、k2.6）2026 年底全部下线，新用户 10 月 31 日起已不可用。附 Poixe AI 8.0 折价格表、kimi-k3 的 curl 调用与迁移建议。"
tags: [kimi, api-pricing, api-gateway, china]
draft: false
ogImage: "../../../assets/images/blog/kimi-k3-api-pricing-cover.png"
---

![Kimi 开放平台模型推理定价页](../../../assets/images/blog/kimi-k3-api-pricing-cover.png)

*截图：Kimi 开放平台「模型推理定价」页（2026-12-17 抓取）。上面三行是 K3 系列，下面是 K2 系列价格表，蓝框里写着 K2 系列的年底下线公告。*

最近拿 Kimi API 的人要搞清楚两件事：K3 到底多少钱，以及 **K2 系列 12 月底全部下线**。如果你还有哪个配置文件里写着 `kimi-k2.7-code` 或者 `kimi-k2.6`，这不是传言——公告就印在月之暗面自己的定价页上，是个有明确日期的死线。

这篇把价格表、K2 的迁移答案，以及怎么用一个 Key 以 8 折调 `kimi-k3` 一次说清楚。

## Kimi K3 API 官方价格（2026-12-17 核对）

K3 系列三个模型都是 **1,048,576 tokens 上下文**，按 token 平铺计价，没有长上下文加价。下表单位为美元 / 百万 tokens（MTok），来自官方 [Model Inference Pricing](https://platform.kimi.ai/docs/pricing/chat)：

| 模型 | 输入 | 输出 | 缓存命中 | 缓存写入 5 分钟 | 缓存写入 1 小时 |
|---|---|---|---|---|---|
| `kimi-k3.1-pro` | $2.00 | $10.00 | $0.20 | $2.00 | $4.00 |
| `kimi-k3.1-pro-highspeed` | $4.00 | $20.00 | $0.20 | $4.00 | $8.00 |
| `kimi-k3` | $3.00 | $15.00 | $0.30 | $3.00 | $6.00 |

`kimi-k3.1-pro` 和 `kimi-k3` 还支持 Batch API，按标准价 60% 计费。缓存是自动的：重复前缀命中按缓存价算，每次写入只收一次费，TTL 默认 5 分钟，请求里也可以选 1 小时。

K3 是上一代旗舰：2.8 万亿参数、开放权重、原生视觉理解、同样是 1M 上下文。K3.1 Pro 是新的旗舰，而且少见地比上一代便宜——$2/$10，而 K3 是 $3/$15。

## K2 系列为什么必须在 12 月底前迁走

定价页上的公告原文是：

> Starting October 31, 2026, K2 series models will no longer be available to newly registered users; existing users are not affected. We plan to retire all K2 series models by the end of December 2026, please prepare your migration in advance.

也就是说：2026 年 10 月 31 日起新注册用户已经用不了 K2 系列，老用户不受影响，但官方计划在 **2026 年 12 月底前把整个 K2 系列下线**。K2 表格还在，三个模型上下文都是 262,144 tokens：

| 模型 | 输入 | 输出 | 缓存命中 |
|---|---|---|---|
| `kimi-k2.7-code` | $0.95 | $4.00 | $0.19 |
| `kimi-k2.7-code-highspeed` | $1.90 | $8.00 | $0.38 |
| `kimi-k2.6` | $0.95 | $4.00 | $0.16 |

K2 最吸引人的就是便宜——编码模型输入不到 1 美元。这批模型下线后，能选的就剩 K3 系列：`kimi-k3` 是 $3/$15（输入价是 K2.7 Code 的 3 倍），`kimi-k3.1-pro` 是 $2/$10（约 2 倍，但上下文大了 4 倍）。跑大批量编码任务时，真正该算的是缓存命中价（$0.20–$0.30），而不是门口的标价。

## Poixe AI 上的 Kimi 价格（8.0 折）

Poixe AI 按各厂商官方美元价的 80% 计费，模型 ID 和 Moonshot 一致。下面是 2026-12-17 在 `GET https://api.poixe.com/v1/models`（共 186 个模型）里能查到的 Kimi 条目：

| 模型 ID | 官方 输入 / 输出 | Poixe AI 输入 / 输出 | 缓存命中（Poixe） |
|---|---|---|---|
| `kimi-k3` | $3.00 / $15.00 | $2.40 / $12.00 | $0.24 |
| `kimi-k2.7-code` | $0.95 / $4.00 | $0.76 / $3.20 | $0.152 |
| `kimi-k2.7-code-highspeed` | $1.90 / $8.00 | $1.52 / $6.40 | $0.304 |
| `kimi-k2.6` | $0.95 / $4.00 | $0.76 / $3.20 | $0.128 |

两个提醒。第一，写稿时 **`kimi-k3.1-pro` 还不在 Poixe 的模型列表里**，只有 `kimi-k3` 和 K2 系列，所以要用 K3.1 Pro 目前得开官方账号。第二，K2 的条目在中转的列表里还看得到，但下线是上游的事，配置里别把宝押在它们身上。

## 怎么调 kimi-k3：一个 Key，两种协议

同一个 Token 既能走 OpenAI Chat Completions（`https://api.poixe.com/v1`），也能走 Anthropic Messages（`https://api.poixe.com`，不带 `/v1`）。模型名就是字面量 `kimi-k3`：

```bash
curl -sS https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "kimi-k3",
    "messages": [{"role": "user", "content": "用一句话解释前缀缓存。"}]
  }'
```

在 Claude Code 或者任何 Anthropic SDK 里用，Base URL 填不带路径的主机名，Key 不变：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=kimi-k3
```

这样一个 Token 就能同时给 OpenAI 兼容客户端、Anthropic 客户端和 Codex CLI 这类 Responses 协议工具用。Poixe 以美元计价、$5 起充，Kimi 的用量和 Claude、GPT 放在同一份余额里。

## 算一笔账

一次请求：100 万未缓存输入 + 20 万输出（大概是一次长编码 Agent 跑完的量）。

| | K3 输入 | K3 输出 | 合计 |
|---|---|---|---|
| Moonshot 官方价 | $3.00 | $3.00 | $6.00 |
| Poixe AI（8.0 折） | $2.40 | $2.40 | $4.80 |

如果这 100 万输入里大部分是重复的前缀，走缓存后输入这一项在 Poixe 上会从 $2.40 降到 $0.24。

## 选哪个 Kimi 模型

- **`kimi-k3`** —— 长上下文和 Agent 循环的默认选项：1M 上下文、平铺计价、开放权重，中转上 $2.40/$12.00。
- **`kimi-k2.7-code`** —— 还在线时的便宜编码选项，Poixe 上 $0.76/$3.20，262K 上下文。12 月之后别再往上建新东西。
- **`kimi-k3.1-pro`** —— 最新旗舰，也是三款 K3 里最便宜的，官方 $2/$10、1M 上下文、原生视觉。目前只能走官方。

想看更大的价格盘，可以读我们的 [2026 年 12 月 LLM API 价格表](https://poixeai.github.io/blog/posts/zh/llm-api-price-list-december-2026/) 和 [Poixe AI Base URL 指南](https://poixeai.github.io/blog/posts/zh/poixe-base-url-guide/)。

## 参考来源

- Kimi 开放平台 — 模型推理定价（2026-12-17 核对）：https://platform.kimi.ai/docs/pricing/chat
- Kimi 开放平台 — Kimi K3 快速开始（规格、1M 上下文、缓存 TTL）：https://platform.kimi.ai/docs/guide/kimi-k3-quickstart
- Kimi 开放平台 — Kimi K3.1 Pro 快速开始：https://platform.kimi.ai/docs/guide/kimi-k3-1-pro-quickstart
- Kimi 开放平台 — 批量推理定价（标准价 60%）：https://platform.kimi.ai/docs/pricing/batch
- Poixe AI — 模型列表，186 个模型（2026-12-17）：https://api.poixe.com/v1/models
- Poixe AI — 价格页（官方价 8.0 折）：https://poixe.com/pricing
- Poixe AI 文档 — Base URL 与接口：https://docs.poixe.com/cn/api-reference/introduction/base-url

*以上均为美元 / 百万 tokens 单价，价格于 2026-12-17 读取；中转上架情况为当日 `/v1/models` 的快照。*
