---
title: "Qwen-Audio-4-ASR tops the AA-WER Index at 1.58%: $1.68 per 1,000 minutes of audio, 38x real time (December 2026)"
pubDatetime: 2026-12-31T06:30:00Z
modDatetime: 2026-12-31T06:30:00Z
description: "Artificial Analysis now lists Alibaba's Qwen-Audio-4-ASR first on its non-streaming AA-WER Index at 1.58% word error rate, just ahead of Seed ASR 2.5 at 1.59%. Alibaba Cloud's price list is out too: $0.00003 per second of audio in Singapore and $0.000028 in Beijing, which is where the $1.68 per 1,000 minutes comes from. Speed is the trade-off at 38.1x real time."
tags: [qwen, speech-to-text, api-pricing, alibaba, asr]
draft: false
ogImage: "../../../assets/images/blog/qwen-audio-4-asr-api-pricing-cover.png"
---

![Artificial Analysis AA-WER Index (non-streaming), December 31, 2026: Qwen-Audio-4-ASR and Seed ASR 2.5 at the top](../../../assets/images/blog/qwen-audio-4-asr-api-pricing-cover.png)

*Artificial Analysis' non-streaming AA-WER Index (v2.2) on December 31, 2026. Qwen-Audio-4-ASR and Seed ASR 2.5 both print as 1.6% on the chart; the published table gives 1.58% and 1.59%. Image: Artificial Analysis.*

Alibaba's **Qwen-Audio-4-ASR** is now first on Artificial Analysis' speech-to-text leaderboard, with a **1.58% word error rate** on the non-streaming AA-WER Index — one hundredth of a point ahead of ByteDance's Seed ASR 2.5 at 1.59%. The model launched on December 30 without a public price; both the benchmark entry and the price list arrived within a day.

Here is the same board's top rows, including speed and price as Artificial Analysis lists them (checked December 31, 2026):

| Model | Provider | AA-WER | Speed factor | Price / 1,000 min |
|---|---|---|---|---|
| Qwen-Audio-4-ASR | Alibaba Cloud | 1.58% | 38.1x | $1.68 |
| Seed ASR 2.5 | BytePlus | 1.59% | 28.1x | $2.00 |
| Scribe v3, ElevenLabs | ElevenLabs | 1.87% | 103.2x | $3.33 |
| MAI-Transcribe-2.5 | Microsoft AI | 1.88% | 291.6x | $1.67 |
| MAI-Transcribe-2 | Microsoft AI | 1.97% | 351.0x | $1.67 |
| Gemini Transcribe 1 | Google | 2.14% | 154.1x | $3.20 |
| Nova-3 | Deepgram | 3.31% | 678.0x | $4.30 |
| StepAudio 2.5 ASR | StepFun | 4.44% | 122.8x | $0.37 |

A third model, Fun-Realtime-ASR-preview, sits at 1.67% but does not appear in the pricing table.

## What the index actually measures

AA-WER v2.2 is a duration-weighted average across roughly eight hours of audio from three datasets: **AA-AgentTalk (50%)**, **VoxPopuli-Cleaned-AA (25%)** and **Earnings22-Cleaned-AA (25%)**. That weighting matters for Alibaba's headline: by dataset, Artificial Analysis ranks Qwen-Audio-4-ASR **#2 on AA-AgentTalk, #3 on Earnings22 and #9 on VoxPopuli**. The overall first place is carried largely by the half of the score that comes from agent-style conversation.

There is a second footnote. For Earnings22, AA chunks models that cannot reliably handle full-length audio into ~9-minute segments, and it names Qwen-Audio-4-ASR (with Cohere Transcribe 2 and its Nano variant) as one of the affected models. It is still a top-three Earnings22 result after chunking, but the comparison is not on identical long-file inputs.

For scale: AA lists Alibaba's earlier Qwen3 ASR Flash at 3.94% on the same index — the new model roughly halves the error rate.

## Official prices on Alibaba Cloud Model Studio

The price list is on the Model Studio model-pricing page (updated December 30, 2026), not in the launch announcement. Audio models are billed **per second of input audio**, not per token:

| Model ID | Singapore | China (Beijing) | Free quota (Singapore only) |
|---|---|---|---|
| qwen-audio-4-asr | $0.00003 / sec | $0.000028 / sec | 36,000 sec, 90 days |
| qwen-audio-4-asr-streaming | $0.00005 / sec | $0.000035 / sec | 36,000 sec, 90 days |
| qwen-audio-4-tts | $0.20 / 10,000 chars | $0.197866 / 10,000 chars | 10,000 chars |
| qwen-audio-4-live | $0.000650 / active sec + $0.000325 / standby sec | $0.000424 + $0.000212 | 36,000 sec |

Frankfurt is also $0.00003 per second for the non-streaming ASR model. Two billing rules are worth reading before estimating cost:

