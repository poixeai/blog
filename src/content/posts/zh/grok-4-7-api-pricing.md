---
title: "Grok 4.7 API 价格：$2/$6 每百万 Token，8 折后多少钱、base_url 怎么配（2026）"
pubDatetime: 2026-12-17T11:05:00Z
modDatetime: 2026-12-17T11:05:00Z
description: "xAI Grok 4.7 官方 API 价：20 万 Token 以内输入 $2.00、缓存 $0.50、输出 $6.00 每百万；超过 20 万整条请求翻倍。Grok 4.7/4.6/4.5/4.3 完整价格表 + Poixe AI 8 折后单价、base_url 与可复制请求。"
tags: [grok, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/grok-4-7-api-pricing-cover.png"
---

![xAI Grok API 价格页：grok-4.7、grok-4.6、grok-4.5、grok-4.3 的短上下文与长上下文单价](../../../assets/images/blog/grok-4-7-api-pricing-cover.png)

*截图：Grok API 官方价格页（docs.x.ai/developers/pricing），2026-12-17 抓取。*

Grok 4.7 是 xAI 目前在 Grok API 上的旗舰模型，也是 Grok Build 和 Cursor 里的默认编码模型。20 万 Token 以内的提示，官方价是 **输入 $2.00 / 缓存输入 $0.50 / 输出 $6.00 每百万 Token**。对有实力进第一梯队的模型来说这个价不贵，但实际账单会被三件事改写：20 万 Token 的长上下文悬崖、越过悬崖后整条请求按高价计费、以及服务端工具的按次收费。

下面先列官方价（2026 年 12 月 17 日核对），再看同一批模型在 Poixe AI 打 8 折之后是多少，最后给可复制的 base_url 和请求。

## Grok 4.7 官方 API 价格（每百万 Token，美元）

| 模型 | 上下文 | 输入 | 缓存输入 | 输出 | 输入 ≥20 万 | 输出 ≥20 万 |
|---|---|---|---|---|---|---|
| `grok-4.7` | 50 万 | $2.00 | $0.50 | $6.00 | $4.00 | $12.00 |
| `grok-4.6` | 50 万 | $2.00 | $0.50 | $6.00 | $4.00 | $12.00 |
| `grok-4.5` | 50 万 | $2.00 | $0.30 | $6.00 | $4.00 | $12.00 |
| `grok-4.3` | 100 万 | $1.25 | $0.20 | $2.50 | $2.50 | $5.00 |

表下面有四条规则：

- **20 万是整条请求的悬崖。** 只要一条请求的提示达到 20 万 Token，这条请求里的**所有 Token** 都按长上下文价算，不是只算超出的那部分。缓存输入也翻倍（4.7 从 $0.50 变 $1.00）。
- **Batch API 打 8 折**，四个模型都适用，输入、输出、缓存、推理 Token 全算。多数批处理任务 24 小时内完成，而且不占速率限制。
- **Priority 加急是 2 倍价**，**美国区域端点加 10%**；**Grok 4.7 Fast**（2 倍价、超 20 万 1.5 倍）不在公开 API 上，只走 Cursor 和 Grok Build 的订阅。
- **服务端工具按次另收**：web search 每 1,000 次 $5，X search 每 1,000 条帖子 $5（用户资料每 1,000 条 $10），代码执行每 1,000 次 $5，collections search 每 1,000 次 $2.50。

## 同一批 Grok 在 Poixe AI 上打 8 折

Poixe 的计费分两步：先按厂商官方单价算出官方费用，再乘平台折扣。价格页当前统一显示 **8.0 折**，所以实付就是官方价 × 0.8：

| 模型 ID | 官方 输入/输出 | Poixe AI 输入/输出 | Poixe 缓存输入 |
|---|---|---|---|
| `grok-4.7` | $2.00 / $6.00 | $1.60 / $4.80 | $0.40 |
| `grok-4.6` | $2.00 / $6.00 | $1.60 / $4.80 | $0.40 |
| `grok-4.5` | $2.00 / $6.00 | $1.60 / $4.80 | $0.24 |
| `grok-4.3` | $1.25 / $2.50 | $1.00 / $2.00 | $0.16 |
| `grok-4.7`（提示 ≥20 万） | $4.00 / $12.00 | $3.20 / $9.60 | $0.80 |

算两笔账（都按 grok-4.7 短上下文价）：

- 一次请求 **10 万输入 + 1 万输出**：官方 $0.20 + $0.06 = **$0.26**；Poixe 上 **$0.208**。
- 一个月 **100 万输入 + 20 万输出**：官方 $2.00 + $1.20 = **$3.20**；Poixe 上 **$2.56**。

2026 年 12 月 17 日实测 `https://api.poixe.com/v1/models` 返回 **186 个模型**，其中就有 `grok-4.7`、`grok-4.6`、`grok-4.5`、`grok-4.3`，以及老的 grok-3 / grok-4 系列。最低充值 **5 美元**，余额按美元记账，单次请求 120 秒超时。

![Grok 4.7 模型文档页：50 万 Token 上下文、文本与图片输入、函数调用与结构化输出](../../../assets/images/blog/grok-4-7-api-pricing-2.png)

*截图：Grok 4.7 模型页——50 万 Token 上下文、文本和图片输入、支持函数调用与结构化输出（2026-12-17 抓取）。*

## base_url 怎么填，请求长什么样

Grok API 说的是 OpenAI 协议，官方 base_url 是 `https://api.x.ai/v1`。用 OpenAI SDK 的 Python 写法：

```python
from openai import OpenAI

client = OpenAI(
    api_key="YOUR_KEY",
    base_url="https://api.poixe.com/v1",   # 官方直连：https://api.x.ai/v1
)

resp = client.chat.completions.create(
    model="grok-4.7",
    messages=[{"role": "user", "content": "重构这个函数并解释 bug"}],
)
print(resp.choices[0].message.content)
```

在官方和网关之间切换，只是改 `base_url` 和 Key 两处。curl 自查：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"grok-4.7","messages":[{"role":"user","content":"hi"}]}'
```

一个容易踩的坑：接 Claude Code 这类 Anthropic 协议的客户端时，base URL **不带 `/v1`**。Grok 不属于这一类，它走 Chat Completions / Responses，所以 `/v1` 要留着。

## grok-4.7 实际支持什么

- **50 万 Token 上下文**，文本 + 图片输入，文本输出，输出无字数上限。
- **推理强度** 从 `low` 到 `xhigh`（默认 `high`），支持函数调用和结构化输出。
- **支持 Batch API**；在 Responses API 上，`grok-4.7` 会总是返回 `reasoning.encrypted_content`，即使你没要求。
- **速率限制** 起步是 150 请求/秒、5000 万 Token/分钟（Tier 0），随累计消费（$50 / $250 / $1,000 / $5,000）提升。

## 什么时候该换便宜的 Grok

Grok 4.7 和 Grok 4.6 同价，基本没有继续用 4.6 的理由。真正值得考虑的替代只有两个：

- **`grok-4.3`**：$1.25 / $2.50，100 万上下文，输出价不到 4.7 的一半（Poixe 上 $1.00 / $2.00）。分类、抽取、高频闲聊这类不需要旗舰的活，用它更划算。
- **`grok-4.5`**：缓存输入是全家最便宜的 $0.30（Poixe $0.24）。Agent 反复读同一段超长 system prompt 时，缓存单价比标价更影响账单。

如果你在国内，卡在境外信用卡或 xAI 控制台注册这一步，中转能绕开支付环节：充值一次美元余额（$5 起），模型名继续写 `grok-4.7`，只改 base_url。厂商发版会调价，本文是 2026-12-17 的快照，做预算前到 [poixe.com/pricing](https://poixe.com/pricing) 核对对应那一行。

## 参考来源

- Grok API 官方价格页：https://docs.x.ai/developers/pricing（2026-12-17 核对）
- Grok 4.7 模型页（上下文、能力、区域）：https://docs.x.ai/developers/models/grok-4.7
- Grok API Quickstart（base URL `https://api.x.ai/v1`）：https://docs.x.ai/developers/quickstart
- Grok 更新日志：https://docs.x.ai/developers/release-notes
- Poixe AI 计费文档（官方费用 × 平台折扣）：https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe AI 价格页：https://poixe.com/pricing
- Poixe AI 模型列表：https://api.poixe.com/v1/models（186 个，2026-12-17 实测）
- Poixe AI 接口地址与超时：https://docs.poixe.com/cn/api-reference/introduction/base-url
