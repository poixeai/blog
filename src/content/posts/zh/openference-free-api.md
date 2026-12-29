---
title: "Openference 免费 API 实测核对：2 个免费模型、要先留 1 美元余额、必须开流式（2026 年 12 月）"
pubDatetime: 2026-12-29T13:20:00Z
modDatetime: 2026-12-29T13:20:00Z
description: "Openference 现在有 2 个免费模型：DeepSeek-V4.1-Flash-1214-Free 免费到 2027 年 1 月 31 日，Qwen4-35B-A3B-Uncensored-Free 到 2026 年 12 月 31 日。免费调用要账户里有至少 1 美元余额、必须 stream=true，30 RPM 与付费请求共用计数器。附错误码与 Poixe 106 个免费模型的对比。"
tags: [免费api, api中转, deepseek, 模型价格, openrouter平替]
draft: false
ogImage: "../../../assets/images/blog/openference-free-api-cover.png"
---

![Openference 免费 AI API 页面：两个免费模型和它们的最后免费日期](../../../assets/images/blog/openference-free-api-cover.png)

*2026 年 12 月 29 日截的 Openference 免费 API 页：两个免费模型 ID，每个都写了 UTC 的最后免费日。作者截图。*

Openference 是 12 月比较新的 LLM 网关：一个 Key，同时给 OpenAI 兼容和 Anthropic 兼容的接口，模型目录页写着 76 个模型、16 家厂商。跟所有中转一样它也有免费层，但免费层有三道门槛，落地页上看不出来。

下面这些是 2026 年 12 月 29 日按它自己的页面核对的，最后附一句跟 Poixe 免费模型的对比。

## 免费层到底是哪些模型

今天能白嫖的只有两个 ID：

| 模型 ID | 上下文 | 图片 | 工具调用 | 最后免费日（UTC） | 北京时间 |
| :--- | ---: | :--- | :--- | :--- | :--- |
| `DeepSeek-V4.1-Flash-1214-Free` | 1.0M | 支持 | 支持 | 2027-01-31 | 2 月 1 日 07:59 |
| `Qwen4-35B-A3B-Uncensored-Free` | 512K | 支持 | 支持 | 2026-12-31 | 1 月 1 日 07:59 |

已经过期的两个：`GLM-5.3-Flash-Free`（12 月 4 日止）、`DeepSeek-V4.1-Flash-1017-Free`（12 月 22 日止）。规律是「按模型给窗口，不按账号」：最后一天过完，模型从 `GET /v1/models` 里消失，请求还没计费就先返回 `404 free_model_ended`；更早退役的 ID 返回 `404 model_retired`，不会自动转发到别的模型。

Base URL 是 `https://api.openference.com/v1`，OpenAI 格式在 `/v1/chat/completions`，Anthropic 格式在 `/v1/messages`，另有 `/v1/responses`、`/v1/embeddings`、`/v1/models`。

## 免费调用前要过三道门

**一、账户里要留至少 1 美元。** 没订阅套餐的账号，调用免费模型时余额必须 ≥ $1，否则返回 `402`、错误码 `free_model_requires_credits`。这 1 美元不会被免费调用花掉，相当于押金；Minion、Boss、Teams 订阅用户免这道要求。

**二、只能流式。** 免费模型只接受 `stream: true`，发非流式请求会直接 `400 streaming_required`。这是最容易踩的一个坑，因为大多数 SDK 默认不开流式。

**三、30 RPM 共用计数器。** 免费模型跟付费请求共用同一个计数器，上限 30 请求/分钟。并发超了返回 `429`，等请求跑完就恢复；每日额度用完成 `429 daily_usage_exceeded`，响应里带 `resets_at`。

三道门都过的最小调用：

```bash
curl -N https://api.openference.com/v1/chat/completions \
  -H "Authorization: Bearer $OPENFERENCE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"DeepSeek-V4.1-Flash-1214-Free","stream":true,
       "messages":[{"role":"user","content":"Say hello"}]}'
```

## 套餐和付费价，顺便看一眼

| 套餐 | 价格 | 包含用量 |
| :--- | ---: | :--- |
| Free | $0/月 | 无，按 token 从余额扣 |
| Minion | $20/月 | 每月 $60 用量 |
| Boss | $80/月 | 每月 $180 用量，无 5 小时限制 |

