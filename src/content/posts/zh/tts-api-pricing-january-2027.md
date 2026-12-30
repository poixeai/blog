---
title: "TTS API 价格 2027：Gemini 3.8 Flash TTS 1 月 1 日翻倍、OpenAI TTS 1 月 6 日停用，每分钟语音合成到底多少钱（2026-12-30 实测报价）"
pubDatetime: 2026-12-30T12:25:00Z
modDatetime: 2026-12-30T12:25:00Z
description: "Google 的 Gemini 3.8 Flash TTS 将在 2027 年 1 月 1 日从 $0.50/$9 涨到 $1/$18 每百万 token，OpenAI 的 tts-1、tts-1-hd、gpt-4o-mini-tts 在 1 月 6 日停用。按每分钟音频折算 Gemini、OpenAI、Deepgram、ElevenLabs、Qwen-Audio-4 的真实成本，并说明为什么按字符计费的中文比英文便宜好几倍。"
tags: [tts, api-pricing, gemini, openai, speech]
draft: false
ogImage: "../../../assets/images/blog/tts-api-pricing-january-2027-cover.png"
---

![Google AI Studio 定价页 Gemini 3.8 Flash TTS 区块，2026-12-30 截图](../../../assets/images/blog/tts-api-pricing-january-2027-cover.png)

*Google AI Studio 定价页（2026 年 12 月 30 日截图）：`gemini-3.8-flash-tts` 12 月 31 日前是 $0.50 文本 / $9.00 音频每百万 token，1 月 1 日起变成 $1.00 / $18.00。表格下方注明了换算：每秒音频 25 个 token。*

如果你的产品接了语音合成 API，接下来一周有两个日子要记：**2027 年 1 月 1 日**，Google 的促销价到期，`gemini-3.8-flash-tts` 翻倍；**1 月 6 日**，OpenAI 停用 `tts-1`、`tts-1-hd` 和 `gpt-4o-mini-tts`。此后 Deepgram、ElevenLabs 这类按字符计费的报价就成了基准线——而「按秒看起来最便宜」的模型，在中文场景里未必最便宜。

## 1 月 1 日：Gemini 3.8 Flash TTS 价格翻倍

`gemini-3.8-flash-tts` 于 2026 年 9 月 22 日发布，一直挂着促销价。下面是 12 月 30 日从 Google AI Studio 定价页抄下来的付费档（Standard）价格，单位是每百万 token：

| `gemini-3.8-flash-tts`（Standard） | 2026-12-31 前 | 2027-01-01 起 |
|---|---|---|
| 文本输入 | $0.50 | **$1.00** |
| 音频输出 | $9.00 | **$18.00** |
| Google 给的每 10 秒折算 | $0.00225 | **$0.0045** |
| Batch / Flex（文本、音频） | $0.25 / $4.50 | $0.50 / $9.00 |
| Priority（文本、音频） | $0.90 / $16.20 | $1.80 / $32.40 |
| 免费档 | Free of charge | Free of charge |

小一号的 `gemini-3.8-flash-lite-tts` 同一天跟着涨：**$0.50 / $6.00 → $1.00 / $12.00**（每 10 秒音频 $0.0015 → $0.003）。免费档价格页仍写「Free of charge」，但同一页有一行要看清楚：免费档的数据「用于改进我们的产品：Yes」，付费档是「No」。

定价页脚注把算法写死了：**每秒音频 = 25 个 token**，也就是每分钟 1,500 token。按 $9/百万算，每分钟 $0.0135，1 月 1 日起每分钟 $0.027。注意它按音频时长计费，跟语言、字符数无关。

## 1 月 6 日：OpenAI 的 TTS 模型停用

OpenAI 的弃用页把 `tts-1`、`tts-1-hd`、`gpt-4o-mini-tts`（含 2025-03-20、2025-12-15 快照）标为 2026 年 10 月 1 日起弃用，**停用日期 2027 年 1 月 6 日**，推荐的替代品只有一个：`gpt-realtime-2.1-mini`。现在挂牌价是：`tts-1` 每百万字符 $15，`tts-1-hd` $30，`gpt-4o-mini-tts` 输入每百万文本 token $0.60、输出每百万音频 token $12。

替代品是实时模型，不是一次性 TTS 接口：`gpt-realtime-2.1-mini` 音频输入 $10、输出 $20 每百万 token（缓存音频 $0.30），文本 $0.60 / $2.40。要换接口做测试，改 base URL 不行。

还有一个日期：Google 在 **2027 年 1 月 30 日**退役 `gemini-3.1-flash-tts-preview`、`gemini-2.5-flash-preview-tts`、`gemini-2.5-pro-preview-tts`，三个都指向 3.8 的两款 TTS。

## 每分钟语音到底多少钱

Gemini 的数字直接来自官方「每秒 25 个音频 token」；按字符计费的厂商按 **900 个英文字符 ≈ 1 分钟**（150 词 × 6 字符）折算——这是估算，不是承诺。

