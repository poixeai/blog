---
title: "Groq 调价后实价：llama 变 Contact Sales，gpt-oss-120b 涨到 $0.33/$0.71，只剩 4 个模型有挂牌价（2026-12-30）"
pubDatetime: 2026-12-30T10:25:00Z
modDatetime: 2026-12-30T10:25:00Z
description: "2026-12-30 打开 Groq 的 Supported Models 页：llama-3.1-8b-instant 和 llama-3.3-70b-versatile 的定价与限流都写着 Contact Sales，能按 token 付费的只剩 gpt-oss-120b（$0.33/$0.71）和 gpt-oss-20b（$0.17/$0.36），再加两个 Whisper 小时价。同一套权重在 OpenRouter、Poixe 上的价格和一个月账单。"
tags: [groq, gpt-oss, api-pricing, llm-api]
draft: false
ogImage: "../../../assets/images/blog/groq-self-serve-models-cover.png"
---

![Groq 文档 Supported Models 表格：GPT OSS 120B $0.33 输入 / $0.71 输出](../../../assets/images/blog/groq-self-serve-models-cover.png)

*Groq 的 Supported Models 页，2026-12-30 截取。两个 Llama 行的定价和限流都是 Contact Sales，GPT-OSS 120B / 20B 成了仅剩的两个有 token 单价的大模型。*

Groq 的价目表这季度一直在缩：10 月把 Llama 3.3 70B 收进企业价，12 月 1 日又把两个 GPT-OSS 的单价提了一轮。到 2026 年 12 月 30 日，Supported Models 页的 Production Models 只剩六行，其中 `llama-3.1-8b-instant` 和 `llama-3.3-70b-versatile` 的「价格」和「限流」两列都写着 Contact Sales，各带一个 Enterprise 徽章。

## 还有挂牌价的四个模型

| 模型 | 速度 | 每 1M token 价格 | 开发者档限流 | 上下文 / 最大输出 |
|---|---|---|---|---|
| `openai/gpt-oss-120b` | 500 t/s | 输入 $0.33 / 输出 $0.71 | 250K TPM、1K RPM | 131,072 / 65,536 |
| `openai/gpt-oss-20b` | 1,000 t/s | 输入 $0.17 / 输出 $0.36 | 250K TPM、1K RPM | 131,072 / 65,536 |
| `whisper-large-v3` | — | $0.111 / 小时 | 200K ASH、300 RPM | 单文件 100 MB |
| `whisper-large-v3-turbo` | — | $0.04 / 小时 | 400K ASH、400 RPM | 单文件 100 MB |

Llama 3.1 8B（560 t/s）和 Llama 3.3 70B（280 t/s）仍在表里，速度和上下文照写，但价格一栏已经没有数字。

Preview 区倒是还标着价：`qwen/qwen3.8-27b` 是 $0.80 / $4.00（450 t/s，131,072 上下文，最大输出 16,384），`openai/gpt-oss-safeguard-20b` $0.17/$0.36，两个 Prompt Guard 模型 $0.03 / $0.04，Orpheus TTS 按每百万字符计价（阿拉伯语 $40、英语 $22）。Groq 自己写着 Preview 模型「不应在生产环境使用」。

## 12 月 1 日涨了多少

Groq 不公布历史价，所以「涨前」一列来自 apicostcalc 12 月 30 日那篇对比（它拿自己记录过的旧价和现在的页面对）：

| 模型 | 12 月 1 日前 | 现在 | 变化 |
|---|---|---|---|
| gpt-oss-120b | $0.15 / $0.60 | $0.33 / $0.71 | 输入 +120%，输出 +18% |
| gpt-oss-20b | $0.075 / $0.30 | $0.17 / $0.36 | 输入 +127%，输出 +20% |

贵的是输入这一侧。Agent 每轮把长长的 system prompt 重发一遍，涨的正好是账单里占大头的那个数。

