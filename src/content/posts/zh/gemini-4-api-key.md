---
title: "Gemini 4 API Key 怎么获取：AI Studio 免费密钥、四个模型 ID 与 5 个常见报错（2026 年 12 月）"
pubDatetime: 2026-12-29T16:10:00Z
modDatetime: 2026-12-29T16:10:00Z
description: "2026 年 12 月实测整理：Gemini 4 API Key 两条获取路径（Google AI Studio 新的授权密钥 + 免费档只有 Helium/Hydrogen；Poixe 一把 Key 188 个模型 8.0 折、$5 起充）、真实存在的四个模型 ID、三种协议写法，以及 401、404、seed 报错、空响应、缓存不命中 5 个坑。"
tags: [gemini, google, api-key, llm-api]
draft: false
ogImage: "../../../assets/images/blog/gemini-4-api-key-cover.png"
---

![Google AI Studio「Using Gemini API keys」文档页](../../../assets/images/blog/gemini-4-api-key-cover.png)

*Google AI Studio 的 API keys 文档页，2026-12-30 截图：标准密钥与授权密钥的区别，以及「Get API key」按钮。作者截图。*

「Gemini 4 API Key 怎么拿」听起来是一个问题，其实是三个：Key 从哪来、请求里填哪个模型 ID、第一次调用报错怎么办。这篇把 2026 年 12 月这一代（Carbon、Neon、Hydrogen、Helium）整理成一张设置清单，事实都对着谷歌文档和 Poixe 线上目录核过，快照时间 **2026 年 12 月 30 日**。

## 两条路：AI Studio 或中转站

| | Google AI Studio | Poixe AI |
| :--- | :--- | :--- |
| 在哪拿 | `aistudio.google.com/apikey` → Get API key | poixe.com 后台建令牌 |
| Gemini 4 模型 ID | `gemini-4-carbon`、`gemini-4-neon`、`gemini-4-hydrogen`、`gemini-helium` | 同样这四个（目录共 188 个 ID，12-30 核） |
| 官方价 每百万 输入/输出 | $4/$20、$3/$15、$1.50/$7.50、$1.50/$7.50 | 8.0 折：$3.20/$16、$2.40/$12、$1.20/$6、$1.20/$6 |
| 免费档 | Helium 和 Hydrogen 免费；Carbon、Neon 没有 | 免费模型页约 106 个；这四个 Gemini 4 ID 按折后价计费 |
| 付款设置 | 要 Google Cloud 项目；付费档要绑结算 | $5 起充，不用 Google Cloud 账号 |
| 协议 | 谷歌原生 + OpenAI 兼容层 | OpenAI 兼容 `/v1`、Gemini 原生 `/v1beta`、Anthropic 走 `https://api.poixe.com` |

## AI Studio 拿 Key 的步骤（以及 2026 年的密钥类型变化）

1. 打开 `aistudio.google.com/apikey`，点 **Get API key**。
2. 新账号接受服务条款后会自动建一个默认 Cloud 项目并生成 Key；已有 Cloud 项目的话得先**导入**（Dashboard → Projects → Import projects），导入的项目可能要过项目验证才能用免费档。
3. Key 只显示一次。AI Studio 只列出「无限制」或限定 Generative Language API 的 Key，最多显示 100 把 / 50 个项目，项目页最多建 10 个。

比步骤更要紧的是两条 2026 年新规：

- **新 Key 全是授权密钥（auth key）。** 2026 年 5 月 28 日起，AI Studio 新建的 Key 一律绑定到服务账号，而且 Gemini API **会直接拒绝无限制的标准密钥**。老标准密钥只有加了限制才能继续用（API Keys → Add restrictions → Restrict to Gemini API only）。
- **授权密钥要等一分钟才生效。** 谷歌文档写明新 auth key 可能先返回 `401 UNAUTHENTICATED`，等一分钟重试即可，别急着换 Key。另外授权密钥的请求不再计入 Cloud 服务账号用量统计，盯账单面板的人会以为没扣费。无限制的标准密钥如果长期闲置，2026 年 5 月 7 日起会被封禁。

拿到后按官方客户端库的约定写进环境变量：

```bash
export GEMINI_API_KEY="你的key"
```

客户端库读 `GEMINI_API_KEY` 或 `GOOGLE_API_KEY`（两个都设时 `GOOGLE_API_KEY` 优先），而 `gemini-api` CLI 只认 `GEMINI_API_KEY`。

## 真实存在的四个模型 ID

| 模型 ID | 谷歌官方描述 | 免费档 |
| :--- | :--- | :--- |
| `gemini-4-carbon` | 最强推理：深度软件工程、数学与科学、多步 Agent，长解码最多 1M | 无 |
| `gemini-4-neon` | 前沿智能 + 快速端到端完成，统一 1M 上下文 | 无 |
| `gemini-4-hydrogen` | 日常编程与 Agent 流程，统一 1M 上下文 | 有 |
| `gemini-helium` | 高吞吐、并行子 Agent、五档思考强度 | 有 |

