---
title: "Voxtral 3.1 API pricing: $0.0035/min transcription, 54 languages, and the leaderboard where Scribe v3 still leads (December 2026)"
pubDatetime: 2026-12-22T07:40:00Z
modDatetime: 2026-12-22T07:40:00Z
description: "Mistral released Voxtral 3.1 on 21 December 2026 as a public preview: four audio models at the same prices as Voxtral 3 — $0.0035/min Mini Transcribe, $0.004/min Small, $0.008/min Realtime, $13 per 1M characters for TTS. 54 languages, Cantonese, speaker references, 2 GB files. On Mistral's DAIS-2 benchmark Small 3.1 ranks #3, while Artificial Analysis still lists ElevenLabs Scribe v3 ahead at 1.87% vs 1.96%. Model IDs, curl, cost per 1,000 hours, and where Poixe fits (188 models, no audio models yet)."
tags: [mistral, voxtral, speech-to-text, api-pricing, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/voxtral-3-1-api-pricing-cover.jpg"
---

![Introducing Voxtral 3.1 — Mistral's launch video thumbnail for the Voxtral 3.1 audio model family](../../../assets/images/blog/voxtral-3-1-api-pricing-cover.jpg)

*Mistral's own launch video thumbnail for Voxtral 3.1, posted on X on 21 December 2026.*

Mistral released **Voxtral 3.1** on **December 21, 2026**, as a public preview across the Mistral API and AI Studio. It is a point release of the October Voxtral 3 family, not a new lineup: four audio models, the same four price points, a few more languages and controls.

If you are searching for **Voxtral 3.1 API pricing**, nothing moved. Transcription starts at **$0.0035 per minute** (about $0.21 per hour of audio), the flagship Small model costs **$0.004 per minute**, realtime streaming is **$0.008 per minute**, and text-to-speech stays at **$13 per million characters**.

## Voxtral 3.1 price table (official, 2026-12-22)

| Model | API model ID | Mode | Languages | Price | Per hour of audio |
|---|---|---|---|---|---|
| Voxtral Mini Transcribe 3.1 | `voxtral-mini-transcribe-3-1` | Offline files | 54 | $0.0035/min | **$0.21** |
| Voxtral Small Transcribe 3.1 | `voxtral-small-transcribe-3-1` | Offline files | 54 | $0.004/min | **$0.24** |
| Voxtral Mini Transcribe Realtime 3.1 | `voxtral-mini-transcribe-realtime-3-1` | Live stream | 46 languages and dialects | $0.008/min | **$0.48** |
| Voxtral Mini TTS 3.1 | `voxtral-mini-tts-3-1` | Text to speech | 39 languages, 50+ dialects | $13 / 1M chars | n/a |

The per-hour column is my arithmetic from the per-minute list price. At volume, **1,000 hours of recorded audio costs $210 on Mini and $240 on Small** — the flagship is only $30 more per 1,000 hours. Both offline models have a 64K-token context window, and all four are billed the same as Voxtral 3 from October 20.

## What's new in 3.1

Speech to text:

- **Multi-language candidate forcing.** You can pass 2 to 5 likely languages (`languages`) instead of one, which helps with bilingual recordings.
- **Cantonese (`yue`)** joins the language list for the offline models, which now cover **54 languages**.
- **Speaker references** on both Mini and Small: short reference clips let the model put real names on speakers instead of just "speaker 1".
- **Files up to 2 GB** on the API (1 GB in AI Studio).
- **Realtime flush**: `input_audio.flush_now` / `transcription.flush_done` returns whatever text the model is holding, on demand. Realtime covers 46 languages and dialects with sub-500ms latency and end-of-turn detection.

Text to speech:

- **39 languages** (up from "35+" for Voxtral 3), explicit language forcing, and **voice localization** (`voice_locale`) that makes a professionally cloned voice sound native in another language.
- **43 preset voices** (seven new), pause tags (`[pause]`, `[pause=long]`), an `expressiveness` dial from 1.0 to 4.0, and `phoneme_hints` for names and brand terms in realtime sessions.
- Voice cloning reference clips are capped at **30 seconds**.

## Two leaderboards, two different stories

Mistral's launch thread quotes benchmarks, and the two public boards you can actually check do not agree — which says more about the boards than about the model.

![Mistral Docs model card for Voxtral Small Transcribe 3.1 showing 54 languages and its feature list](../../../assets/images/blog/voxtral-3-1-api-pricing-2.png)

*Mistral Docs model card for Voxtral Small Transcribe 3.1, captured 2026-12-22.*

- **DAIS-2 (David AI, multilingual ASR, 21 languages):** Voxtral Small Transcribe 3.1 ranks **#3**, Mini 3.1 ranks **#4**. Small 3.1 makes 45% fewer transcription errors than Small 3.0, and Mini 3.1 makes 42% fewer than Mini 3.0. Small 3.1 is #1 in Bengali and #2 in French, Hindi, Marathi, Spanish and Tagalog; Mini 3.1 ranks #1 on speaker-counting accuracy.
- **Artificial Analysis (speech-to-text, non-streaming, AA-WER):** ElevenLabs **Scribe v3 sits at 1.87%** and ranks #2 overall, while **Voxtral Small Transcribe 3.1 is listed at 1.96%**, ranked #5. On the same board, the older **Voxtral Small Transcribe 3 is at 1.93%** — so within AA's methodology 3.1 did not move ahead of its predecessor.

Same family, opposite conclusions. If your workload is English-heavy, the AA board is the one that matches your traffic; if it spans 20+ languages, DAIS-2 is closer. Short version: test 50 to 100 clips of your own before migrating a pipeline, and don't mix numbers from two different leaderboards into one comparison.

## Four catches before you migrate

1. **The docs still point at Voxtral 3.0.** The speech-to-text overview's model-picker table lists the 3.0 models, and the file-transcription quickstart still sends `model=voxtral-mini-transcribe-3`. For 3.1 you have to type the full `-3-1` model ID yourself.
2. **This one is not open weights.** The model page lists the license as **Premier** and the status as **Public Preview** — hosted on Mistral's API and AI Studio only. The July 2025 Voxtral models were open and downloadable; 3.1 is not. Don't budget for self-hosting.
3. **Watch the upload limit.** 2 GB is the API limit; the AI Studio interface takes up to 1 GB.
4. **Price did not drop for the preview.** 3.1 and 3.0 are the same price, so you are paying for language coverage and controls, not a discount. On AA's number, 3.0 remains a perfectly reasonable default for existing pipelines.

## Calling Voxtral 3.1

The endpoint is unchanged from Voxtral 3; only the model ID is new:

```bash
curl https://api.mistral.ai/v1/audio/transcriptions \
  -H "Authorization: Bearer $MISTRAL_API_KEY" \
  -F model=voxtral-mini-transcribe-3-1 \
  -F file=@meeting.mp3
```

The response includes `text`, a `language` field, `segments` when timestamps are requested, and a `usage` block with `prompt_audio_seconds` — which is what the per-minute bill is calculated from.

## Where Poixe fits: the text half of the pipeline

Nothing about Voxtral is on Poixe AI today. As of **2026-12-22**, `GET https://api.poixe.com/v1/models` returns **188 model IDs**, and checking the Poixe price table turns up no audio, speech or transcription models at all — no Voxtral, no Whisper. If you need speech-to-text, you go to Mistral (or another ASR vendor) directly.

What Poixe does carry is the second half of most voice pipelines: the transcript still has to be summarized, structured or translated. Poixe bills most listed models at the vendor's official USD price times **0.8** (the `level_config` `2000: 0.8` column), tops up from **$5**, and speaks OpenAI-compatible at `https://api.poixe.com/v1/chat/completions`. For example, `gpt-6.3-astra` lists at $8 / $40 per million input/output officially and **$6.40 / $32.00** on Poixe, and `claude-opus-5-6` (added to the model list on 22 December) lists at $4 / $20 officially and **$3.20 / $16.00** after the 0.8 factor.

A minimal two-step setup: transcribe with Voxtral, then send the `text` field to a Poixe model:

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gpt-6.3-astra","messages":[{"role":"user","content":"Summarize this meeting transcript into action items: <paste transcript>"}]}'
```

One key for the text side, and the transcription stays on Mistral's per-minute billing where it belongs.

## Sources

- [Mistral Docs release notes: Voxtral 3.1 audio model family in Public Preview (2026-12-21)](https://docs.mistral.ai/resources/release-notes/2026-12-21-voxtral-3-1-audio-family)
- [Mistral Docs pricing: audio models](https://docs.mistral.ai/inference/pricing)
- [Voxtral Small Transcribe 3.1 model page](https://docs.mistral.ai/models/voxtral-small-transcribe-3-1) and [Voxtral Mini Transcribe 3.1](https://docs.mistral.ai/models/voxtral-mini-transcribe-3-1) (price, 64K context, Public Preview, Premier license)
- [Mistral Docs: Speech to Text overview and file-transcription quickstart](https://docs.mistral.ai/studio/audio/speech-to-text) (still listing the 3.0 model IDs)
- [David AI DAIS-2 benchmark thread on X (@withdavidai, 2026-12-22)](https://x.com/withdavidai/status/2135113640344985905)
- [Artificial Analysis: Speech to Text (ASR) leaderboard, non-streaming](https://artificialanalysis.ai/speech-to-text/non-streaming)
- [Mistral on X: Voxtral 3.1 launch thread (2026-12-21)](https://x.com/MistralAI/status/2135110060615356871)
- [Poixe AI model list](https://api.poixe.com/v1/models) and `https://backend.poixe.com/api/tool/price_v2` (both queried 2026-12-22), [Poixe pricing](https://poixe.com/pricing)
