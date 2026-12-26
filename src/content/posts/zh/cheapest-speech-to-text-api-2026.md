---
title: "2026 年底最便宜的语音转文字 API 多少钱：每小时 $0.04 到 $0.39，逐家换算给你看"
pubDatetime: 2026-12-26T01:12:00Z
modDatetime: 2026-12-26T01:12:00Z
description: "把 Groq Whisper、Gemini Transcribe 1、OpenAI 转写模型、Deepgram Nova-3、Soniox 的官方单价统一换成「每小时多少钱」，2026-12-26 逐家查价，附上会偷偷加价的附加项。"
tags: [speech-to-text, api-pricing, gemini, whisper]
draft: false
ogImage: "../../../assets/images/blog/cheapest-speech-to-text-api-2026-cover.png"
---

![Google AI Studio 上 gemini-transcribe-1 的定价区，2026-12-26 截图](../../../assets/images/blog/cheapest-speech-to-text-api-2026-cover.png)

*Google AI Studio 里 `gemini-transcribe-1` 的定价表，2026-12-26 截图：音频输入 $1.25 / 1M token，文字输出 $7.50 / 1M token，「约 $0.0032 每分钟，即 $0.19 每小时」。*

语音转文字（STT）是唯一一个各家连报价单位都不肯统一的 API 品类：Groq 直接写「每小时多少钱」，Deepgram 写「每分钟几分钱」，OpenAI 也写每分钟但叫 transcription，Google 按百万 token 报价、然后在脚注里帮你换算成每分钟，Soniox 按 token 报价却自己说「约 $0.10/小时」。

下面把它们全部换成同一个单位——**每处理 1 小时音频的美元价格**，数据来自各家官网定价页，查价日期 **2026-12-26**。

## 每小时价格对照表

| 厂商 / 模型 | 官网写的价格 | 折合每小时 |
|---|---|---|
| Groq `whisper-large-v3-turbo` | $0.04 / 小时 | **$0.04** |
| Soniox 异步（文件） | 按 token，「约 $0.10/小时」 | **$0.10** |
| Groq `whisper-large-v3` | $0.111 / 小时 | **$0.111** |
| Soniox 实时流式 | 按 token，「约 $0.12/小时」 | **$0.12** |
| OpenAI `gpt-4o-mini-transcribe` | $0.003 / 分钟 | **$0.18** |
| Gemini Transcribe 1 | 输入 $1.25 / 输出 $7.50（每 1M token） | **$0.19** |
| OpenAI `gpt-transcribe` | $0.0045 / 分钟 | **$0.27** |
| Deepgram Nova-3 单语（促销价） | $0.0048 / 分钟（原价 $0.0077） | **$0.29** |
| OpenAI `gpt-4o-transcribe`、Whisper | $0.006 / 分钟 | **$0.36** |
| Gemini Transcribe Live 1 | 输入 $2.50 / 输出 $15（每 1M token） | **$0.38** |
| Deepgram Flux STT 英语 | $0.0065 / 分钟 | **$0.39** |
| OpenAI `gpt-live-transcribe` | $0.017 / 分钟 | **$1.02** |

Groq 在文档里把代价写得很实在：`whisper-large-v3-turbo` 每小时 $0.04、自报词错率 12%、不支持翻译成英文；`whisper-large-v3` 每小时 $0.111、词错率 10.3%、支持翻译。Deepgram 的 0.0048 美元是标了「was $0.0077」的促销价，促销停了就回到 $0.46/小时，做预算时别按最低档算。

## Gemini 的账为什么一直在动

Google 对 `gemini-transcribe-1` 按 token 计费，模型页脚注给了换算基准：输入按 **每秒 25 个音频 token**，输出按 **每分钟 175 个文字 token**，合起来约每分钟 $0.0032、每小时 $0.19。

拿一段真实的 8 小时录音走一遍这个算术：

- 音频输入：8 小时 × 3600 秒 × 25 token = **720,000 个音频 token** → $0.90
- 文字输出：480 分钟 × 175 token = **84,000 个文字 token** → $0.63
- 合计：**约 $1.53** 转完 8 小时录音

同样 8 小时，Groq 的 turbo 是 $0.32，OpenAI 的 `gpt-4o-transcribe` 是 $2.88，`gpt-live-transcribe` 是 $8.16。按 token 计费不是坑，只是把账单和「谁在说、说多久」绑在了一起。

