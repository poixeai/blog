---
title: "MiniMax M4 API 价格与实测成绩：$0.80/$3.10，Fireworks 专业智能指数开源第一（2026 年 12 月）"
pubDatetime: 2026-12-19T12:10:00Z
modDatetime: 2026-12-19T12:10:00Z
description: "MiniMax M4 上线 Fireworks 无服务器档：每百万 Token $0.80 输入 / $3.10 输出，Fireworks 专业智能指数开源权重第一。官方价格、四项基准成绩，以及通过中转调用要花多少钱。"
tags: [minimax, model-release, pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/minimax-m4-fireworks-pricing-cover.webp"
---

![MiniMax M4 官方主视觉图](../../../assets/images/blog/minimax-m4-fireworks-pricing-cover.webp)

*MiniMax M4 官方主视觉图（minimax.io，2026-12-04）。*

MiniMax 的旗舰模型 M4 在 12 月 16 日上了 Fireworks 的无服务器档，成绩对开源权重模型来说相当能打：Fireworks 专业智能指数（SII）里开源权重第一、总榜 29 个模型里排第六，还是前十名里单任务成本最低的一个。国内媒体 12 月 18 日跟进报道，如果你正在考虑把工作流换过去，价格和成绩这篇一次说清。

## MiniMax M4 是什么

以下来自 MiniMax 官方发布博客（2026-12-04）：

| 规格 | 数值 |
|---|---|
| 总参数 | 2.74 万亿 |
| 每 Token 激活参数 | 660 亿 |
| 架构 | 原生多模态稀疏 MoE |
| 上下文窗口 | 100 万 Token |
| 注意力机制 | 全部 68 层注意力层采用 MSA2（MiniMax 稀疏注意力 2） |
| 可用渠道 | MiniMax 官方 API、Fireworks 无服务器档（Standard + Priority） |

M4 还用上了 **MFlashKV**：把大部分 KV 缓存放到 NVMe SSD 而不是 HBM 上。MiniMax 在 12 月 7 日单独发了一篇工程细节；对 API 用户来说，实际意义只是长上下文会话的服务成本能更低，存储层不用操心。

模型原生支持图片输入和工具调用——Fireworks 的模型页写明了支持 function calling 和图像输入，不提供微调和 embedding。

## 基准成绩（Fireworks SII，2026-12-16）

Fireworks 的专业智能指数用行业合作伙伴出的测试题，官方随上线公布的四项专业工作成绩如下：

| 基准 | M4 成绩 | 排名 | 单任务成本 | 对比 |
|---|---|---|---|---|
| LAB: Contracts | 全项通过 13.3%（单项通过 90.3%） | 21 个里第 2 | $1.95 | Gemini 4 Carbon 14.0%；Grok 4.7 13.0%，成本 $5.01 |
| τ³-Banking | 53.8 | 27 个里第 6 | $0.16 | GPT-6.3 Astra 53.6，成本 $1.62 |
| CorporateBench | 76.2 | 18 个里第 6 | $0.37 | 比 Gemini 3.8 Flash 低 1.4 分，后者成本 $1.18 |
| RedlineBench | 55.4 | 16 个里第 2 | $0.82 | GPT-6 Astra 最高推理档 62.8，成本 $9.26 |

重点看成本那一列：M4 很少排第一，但它是用对手十分之一左右的单次成本，交出只差一两分的成绩。τ³-Banking 上它比 GPT-6.3 Astra 低 0.2 分，单次测试 $0.16 对 $1.62。

## M4 多少钱

MiniMax 官方价格页和 Fireworks 各档基本对得上，有一个细节要看清：

| 档位 | 输入 / 百万 | 缓存读 / 百万 | 输出 / 百万 |
|---|---|---|---|
| MiniMax 官方 · M4 | $0.80 | $0.05 | $3.10 |
| MiniMax 官方 · M4 Highspeed | $1.60 | $0.10 | $6.20 |
| 美国托管（合作方）· M4 | $1.20 | $0.075 | $4.65 |
| Fireworks 无服务器 · Standard | $0.80 | $0.05 | $3.10 |
| Fireworks 无服务器 · Priority | $1.20 | $0.075 | $4.65 |

便宜那档就是 $0.80 输入、$3.10 输出，MiniMax 官方 API 和 Fireworks Standard 都是这个价；$1.20/$4.65 是优先档（美国托管）的价，同样的模型，为了更快或部署在美国境内多付钱。Highspeed 输出速度快 2–3 倍，单价翻倍。

![Fireworks 博客上的 MiniMax M4 上线横幅](../../../assets/images/blog/minimax-m4-fireworks-pricing-2.png)

*Fireworks 宣布 M4 上线，是最早提供该模型的推理平台之一（Fireworks 博客，2026-12-16）。*

## 怎么调

Fireworks 的 Standard 和 Priority 两档都提供完整 100 万 Token 上下文、图像输入和工具调用，接口是 OpenAI 兼容的，现有客户端只要换个 base URL 和模型名：

```bash
curl https://api.fireworks.ai/inference/v1/chat/completions \
  -H "Authorization: Bearer $FIREWORKS_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"fireworks/minimax-m4","messages":[{"role":"user","content":"hi"}]}'
```

## Poixe 暂时没有 M4，先用什么

2026-12-19 查 Poixe AI 的 `/v1/models` 一共 186 个 ID，里面没有 MiniMax 任何型号，所以现在用 Poixe 的 Key 调不到 M4。如果这周就要用专业工作类的模型，又想在 Poixe 上按官方价 8 折算，这几个是同一批基准里能直接用的：

| 模型 ID | Poixe 价格（输入 / 输出） | 替代理由 |
|---|---|---|
| `gemini-4-carbon` | $3.20 / $16.00 | LAB: Contracts 14.0% 排第一，比 M4 高 |
| `gpt-6.3-astra` | $6.40 / $32.00 | τ³-Banking 53.6，跟 M4 基本持平 |
| `gemini-3.8-flash` | $0.60 / $3.00 | CorporateBench 只差 M4 1.4 分，价格三分之一 |
| `grok-4.7` | $1.60 / $4.80 | 同一个 LAB: Contracts 任务 13.0% |
| `deepseek-v4-flash` | 免费档 | 不需要旗舰分数的试用直接用免费档 |

等 M4 上了 Poixe，走的是同一套 OpenAI 兼容地址（`https://api.poixe.com/v1`），隔几天可以查一下：

```bash
curl https://api.poixe.com/v1/models | grep -i minimax
```

## 参考来源

- MiniMax M4 发布博客（2026-12-04）：https://www.minimax.io/blog/m4
- MiniMax API 价格总览：https://platform.minimax.io/docs/pricing/overview
- Fireworks 博客，MiniMax M4（2026-12-16）：https://fireworks.ai/blog/minimax-m4-fireworks
- Fireworks 模型页：https://fireworks.ai/models/fireworks/minimax-m4
- MiniMax MFlashKV 博客（2026-12-07）：https://www.minimax.io/blog/mflashkv-open
- Poixe AI 模型列表：https://api.poixe.com/v1/models · 价格：https://poixe.com/pricing
