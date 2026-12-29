---
title: "Gemini Transcribe Live 1 价格：每百万 Token $2.50/$15，每小时音频约 $0.38，正好是批量版两倍（2026 年 12 月）"
pubDatetime: 2026-12-29T05:24:00Z
modDatetime: 2026-12-29T05:24:00Z
description: "Gemini Transcribe Live 1 是 Google 跑在 Live API 上的流式语音转写模型。官方价：音频输入 $2.50/百万 Token、文本输出 $15/百万 Token，折合每分钟 $0.0064、每小时 $0.38、每千分钟 $6.38，正好是批量版 Gemini Transcribe 1 的两倍。本文算清每分钟、每小时、每千分钟的钱，10 分钟会话上限等硬限制，并对比 Cohere Transcribe 2 和 Deepgram Nova-3。"
tags: [gemini, speech-to-text, api-pricing, google, transcription]
draft: false
ogImage: "../../../assets/images/blog/gemini-transcribe-live-1-pricing-cover.jpg"
---

![Google 官方发布的 Gemini Transcribe Live 1 与 Gemini Transcribe 1 头图](../../../assets/images/blog/gemini-transcribe-live-1-pricing-cover.jpg)

*Google 12 月 10 日发布 Gemini Transcribe Live 1 和 Gemini Transcribe 1 时的官方头图。*

Google 在 2026 年 12 月 10 日一次上了两个语音转写模型：跑在 Live API 上做流式识别的 **Gemini Transcribe Live 1**，以及一次能吃 8 小时文件的批量版 **Gemini Transcribe 1**。两个都按 Token 计费，流式版的价格恰好是批量版的 **两倍**。下面把它换算成每分钟、每小时、每千分钟的钱，再说几个比价格更容易踩的坑。

## Gemini Transcribe Live 1 的官方价格

数字取自 Gemini API 定价页，核对时间 2026-12-29：

| | 免费档 | 付费档（每百万 Token） |
|---|---|---|
| 音频输入 | 免费 | **$2.50**（约 $0.0038/分钟） |
| 文本输出 | 免费 | **$15.00**（约 $0.0026/分钟） |
| 上下文缓存 | — | 不支持 |
| 用于改进 Google 产品 | 是 | 否 |

Google 自己的估算口径是：输入按每秒 25 个音频 Token，输出按每分钟 175 个文本 Token。自己乘一遍：

- 输入：25 Token/秒 × 60 = 1,500 Token/分钟 → $2.50 × 1,500 / 100 万 = **$0.00375/分钟**
- 输出：175 Token/分钟 → $15 × 175 / 100 万 = **$0.002625/分钟**
- 合计：**$0.00638/分钟**，四舍五入就是官方的 **$0.0064/分钟 ≈ $0.38/小时**

跑量的话，等于 **每千分钟 $6.38**、**每千小时 $382.50**。

## 和批量版、和别家比一比

同样按每秒 25 音频 Token、每分钟 175 文本 Token 估算，价格均为 2026-12-29 的官方标价：

| 模型 | 模式 | 每分钟 | 每小时音频 | 每千分钟 |
|---|---|---|---|---|
| Gemini Transcribe Live 1 | 流式 | $0.0064 | **$0.38** | $6.38 |
| Gemini Transcribe 1 | 批量，单次 8 小时 | $0.0032 | **$0.19** | $3.19 |
| Gemini 3.5 Transcribe Live（上一代） | 流式 | $0.0089 | $0.54 | $8.93 |
| Gemini 3.5 Transcribe（上一代） | 批量 | $0.0051 | $0.31 | $5.10 |
| Cohere Transcribe 2（经 OpenRouter） | 批量 | $0.0015 | $0.09 | $1.50 |
| Deepgram Nova-3 流式（促销价） | 流式 | $0.0048 | $0.29 | $4.80 |
| Deepgram Flux STT 英文（促销价） | 流式 | $0.0065 | $0.39 | $6.50 |

三句话结论：

1. **在 Google 家里，流式就是批量的 2 倍**（$0.00638 vs $0.00319 每分钟）；Live 1 比被它替换的 3.5 流式版便宜 40%。
2. **Cohere Transcribe 2 每小时便宜 4.25 倍**，但它只有批量，14 种语言，不能流式。
3. **Deepgram 的促销流式价（$0.29/小时）比 Live 1 低约四分之一**，Flux STT 英文 $0.39/小时 基本与 Google 持平。注意 Nova-3 的 $0.0048 是促销价（标注原价 $0.0077，折合 $0.46/小时）；附加项另算：关键术语提示 $0.0013/分钟、流式说话人分离 $0.0020/分钟，两项都加是 $0.0081/分钟，约 $0.49/小时。

![Google AI Studio 定价页上的 Gemini Transcribe Live 1 小节，2026-12-29 截图](../../../assets/images/blog/gemini-transcribe-live-1-pricing-2.png)

*2026-12-29 截的 aistudio.google.com/docs/pricing 定价小节。*

## 比价格更影响架构的几个硬限制

模型页把上限写得很清楚，其中两条直接决定你的系统怎么设计：

