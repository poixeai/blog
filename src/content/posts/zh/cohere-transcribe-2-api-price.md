---
title: "Cohere Transcribe 2 语音转写价格：每千分钟 $1.50，Apache 2.0 开源免费自建，AA-WER 2.29%"
pubDatetime: 2026-12-29T04:20:00Z
modDatetime: 2026-12-29T04:20:00Z
description: "Cohere 12 月 7 日把 Transcribe 2 和 Transcribe 2 Nano 以 Apache 2.0 开源，12 月 28 日 Artificial Analysis 补上首批独立成绩：AA-WER 2.29%，开源语音模型第 2，只比参数量 12 倍的 SOV-Transcribe-1 差 0.12 个点。每千分钟 $1.50、每千分钟 $0.48、14 种语言含中文，以及 Cohere 和 AA 差 4% 的那个数字。"
tags: [cohere, speech-to-text, api-pricing, open-weights, transcription]
draft: false
ogImage: "../../../assets/images/blog/cohere-transcribe-2-api-price-cover.jpg"
---

![Cohere 官方 Transcribe 2 发布配图](../../../assets/images/blog/cohere-transcribe-2-api-price-cover.jpg)

*Cohere 官方发布图。模型权重已在 Hugging Face 以 Apache 2.0 公开。*

语音转写这条赛道在 2026 年悄悄降了一轮价，Cohere 这一款是目前最值得拿来比价的对标。Cohere Labs 在 12 月 7 日把 **Transcribe 2** 和 **Transcribe 2 Nano** 以 Apache 2.0 开源（Hugging Face 仓库 12 月 4 日建好），12 月 28 日 Artificial Analysis 补上了两个模型的独立错误率。

## 关键数字

| | Cohere Transcribe 2 | Cohere Transcribe 2 Nano |
|---|---|---|
| 模型 ID | `cohere-transcribe-2.0` | `cohere-transcribe-2.0-nano` |
| 参数量 | 2B（AA 口径 2.15B） | 450M（AA 口径 456M） |
| AA-WER（12-28） | **2.29%** | **2.80%** |
| 开源排名 | 第 2 | 20 个开源模型里第 5 |
| OpenRouter 价格 | $1.50 / 千分钟（$0.09/小时） | $0.48 / 千分钟（约 $0.03/小时） |
| 速度（AA） | 294 倍实时 | 376 倍实时 |
| 许可 | Apache 2.0 | Apache 2.0 |
| 语言 | 14 种，含中文普通话 | 同 14 种 |

给准确率一列补个参照：排它前面的 SOV-Transcribe-1 只好 0.12 个百分点，但总参数 26.6B（激活 4.6B），大约是它的 12 倍；Transcribe 2 把上一代 Cohere Transcribe（4.52%）的错误率砍了一半；Nano 用 456M 参数（不到 Whisper Large v3 的三分之一）做到 2.80%，强过 Whisper Large v3 的 3.93%。整张榜 71 个模型里 Transcribe 2 排第 14，前面是 12 个闭源 API 加那一个开源模型。

速度有两个口径，都值得记：AA 走 OpenRouter 实测 294 / 376 倍实时；Cohere 自己文档写「在 GPU 优化推理引擎上」Transcribe 2 超过 8,700 倍、Nano 超过 20,000 倍实时。两者不矛盾，只是 batch 大小不同。

## 每千分钟的价格，以及那 4% 的差异

Cohere 博客按秒报价：Transcribe 2 是每秒 $0.000025，Nano 是 $0.00000833。乘出来每小时 $0.09 和 $0.03，也就是**每千分钟 $1.50 和约 $0.50**。AA 帖子给的是走 OpenRouter 每千分钟 **$1.50 和 $0.48**（OpenRouter 路由到 Cohere 官方 API）。大模型那个分毫不差，Nano 差 4%，不知道哪边做了四舍五入——如果你要按量给 Nano 做预算，按 $0.50 算。

真正的地板价是自建：两个权重都是 Apache 2.0，450M 的 Nano 落在 Cohere 自己说的「笔记本、手机、边缘设备」范围里。API 卖的是每文件 25MB 这类便利，不是模型本身。

![Hugging Face 页面 CohereLabs/cohere-transcribe-2.0-nano，2026-12-29 截图](../../../assets/images/blog/cohere-transcribe-2-api-price-2.png)

*Nano 的模型卡，2026-12-29 截取：450M 参数、Apache 2.0、14 种语言、词级时间戳。*

