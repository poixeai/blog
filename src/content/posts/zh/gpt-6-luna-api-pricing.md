---
title: "GPT-6 Luna API 价格：官方 $0.10/$0.50，Poixe 8 折 $0.08/$0.40，1.05M 上下文与 272K 阈值（2026）"
pubDatetime: 2026-12-27T14:40:00Z
modDatetime: 2026-12-27T14:40:00Z
description: "GPT-6 Luna 是 OpenAI GPT-6 系列里最便宜的一档：输入 $0.10 / 输出 $0.50 每百万 token，缓存读 $0.01，1,050,000 上下文、128K 最大输出。整理官方价目表、272K 长上下文翻倍、Fast 与 Flex 倍率，以及 Poixe AI 8 折后的实付价。"
tags: [openai, gpt-6-luna, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/gpt-6-luna-api-pricing-cover.png"
---

![OpenAI GPT-6 Luna 模型页，展示 $0.1/$0.5 价格、1,050,000 上下文与 128,000 最大输出](../../../assets/images/blog/gpt-6-luna-api-pricing-cover.png)

*截图：OpenAI API 文档里的 GPT-6 Luna 模型页，2026-12-27 抓取。*

GPT-6 Luna 是 OpenAI GPT-6 这条线里最便宜的一档，也是跑量的那一档：分类、抽取、分流、小 agent。标准价 **输入 $0.10 / 百万 token、缓存输入 $0.01、缓存写入 $0.125、输出 $0.50** —— 输入是上一代 GPT-5.6 Luna 的一半，输出便宜了约 58%。

下面按 **2026 年 12 月 27 日** 官方页面整理完整价目、会把账单悄悄翻倍的那几个开关，以及在 Poixe AI 打 8.0 折后的实付价。

## GPT-6 Luna 官方价目（每百万 token）

| 项目 | 标准价 | 提示词 >272K token | Batch / Flex（5 折） | Fast（2 倍） |
|---|---|---|---|---|
| 输入 | $0.10 | $0.20 | $0.05 | $0.20 |
| 缓存输入 | $0.01 | $0.02 | $0.005 | $0.02 |
| 缓存写入（30 分钟） | $0.125 | $0.25 | $0.0625 | $0.25 |
| 缓存写入（12 小时） | $0.25 | $0.50 | $0.125 | $0.50 |
| 输出 | $0.50 | $0.75 | $0.25 | $1.00 |

和同门比一比（官方标准价、短上下文）：

| 模型 | 输入 | 缓存输入 | 输出 | 长上下文输入 | 长上下文输出 |
|---|---|---|---|---|---|
| `gpt-6.3-astra` | $8.00 | $0.40 | $40.00 | $16.00 | $60.00 |
| `gpt-6.2-sol` | $2.00 | $0.10 | $10.00 | $4.00 | $15.00 |
| `gpt-6.1-terra` | $1.00 | $0.05 | $5.00 | $2.00 | $7.50 |
| **`gpt-6-luna`** | **$0.10** | **$0.01** | **$0.50** | **$0.20** | **$0.75** |
| `gpt-5.6-luna`（上一代） | $0.20 | $0.02 | $1.20 | $0.40 | $1.80 |

定价页还有两条附注：GPT-6 Luna 适用 **后台完成窗口折扣**（2 小时窗口比标准价低 30%，8 小时窗口低 40%，Responses API 公测），以及一个 **`gpt-6-luna-healthcare`** 配置，短上下文同样是 $0.10 / $0.50。区域处理（regional processing）在可用地区加价 10%。

## Poixe AI 上的 GPT-6 Luna（8.0 折）

Poixe AI 按厂商 token 价计费再乘平台折扣，目前是 **8.0 折**（官方价 × 0.8），一个 key 覆盖 **188 个模型 ID**（2026-12-27 查询）：

| 计价行 | 官方输入 / 输出 | Poixe 输入 / 输出 | Poixe 缓存输入 | Poixe 12h 缓存写入 |
|---|---|---|---|---|
| `gpt-6-luna` | $0.10 / $0.50 | **$0.08 / $0.40** | $0.008 | $0.20 |
| `gpt-6-luna`（>272K 提示） | $0.20 / $0.75 | $0.16 / $0.60 | $0.016 | $0.40 |
| `gpt-6.1-terra` | $1.00 / $5.00 | $0.80 / $4.00 | $0.04 | $2.00 |
| `gpt-6.2-sol` | $2.00 / $10.00 | $1.60 / $8.00 | $0.08 | $4.00 |
| `gpt-6.3-astra` | $8.00 / $40.00 | $6.40 / $32.00 | $0.32 | $16.00 |

按短上下文算几笔：

- **10 万输入 + 1 万输出**：官方 $0.01 + $0.005 = **$0.015**；Poixe **$0.012**。
- **100 万输入 + 20 万输出**：官方 $0.10 + $0.10 = **$0.20**；Poixe **$0.16** —— 是 GPT-6.1 Terra（$1.60）的十分之一、GPT-6.3 Astra（$12.80）的四十分之一。
- **充 $5**（最低充值）在 Poixe 的 Luna 价下约等于 **6,250 万输入 token 或 1,250 万输出 token**。

OpenAI 兼容调用的 base 是 `https://api.poixe.com/v1`；Anthropic Messages 是 `https://api.poixe.com`（不带 `/v1`）；请求超时 120 秒。

![OpenAI 定价页 Flagship models 表格，含 gpt-6-luna 一行](../../../assets/images/blog/gpt-6-luna-api-pricing-2.png)

*OpenAI 定价页（Standard / Short 筛选），2026-12-27 抓取。右边三列缓存价才是 Luna 真正藏成本的地方。*

## 价格行里看不出来的几个数字

- **上下文 1,050,000 token，最大输入 922,000，最大输出 128,000**，知识截止 **2026-05-18**。窗口和 Terra 一样大，便宜并不意味着要放弃长文档。
- **272K 是真正的价格悬崖。** 提示词超过 272,000 输入 token，整个请求按输入与缓存 2 倍、输出 1.5 倍计费。30 万 token 的提示要 $0.06 输入，不是 $0.03。
- **Chat Completions 只有在 `reasoning_effort` 设成 `none` 时才支持 function calling。** 如果你的代码走 `/v1/chat/completions` 又开了推理，就要换 Responses API —— web search、file search、code interpreter、hosted shell、`apply_patch`、skills、computer use、MCP 都在那边。
- **端点**：支持 Chat Completions、Responses、Batch；不支持 Realtime、Live、微调、embeddings、图像生成、语音、转写、moderation 和旧版 completions。
- **`reasoning.effort`** 可取 `none`、`low`、`medium`（默认）、`high`、`xhigh`、`max`；推理 token 按输出计费。
- **输入是文本 + 图片，输出是文本**，没有音频和视频。
- **OpenAI 自己的速率表里，`gpt-6-luna` 不支持 Free 档**（Build 档起步是 5,000 RPM / 200 万 TPM）。走中转没有这个档位门槛，代价是你依赖的是中转的余量，而不是 OpenAI 的配额。
- **只有一个快照**（`gpt-6-luna`），没有日期版本可以锁。

## 两个让 Luna 变贵的办法

1. **开 Fast。** Fast 是 2 倍价：`gpt-6-luna` 变成 $0.20 输入 / $1.00 输出 —— 正好等于上一代 GPT-5.6 Luna 的标准价。为了降延迟开 Fast，等于把这一代的降价全部还回去。
2. **缓存写入是输入的 1.25 倍，12 小时写入又是 30 分钟写入的两倍。** 提示缓存只有在复用前缀时才划算：10 万 token 的系统提示写一次 30 分钟缓存（$0.0125）再读十次（每次 $0.001）很便宜；每次请求都重写，或者开了 12 小时缓存却没用上，就不便宜了。

价格随版本变动，本文是 **2026-12-27** 的快照，排预算前请到 [poixe.com/pricing](https://poixe.com/pricing) 看当前那一行。OpenAI 的模型页只把 Luna 描述为「面向高频任务的最高效模型」，没有公布任何 benchmark 分数，所以用你自己的评测集判断，而不是榜单数字。

## 参考来源

- GPT-6 Luna 模型页（价格、上下文、端点、功能、速率限制）：https://developers.openai.com/api/docs/models/gpt-6-luna
- OpenAI API 定价页（Standard / Long / Batch / Fast / 后台窗口）：https://developers.openai.com/api/docs/pricing
- Poixe AI 定价页：https://poixe.com/pricing
- Poixe AI 计费说明：https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe AI 模型列表：https://api.poixe.com/v1/models（188 个 ID，2026-12-27 查询）
