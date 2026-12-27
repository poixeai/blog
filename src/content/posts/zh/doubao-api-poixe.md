---
title: "豆包 API 怎么接入 Poixe：12 个 doubao 模型 ID、8 折后价格，以及豆包 1.6 已经停列这件事（2026-12）"
pubDatetime: 2026-12-27T07:05:00Z
modDatetime: 2026-12-27T07:05:00Z
description: "Poixe 的 188 个模型里有 12 个 doubao ID，全是 2025 年的豆包 1.5 / seed-1.6 一代。这里列出完整 ID 清单、官方价与 8 折价、可直接用的 curl，说明火山引擎按输入长度分档计费为什么在中转价格表中看不到，以及为什么豆包 Seed-Evolving 在 ProgramBench Pro 上只拿 17.2 分。"
tags: [doubao, bytedance, api-gateway, poixe, pricing]
draft: false
ogImage: "../../../assets/images/blog/doubao-api-poixe-cover.png"
---

![火山方舟模型价格页：豆包 Seed 系列在线推理常规计费表，2026 年 12 月](../../../assets/images/blog/doubao-api-poixe-cover.png)

*截图：docs.volcengine.com/docs/ark/model-pricing，「在线推理（常规）」计费表的开头。列表从 Doubao-Seed-Evolving 开始，Poixe 上还在卖的 1.6 系列已经不在这里了。2026-12-27 抓取。*

在中文社区问「豆包 API 怎么接」，一半回答会把你带去火山引擎控制台填一堆手续。省事一点的路线是找已经有火山引擎账号的中转站——Poixe 就是其中之一：它的 `/v1/models` 今天返回 **188 个 ID，其中 `doubao-*` 有 12 个**（2026-12-27 15:00 CST 核对）。

问题是，这 12 个全是 2025 年的东西。字节自己的价格页现在从 Doubao-Seed-Evolving 和 Seed-2.1/2.2 开始列。所以这篇分两半讲：怎么调现有的豆包 ID，以及用它会吃亏在哪里。

## Poixe 上的 12 个 doubao 模型 ID

价格单位为美元 / 百万 token。Poixe 按「官方价 × 平台折扣」扣费，目前是 8 折。

| 模型 ID | 是什么 | 官方价（输入 / 输出） | Poixe 折后（输入 / 输出） |
| :--- | :--- | :--- | :--- |
| `doubao-seed-1-6-250615` | seed-1.6，思考开关、视觉 | $0.11 / $1.10 | $0.088 / $0.88 |
| `doubao-seed-1-6-thinking-250615` | seed-1.6 深度思考版 | $0.11 / $1.10 | $0.088 / $0.88 |
| `doubao-seed-1-6-flash-250615` | seed-1.6 极速版，TOPT 10ms | $0.02 / $0.20 | $0.016 / $0.16 |
| `doubao-1-5-pro-256k-250115` | 1.5 Pro，256K 上下文 | $0.68 / $1.20 | $0.544 / $0.96 |
| `doubao-1-5-pro-32k-250115` | 1.5 Pro，32K | $0.11 / $0.28 | $0.088 / $0.224 |
| `doubao-1-5-pro-32k-character-250228` | 1.5 Pro 角色扮演版 | $0.11 / $0.28 | $0.088 / $0.224 |
| `doubao-1-5-thinking-pro-250415` | 1.5 深度思考 | $0.55 / $2.20 | $0.44 / $1.76 |
| `doubao-1-5-thinking-vision-pro-250428` | 1.5 思考 + 视觉 | $0.40 / $1.20 | $0.32 / $0.96 |
| `doubao-1-5-vision-pro-32k-250115` | 1.5 视觉，32K | $0.40 / $1.20 | $0.32 / $0.96 |
| `doubao-1.5-vision-pro-250328` | 1.5 视觉 Pro 新版 | $0.40 / $1.20 | $0.32 / $0.96 |
| `doubao-1.5-vision-lite-250315` | 1.5 视觉 Lite | $0.20 / $0.60 | $0.16 / $0.48 |
| `doubao-1-5-lite-32k-250115` | 1.5 Lite，纯文本 | $0.04 / $0.08 | $0.032 / $0.064 |

注意命名不统一：三个 ID 带点写成 `1.5`，其余写成 `1-5`。别手打，直接照 `/v1/models` 复制——拼错回的是 400 `model_not_found`，不会悄悄回退到别的模型。

![Poixe 文档：已覆盖的模型系列中包含豆包（Doubao）](../../../assets/images/blog/doubao-api-poixe-2.png)

*截图：docs.poixe.com「支持模型」页。豆包（Doubao）是八个已覆盖系列之一，火山引擎（Volcengine）写在支持厂商列表里。2026-12-27 抓取。*