- **Non-streaming ASR charges the full duration of the input audio, including silence.** You are paying for the quiet parts.
- **Streaming ASR bills from the start of the audio to the end of the last detected sentence**, rounded to the nearest second — leading silence and pauses between sentences count, trailing silence does not.

### Why AA prints $1.68, not $1.80

At the Singapore rate of $0.00003 per second, 1,000 minutes (60,000 seconds) costs **$1.80**. At the Beijing rate of $0.000028 per second it costs **$1.68** — which is exactly the figure on Artificial Analysis' table. So the "cheaper than Seed ASR 2.5 ($2.00)" line holds at $1.68 vs $2.00, but if you buy the Singapore endpoint the real gap narrows to $1.80 vs $2.00. Choose the region before quoting the number.

## The catch is speed, not accuracy

Qwen-Audio-4-ASR transcribes at **38.1x real time**. That is faster than Seed ASR 2.5 (28.1x) but slower than most of the ten most accurate models on the board, and nowhere near the throughput leaders: Nova-3 at 678x, MAI-Transcribe-2 at 351x, MAI-Transcribe-2.5 at 291.6x — the last one also priced at $1.67 per 1,000 minutes with a 1.88% WER.

For batch transcription of podcasts, meetings or call recordings, 38x is fine: an hour of audio finishes in about 94 seconds. For live captions or call-centre streams, you want the `qwen-audio-4-asr-streaming` variant (double the Singapore price) rather than the batch model.

## What else is in the model card

The official `qwen-audio-4-asr` page on Model Studio lists capabilities beyond raw transcription: **speaker diarization** with per-speaker timestamps (including overlapping speech), multilingual recognition with Chinese dialects and code-switching, language instructions, **precompiled and instant hotwords** for domain terms, and **contextual recognition** that uses previous transcripts to keep names and homophones consistent. The capability table also lists text, image, video and audio as input modalities — the same "visual context" idea Alibaba showed at launch, where on-screen text helps the model get jargon right.

Separately, Alibaba's Qwen account said on December 31 that **Qwen-Audio-4-TTS is now globally available** on Alibaba Cloud. Artificial Analysis had noted a day earlier that the TTS API was only on Aliyun and not yet global via Alibaba Cloud; its English scores put the model first on both Speech Arena leaderboards (Provider Voice, where it ties Qwen-Audio-3.1-TTS-Plus, and Controlled Voice), with Mandarin third behind Seed TTS 3.0 and MOSS-TTS-2.0-Pro-Preview.

## If you just want a transcript, then a summary

Poixe AI's `/v1/models` returned **188 model IDs on December 31, 2026**, and none of them are speech-to-text or TTS models — Poixe is a text, image and video gateway, so transcription itself goes to Alibaba's endpoint.

What Poixe is useful for is the step after. Once the audio is text, summarising it is cheap: 1,000 minutes of speech is roughly 150,000 words, or about 200,000 tokens (a rough estimate, not a measured figure). Send that as a 0.2M-token input with a 10k-token output to `qwen-turbo` on Poixe at the 8.0 discount rate ($0.032 per million input, $0.064 per million output) and the summary costs about **$0.007**; `qwen-plus` ($0.088 / $0.216) comes to about **$0.02**. Compared with the $1.68–$1.80 you spend on the transcription, the text side is a rounding error. Top-ups start at $5, and Poixe is OpenAI-compatible, so it drops into the same script after the ASR call.

## Sources

- Artificial Analysis, [Speech to Text leaderboard](https://artificialanalysis.ai/speech-to-text) (accessed 2026-12-31; AA-WER v2.2, speed factor, price per 1,000 minutes)
- Artificial Analysis, [post on Qwen-Audio-4-ASR](https://x.com/ArtificialAnlys/status/2138504748340740273) (2026-12-31; per-dataset ranks, 3.94% prior Qwen3 ASR Flash, price $1.68 vs $2.00)
- Artificial Analysis, [post on Qwen-Audio-4-TTS](https://x.com/ArtificialAnlys/status/2138152552936124831) (2026-12-30; Speech Arena ranks, Aliyun-only availability)
- Qwen, [post on Qwen-Audio-4-TTS availability](https://x.com/Alibaba_Qwen/status/2138474505819578682) (2026-12-31) and [Qwen-Audio-4-ASR ranking](https://x.com/Alibaba_Qwen/status/2138511056800755952) (2026-12-31)
- Alibaba Cloud Model Studio, [Model invocation price](https://www.alibabacloud.com/help/en/model-studio/model-pricing) (updated 2026-12-30; all per-second rates, free quotas, billing rules)
- Alibaba Cloud Model Studio, [qwen-audio-4-asr model information](https://www.alibabacloud.com/help/en/model-studio/qwen-audio-4-asr) (updated 2026-12-30; capabilities, diarization, hotwords)
- Poixe AI, [`/v1/models`](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing) (pulled 2026-12-31; 188 IDs, 8.0 折, $5 minimum top-up)