充值页写着「刷卡买 credits 加收 5% 手续费」。它自己两页数字还对不上：文档的套餐页写 DeepSeek V4.1 Flash 缓存读 **$0.006**，价格页写 **$0.01**；另外 DeepSeek 模型页说 `DeepSeek-V4.1-Flash-1214` 在 UTC 14:00–24:00 打五折，`/v1/models` 里也有 `off_peak` 字段带 `windows_utc`——同一个请求不同小时价钱不一样。

## 免费层对比：Openference vs Poixe

![Openference 套餐文档：Free、Minion、Boss 三档和免费模型要 1 美元余额的说明](../../../assets/images/blog/openference-free-api-2.png)

*免费模型的规则写在文档里而不是落地页：1 美元余额、30 RPM、必须流式。作者截图。*

| | Openference | Poixe AI |
| :--- | :--- | :--- |
| 模型总量 | 76 个模型、16 家厂商 | 188 个模型 ID |
| 免费模型 | 2 个，每个带截止日 | 约 106 个名字（57%+），12 月 27 日实测 80 个 `:free` 可用 |
| 免费 ID 写法 | 原样 ID，如 `DeepSeek-V4.1-Flash-1214-Free` | `<模型名>:free`，如 `gpt-4o-mini:free` |
| 免费门槛 | ≥$1 余额（或订阅）+ `stream: true` | 账户余额，四档配额 |
| 限速 | 30 RPM，与付费共用 | 2 / 20 / 10 / 20 RPM 四档，单次输入上限 4,000 token |
| 到期 | 每个模型写明日期 | 不公布，跑时才判定 |
| 折扣 | 原价 | 官方价 8 折（0.8 倍率） |
| 最低门槛 | 留 $1，刷卡另加 5% 手续费 | $5 起充 |

付费侧价格对比（每百万 token，原价 vs Poixe 8 折后）：

| 模型 | Openference 输入/输出 | Poixe 输入/输出 |
| :--- | ---: | ---: |
| DeepSeek V4.1 Flash | $0.30 / $1.20 | $0.2388 / $0.9552 |
| Kimi K3 | $3.00 / $15.00 | $2.352 / $11.768 |
| GPT-6.1 Terra | $1.00 / $5.00 | $0.80 / $4.00 |
| Claude Fable 5.2 | $8.00 / $40.00 | $6.40 / $32.00 |

## 怎么选

只想白嫖一个能跑工具的模型、并且接受「到期就没了」：Openference 的 `DeepSeek-V4.1-Flash-1214-Free` 更清爽，1M 上下文、押 1 美元、开流式、30 RPM，能用到 1 月 31 日。另一个 Qwen4 无审查模型北京时间 1 月 1 日 07:59 就下线，这周别在上面搭东西。

要的是覆盖面（Claude、Gemini、Grok、Qwen3），或者不想在第二个网关里再留余额：Poixe 的免费清单宽 4 倍，但 ID 比较乱——必须带 `:free` 后缀、`/v1/models` 里一个都看不到、单次请求输入封顶 4,000 token。

两边通用的两个坑：免费模型下线不会帮你迁移，配置里要留付费兜底；免费流量和付费流量共用限速计数器，付费跑一波就可能把免费请求挤掉。

## 参考来源

- Openference 免费 AI API — https://openference.com/free-ai-api
- Openference 模型页 DeepSeek-V4.1-Flash-1214-Free — https://openference.com/models/DeepSeek-V4.1-Flash-1214-Free
- Openference 文档：Base URL 与鉴权 — https://docs.openference.com/getting-started/base-url-auth
- Openference 文档：套餐与用量 — https://docs.openference.com/billing/plans
- Openference 模型目录（76 个模型、16 家厂商）— https://openference.com/models
- Openference 价格页 — https://openference.com/pricing
- Poixe AI 价格页 — https://poixe.com/pricing
- Poixe 文档：模型价格 — https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe 免费模型清单（:free ID、配额、4,000 token 上限）— https://poixeai.github.io/blog/posts/zh/poixe-free-models-list-2026/
- `GET https://api.poixe.com/v1/models` 与 `GET https://backend.poixe.com/api/tool/price_v2`，2026-12-29 查询
