---
title: "Cheapest speech-to-text API in December 2026: $0.04, $0.19 and $0.29 an hour, compared"
pubDatetime: 2026-12-26T01:12:00Z
modDatetime: 2026-12-26T01:12:00Z
description: "Per-hour prices for Groq Whisper, Gemini Transcribe 1, OpenAI's transcription models, Deepgram Nova-3 and Soniox, all converted from their own pricing pages on 2026-12-26, plus the add-ons that quietly change the bill."
tags: [speech-to-text, api-pricing, gemini, whisper]
draft: false
ogImage: "../../../assets/images/blog/cheapest-speech-to-text-api-2026-cover.png"
---

![Gemini Transcribe 1 pricing table on Google AI Studio, captured 2026-12-26](../../../assets/images/blog/cheapest-speech-to-text-api-2026-cover.png)

*Google AI Studio's pricing block for `gemini-transcribe-1`, captured 2026-12-26: $1.25 per 1M audio input tokens, $7.50 per 1M text output tokens, "approximately $0.0032 per min ($0.19 per hour)".*

Speech-to-text is the one API category where vendors refuse to speak the same language. Groq quotes dollars per hour. Deepgram quotes cents per minute. OpenAI quotes cents per minute too, but calls it "transcription". Google quotes per million tokens and then, in a footnote, converts them to a per-minute estimate for you. Soniox quotes tokens and says "about $0.10/hour" in the same breath.

So here is the whole list converted to one unit — US dollars per hour of audio — using each vendor's own pricing page, read on **2026-12-26**. No rounded-up claims, no affiliate numbers.

## The per-hour price table

| Provider and model | List price as published | ≈ per hour |
|---|---|---|
| Groq `whisper-large-v3-turbo` | $0.04 / hour | **$0.04** |
| Soniox async (file) | tokens, "about $0.10/hour" | **$0.10** |
| Groq `whisper-large-v3` | $0.111 / hour | **$0.111** |
| Soniox real-time | tokens, "about $0.12/hour" | **$0.12** |
| OpenAI `gpt-4o-mini-transcribe` | $0.003 / minute | **$0.18** |
| Gemini Transcribe 1 | $1.25 in / $7.50 out per 1M tokens | **$0.19** |
| OpenAI `gpt-transcribe` | $0.0045 / minute | **$0.27** |
| Deepgram Nova-3 Monolingual (promo) | $0.0048 / minute (list $0.0077) | **$0.29** |
| OpenAI `gpt-4o-transcribe`, Whisper | $0.006 / minute | **$0.36** |
| Gemini Transcribe Live 1 | $2.50 in / $15 out per 1M tokens | **$0.38** |
| Deepgram Flux STT English | $0.0065 / minute | **$0.39** |
| OpenAI `gpt-live-transcribe` | $0.017 / minute | **$1.02** |

Groq's own docs publish the trade-off next to the price: `whisper-large-v3-turbo` is $0.04/hour with a listed word error rate of 12% and no translation support; `whisper-large-v3` is $0.111/hour at 10.3% WER and translates. Deepgram's promo rates are labelled "was" prices on the pricing page, so plan on $0.0077/minute ($0.46/hour) if the promotion ends.

## Why Gemini's number moves

Google bills `gemini-transcribe-1` per token, not per second, and the footnote on its model page does the conversion: **25 audio tokens per second** for input and **175 text tokens per minute** for output. That yields roughly $0.0032 per minute, or $0.19 per hour.

Run an actual 8-hour recording through that arithmetic:

- Audio input: 8 h × 3,600 s × 25 tokens = **720,000 audio tokens** → $0.90
- Text output: 480 min × 175 tokens = **84,000 text tokens** → $0.63
- Total: **≈ $1.53** for eight hours of audio

The same eight hours on Groq's turbo Whisper is $0.32, on OpenAI's `gpt-4o-transcribe` $2.88, and on `gpt-live-transcribe` $8.16. The token model is not a trick; it just makes the bill depend on how much someone talks.

Gemini Transcribe 1 also replaced `gemini-3.5-transcribe` at the same request schema. The old model's published rates were $2.00/$12.00 per million — about $0.0051 per minute, or $0.31 an hour — so the new one is roughly a third cheaper (Google's changelog puts the paid-tier cut at 37%). For live streaming, Transcribe Live 1 is $2.50/$15.00, about $0.38 an hour, against $0.54 for the model it replaces.