## 接入：当成普通 OpenAI 模型调

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "doubao-seed-1-6-flash-250615",
    "messages": [{"role": "user", "content": "用一句话解释豆包是什么"}],
    "max_tokens": 200
  }'
```

OpenAI SDK 的 base URL 填 `https://api.poixe.com/v1`；同一把 key 能调其它 176 个模型，$5 起充；Anthropic 风格客户端用 `https://api.poixe.com`（不带 `/v1`）。

## 一个价格坑：火山按输入长度分档，中转表里只有一行

seed-1.6 当年首创「按输入长度区间定价」：请求落进哪一档，所有 token 都按那一档单价算。

| 输入长度 | 火山官方价（元 / 百万 token，输入 / 输出） | 约合美元 |
| :--- | :--- | :--- |
| 0–32K | ¥0.8 / ¥8 | $0.11 / $1.10 |
| 32K–128K | ¥1.2 / ¥16 | $0.16 / $2.20 |
| 128K–256K | ¥2.4 / ¥24 | $0.33 / $3.30 |

而 Poixe 的价格表每个模型只有一行：$0.11 / $1.10，也就是 0–32K 那一档。如果中转按这个固定价结算，长上下文反而更划算；如果它按官方分档走，你的预算就得按上表重算。跑 128K+ 长提示词之前，先用余额/用量接口对一次真实账单。

## 官方现在卖的是什么

2026-12-27 的火山方舟价格页「在线推理（常规）」表里：**Doubao-Seed-Evolving** ¥3.00 / ¥15.00（12 月 15 日刚从 ¥6 / ¥30 降下来），Doubao-Seed-2.2-turbo ¥3.00 / ¥15.00，Doubao-Seed-2.1-pro ¥6.00 / ¥30.00，Doubao-Seed-2.1-lite ¥0.80 / ¥2.70，2.1-turbo ¥3.00 / ¥15.00，再往下是 2.0 pro / lite / mini 三档。1.6 系列已经从这张常规表里消失；第三方价格追踪站把下架时间记在 2026-11-24，并标注旧价 ¥0.8 / ¥8「冻结」。

这些新模型 Poixe 一个都还没上。中转落后一代不算意外，但如果你要的是字节现在的主力，这就是诚实的分手理由——Poixe 上最新的豆包停在 2025 年 6 月的快照。

## 我们自己实测踩到的两点

- **容量。** 12 月 27 日上午那次 102 个 ID 的探测里，被测到的 2 个豆包 ID 全都回 **503 `model_overloaded`**（「This model is currently under heavy load」）。这是容量信号不是请求写错：重试或换模型就行。
- **编程不是它的活。** 在「让编程 Agent 八小时从零重建 37 个真实软件」的 ProgramBench Pro 里，**Doubao-Seed-Evolving 高努力档只有 17.2 分**，11 个模型里排第 9，只比 Qwen3.8 Max（15.9）和 GLM 5.3 Flash（13.6）高。Poixe 上的 1.6 一代根本没进这场测试。该榜前四名全是 Claude 或 GPT。

## 那谁该在 Poixe 上用豆包

- **便宜跑视觉。** `doubao-1.5-vision-lite-250315` 折后 $0.16 / $0.48 每百万 token，是网关上给一批图片打标签、跑 OCR 类任务最省的选项。
- **聊天 / 角色扮演。** `character` 版折后 $0.088 / $0.224，本来就是给拟人回复训练的，中文表达是它主场。
- **量大、低风险文本。** `doubao-seed-1-6-flash-250615` 折后 $0.016 / $0.16，大概是中端旗舰十分之一的价格。

需要 seed-2.1/2.2 或 Seed-Evolving，目前只能自己去火山引擎开——而且要注意预算用人民币算，音频输入单独计费：¥45 / 百万 token（缓存 ¥2.25），文本输入只要 ¥3.00。

## 参考来源

- Poixe 模型列表，2026-12-27 15:00 CST（188 个 ID 中 12 个 `doubao-*`）：https://api.poixe.com/v1/models
- Poixe 价格接口（`price_v2`，本文官方价来源）：https://backend.poixe.com/api/tool/price_v2
- Poixe 文档，支持模型与厂商：https://docs.poixe.com/cn/docs/models-pricing/models
- Poixe 文档，计费与折扣逻辑：https://docs.poixe.com/cn/docs/models-pricing/pricing
- 火山方舟模型价格：https://docs.volcengine.com/docs/ark/model-pricing?lang=zh
- 豆包 1.6 发布定价（按输入长度分档）：https://finance.sina.com.cn/tech/roll/2025-06-12/doc-inezsyzc9165531.shtml
- Pricemon，doubao-seed-1-6 价格冻结记录：https://pricemon.net/models/doubao-seed-1-6
- ProgramBench Pro 榜单：https://lab.einsia.ai/programbench-pro/