## 有什么、没什么

两个模型都是 FastConformer 编码器-解码器（RoPE、RMSNorm、SwiGLU）+ GQA 解码器，从零训练，覆盖 14 种语言：英、法、德、意、西、葡、希、荷、波、中文普通话、日、韩、越、阿。输出文本，可选词级时间戳——设 `response_format=verbose_json` 加 `timestamp_granularities[]=word`，文档特别说明时间戳来自模型本身，不需要额外的对齐模型；支持自动语言检测，以及逐字稿/清洗稿两种模式。

走 Cohere 官方 API 就一条 multipart 请求：

```bash
curl -X POST https://api.cohere.com/v2/audio/transcriptions \
  -H "Authorization: Bearer $COHERE_API_KEY" \
  -F model=cohere-transcribe-2.0 \
  -F language=auto \
  -F response_format=verbose_json \
  -F "timestamp_granularities[]=word" \
  -F file=@sample.wav
```

限制写得非常直白，比准确率表更影响选型：**不做说话人分离**（不会告诉你谁说的）、**不支持自定义词表/关键词提示**、**不做语音翻译**（说哪种语言就转写哪种）、**单文件 25MB 上限**，只收 FLAC、MP3、MPEG、MPGA、OGG、WAV。长录音得压一压或切片。

## 中转站这边的情况

如果你习惯一个 API Key 跑所有模型，这里有个空缺：2026-12-29 查 Poixe 的 `/v1/models` 是 188 个模型 ID，里面没有任何音频/转写模型（没有 whisper、transcribe、tts）。语音这一跳还是得走 Cohere 官方 API、OpenRouter，或者自己的 GPU。

实际做法是两跳：先转写，再用同一个中转上的便宜文本模型整理稿件。1000 分钟音频的账是这么算的：

| 1000 分钟音频（约 16.7 小时） | 费用（美元） |
|---|---|
| Transcribe 2（OpenRouter） | $1.50 |
| Transcribe 2 Nano（OpenRouter） | $0.48 |
| 用 Poixe 上的 `gpt-6-luna` 整理稿件（8 折：$0.08 / $0.40 每百万） | 约 $0.02（估算） |

估算按每分钟 150 词、每词约 1.33 token，1000 分钟约 20 万输入 token，按 $0.08/百万算是 $0.016。整张账单的主角只有转写，后面那个把转写变成纪要或要点的模型基本是零头。Poixe 最低充值 $5，够 33,000 分钟 Nano 转写加上配套的文本后处理。

## 结论

Cohere Transcribe 2 现在是开源语音转写的诚实基准线：AA-WER 2.29%、2B 参数、Apache 2.0、托管价每千分钟 $1.50（约每小时 $0.09）。要速度或走量就选 Nano、能接受 2.80%；音频出不了内网就自己部署 Nano；另外先想清楚是否真需要词级时间戳——整个 25MB 每文件的流程就是按整段请求设计的，不是流式。

## 参考来源

- [Artificial Analysis（@ArtificialAnlys）X 帖，2026-12-28：AA-WER、排名、吞吐、OpenRouter 价格](https://x.com/ArtificialAnlys/status/2137424155503218836)
- [Cohere Transcribe 语音识别模型 — Cohere 文档：规格、文件类型、25MB 限制、时间戳](https://docs.cohere.com/docs/transcribe)
- [Create audio transcription — Cohere API 参考（`/v2/audio/transcriptions`）](https://docs.cohere.com/reference/create-audio-transcription)
- [Announcing Cohere Transcribe 2 and Transcribe 2 Nano — Cohere 文档更新](https://docs.cohere.com/changelog/transcribe-2)
- [Cohere Transcribe 2: Open-Weight Speech Recognition — Cohere 博客，2026-12-07](https://cohere.com/blog/transcribe-2)
- [CohereLabs/cohere-transcribe-2.0-nano — Hugging Face 模型卡](https://huggingface.co/CohereLabs/cohere-transcribe-2.0-nano)
- [Cohere Transcribe 2: 2.29% AA-WER, #2 Among Open Weights — orcarouter（排名计数、AA-WER 构成）](https://orcarouter.ai/blog/cohere-transcribe-2-aa-wer-ranking-open-weights)
- [Poixe AI 价格页](https://poixe.com/pricing) · `/v1/models`（188 个 ID，无音频模型）与 `price_v2` 于 2026-12-29 核对
