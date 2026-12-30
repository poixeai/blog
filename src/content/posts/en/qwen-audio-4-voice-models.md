---
title: "Qwen-Audio-4: Alibaba's Live, TTS and ASR voice models, No.1 on Artificial Analysis, API from ¥0.18 a minute (December 2026)"
pubDatetime: 2026-12-30T06:12:00Z
modDatetime: 2026-12-30T06:12:00Z
description: "Alibaba split its new voice generation into three models on December 30, 2026: Qwen-Audio-4-Live (full-duplex), Qwen-Audio-4-TTS (Quality Elo 1370, top of Artificial Analysis) and Qwen-Audio-4-ASR (153 languages, 42.2% lower error than the previous generation). All three are live on the Qianwen platform API; only the Live price (from ¥0.18 per minute) has been published."
tags: [qwen, voice-models, api-pricing, alibaba, speech]
draft: false
ogImage: "../../../assets/images/blog/qwen-audio-4-voice-models-cover.jpg"
---

![Artificial Analysis Voice Arena preference Elo chart, December 30, 2026](../../../assets/images/blog/qwen-audio-4-voice-models-cover.jpg)

*Artificial Analysis Provider Voice Arena: Qwen-Audio-4-TTS sits first at Elo 1370, one point above Qwen-Audio-3.1-TTS-Plus. Screenshot reproduced by ITHome on 2026-12-30.*

Alibaba released the **Qwen-Audio-4** series on December 30, 2026 — and, unlike earlier single audio models, it ships as three separate models: **Live** for real-time full-duplex conversation, **TTS** for speech synthesis and voice cloning, and **ASR** for transcription. All three are already on the Qianwen (千问) platform API, and Artificial Analysis now lists Qwen-Audio-4-TTS as the highest-quality text-to-speech model in its comparison, with a Quality Elo of 1370.

| Model | What it does | Headline number | Price published |
|---|---|---|---|
| Qwen-Audio-4-Live | Native full-duplex voice conversation, tasks run in the background | 1st in 5 of 6 metrics on the FDB full-duplex eval | from ¥0.18 per minute |
| Qwen-Audio-4-TTS | Speech synthesis, voice cloning | Quality Elo 1370, No.1 on Artificial Analysis | not published |
| Qwen-Audio-4-ASR | Transcription, real-time speaker separation | 153 languages; 42.2% lower error on 16 key languages | not published |

## Live: talk while the task runs

Qwen-Audio-4-Live is a **native full-duplex** model — it listens and speaks at the same time instead of waiting for a silence-based turn boundary. Alibaba says it reads context, tone and pauses to decide when to listen, cut in or stay quiet. In the FDB full-duplex benchmark, which covers three real scenarios including natural interruptions and pause handling, Alibaba reports the model beat **GPT-Live-1.2 and SeedDuplex**, taking first place in five of six metrics.

The more practical feature is front-end/back-end coordination: the model keeps talking while a task executes in the background, and the user can add conditions, change parameters or cancel mid-sentence. Alibaba calls this "voice coding" — you speak a change, the running job takes it. For anyone building call-centre bots, in-car assistants or desktop agents, this is the part worth testing: not latency alone, but whether the background job actually obeys the new instruction.

## TTS: top of the blind leaderboards

The TTS model supports **138 languages, 24 dialects** and adds 7 Chinese and English accents. Alibaba's own DRAMA-Eval numbers put character error rate at **2.16%** for Chinese and word error rate at **3.69%** for English, both the lowest among models compared.

The independent part is better: Artificial Analysis lists Qwen-Audio-4-TTS at **Quality Elo 1370**, above Qwen-Audio-3.1-TTS-Plus, Mistral Voxtral 3-TTS and Eleven v4. A second list, the Controlled Voice Arena (cloning the same reference voices), puts it first at **1274** with a 95% interval of 1255–1293.

![Artificial Analysis Controlled Voice Arena preference Elo chart, December 30, 2026](../../../assets/images/blog/qwen-audio-4-voice-models-2.jpg)

*Controlled Voice Arena: Qwen-Audio-4-TTS at Elo 1274 (95% CI 1255–1293), the same eight cloned voices across providers. Screenshot reproduced by ITHome on 2026-12-30.*

## ASR: 153 languages, plus the screen

The ASR model recognises **153 languages** and separates multiple speakers in real time, which means diarised output without a second diarisation pass. On 16 key languages Alibaba reports an average error rate **42.2% lower** than the previous generation. It also accepts **visual context**: share a slide or document, and the model uses the text on screen to get abbreviations, product codes and jargon right instead of guessing from audio. Alibaba says the polished-transcript feature already runs in Qianwen Workspace and DingTalk.

## Where it runs, and what it costs

All three are available through the Qianwen AI platform API, and you can try them through CosyVoice. Only one price is public so far: **Qwen-Audio-4-Live from ¥0.18 per minute**. Artificial Analysis shows no per-million-character price for Qwen-Audio-4-TTS at the time of writing, and the Chinese coverage does not quote TTS or ASR rates either.

Three things to know before planning around it:

- **Partly trained on domestic silicon.** Alibaba says part of the post-training ran on its own T-Head **Zhenwu 810** chip, where a single card processes 4.65 million tokens and 60 hours of audio per hour. Treat it as a capability signal, not a spec you can benchmark.
- **No official blog post.** The release came through Chinese business media; at writing time we found no Alibaba technical page with model IDs, context limits or rate limits. Confirm the model IDs on the platform before writing them into code.
- **Vendor benchmarks dominate.** The FDB ranking and the DRAMA-Eval error rates are Alibaba's own; the Artificial Analysis Elo is the independent piece.

For comparison, Poixe AI's `/v1/models` returned **188 model IDs on 2026-12-30** and none of them are Qwen-Audio-4 — it is a text, image and video gateway, with no speech endpoints. If your product is voice-first, plan for a second vendor alongside your text gateway rather than assuming one key covers both.

## Sources

- ITHome, [用自研真武 810 练出世界最强音：阿里 Qwen-Audio-4-TTS 模型登顶权威 AI 榜单双第一](https://www.ithome.com/1/049/656.htm) (2026-12-30)
- Sina Tech, [阿里发布新一代语音模型 Qwen-Audio-4 系列](https://finance.sina.com.cn/7x24/2026-12-30/doc-inkfwqes1496656.shtml) (2026-12-30)
- ifeng Tech, [阿里发布 Qwen-Audio-4 系列语音模型 含 Live、TTS、ASR 三款](https://tech.ifeng.com/c/8zH6hHHfaA7) (2026-12-30)
- Artificial Analysis, [Text to Speech leaderboard](https://artificialanalysis.ai/text-to-speech) (accessed 2026-12-30; Quality Elo 1370)
- Poixe AI, [`/v1/models`](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing) (pulled 2026-12-30; 188 IDs, 8.0 折, $5 minimum top-up)