- **单次连续流式会话 10 分钟。** 做实时字幕必须每 10 分钟重连一次——一小时 6 次，24 小时常驻流一天 144 次。一个 10 分钟会话的账大约是 $0.064。
- **输入上限 32,768 Token**，按 25 Token/秒 算等于 1,310 秒（21.8 分钟）音频，所以先撞上的是 10 分钟会话上限。
- **输出上限 8,192 Token/次**，按每分钟 175 个文本 Token 算够用，不是瓶颈。
- **不支持说话人分离、不支持词级时间戳。** 这两项在批量版 `gemini-transcribe-1` 上：单请求最长 8 小时、输入 100 万 Token、有词级时间戳，说话人分离最多 8 人——但分离只在 15 分钟以内的录音上支持。
- **没有上下文缓存，没有 function calling，没有 Batch API、Flex、Priority 推理。** 限流只看每分钟 Token：免费档 50,000 TPM，Tier 1 是 200,000，Tier 2 是 1,000,000；RPM 和 RPD 写的是「未设置」。
- **`gemini-3.5-transcribe-live` 还没公布关停日期**，但弃用页把它的退役窗口标在 2026 年 8 月，替代品写的是 `gemini-transcribe-live-1`。

## 流式版到底给了什么

- 88 种语言，自动语言检测（`language_codes: []`，支持混说），也可以给 BCP-47 提示（如 `["es-ES"]`）。
- 8 kHz 和 16 kHz 原始 16-bit PCM——所以 Google 主打 8 kHz 电话音质和呼叫中心录音。
- 最多 **1,000 个自定义词表**（`custom_vocabulary`），用来纠正品牌名、药名、账号代码。
- **Smart transcription**：`input_audio_transcription.mode` 选 `VERBATIM`（默认，保留「嗯」「那个」和口误重复）或 `SMART`（去掉口头语、整理列表和数字、修大小写和标点）。
- **语音编辑**：`SMART` 模式下默认开启，你说的话可以直接改前面的文字；也能在开会话时用 `source_text`（最多 64 KiB）预置一份现成文本。

一个专门坑开发的细节：`SMART` 模式下每次返回的 `server_content.input_transcription.text` 是**整个会话累积至今的全文**，不是增量。客户端必须用「替换缓冲区」而不是「追加」，否则前面每一轮都会重复一遍。这写在 Live transcription 指南里，基本是第一个会遇到的 bug。

## 怎么把账单压下来

- **混合用**：Live 1 做实时字幕（$0.38/小时），把音频存下来再用批量 Transcribe 1 出带词级时间戳的归档（$0.19/小时），合计 **$0.57/小时**，每千小时 $573.75。
- **能等就用批量**：Token 结构完全一样，价格一半，还多出说话人分离和时间戳。
- **免费档只拿来测**：免费档内容会被用于改进 Google 产品，付费档不会。
- **转写之后的事交给文本侧**：Poixe 的 `/v1/models` 在 2026-12-29 是 188 个 ID，一个音频模型都没有，所以转写还是得用 Google、Cohere 或 Deepgram。但把文稿交给便宜文本模型做总结几乎不花钱：1 小时英文语音约 9,000 词、约 12,000 Token，用 Poixe 上的 `gpt-6-luna`（官方价 8 折后 $0.08 / $0.40 每百万）总结一遍约 **$0.0014**，只占那 $0.38 转写费的 0.35%。

## 结论

Gemini Transcribe Live 1 是个非常干净的按 Token 计价产品：**输入 $2.50/百万、输出 $15/百万，每小时音频 $0.38**，正好是批量版的两倍。需要流式、语言多、自定义词表、语音编辑的，它的价位和 Deepgram 促销价同一档；需要说话人分离、词级时间戳或者更低单价，就用批量版或 Cohere——并且在动手设计前，先记住那条 10 分钟会话上限。

## 参考来源

- [Gemini Transcribe Live 1 — 模型页：限制、能力、定价](https://aistudio.google.com/docs/models/gemini-transcribe-live-1)
- [Gemini API 定价 — Gemini Transcribe Live 1 / Transcribe 1 表格](https://aistudio.google.com/docs/pricing)
- [Live transcription with Gemini Live API — WebSocket 接入、VAD、SMART 模式、语音编辑](https://aistudio.google.com/docs/live-api/live-transcribe)
- [Gemini API 限流 — gemini-transcribe-live-1 各档 TPM](https://aistudio.google.com/docs/rate-limits)
- [Gemini API 弃用页 — gemini-3.5-transcribe-live 的替代关系](https://aistudio.google.com/docs/deprecations)
- [Introducing Gemini Transcribe Live 1 and Gemini Transcribe 1 — Google 官方博客，2026-12-10](https://blog.google/innovation-and-ai/models-and-research/gemini-models/gemini-transcribe-1/)
- [Deepgram 定价页 — 流式语音转写、促销价与附加项](https://deepgram.com/pricing)
- [Cohere Transcribe 2 API 价格 — Poixe AI Blog，2026-12-29](https://poixeai.github.io/blog/posts/zh/cohere-transcribe-2-api-price/)
- [Poixe AI 定价](https://poixe.com/pricing) · `/v1/models`（188 个 ID，无音频模型）与 `price_v2` 核对于 2026-12-29