## What actually changes the bill

**1. Add-ons.** Deepgram's base rate is $0.0048/minute, but speaker diarization adds $0.0020/minute ($0.12/hour), keyterm prompting $0.0013/minute, entity detection $0.0017/minute, redaction $0.0020/minute. A Nova-3 job with diarization is an $0.41/hour job, not a $0.29/hour job. Soniox folds diarization, language ID and formatting into its hourly rate. Gemini includes diarization and word timestamps at no extra charge, but only on recordings up to 15 minutes when diarization is on.

**2. Feature limits that force a split.** Gemini Transcribe 1 takes up to 8 hours per request with word-level timestamps, up to 1,000 custom vocabulary terms, 93 languages, and 1,048,576 input / 262,144 output token limits. Turn diarization on and the ceiling drops to 15 minutes — long interviews become chunked jobs. Its Live sibling is a 10-minute WebSocket session with 8 kHz/16 kHz PCM input and no diarization or timestamps at all; you reconnect for longer calls.

**3. Free tiers have different fine print.** Gemini's table marks free-tier usage "Used to improve our products: Yes" and the paid tier "No". Deepgram hands new accounts $200 of credit with no card required. Groq's free tier caps uploads at 25 MB, 100 MB on the developer tier.

## Which one to pick

- **Podcasts, meetings, long files, many languages:** Gemini Transcribe 1 at about $0.19/hour. 8-hour single request, timestamps, 1,000 custom terms, no add-on maths.
- **Pure price on English batch jobs:** Groq `whisper-large-v3-turbo` at $0.04/hour, or Soniox at roughly $0.10/hour if you also want diarization and translation in the same call.
- **Live voice agents:** Gemini Transcribe Live 1 ($0.38/hour, 88 languages) or Deepgram Flux ($0.39/hour for English) if you already buy Deepgram's add-ons.
- **You need a human-readable speaker split on long recordings:** Soniox (included) beats Deepgram's $0.12/hour diarization surcharge.

## After the transcript: the cheap part

The transcript is rarely the deliverable. Usually it gets summarized, tagged, translated or turned into action items — which is a text-model job, and that is where a gateway matters more than the per-hour rate. Poixe AI exposes an OpenAI-compatible endpoint at `https://api.poixe.com/v1` (188 model IDs returned by `/v1/models` on 2026-12-26), bills official vendor prices at **8.0 折** (20% off list), and starts at a **$5** minimum top-up. Sending a 90-minute transcript summary through a small model costs less than the transcription itself.

## FAQ

**Is Gemini Transcribe 1 free?** There is a free tier with no charge for input or output, but Google marks free-tier content as used to improve its products; the paid tier is not.

**Why is Groq so much cheaper than everyone?** It serves open Whisper checkpoints, so there is no proprietary model to amortize. The price difference shows in the published WER: 12% for turbo, 10.3% for `whisper-large-v3`, against the ~2–5% range newer models advertise.

**What is the cheapest streaming option?** Soniox real-time at about $0.12/hour, then Gemini Transcribe Live 1 at $0.38 and Deepgram Flux at $0.39.

**Can I upload an 8-hour file anywhere else?** Gemini Transcribe 1 is the only one of these that documents an 8-hour single request. Everything else wants chunks or a 25–100 MB upload cap.

## Sources

- Google AI Studio, Gemini Transcribe 1 model page and pricing: https://aistudio.google.com/docs/models/gemini-transcribe-1
- Google AI Studio, Gemini Transcribe Live 1: https://aistudio.google.com/docs/models/gemini-transcribe-live-1
- Groq docs, Speech to Text (model table with cost per hour, WER, file limits): https://console.groq.com/docs/speech-to-text
- OpenAI API pricing (per-minute transcription rates): https://developers.openai.com/api/docs/pricing
- Deepgram pricing (Nova-3, Flux, add-ons): https://deepgram.com/pricing
- Soniox pricing (token rates, per-hour equivalents): https://soniox.com/pricing
- Poixe AI models and pricing: https://api.poixe.com/v1/models · https://poixe.com/pricing