## 同一套权重，别家什么价

GPT-OSS 是开放权重，同一个模型很多家都在服务。当天把另外两家目录也拉了一遍：

| 平台 | gpt-oss-120b 输入 / 输出 | gpt-oss-20b 输入 / 输出 |
|---|---|---|
| Groq | $0.33 / $0.71 | $0.17 / $0.36 |
| OpenRouter（`openai/gpt-oss-120b`） | $0.09 / $0.36 | $0.03 / $0.13 |
| OpenRouter `:batch` | $0.0296 / $0.136 | $0.024 / $0.112 |
| Poixe AI（官方价 → 8 折） | $0.15 / $0.60 → **$0.12 / $0.48** | $0.10 / $0.50 → **$0.08 / $0.40** |

OpenRouter 的数字取自 12 月 30 日的 `/api/v1/models` JSON；Poixe 的取自公开价格接口 `backend.poixe.com/api/tool/price_v2`，两个模型在各标签下都是同一个官方价、同一个 0.8 倍率 —— 包括那个名字叫 `groq` 的标签，里面还写着涨价前的 $0.15/$0.60。

顺带说明：apicostcalc 的文章里写 Together AI 和 Fireworks 还是 Groq 涨价前的 $0.15/$0.60、DeepInfra 是 $0.05/$0.45，但它给的 OpenRouter 价格（$0.04/$0.17）跟我们当天从 OpenRouter API 读到的对不上，所以上表用的是 API 数字。它说的 Llama 3.3 70B 只走企业价，和 Groq 现在页面上的状态一致。

## 一个月大概多少钱

三种用量、gpt-oss-120b、不计算缓存命中：

| 用量 | Groq | OpenRouter | OpenRouter batch | Poixe（8 折） |
|---|---|---|---|---|
| 3000 万输入 + 300 万输出 | $12.03 | $3.78 | $1.30 | $5.04 |
| 3 亿输入 + 1000 万输出 | $106.10 | $30.60 | $10.24 | $40.80 |
| 1000 万输入 + 2000 万输出 | $17.50 | $8.10 | $3.02 | $10.80 |

输出占比高时差价缩到 2 倍左右，输入占比高时是 3.5 倍。

## 贵出来的钱买的是什么

速度和明码的限流。120B 级别 500 tokens/秒 不是别家会写在价目表上的东西，开发者档 250K TPM / 1K RPM 也是公开的。要接语音 agent 或者实时补全，这是产品能力；如果只是跑批处理、没人盯着 token 一个个蹦出来，那多花的 2–3.5 倍就是没用到。

Groq 接口是 OpenAI 兼容的，换过去就是换个 base URL 和模型名：

```python
from openai import OpenAI
client = OpenAI(api_key="GROQ_API_KEY", base_url="https://api.groq.com/openai/v1")
r = client.chat.completions.create(model="openai/gpt-oss-120b", messages=[{"role": "user", "content": "hi"}])
```

`GET https://api.groq.com/openai/v1/models` 会列出你这把 Key 能用的模型，信任何一张价表（包括上面这张）之前，先调一次它。

## 参考来源

- Groq 文档：[Supported Models](https://console.groq.com/docs/models)（2026-12-30 读取）—— 价格、速度、限流、上下文与最大输出
- [apicostcalc：Groq's Own Dec 1 Price Hike Made It the Priciest Self-Serve GPT-OSS-120B Host](https://apicostcalc.com/blog/groq-gpt-oss-price-hike-no-longer-cheapest.html)（2026-12-30）—— 涨价前价格、Together / Fireworks / DeepInfra 数字
- OpenRouter `GET https://openrouter.ai/api/v1/models`（2026-12-30）
- Poixe AI `GET https://backend.poixe.com/api/tool/price_v2`、`GET https://api.poixe.com/v1/models`（2026-12-30）；[价格文档](https://docs.poixe.com/cn/docs/models-pricing/pricing)
