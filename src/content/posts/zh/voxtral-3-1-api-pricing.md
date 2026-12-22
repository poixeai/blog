---
title: "Voxtral 3.1 API 价格：转录 $0.0035/分钟、54 种语言，以及 Scribe v3 仍然领先的那张榜（2026 年 12 月）"
pubDatetime: 2026-12-22T07:40:00Z
modDatetime: 2026-12-22T07:40:00Z
description: "Mistral 12 月 21 日放出 Voxtral 3.1 公共预览：四个音频模型，价格与 Voxtral 3 完全一致——Mini Transcribe $0.0035/分钟、Small $0.004、Realtime $0.008、TTS 每百万字符 $13。54 种语言、粤语、说话人参考片段、2GB 文件。Mistral 引用的 DAIS-2 榜上 Small 3.1 排第 3，Artificial Analysis 榜上 ElevenLabs Scribe v3 仍以 1.87% 对 1.96% 领先。附模型 ID、curl、千小时成本，以及 Poixe 的位置（188 个模型，暂无音频模型）。"
tags: [mistral, voxtral, speech-to-text, api-pricing, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/voxtral-3-1-api-pricing-cover.jpg"
---

![Introducing Voxtral 3.1：Mistral 为 Voxtral 3.1 音频模型系列发布的视频封面](../../../assets/images/blog/voxtral-3-1-api-pricing-cover.jpg)

*Mistral 在 X 上发布的 Voxtral 3.1 发布视频封面（2026 年 12 月 21 日）。*

Mistral 在 **2026 年 12 月 21 日**放出 **Voxtral 3.1**，通过 Mistral API 和 AI Studio 提供公共预览（Public Preview）。它是 10 月 Voxtral 3 家族的小版本更新，不是新阵容：还是四个音频模型、还是那四档价格，多了一些语言和参数控制。

如果你在搜「Voxtral 3.1 API 多少钱」：价格没变。转录每档分别是 **$0.0035/分钟**（约合每小时 $0.21）、旗舰 Small **$0.004/分钟**、实时流式 **$0.008/分钟**，语音合成维持 **每百万字符 $13**。

## Voxtral 3.1 官方价格表（2026-12-22 核对）

| 模型 | API 模型 ID | 模式 | 语言 | 价格 | 每小时音频 |
|---|---|---|---|---|---|
| Voxtral Mini Transcribe 3.1 | `voxtral-mini-transcribe-3-1` | 离线文件 | 54 种 | $0.0035/分钟 | **$0.21** |
| Voxtral Small Transcribe 3.1 | `voxtral-small-transcribe-3-1` | 离线文件 | 54 种 | $0.004/分钟 | **$0.24** |
| Voxtral Mini Transcribe Realtime 3.1 | `voxtral-mini-transcribe-realtime-3-1` | 实时流式 | 46 种语言和方言 | $0.008/分钟 | **$0.48** |
| Voxtral Mini TTS 3.1 | `voxtral-mini-tts-3-1` | 文本转语音 | 39 种语言、50+ 方言 | $13 / 百万字符 | — |

「每小时」一列是我按分钟单价算的。走量的时候，**1,000 小时录音用 Mini 是 $210，用 Small 是 $240**——旗舰每 1,000 小时只贵 $30。两个离线模型的上下文窗口都是 64K token，四档价格都和 10 月 20 日的 Voxtral 3 一致。

## 3.1 改了什么

语音转文字：

- **多候选语言**：`languages` 可以一次给 2 到 5 个候选语言，不再只能指定一个，双语录音会明显好一些。
- **粤语（`yue`）**加入离线模型的语言列表，两个离线模型覆盖 **54 种语言**。
- **说话人参考片段（speaker_references）**上了 Mini 和 Small：给几段参考音频，转录结果里的说话人会直接标真名，而不只是「speaker 1」。
- **文件上限 2 GB**（API；AI Studio 里是 1 GB）。
- **实时刷新（flush）**：`input_audio.flush_now` / `transcription.flush_done` 可以按需立刻吐出模型手里压着的文本。实时模型覆盖 46 种语言和方言，延迟低于 500 毫秒，并带语句结束检测。

语音合成：

- **39 种语言**（Voxtral 3 写的是「35+」），支持显式 `language` 指定，以及 `voice_locale` 声音本地化——让专业克隆的声音在另一种语言或口音里听起来像母语。
- **43 个预设音色**（新增 7 个）、停顿标签（`[pause]`、`[pause=long]`）、1.0 到 4.0 的 `expressiveness` 情绪强度，以及实时会话里的 `phoneme_hints`（名字、品牌词按拼写发音）。
- 声音克隆的参考音频上限是 **30 秒**。

## 两张榜，两个结论

Mistral 发布推文里引了榜单，但公开能查的两张榜并不一致——这更多说明的是榜单口径的差异，而不是模型本身。

![Mistral Docs 上 Voxtral Small Transcribe 3.1 的模型卡片：54 种语言与功能列表](../../../assets/images/blog/voxtral-3-1-api-pricing-2.png)

*Mistral Docs 上 Voxtral Small Transcribe 3.1 的模型卡片（2026-12-22 抓取）。*

- **DAIS-2（David AI，多语言 ASR，21 种语言）**：Voxtral Small Transcribe 3.1 排 **第 3**，Mini 3.1 排 **第 4**。Small 3.1 的转录错误比 Small 3.0 少 45%，Mini 3.1 比 Mini 3.0 少 42%；Small 3.1 在孟加拉语排第 1，在法语、印地语、马拉地语、西班牙语和他加禄语排第 2；Mini 3.1 的说话人计数准确率排第 1。
- **Artificial Analysis（语音转文字，非流式，AA-WER）**：ElevenLabs **Scribe v3 是 1.87%**、总榜第 2，**Voxtral Small Transcribe 3.1 是 1.96%**、排第 5。同一张榜上，上一代 **Voxtral Small Transcribe 3 是 1.93%**——按 AA 的口径，3.1 并没有超过前代。

同一个家族、相反的结论。流量以英语为主就看 AA 这张榜；要覆盖 20 多种语言就更接近 DAIS-2 的场景。最省事的办法：迁移前拿自己业务的 50 到 100 条音频跑一遍，别把两张榜上的数字拼进同一个对比。

## 迁移前要看清楚的四个坑

1. **文档还停在 Voxtral 3.0。** 语音转文字总览页里的选型表列的还是 3.0 的模型，文件转录 quickstart 里发的是 `model=voxtral-mini-transcribe-3`。要用 3.1 必须自己写全 `-3-1` 后缀的模型 ID。
2. **这一版不是开放权重。** 模型页写的许可是 **Premier**、状态是 **Public Preview**——只在 Mistral 托管的 API 和 AI Studio 上提供。2025 年 7 月的初代 Voxtral 是开放权重、可以下载自部署的，3.1 不行，别按自托管做预算。
3. **注意上传上限。** API 是 2 GB，AI Studio 界面里最多 1 GB。
4. **预览版没降价。** 3.1 和 3.0 同价，你付的钱买到的是语言覆盖和控制项，不是折扣；按 AA 的数字，现有流水线继续用 3.0 完全说得过去。

## 怎么调 Voxtral 3.1

端点和 Voxtral 3 完全一样，只有模型 ID 是新的：

```bash
curl https://api.mistral.ai/v1/audio/transcriptions \
  -H "Authorization: Bearer $MISTRAL_API_KEY" \
  -F model=voxtral-mini-transcribe-3-1 \
  -F file=@meeting.mp3
```

返回里有 `text`、`language` 字段，要时间戳时会有 `segments`，还有带 `prompt_audio_seconds` 的 `usage` 块——按分钟计费就是用它算的。

## Poixe 在这条链路里的位置：文本那一半

Voxtral 目前在 Poixe AI 上没有。截至 **2026-12-22**，`GET https://api.poixe.com/v1/models` 返回 **188 个模型 ID**，翻一遍 Poixe 价格表也没有任何音频、语音或转录类模型——没有 Voxtral，也没有 Whisper。要做语音转文字，得直接找 Mistral 或其他 ASR 厂商。

Poixe 承接的是语音流水线的后半段：转录出来的文本还要总结、抽结构、翻译。Poixe 上大多数模型按厂商官方美元价乘 **0.8** 计费（价格表里 `level_config` 的 `2000: 0.8`），**$5 起充**，OpenAI 兼容端点在 `https://api.poixe.com/v1/chat/completions`。比如 `gpt-6.3-astra` 官方每百万输入/输出是 $8 / $40，Poixe 上是 **$6.40 / $32.00**；`claude-opus-5-6`（12 月 22 日已进入模型列表）官方 $4 / $20，按 0.8 折是 **$3.20 / $16.00**。

最小两步走：Voxtral 转录，再把 `text` 字段交给 Poixe 的模型：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gpt-6.3-astra","messages":[{"role":"user","content":"把这段会议转录整理成待办项：<粘贴转录文本>"}]}'
```

文本这一侧一把 key 搞定，转录留在 Mistral 的按分钟计费里，各管各的账。

## 参考来源

- [Mistral Docs 发布说明：Voxtral 3.1 音频模型系列进入公共预览（2026-12-21）](https://docs.mistral.ai/resources/release-notes/2026-12-21-voxtral-3-1-audio-family)
- [Mistral Docs 价格页：音频模型](https://docs.mistral.ai/inference/pricing)
- [Voxtral Small Transcribe 3.1 模型页](https://docs.mistral.ai/models/voxtral-small-transcribe-3-1) 与 [Voxtral Mini Transcribe 3.1 模型页](https://docs.mistral.ai/models/voxtral-mini-transcribe-3-1)（价格、64K 上下文、Public Preview、Premier 许可）
- [Mistral Docs：Speech to Text 总览与文件转录 quickstart](https://docs.mistral.ai/studio/audio/speech-to-text)（仍在用 3.0 的模型 ID）
- [David AI 的 DAIS-2 榜单推文（@withdavidai，2026-12-22）](https://x.com/withdavidai/status/2135113640344985905)
- [Artificial Analysis：Speech to Text（ASR）非流式榜](https://artificialanalysis.ai/speech-to-text/non-streaming)
- [Mistral 在 X 上的 Voxtral 3.1 发布推文（2026-12-21）](https://x.com/MistralAI/status/2135110060615356871)
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 `https://backend.poixe.com/api/tool/price_v2`（均于 2026-12-22 查询）、[Poixe 价格页](https://poixe.com/pricing)