没有 `gemini-4-pro`——旗舰是 Carbon 和 Neon，小杯是 Hydrogen 和 Helium。注意 `gemini-helium` **没有 `4-` 前缀**，自己猜一个 `gemini-4-helium` 必然报模型不存在。Argon 已退役由 Carbon 取代（见[Gemini 4 Argon 为什么退役](/blog/posts/zh/gemini-4-argon-deprecated-carbon/)）。

## 第一次调用：三种协议里 Key 放哪

Poixe 上同一把 Key 走三种协议（12-30 查共 188 个 ID，完整对照见 [Poixe base URL 指南](/blog/posts/zh/poixe-base-url-guide/)）：

```bash
# Gemini 原生
curl "https://api.poixe.com/v1beta/models/gemini-4-neon:generateContent" \
  -H "x-goog-api-key: $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -X POST -d '{"contents":[{"parts":[{"text":"Reply with OK"}]}]}'
```

- **OpenAI 兼容：** `POST https://api.poixe.com/v1/chat/completions`，Key 放 `Authorization: Bearer …`，模型名放 body。
- **Gemini 原生：** `POST https://api.poixe.com/v1beta/models/<id>:generateContent`，Key 放 `x-goog-api-key`，模型名在 URL 里。谷歌自家接口同一个路径在 `https://generativelanguage.googleapis.com/v1beta`。
- **Anthropic：** base 是 `https://api.poixe.com`（不带 `/v1`），Key 放 `x-api-key`。

![Poixe 文档「Google Gemini Content Protocol」页，v1beta 端点与 x-goog-api-key 头](../../../assets/images/blog/gemini-4-api-key-2.png)

*Poixe 的 Google Gemini Content 协议页：模型名在 URL，Key 在 `x-goog-api-key`。2026-12-30 截图。*

## 5 个常见报错

**1. 刚建的 Key 就 `401 UNAUTHENTICATED`。** 授权密钥最多要一分钟激活，等一下重试。

**2. `404` 模型不存在。** 要么写了不存在的 `gemini-4-pro`，要么写了 `gemini-4-helium`（正确 ID 是 `gemini-helium`），要么还在用退役的 Argon 名字。先对一遍模型列表再怀疑 Key。

**3. OpenAI 兼容端点报 `400 Unknown name "seed"` / `"logprobs"`。** 我们 12 月 26 日的中转实测里，Gemini 走 `/v1/chat/completions` 传 `seed`、`logprobs`、`top_logprobs` 都被谷歌以 Unknown name 拒掉；原生 `/v1beta` 接受 `seed`，但 `logprobs` 仍返回 `400 Logprobs is not enabled for this model`。如果代码里所有厂商共用一套采样参数，记得给 Gemini 去掉这几项。

**4. 返回空白 + `finish_reason=length`。** Carbon/Neon 跑长审读提示词时 `max_tokens` 给 1024 或 4096，会返回 `completion_tokens` 正好卡在上限、message 里没有 content——思考 Token 把预算吃光了。至少给 8192，实测过程见[Gemini 4 空响应](/blog/posts/zh/gemini-4-empty-response-max-tokens/)。

**5. 缓存命中怎么都看不到。** 隐式缓存门槛是 4,096 个输入 Token，低于门槛 `usage` 里连 `cached_tokens` 字段都没有；过了门槛，实测命中只覆盖约 59% 的重复前缀（5,038 → 2,969）。另外 2027 年 1 月 12 日起 Gemini 4 模型缓存写入按输入价 1.25 倍计费、默认 TTL 5 分钟，详见 [Poixe 上的 Gemini 提示缓存](/blog/posts/zh/gemini-prompt-caching-poixe/)。

顺带提醒价格：`gemini-3.8-flash` 和 `gemini-3.6-flash` 明年 1 月 1 日翻倍，完整单价表在昨天的 [Gemini 4 API 价格一览](/blog/posts/zh/gemini-4-api-price-list/)。想免费就用谷歌免费档的 Hydrogen 或 Helium；想一把 Key 管多家、比官价便宜 20%，走中转。两者的便宜不是同一种便宜，免费的 Helium 不可能比零更便宜。

## 参考来源

- [Using Gemini API keys — Google AI Studio 文档](https://aistudio.google.com/docs/api-key)，2026-12-30 读（5 月 28 日起新键为 auth key、拒绝无限制标准密钥、闲置封禁、激活时间、项目与密钥上限、环境变量）
- [Gemini Developer API pricing](https://ai.google.dev/gemini-api/docs/pricing)，2026-12-29 读（Carbon/Neon 无免费档；Helium/Hydrogen 免费；单价）
- `https://api.poixe.com/v1/models`（188 个 ID，2026-12-30）、`https://backend.poixe.com/api/tool/price_v2`（8.0 折档位，同日）
- [Poixe 文档：Google Gemini Content 协议](https://docs.poixe.com/en/api-reference/text-api/google-gemini-content/overview)
- [Poixe 文档：计费方式](https://docs.poixe.com/en/docs/models-pricing/pricing)
