---
title: "GPT-6.1 Terra 价格：$1/$5 每百万 Token、105 万上下文，8 折后多少钱、怎么接（2026）"
pubDatetime: 2026-12-17T11:10:00Z
modDatetime: 2026-12-17T11:10:00Z
description: "GPT-6.1 Terra 官方 API 价：输入 $1.00、缓存 $0.05、输出 $5.00 每百万 Token，只有 GPT-6.1 Sol 的一半；105 万上下文，超过 27.2 万输入整条请求按 2 倍/1.5 倍计费。含官方价格表、Poixe AI 8 折后单价、端点与能力说明。"
tags: [openai, gpt-6-1-terra, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/gpt-6-1-terra-api-pricing-cover.png"
---

![OpenAI GPT-6.1 Terra 模型页：$1/$5 价格、1,050,000 Token 上下文窗口、最大输出 128,000 Token](../../../assets/images/blog/gpt-6-1-terra-api-pricing-cover.png)

*截图：OpenAI API 文档的 GPT-6.1 Terra 模型页，2026-12-17 抓取。*

GPT-6.1 Terra 在 OpenAI 的四档模型里排第二档——在 Sol 和 Astra 之下、Luna 之上——也是这一轮降价最狠的一档：官方标准价 **输入 $1.00 / 缓存输入 $0.05 / 输出 $5.00 每百万 Token**。OpenAI 自己说，这个价格比 **GPT-5.6 Terra 和 GPT-6.1 Sol 都便宜 50%**。

下面按 2026 年 12 月 17 日官方 page 的写法把价格结构列清楚，再算 Poixe AI 打 8 折之后是多少，最后说端点与踩坑点。

## GPT-6.1 Terra 官方价格（每百万 Token，美元）

| 计费项 | 价格 | 说明 |
|---|---|---|
| 输入 | $1.00 | 标准价，提示 ≤27.2 万输入 Token |
| 缓存输入 | $0.05 | 未缓存输入价的 5% |
| 缓存写（30 分钟保留） | $1.25 | 标准缓存写 |
| 缓存写（12 小时保留） | $2.50 | 长保留缓存写 |
| 输出 | $5.00 | 含推理 Token |
| 长上下文输入（提示 >27.2 万） | $2.00 | 2 倍，整条请求适用 |
| 长上下文输出（提示 >27.2 万） | $7.50 | 1.5 倍，整条请求适用 |

再看它在同门里排第几（官方标准价、短上下文）：

| 模型 | 输入 | 缓存输入 | 输出 | 长上下文输入 | 长上下文输出 |
|---|---|---|---|---|---|
| `gpt-6.3-astra` | $8.00 | $0.40 | $40.00 | $16.00 | $60.00 |
| `gpt-6.2-sol` / `gpt-6.1-sol` | $2.00 | $0.10 | $10.00 | $4.00 | $15.00 |
| **`gpt-6.1-terra`** | **$1.00** | **$0.05** | **$5.00** | **$2.00** | **$7.50** |
| `gpt-6-luna` | $0.10 | $0.01 | $0.50 | $0.20 | $0.75 |

## 27.2 万 Token 的分水岭和真实上限

Terra 的窗口很大，但折扣不多：模型卡写的是 **105 万 Token 上下文**、**最大输入 92.2 万 Token**、**最大输出 12.8 万 Token**；而提示只要超过 **27.2 万输入 Token**，整条请求就按输入的 2 倍、缓存 2 倍、输出的 1.5 倍计费。也就是说，一条 30 万 Token 的提示，输入要花 $0.60（0.3M × $2.00），而不是 $0.30。在乎成本的把长文档控制在 27.2 万以内，可复用的前缀走缓存输入。

其他会改账的倍率：

- **Batch 和 Flex 比标准价低 50%**：输入 $0.50、输出 $2.50 每百万。
- **后台完成窗口（background completion windows）** 目前公开测试中，GPT-6.1 Terra 可用：2 小时窗口低 30%（$0.70 / $3.50），8 小时窗口低 40%（$0.60 / $3.00）。
- **Fast 模式是标准价 2 倍**（$2.00 / $10.00），指定区域处理在可用地区加 **10%**。

## 在 Poixe AI 上打 8 折是多少

Poixe 的算法是先按厂商官方单价算官方费用，再乘平台折扣，当前是 **8.0 折**（官方价 × 0.8）：

| 行 | 官方 输入/输出 | Poixe AI 输入/输出 | Poixe 缓存输入 |
|---|---|---|---|
| `gpt-6.1-terra` | $1.00 / $5.00 | $0.80 / $4.00 | $0.04 |
| `gpt-6.1-terra`（提示 >27.2 万） | $2.00 / $7.50 | $1.60 / $6.00 | $0.08 |
| `gpt-6.1-sol` | $2.00 / $10.00 | $1.60 / $8.00 | $0.08 |
| `gpt-6.3-astra` | $8.00 / $40.00 | $6.40 / $32.00 | $0.32 |
| `gpt-6-luna` | $0.10 / $0.50 | $0.08 / $0.40 | $0.01 |

按短上下文算两笔：

- **10 万输入 + 1 万输出**：官方 $0.10 + $0.05 = **$0.15**；Poixe 上 **$0.12**。
- **100 万输入 + 20 万输出**：官方 $1.00 + $1.00 = **$2.00**；Poixe 上 **$1.60**——同样用量 GPT-6.1 Sol 要 $3.20，GPT-6.3 Astra 要 $12.80。

2026 年 12 月 17 日实测 `https://api.poixe.com/v1/models` 返回 **186 个模型**，其中包含 `gpt-6.1-terra`。base URL 是 `https://api.poixe.com/v1`，最低充值 **5 美元**，请求 120 秒超时。

## 端点和能力

- **Chat Completions 和 Responses 都支持**，Batch 也支持。但**工具调用必须走 Responses API**——web search、file search、computer use、code interpreter、MCP、`apply_patch` 都在那边。
- `reasoning.effort` 支持 `none`、`low`、`medium`（默认）、`high`、`xhigh`、`max`，推理 Token 按输出计费。
- 输入支持文本和图片，输出只有文本（不支持音频、视频）。知识截止 **2026 年 6 月 1 日**。
- 支持结构化输出、函数调用、流式、提示词缓存；不支持微调和 predicted outputs。

## 官方评测数字（厂商口径）

下面这些是发布文里 OpenAI 自己给的数字，当参考看：

- **Terminal-Bench 4.0**（命令行编码 Agent）：最高推理强度下 Terra 解出 **50.3%** 的题，超过 GPT-5.6 Terra 公布成绩 **21.5%** 一倍多。但 OpenAI 依然说最难的编码任务选 Sol 或 Astra。
- **Agents' Last Exam**（电脑使用的专业任务）：中等推理强度下，Terra 比 GPT-5.6 Terra 高 **15 个百分点**、成本约为三分之一；每 Token 价格只有 GPT-6 Astra 的十分之一，成绩持平。
- OpenAI 内部的“易出错提示”基准：低推理强度下错误率从 GPT-5.6 Terra 的 **53.6%** 降到 **16.7%**，最高强度降到 **4.3%**。

## Terra / Sol / Luna 怎么选

| 任务 | 模型 | Poixe AI 价（输入/输出） |
|---|---|---|
| 高频分类、抽取、起草 | `gpt-6-luna` | $0.08 / $0.40 |
| 电脑操作、视觉推理、多数编码 Agent | `gpt-6.1-terra` | $0.80 / $4.00 |
| 硬编码、长 Agent 任务、在乎质量 | `gpt-6.1-sol` | $1.60 / $8.00 |
| 顶配推理、最后手段 | `gpt-6.3-astra` | $6.40 / $32.00 |

价格随发版变动，本文是 **2026-12-17** 的快照，做预算前到 [poixe.com/pricing](https://poixe.com/pricing) 看当前那一行。

## 参考来源

- GPT-6.1 Terra 模型页（价格、上下文、端点、能力）：https://developers.openai.com/api/docs/models/gpt-6.1-terra
- OpenAI API 价格页（Standard / Batch / Flex / Fast）：https://developers.openai.com/api/docs/pricing
- 发布文《Introducing GPT-6.1 Terra》：https://openai.com/index/introducing-gpt-6-1-terra/
- OpenAI 模型发布说明（Terra 上线，2026-10-26）：https://help.openai.com/en/articles/9624314-model-release-notes
- Poixe AI 计费文档：https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe AI 价格页：https://poixe.com/pricing
- Poixe AI 模型列表：https://api.poixe.com/v1/models（186 个，2026-12-17 实测）
