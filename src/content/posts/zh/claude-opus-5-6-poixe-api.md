---
title: "Claude Opus 5.6 API 接入 Poixe：模型 ID、8 折价格和一条 curl 命令（2026 年 12 月）"
pubDatetime: 2026-12-22T12:20:00Z
modDatetime: 2026-12-22T12:20:00Z
description: "Claude Opus 5.6（claude-opus-5-6）和 Claude Sonnet 5.6（claude-sonnet-5-6）已上架 Poixe AI：8 折后每百万 Token 输入/输出 $3.20/$16 和 $1.60/$8。附模型 ID、Anthropic Messages 与 OpenAI 兼容两种 curl 写法、Claude Code 环境变量，以及从 5.5 迁到 5.6 的 5 个坑。"
tags: [claude-opus-5-6, claude-sonnet-5-6, poixe, api-gateway, claude-code]
draft: false
ogImage: "../../../assets/images/blog/claude-opus-5-6-poixe-api-cover.jpg"
---

![Claude Opus 5.6 与 Claude Sonnet 5.6 官方发布主视觉](../../../assets/images/blog/claude-opus-5-6-poixe-api-cover.jpg)

*Anthropic 2026 年 12 月 21 日发布的 Claude Opus 5.6 / Sonnet 5.6 主视觉。*

**Claude 5.6 两个模型都已经上架 Poixe。** Anthropic 在 2026 年 12 月 21 日发布 `claude-opus-5-6` 和 `claude-sonnet-5-6`；12 月 22 日我拉了一遍 [Poixe 的模型列表](https://api.poixe.com/v1/models)，接口返回 188 个不重复的 ID，两个 5.6 的 ID 都在里面，距离发布不到 24 小时。这篇只写能直接抄的部分：模型 ID、8 折之后到底多少钱、两种协议的请求写法。

## 模型 ID 和价格

| 模型 | Poixe 模型 ID | Anthropic 官方价（输入 / 输出 / 缓存读） | Poixe 8 折价（输入 / 输出 / 缓存读） |
|---|---|---|---|
| Claude Opus 5.6 | `claude-opus-5-6` | $4.00 / $20.00 / $0.20 | **$3.20 / $16.00 / $0.16** |
| Claude Sonnet 5.6 | `claude-sonnet-5-6` | $2.00 / $10.00 / $0.10 | **$1.60 / $8.00 / $0.08** |

单位：美元 / 百万 Token。Poixe 价格接口里这两个模型的官方价和 Anthropic 一致，乘数都是 `0.8`，上面折扣列就是这么算出来的。两款都是 100 万 Token 上下文、128K 最大输出、自适应思考且**不能关闭**，共五档 effort（`low` / `medium` / `high` / `xhigh` / `max`），默认 `medium`。

![Claude Platform 官方 Models overview 表格里的 claude-opus-5-6 和 claude-sonnet-5-6](../../../assets/images/blog/claude-opus-5-6-poixe-api-2.png)

*Claude Platform 的 Models overview（2026 年 12 月 22 日查），两个 5.6 ID 官方价分别是 $4/$20 和 $2/$10。*

## 用 Anthropic 原生协议调 Opus 5.6

Messages 协议走主接口 `https://api.poixe.com/v1/messages`，鉴权用 `X-Api-Key`：

```bash
curl https://api.poixe.com/v1/messages \
  -H "Content-Type: application/json" \
  -H "anthropic-version: 2023-06-01" \
  -H "X-Api-Key: $POIXE_API_KEY" \
  -d '{
    "model": "claude-opus-5-6",
    "max_tokens": 1024,
    "messages": [{"role": "user", "content": "用一句话解释这段报错。"}]
  }'
```

用 OpenAI SDK 或 Chat Completions 的客户端不用改 base，直接换模型名：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "claude-sonnet-5-6",
    "messages": [{"role": "user", "content": "Sonnet 5.6 比 5.5 改了什么？"}]
  }'
```

Poixe 文档写明不做协议转换：Chat Completions 的请求会走厂商自己提供的 Chat Completions 兼容实现，所以结构化输出、思考参数的写法和 Anthropic 原生协议不完全一样，以对应协议的官方定义为准。

## Claude Code 怎么配

Claude Code 说的是 Anthropic Messages，base URL **不带 `/v1`**：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-6
```

进入会话后用 `/model` 就能在 `claude-sonnet-5-6` 和 `claude-opus-5-6` 之间切，不用退出重开。两个实际操作上的点：主接口经 Cloudflare 有 120 秒强制超时，长时间流式或复杂 agent 任务建议按[文档](https://docs.poixe.com/cn/api-reference/introduction/base-url)换副接口；平台最低充值 $5。

## 从 5.5 迁到 5.6 的 5 个坑

- **思考关不掉。** Opus 5.6 和 Sonnet 5.6 的自适应思考是常开的，显式关掉的请求会直接报错。以前脚本里写着关闭 thinking 的都要改：把 effort 调低、`max_tokens` 调大。
- **Sonnet 5.6 干同样的事更费 Token。** Anthropic 自己的说法是：在 Claude Code 默认设置下，Sonnet 5.6 比 Sonnet 5.5 贵约 10%，尽管单价一模一样，原因是它会多拉上下文来复核。对成本敏感的循环任务，把 effort 降一档。
- **Opus 5.6 会拦预训练相关请求。** 碰到预训练数据、分词器、模型架构、优化器的请求会被转给旧版本模型处理。Anthropic 估计影响不到 0.1% 的会话，但写 ML 代码的 agent 基准测试里可能出现「悄悄换了模型」。
- **Opus 5.6 在 Anthropic 自家 API 上有 30 天数据保留要求。** 设了零数据保留（ZDR）的组织要先改配置，否则直接 400；Sonnet 5.6 没这条。
- **fast mode 不在这里。** $8/$40、最高 2.5 倍速的 fast 档只跑在 Google Cloud 托管上，Poixe 模型列表里没有单独的 fast 型 ID，能用的 5.6 ID 只有 `claude-opus-5-6` 和 `claude-sonnet-5-6`。

## 为什么还要走中转

理由很朴素：同一个模型 ID，官方价基础上再打 8 折。Opus 5.6 在 Poixe 是输入 $3.20 / 输出 $16，比 Anthropic 自家的 $4/$20 还低；同一个 key 能调到 188 个模型，最低 $5 起充，三种主流协议都收。如果你只调 Claude，省的是 20% 和多一跳网络；如果你本来就同时用 Claude Code 和 Codex CLI 或别的编程模型，那就变成一个 key 而不是三个。

## 参考来源

- Anthropic 官方公告 Claude Opus 5.6 and Sonnet 5.6（2026-12-21）：https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6
- Claude Platform 文档 Models overview（价格与模型 ID）：https://platform.claude.com/docs/en/about-claude/models/overview
- Poixe AI 模型列表（2026-12-22 查，188 个 ID，含 `claude-opus-5-6`、`claude-sonnet-5-6`）：https://api.poixe.com/v1/models
- Poixe AI 价格页：https://poixe.com/pricing
- Poixe 文档 计费与平台折扣：https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe 文档 Anthropic Messages 协议：https://docs.poixe.com/cn/api-reference/text-api/anthropic-messages/overview
- Poixe 文档 Claude Code：https://docs.poixe.com/cn/use-cases/code/claude-code
- StockAnalysis：Anthropic keeps prices flat on new Claude Opus 5.6 and Sonnet 5.6（2026-12-21）：https://stockanalysis.com/news/anthropic-launches-claude-opus-sonnet-5-6/