Gemini Transcribe 1 替换的是 `gemini-3.5-transcribe`，请求格式不变。老模型公布价是 $2.00/$12.00 每百万 token，约 $0.0051/分钟（$0.31/小时），所以新模型大约便宜三分之一（Google 更新日志的说法是付费档降价 37%）。直播流式的 Transcribe Live 1 是 $2.50/$15.00，约 $0.38/小时，对上一代（约 $0.54/小时）也是同样的降幅逻辑。

## 真正会让账单变贵的三件事

**1. 附加项。** Deepgram 基础价是 $0.0048/分钟，但说话人分离要加 $0.0020/分钟（$0.12/小时），关键词提示加 $0.0013/分钟，实体识别加 $0.0017/分钟，脱敏加 $0.0020/分钟。一个开了说话人分离的 Nova-3 任务实际是 $0.41/小时，不是 $0.29/小时。Soniox 把说话人分离、语种识别、格式化都包进小时价里。Gemini 的分离和时间戳不额外收钱，但开说话人分离时音频上限压到 15 分钟。

**2. 功能上限会逼你切片。** Gemini Transcribe 1 单次请求支持最长 8 小时、词级时间戳、最多 1000 个自定义术语、93 种语言，token 上限 1,048,576 输入 / 262,144 输出。一开说话人分离，上限就掉到 15 分钟，长访谈必须分段。同门 Live 1 是 10 分钟一条 WebSocket 会话，输入只收 8 kHz / 16 kHz PCM，不支持说话人分离和时间戳，长通话得自己重连。

**3. 免费层的细则各家不同。** Gemini 的表格明写免费层「Used to improve our products: Yes」，付费层「No」；Deepgram 新账号给 $200 额度、不用绑卡；Groq 免费层上传上限 25 MB，开发者层 100 MB。

## 该怎么选

- **播客、会议、长文件、多语种：** Gemini Transcribe 1，约 $0.19/小时，单次 8 小时 + 时间戳 + 1000 个术语，不用算附加项。
- **纯英语批量、只看价格：** Groq `whisper-large-v3-turbo`（$0.04/小时）；如果你还要说话人分离和翻译一次搞定，Soniox 约 $0.10/小时。
- **实时语音 Agent：** Gemini Transcribe Live 1（$0.38/小时，88 种语言）或 Deepgram Flux（英语 $0.39/小时，前提是你本来就在用 Deepgram 的附加项）。
- **长录音要分清谁在说：** Soniox（包含在小时价里）比 Deepgram 每小时 +$0.12 的分离费划算。

## 转完之后的活才是最便宜的环节

拿到转写稿通常只是开始：还要总结、打标签、翻译、抽待办——这些是文字模型的活，这时候网关比「每小时多少钱」更重要。Poixe AI 的 OpenAI 兼容入口是 `https://api.poixe.com/v1`（2026-12-26 用 `/v1/models` 查到 188 个模型 ID），按厂商官方价 **8.0 折**扣费，最低 **$5** 起充。一份 90 分钟的转写稿丢给小模型做摘要，花的钱比转写本身还少。

## 常见问题

**Gemini Transcribe 1 能免费用吗？** 有免费层，输入输出都不收钱，但 Google 标注免费层内容会用于改进产品，付费层不会。

**Groq 为什么便宜成这样？** 它跑的是开源 Whisper 权重，没有自研模型要摊销。代价写在官方文档的词错率里：turbo 是 12%，`whisper-large-v3` 是 10.3%，而新模型普遍宣称 2%–5%。

**最便宜的流式方案是哪个？** Soniox 实时约 $0.12/小时，然后是 Gemini Transcribe Live 1 的 $0.38 和 Deepgram Flux 的 $0.39。

**8 小时长文件还有别家能一次传吗？** 这批厂商里只有 Gemini Transcribe 1 明确写了单次 8 小时；其它都要切片，或者撞上 25–100 MB 的上传上限。

## 参考来源

- Google AI Studio：Gemini Transcribe 1 模型页与定价 https://aistudio.google.com/docs/models/gemini-transcribe-1
- Google AI Studio：Gemini Transcribe Live 1 https://aistudio.google.com/docs/models/gemini-transcribe-live-1
- Groq 文档 Speech to Text（小时价、词错率、文件限制表）https://console.groq.com/docs/speech-to-text
- OpenAI API 定价（转写类每分钟单价）https://developers.openai.com/api/docs/pricing
- Deepgram 定价页（Nova-3、Flux 与附加项）https://deepgram.com/pricing
- Soniox 定价页（token 单价与每小时换算）https://soniox.com/pricing
- Poixe AI 模型与价格：https://api.poixe.com/v1/models · https://poixe.com/pricing
