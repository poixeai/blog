---
title: "Claude API 价格 2026：Fable 5.2 / Opus 5.5 / Sonnet 5.5 / Haiku 5.5 每百万 Token 多少钱"
pubDatetime: 2026-12-17T06:20:00Z
modDatetime: 2026-12-17T06:20:00Z
description: "Anthropic 官方 Claude API 价目（输入、输出、缓存、Batch、Fast 模式）+ Poixe AI 8.0 折后的实际单价，2026-12-17 核对；含一个 Claude Code 任务的真实账单估算。"
tags: [claude-api, pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-api-pricing-cover.png"
---

![Anthropic 官方 Claude 价格页：Claude Fable 5.2、Opus 5.5、Sonnet 5.5、Haiku 5.5 每百万 Token 价格表](../../../assets/images/blog/claude-api-pricing-cover.png)

*截图：Anthropic 官方 Claude Platform 价格页，2026-12-17 抓取。*

2026 年 12 月还在用的 Claude 模型就四个：顶配 **Claude Fable 5.2**、主打长时间 Agent 编码的 **Opus 5.5**、万金油 **Sonnet 5.5**，以及便宜量大的 **Haiku 5.5**。下面先把 Anthropic 官方价（2026-12-17 从官方价格页核对）列清楚，再看同一批模型在 Poixe AI 上打 8.0 折之后是多少。

## Claude API 官方价格（每百万 Token，美元）

| 模型 | 输入 | 5 分钟缓存写 | 1 小时缓存写 | 缓存命中 | 输出 |
|---|---|---|---|---|---|
| Claude Fable 5.2 | $8.00 | $10.00 | $16.00 | $0.20 | $40.00 |
| Claude Opus 5.5 | $4.00 | $5.00 | $8.00 | $0.20 | $20.00 |
| Claude Sonnet 5.5 | $2.00 | $2.50 | $4.00 | $0.10 | $10.00 |
| Claude Sonnet 5 | $2.00 | $2.50 | $4.00 | $0.20 | $10.00 |
| Claude Sonnet 4.6 | $3.00 | $3.75 | $6.00 | $0.30 | $15.00 |
| Claude Haiku 5.5（提示 ≤10 万） | $0.10 | $0.125 | $0.20 | $0.01 | $0.50 |
| Claude Haiku 5.5（提示 >10 万） | $0.50 | $0.625 | $1.00 | $0.05 | $2.50 |
| Claude Haiku 4.5 | $1.00 | $1.25 | $2.00 | $0.10 | $5.00 |

有四个细节会让实际账单和表里数字不一样：

- **缓存命中折扣不同。** Fable 5.2 / Fable 5.1 命中价是输入价的 0.025 倍，Opus 5.5 和 Sonnet 5.5 是 0.05 倍，老模型统一 0.1 倍。缓存写是 5 分钟版 1.25 倍、1 小时版 2 倍。
- **Haiku 5.5 按提示长度分档。** 单次请求超过 10 万输入 token（缓存读写都算在内），整条请求按高价那一档计费，等于直接贵 5 倍。
- **Batch / Fast / 地区附加费。** Batch API 输入输出都五折（Fable 5.2 $4/$20、Opus 5.5 $2/$10、Sonnet 5.5 $1/$5、Haiku 5.5 $0.05/$0.25）；Fast 模式在 Fable 5.2（$16/$80）和 Opus 5.5（$8/$40）上翻倍；指定美国境内推理加 1.1 倍；Web search 每 1,000 次 $10，另加 token。
- **新分词器。** Claude 4.7 及以后换了分词器，同样一段文字大约多出 30% 的 token。拿 5.5 和 4.6 比单价，会低估实际涨幅。

Claude Mythos 5.2 单价也是 $8/$40，但只对通过 Anthropic 验证（Cyber Verification Program）的机构开放，普通人当它不存在就行。

## 同一批 Claude 模型在 Poixe AI 上打 8.0 折

Poixe AI 的计费文档写得很直白：先按官方单价算出官方费用，再乘平台折扣，最后扣余额。价格页每一行现在都挂着 **8.0 折**标签，也就是 `官方价 × 0.8`。

| 模型 ID | 官方 输入/输出 | Poixe 输入/输出 | Poixe 缓存命中 |
|---|---|---|---|
| `claude-fable-5-2` | $8.00 / $40.00 | $6.40 / $32.00 | $0.16 |
| `claude-opus-5-5` | $4.00 / $20.00 | $3.20 / $16.00 | $0.16 |
| `claude-sonnet-5-5` | $2.00 / $10.00 | $1.60 / $8.00 | $0.08 |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 | $0.008 |
| `claude-opus-5` | $5.00 / $25.00 | $4.00 / $20.00 | $0.40 |
| `claude-fable-5-1` | $10.00 / $50.00 | $8.00 / $40.00 | $0.20 |
| `claude-sonnet-4-6` | $3.00 / $15.00 | $2.40 / $12.00 | $0.24 |
| `claude-haiku-4-5` | $1.00 / $5.00 | $0.80 / $4.00 | $0.08 |

![Poixe AI 文档「计费方式」页：先算官方费用，再乘平台折扣，最后扣余额](../../../assets/images/blog/claude-api-pricing-2.png)

*截图：Poixe AI 文档 How billing works，2026-12-17 抓取。*

一个余额走三种协议：Chat Completions、Responses、Anthropic Messages。Claude Code 把 `ANTHROPIC_BASE_URL` 指到 `https://api.poixe.com`（不带 `/v1`），OpenAI 兼容客户端用 `https://api.poixe.com/v1`。2026-12-17 实测 `/v1/models` 返回 **186 个模型**，其中 Claude 系列 26 个 ID；最低充值 **$5**，单请求超时 120 秒。

## 算一笔账：一个 Claude Code 任务多少钱

假设一个任务：200,000 输入 token（其中 160,000 走缓存命中，40,000 是新读的），输出 10,000 token。

| 模型 | 官方价 | Poixe 价 | 每月 300 个任务（Poixe） |
|---|---|---|---|
| Claude Fable 5.2 | $0.752 | $0.602 | $180.48 |
| Claude Opus 5.5 | $0.392 | $0.314 | $94.08 |
| Claude Sonnet 5.5 | $0.196 | $0.157 | $47.04 |
| Claude Haiku 5.5* | $0.053 | $0.042 | $12.72 |

\* 20 万 token 的提示越过了 Haiku 5.5 的 10 万分界线，所以这一行按 $0.50/$2.50 的高价档和 $0.05 的缓存命中价算。表里没算缓存写入费用；第一次把前缀写进缓存的那一轮，写入部分按 1.25 倍收费。

表里能看出两件事。第一，缓存才是省钱的关键：Sonnet 5.5 那 16 万缓存 token 只花 $0.016，4 万新 token 却要 $0.08——四分之一的量，五倍的价钱。把 system prompt、仓库上下文、工具定义固定下来别乱改，缓存才留得住。第二，Sonnet 5.5 到 Opus 5.5 正好贵一倍，Fable 5.2 再贵一倍。按评测结果选够用就行，别默认顶配。

## 四个模型怎么选

- **Haiku 5.5**：分类、抽取、路由、高并发低延迟任务。注意 10 万分界线，Agent 上下文一长，价格悄悄变 5 倍。
- **Sonnet 5.5**：大多数编码 Agent 和 Claude Code 会话的默认选择，官方 $2/$10，Poixe $1.60/$8.00。
- **Opus 5.5**：长时间 Agent 编码、需要它才能收尾的知识工作。
- **Fable 5.2**：最难的推理任务，输入输出都是 Sonnet 的 4 倍。

## 有免费的 Claude API 吗

Anthropic 官方 API 按量付费，当前模型没有免费档。Poixe 的免费额度是另外一批：**186 个模型里有 106 个**可免费调用，但有每日请求次数上限，且上面这四个 Claude 5.5 的 ID 在实时模型列表里都没有 `:free` 后缀，所以还是要按 8.0 折的价做预算。只想验证接入，可以先用免费模型跑通，再充 $5 换成 Claude。

价格随厂商发版变动，本文是 2026-12-17 的快照，做预算前请到 [poixe.com/pricing](https://poixe.com/pricing) 核对对应那一行。

## 参考来源

- Anthropic 官方价格页：https://platform.claude.com/docs/en/about-claude/pricing（2026-12-17 核对）
- Poixe AI 计费文档：https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe AI 价格页：https://poixe.com/pricing
- Poixe AI 模型列表：https://api.poixe.com/v1/models（186 个，2026-12-17 实测）
- Poixe AI 免费模型：https://poixe.com/products/free