| 厂商 / 模型 | 计费单位 | 挂牌价 | 约每分钟（英文） | 2027-01-01 后 |
|---|---|---|---|---|
| Gemini 3.8 Flash TTS | 百万音频 token | $9.00 | $0.0135 | **$0.027** |
| Gemini 3.8 Flash-Lite TTS | 百万音频 token | $6.00 | $0.009 | **$0.018** |
| OpenAI `tts-1`（1 月 6 日停） | 百万字符 | $15.00 | $0.0135 | — |
| OpenAI `tts-1-hd`（1 月 6 日停） | 百万字符 | $30.00 | $0.027 | — |
| Deepgram Aura-1 | 千字符 | $0.0150 | $0.0135 | 不变 |
| Deepgram Aura-2 | 千字符 | $0.030 | $0.027 | 不变 |
| Deepgram Flux TTS | 千字符 | $0.0450 | $0.0405 | 不变 |
| ElevenLabs Starter，Eleven v4/v3（1 credit/字符） | $6/月含 3 万 credits | 约 $0.20/千字符 | $0.18 | 不变 |
| ElevenLabs Starter，Flash/Turbo（0.5 credit/字符） | 同上 | 约 $0.10/千字符 | $0.09 | 不变 |
| Qwen-Audio-4-TTS | 未公布价格 | — | — | — |
| mili-tts | 本地自部署，5.1 MB | $0 + 自己的显卡 | — | — |

![ElevenLabs 定价页，2026-12：Free 10k、Starter 30k、Creator 121k、Pro 600k credits 每月](../../../assets/images/blog/tts-api-pricing-january-2027-2.png)

*ElevenLabs 定价页（2026-12-30 截图）。它的 FAQ 写明：API 走 Eleven v4、v3、Multilingual v2 是 1 credit/字符，Turbo、Flash、v3 Conversational 是 0.5。*

英文场景其实比价签看起来更挤：今天的 `gemini-3.8-flash-tts`、`tts-1`、`Aura-1`、ElevenLabs 的 Flash 档，都落在每分钟 $0.009–$0.09。两个 1 月日期过后，Gemini Flash-Lite 的 $0.018 比 Aura-2 的 $0.027 便宜，和 `tts-1` 原来的 $0.0135 接近，但 Deepgram Aura-1 还稳在 $0.0135——Gemini 已经不是「比所有人便宜一档」，只是「同一档里不算贵」。

## 中文是另一张账单

中文正常语速大约**每分钟 250 字**，不是 900 字符，所以按字符计费的厂商在中文上只有英文三分之一的价。按每分钟 250 字算：

| 模型 | 每分钟中文成本 |
|---|---|
| Gemini 3.8 Flash-Lite TTS | $0.009 → **$0.018**（按音频时长，与字符无关） |
| OpenAI `tts-1`（限 1 月 6 日前） | $0.0038 |
| Deepgram Aura-1 | $0.0038 |
| Deepgram Aura-2 | $0.0075 |
| Deepgram Flux TTS | $0.0113 |
| ElevenLabs Starter，Eleven v4 | $0.05 |

第一行要特别看：Gemini 按每秒 25 个音频 token 计费，跟语言无关，一分钟中文和一分钟英文同价。OpenAI 的 `tts-1` 在 1 月 6 日停掉之后，原本 $0.0038/分钟的中文任务，最便宜的是 **Deepgram Aura-1（$0.0038）** 或 **Aura-2（$0.0075）**，比 Gemini Flash-Lite 的 $0.018 便宜 2–5 倍。反过来，长段英文旁白上，Gemini 的 $0.0135（涨到 $0.027）和 `tts-1-hd`、Aura-2 是直接对冲的。

另外两个选项：阿里 **Qwen-Audio-4-TTS** 截至 12 月 30 日在 Artificial Analysis 语音合成榜排第一，但按 token 的价格还没公布（同系列 Live 是 ¥0.18/分钟）；**mili-tts** 是 5.1 MB 的离线中文 TTS，没有 API、也不按分钟收费。如果你走的是统一网关，Poixe AI 的 `/v1/models` 在 12 月 30 日返回 188 个模型 ID，里面没有任何语音模型（8.0 折、$5 起充只覆盖文本/图像类），TTS 还得单独签一份合同。

## 参考来源

- Google AI Studio，[Gemini Developer API pricing](https://ai.google.dev/gemini-api/docs/pricing)（2026-12-30 查，TTS 区块与「25 audio tokens/second」脚注）
- Google AI Studio，[Model deprecations](https://ai.google.dev/gemini-api/docs/deprecations)（2026-12-30 查，TTS 预览版 2027-01-30 退役）
- OpenAI，[Pricing](https://developers.openai.com/api/docs/pricing.md) 与 [Deprecations](https://developers.openai.com/api/docs/deprecations.md)（2026-12-30 查）
- Deepgram，[Pricing](https://deepgram.com/pricing)（2026-12-30 查，TTS 按每千字符）
- ElevenLabs，[Pricing](https://elevenlabs.io/pricing)（2026-12-30 查，套餐 credits 与 credit/字符 FAQ）
- Poixe AI，[`/v1/models`](https://api.poixe.com/v1/models) 与 [pricing](https://poixe.com/pricing)（2026-12-30 拉取，188 个 ID、8.0 折、$5 起充）
