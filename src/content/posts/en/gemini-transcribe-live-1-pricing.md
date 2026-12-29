---
title: "Gemini Transcribe Live 1 API pricing: $2.50 in, $15 out, about $0.38 per audio hour (December 2026)"
pubDatetime: 2026-12-29T05:20:00Z
modDatetime: 2026-12-29T05:20:00Z
description: "Gemini Transcribe Live 1 is Google's streaming speech-to-text model on the Live API. Official rates are $2.50 per 1M audio input tokens and $15 per 1M text output tokens, which works out to $0.0064 per minute, $0.38 per audio hour and $6.40 per 1,000 minutes — exactly twice the batch Gemini Transcribe 1. Per-minute math, the 10-minute session cap, and how it compares with Cohere Transcribe 2 and Deepgram Nova-3."
tags: [gemini, speech-to-text, api-pricing, google, transcription]
draft: false
ogImage: "../../../assets/images/blog/gemini-transcribe-live-1-pricing-cover.jpg"
---

![Gemini Transcribe Live 1 and Gemini Transcribe 1 official header from Google](../../../assets/images/blog/gemini-transcribe-live-1-pricing-cover.jpg)

*Google's own title card for the December 10 launch of Gemini Transcribe Live 1 and Gemini Transcribe 1.*

Google shipped two speech-to-text models on December 10, 2026: **Gemini Transcribe Live 1** for streaming audio on the Live API, and **Gemini Transcribe 1** for batch files up to eight hours. Both are billed per token, and the streaming model costs exactly **twice** the batch one. Here is what that means per minute, per hour and per 1,000 minutes, plus the limits that bite before the price does.

## Gemini Transcribe Live 1 price

Official numbers from the Gemini API pricing page, checked 2026-12-29:

| | Free tier | Paid tier (per 1M tokens) |
|---|---|---|
| Audio input | Free of charge | **$2.50** (or $0.0038/min) |
| Text output | Free of charge | **$15.00** (or $0.0026/min) |
| Context caching | — | Not supported |
| Used to improve Google products | Yes | No |

Google's own estimate assumes 25 audio tokens per second on the input and 175 text tokens per minute on the output. Run that arithmetic yourself:

- Input: 25 tokens/s × 60 = 1,500 tokens/min → $2.50 × 1,500 / 1,000,000 = **$0.00375/min**
- Output: 175 tokens/min → $15 × 175 / 1,000,000 = **$0.002625/min**
- Total: **$0.00638/min**, which rounds to Google's **$0.0064/min ≈ $0.38 per audio hour**

At volume that is **$6.38 per 1,000 minutes** and **$382.50 per 1,000 hours** of audio.

## Live vs batch vs everyone else

The same 25 audio tokens/s and 175 text tokens/min assumptions, applied to list prices on 2026-12-29:

| Model | Mode | Per minute | Per audio hour | Per 1,000 min |
|---|---|---|---|---|
| Gemini Transcribe Live 1 | streaming | $0.0064 | **$0.38** | $6.38 |
| Gemini Transcribe 1 | batch, 8h files | $0.0032 | **$0.19** | $3.19 |
| Gemini 3.5 Transcribe Live (previous gen) | streaming | $0.0089 | $0.54 | $8.93 |
| Gemini 3.5 Transcribe (previous gen) | batch | $0.0051 | $0.31 | $5.10 |
| Cohere Transcribe 2 (via OpenRouter) | batch | $0.0015 | $0.09 | $1.50 |
| Deepgram Nova-3 streaming (promo) | streaming | $0.0048 | $0.29 | $4.80 |
| Deepgram Flux STT English (promo) | streaming | $0.0065 | $0.39 | $6.50 |

Three things fall out of that table:

1. **Streaming costs exactly 2× batch** at Google ($0.00638 vs $0.00319 per minute), and Live 1 is 40% cheaper than the 3.5 streaming model it replaces.
2. **Cohere Transcribe 2 is 4.25× cheaper per hour** — but it is batch-only, 14 languages, no streaming.
3. **Deepgram's promo streaming rate ($0.29/hr) undercuts Live 1 by about a quarter**, and Flux STT English lands at $0.39/hr, a hair above Google. Deepgram's promo rates are marked "(was $0.0077)" for Nova-3; the list price would be $0.46/hr. Add-ons are extra: keyterm prompting $0.0013/min, streaming speaker diarization $0.0020/min — so Nova-3 streaming with both is $0.0081/min, or $0.49/hr.

![Gemini Transcribe Live 1 pricing section on the Google AI Studio pricing page, captured 2026-12-29](../../../assets/images/blog/gemini-transcribe-live-1-pricing-2.png)

*The pricing section on aistudio.google.com/docs/pricing, captured 2026-12-29.*

## The limits that matter more than the price

The model page lists hard caps, and two of them shape any production design:

- **10 minutes per continuous streaming session.** A live caption pipeline needs to reconnect every 10 minutes — six sessions per hour, 144 per day for an always-on stream. The 10-minute session costs about $0.064.
- **32,768 input tokens**, which at 25 tokens/s is 1,310 seconds (21.8 minutes) of audio. The 10-minute session cap binds first.
- **8,192 output tokens** per response, which is not a practical limit at 175 text tokens/min.
- **No speaker diarization, no word-level timestamps.** Those live on the batch model: `gemini-transcribe-1` handles up to 8 hours per request, 1M input tokens, word timestamps, and up to 8 speakers — but diarization is only supported on recordings under 15 minutes.
- **No context caching, function calling, Batch API, Flex or Priority inference.** Rate limits are token-per-minute only: 50,000 TPM on the free tier, 200,000 on Tier 1, 1,000,000 on Tier 2; RPM and RPD are "not set".
- **No shutdown date** for `gemini-3.5-transcribe-live` yet, but Google's deprecations page lists August 2026 as its retirement window and points to `gemini-transcribe-live-1` as the replacement.

## What you actually get for streaming

- 88 languages, automatic language detection (`language_codes: []`) including code-switching, or a BCP-47 hint such as `["es-ES"]`.
- 8 kHz and 16 kHz raw 16-bit PCM, which is why Google pitches 8 kHz telephony and call-centre audio.
- Up to **1,000 custom vocabulary terms** (`custom_vocabulary`) for brand names, drug names and account codes.
- **Smart transcription** via `input_audio_transcription.mode`: `VERBATIM` (default, keeps "um", repetitions, false starts) or `SMART` (removes disfluencies, formats lists and numbers, fixes casing).
- **Voice editing** on by default in `SMART` mode: spoken instructions rewrite the transcript, and you can seed it with existing text via `source_text` (up to 64 KiB).

One integration trap: in `SMART` mode, `server_content.input_transcription.text` returns the **cumulative transcript for the whole session** on every turn, not a delta. Clients must replace their buffer instead of appending, or every earlier turn gets duplicated. That is written in the Live transcription guide, and it is the first bug you will hit.

## How to cut the bill

- **Hybrid.** Stream with Live 1 for captions ($0.38/hr), then run the saved audio through batch Transcribe 1 for a word-timestamped archive ($0.19/hr) — **$0.57 per audio hour**, or $573.75 per 1,000 hours.
- **Use batch when the transcript can wait.** Half the price for the same token structure, plus diarization and timestamps.
- **Take the free tier only for tests.** Free-tier content is used to improve Google's products; the paid tier is not.
- **Post-process elsewhere.** Poixe's `/v1/models` listed 188 IDs on 2026-12-29 and none of them is an audio model, so transcription stays with Google, Cohere or Deepgram. Summarising the transcript is still cheap on a text relay: one hour of English speech (~9,000 words, ~12,000 tokens) summarised with `gpt-6-luna` on Poixe at the 8 折 rate ($0.08 in / $0.40 out per 1M) costs roughly **$0.0014** — about 0.35% of the $0.38 transcription hour.

## So what

Gemini Transcribe Live 1 is a clean per-token product: **$2.50/M in, $15/M out, $0.38 per audio hour**, exactly 2× its batch sibling. If you need streaming with a huge language list, custom vocabulary and spoken editing, it is priced in the same band as Deepgram's promo rates. If you need diarization, word timestamps or the lowest price per hour, use the batch model or Cohere — and remember the 10-minute session ceiling before you architect around it.

## Sources

- [Gemini Transcribe Live 1 — model page: limits, capabilities, pricing](https://aistudio.google.com/docs/models/gemini-transcribe-live-1)
- [Gemini API pricing — Gemini Transcribe Live 1 and Gemini Transcribe 1 tables](https://aistudio.google.com/docs/pricing)
- [Live transcription with Gemini Live API — WebSocket setup, VAD, SMART mode, voice editing](https://aistudio.google.com/docs/live-api/live-transcribe)
- [Gemini API rate limits — gemini-transcribe-live-1 TPM by tier](https://aistudio.google.com/docs/rate-limits)
- [Gemini API deprecations — gemini-3.5-transcribe-live replacement](https://aistudio.google.com/docs/deprecations)
- [Introducing Gemini Transcribe Live 1 and Gemini Transcribe 1 — Google blog, 2026-12-10](https://blog.google/innovation-and-ai/models-and-research/gemini-models/gemini-transcribe-1/)
- [Deepgram pricing — streaming STT, promo rates, add-ons](https://deepgram.com/pricing)
- [Cohere Transcribe 2 API price — Poixe AI Blog, 2026-12-29](https://poixeai.github.io/blog/posts/en/cohere-transcribe-2-api-price/)
- [Poixe AI pricing](https://poixe.com/pricing) · `/v1/models` (188 IDs, no audio models) and `price_v2` checked 2026-12-29
