---
title: "gpt-oss-120b API 价格：1M 输入 $0.12、输出 $0.48，附模型 ID 与调用方式（2026）"
pubDatetime: 2026-12-21T15:10:00Z
modDatetime: 2026-12-21T15:10:00Z
description: "gpt-oss-120b / gpt-oss-20b 的 API 报价：上游 list 价 $0.15/$0.60 和 $0.10/$0.50 每百万 Token，Poixe AI 8 折后 $0.12/$0.48 和 $0.08/$0.40。附模型 ID、可直接跑的 curl、推理档位写法，以及为什么 2026 年 12 月它已经不是最便宜的选项。"
tags: [gpt-oss, openai, api-pricing, llm-api, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/gpt-oss-120b-api-pricing-cover.png"
---

![Hugging Face 上 openai/gpt-oss-120b 模型页：117B 参数，月下载约 160 万次](../../../assets/images/blog/gpt-oss-120b-api-pricing-cover.png)

*Hugging Face 的 `openai/gpt-oss-120b` 模型页，2026-12-21 截图：117B 参数、激活 5.1B、Apache-2.0，月下载约 160 万。*

「gpt oss api pricing」「gpt oss api free」这类问题，短答案一句话：**权重免费下载，API 调用不免费。** 在 Poixe AI 上，**`gpt-oss-120b` 标价每百万 Token 输入 $0.15、输出 $0.60，打完 8 折是 $0.12 / $0.48**；20b 版本 $0.10 / $0.50，折后 **$0.08 / $0.40**。下面把参数、价格算术、调用方式和几个坑一次说清。

![gpt-oss 模型卡 Figure 1：gpt-oss-120b / 20b 对比 o3、o3-mini、o4-mini，覆盖 AIME 2024、AIME 2025、GPQA Diamond、HLE、MMLU](../../../assets/images/blog/gpt-oss-120b-api-pricing-2.png)

*官方模型卡（arXiv:2508.10925，2025-08-05）的 Figure 1：gpt-oss-120b 落在 o3-mini 和 o4-mini 之间，小 6 倍的 20b 也很有竞争力。*

## gpt-oss 这两个模型是什么

| | gpt-oss-120b | gpt-oss-20b |
|---|---|---|
| 总参数 / 激活参数 | 117B / 5.1B（MoE） | 21B / 3.6B（MoE） |
| 层数 | 36 | 24 |
| 上下文 | 128K | 128K |
| 许可 | Apache 2.0 | Apache 2.0 |
| 跑起来需要 | 单张 80GB 显卡（H100 / MI300X） | 16GB 显存 |
| 推理档位 | low / medium / high | low / medium / high |
| 发布日 | 2025-08-05 | 2025-08-05 |
| 知识截止 | 2024 年 6 月 | 2024 年 6 月 |

两个都是**纯文本**模型，训练语料以英文 STEM 和代码为主，使用 OpenAI 的 `harmony` 响应格式。官方自报成绩：gpt-oss-120b 在 AIME 2024（带工具）96.6、GPQA Diamond 80.1、MMLU 90.0——大致是 o4-mini 的水平，放到 2026 年已经不算前沿。

## API 价格（每百万 Token）

以下数字取自 **2026-12-21** 的 Poixe AI 价格接口（等级 2000 = 0.8）。list 是上游官方价，Poixe 列是充值后实际扣的钱：

| 模型 ID | 上游 list 输入 / 输出 | Poixe AI 输入 / 输出（8 折） | 缓存价 |
|---|---|---|---|
| `gpt-oss-120b` | $0.15 / $0.60 | **$0.12 / $0.48** | 未列出 |
| `gpt-oss-20b` | $0.10 / $0.50 | **$0.08 / $0.40** | 未列出 |

折算成实际用量：

| 用量 | gpt-oss-120b | gpt-oss-20b |
|---|---|---|
| 100 万输入 + 100 万输出 | $0.60 | $0.48 |
| 1000 万输入 + 100 万输出 | $1.68 | $1.20 |
| 1 亿输入 + 1000 万输出 | $16.80 | $12.00 |

两点值得注意。第一，价格接口里同一个模型列了多条上游通道（`cerebras`、`groq`、`fireworks`、`together`、`nebius`、`novita`，以及 `azure`、`openai`、`openrouter`、`cli2api`），上表是 `default` 路由；主流 GPU 厂商通道的 list 价基本一致。第二，**gpt-oss 的缓存列是空的**——没有单独的缓存命中价，长 system prompt 每轮都按输入价重新计费。

## 怎么调用

`gpt-oss-120b`、`gpt-oss-20b` 都在 `GET https://api.poixe.com/v1/models` 的实时列表里（2026-12-21 共 186 个 ID，约 106 个免费）。OpenAI 兼容协议的请求如下：

```bash
curl -s https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "gpt-oss-120b",
    "messages": [
      {"role": "system", "content": "Reasoning: high"},
      {"role": "user", "content": "Which is faster, a H100 or an MI300X, for a 117B MoE at batch 1?"}
    ]
  }'
```

推理档位按官方模型卡的写法，在 system 消息里写 `"Reasoning: low"` / `"medium"` / `"high"`，不是单独的 API 参数。同一个 key 也能走 `https://api.poixe.com/v1/responses` 和 Anthropic Messages 协议（后者 base 是 `https://api.poixe.com`，不带 `/v1`）。最低 $5 起充。

## gpt-oss 的 API 有免费的吗

权重免费（Apache 2.0），自己部署的门槛也不高：120b 塞进 80GB 显存，20b 用 MXFP4 量化后 16GB 就能跑。但**托管的 API 不免费**——Poixe 和价格表里所有上游都一样。Poixe 的免费额度是另一批约 106 个模型（每日有请求上限），`gpt-oss-120b`、`gpt-oss-20b` 在实时模型列表里没有 `:free` 后缀，别指望免费桶。

## 坑：2026 年 12 月它已经不是最便宜的那张牌

同一份价格快照、同一 `default` 路由：

| 模型 | 上游 list 输入 / 输出 | Poixe 折后 | 缓存命中 |
|---|---|---|---|
| `gpt-oss-120b` | $0.15 / $0.60 | $0.12 / $0.48 | — |
| `gpt-oss-20b` | $0.10 / $0.50 | $0.08 / $0.40 | — |
| `gpt-6-luna` | $0.10 / $0.50 | $0.08 / $0.40 | $0.008 |
| `gpt-5-nano` | $0.05 / $0.40 | $0.04 / $0.32 | $0.004 |
| `qwen3-32b` | $0.27 / $1.10 | $0.216 / $0.88 | — |
| `deepseek-flash` | $0.2985 / $1.194 | $0.239 / $0.955 | $0.005 |
| `gpt-4.1-mini` | $0.40 / $1.60 | $0.32 / $1.28 | $0.08 |

2026 年 12 月选 gpt-oss，理由已经不是账单：**GPT-6 Luna 和 gpt-oss-20b 同价，GPT-5 nano 比 gpt-oss-120b 更便宜，而且还有缓存折扣**。该选 gpt-oss 的场景是：需要看完整思维链、要自己微调、要本地或离线部署，或者想要一个 128K 上下文、自己也能跑起来的主力模型。

## 两个小坑

- **别把思维链直接给终端用户看。** 模型卡写明完整 CoT 是按设计返回的，不能直接展示；渲染前把 `<|channel|>analysis` 段去掉。
- **自建 vLLM 别忘了 harmony。** 自己起服务要用 Transformers 的 chat template 或 `openai-harmony` 包；走中转站这类 API 则由平台处理好了。

## 参考来源

- OpenAI — Introducing gpt-oss（2025-08-05）：https://openai.com/index/introducing-gpt-oss/
- OpenAI — gpt-oss-120b & gpt-oss-20b Model Card，arXiv:2508.10925：https://arxiv.org/abs/2508.10925
- Hugging Face — openai/gpt-oss-120b 模型卡（推理档位、harmony 格式、硬件要求）：https://huggingface.co/openai/gpt-oss-120b
- Poixe AI — 2026-12-21 查询的模型列表与 `price_v2` 快照：https://api.poixe.com/v1/models 、https://backend.poixe.com/api/tool/price_v2
- Poixe AI — 价格、充值与 base URL 文档：https://poixe.com/pricing 、https://docs.poixe.com/cn/api-reference/introduction/model-naming
