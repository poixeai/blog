---
title: "Cohere Transcribe 2 API price: $1.50 per 1,000 minutes, 2.29% AA-WER — the first independent numbers (December 2026)"
pubDatetime: 2026-12-29T04:20:00Z
modDatetime: 2026-12-29T04:20:00Z
description: "Cohere put Transcribe 2 and Transcribe 2 Nano on Hugging Face under Apache 2.0 on December 7, and Artificial Analysis added independent scores on December 28: 2.29% AA-WER, #2 among open-weight speech models, 0.12 points behind a model with 12x the parameters. Price, speed, limits, and the one number Cohere and AA disagree on."
tags: [cohere, speech-to-text, api-pricing, open-weights, transcription]
draft: false
ogImage: "../../../assets/images/blog/cohere-transcribe-2-api-price-cover.jpg"
---

![Cohere's launch graphic for Transcribe 2](../../../assets/images/blog/cohere-transcribe-2-api-price-cover.jpg)

*Cohere's own launch art for Transcribe 2. The weights are on Hugging Face under Apache 2.0.*

Speech-to-text had a quiet price collapse in 2026, and Cohere's entry is the one to price against right now. Cohere Labs released **Transcribe 2** and **Transcribe 2 Nano** as open weights on December 7 (the Hugging Face repos were created December 4), and on December 28 Artificial Analysis added the first independent error rates for both checkpoints.

## The numbers that matter

| | Cohere Transcribe 2 | Cohere Transcribe 2 Nano |
|---|---|---|
| Model ID | `cohere-transcribe-2.0` | `cohere-transcribe-2.0-nano` |
| Parameters | 2B (2.15B per AA) | 450M (456M per AA) |
| AA-WER (Dec 28) | **2.29%** | **2.80%** |
| Open-weight rank | #2 | #5 of 20 |
| Price via OpenRouter | $1.50 / 1,000 min ($0.09/hr) | $0.48 / 1,000 min (~$0.03/hr) |
| Speed (AA) | 294x real time | 376x real time |
| License | Apache 2.0 | Apache 2.0 |
| Languages | 14, includes Mandarin Chinese | same 14 |

Context for the accuracy column: the model ahead of it, SOV-Transcribe-1, scores 0.12 points better with 26.6B total parameters (4.6B active) — roughly 12x the size. Transcribe 2 also halves the error rate of the previous Cohere Transcribe (4.52%), and Nano at 456M beats Whisper Large v3 (3.93%) with under a third of the parameters. Overall, AA places Transcribe 2 14th out of 71 scored models, behind twelve proprietary APIs and that one open checkpoint.

The speed numbers come from two different harnesses and both are worth quoting: AA measured 294x / 376x real time through OpenRouter, while Cohere's own docs claim "more than 8,700x real time" for Transcribe 2 and "more than 20,000x" for Nano on a GPU-optimised inference engine. Those are not contradictory; they are different batch sizes.

## Price per 1,000 minutes, and the 4% disagreement

Cohere's blog lists $0.000025 per second of audio for Transcribe 2 and $0.00000833 for Nano. Multiply out: $0.09 and $0.03 per hour, or exactly **$1.50 and ~$0.50 per 1,000 minutes**. AA's post quotes **$1.50 and $0.48** per 1,000 minutes through OpenRouter (which routes to Cohere's API). So the full model agrees to the cent; the Nano differs by about 4%, and we don't know which side rounded. If you are budgeting Nano at volume, take $0.50.

Self-hosting is the real cost floor, because both checkpoints are Apache 2.0: 450M parameters sits in the "laptop, phone, edge device" range Cohere itself names. The API adds the 25MB-per-file convenience, not the model.

![Hugging Face model page for CohereLabs/cohere-transcribe-2.0-nano, captured 2026-12-29](../../../assets/images/blog/cohere-transcribe-2-api-price-2.png)

*The Nano model card, captured 2026-12-29: 450M parameters, Apache 2.0, 14 languages, word-level timestamps.*

## What you get, and what you don't

Both models are FastConformer encoder-decoder (rotary position embeddings, RMSNorm, SwiGLU) with a grouped-query-attention decoder, trained from scratch on 14 languages: English, French, German, Italian, Spanish, Portuguese, Greek, Dutch, Polish, Mandarin Chinese, Japanese, Korean, Vietnamese and Arabic. Output is text with optional word-level timestamps — set `response_format=verbose_json` and `timestamp_granularities[]=word`, and the docs note the timings come from the model itself, with no separate alignment model. It also does automatic language detection and has a verbatim-vs-clean transcript mode.

Calling it through Cohere's own API is one multipart request:

```bash
curl -X POST https://api.cohere.com/v2/audio/transcriptions \
  -H "Authorization: Bearer $COHERE_API_KEY" \
  -F model=cohere-transcribe-2.0 \
  -F language=auto \
  -F response_format=verbose_json \
  -F "timestamp_granularities[]=word" \
  -F file=@sample.wav
```

The limitations page is unusually blunt, and they matter more than the accuracy table: **no speaker diarization** (it does not tell you who spoke), **no custom vocabulary or keyword prompting**, **no speech translation** (it transcribes the spoken language and does not translate), and **25MB per request** — FLAC, MP3, MPEG, MPGA, OGG and WAV only. Long recordings need compressed audio or chunking.

## Where this leaves a relay

If you are already routing text models through one API key, there is a gap here: Poixe's `/v1/models` listed 188 IDs on 2026-12-29 and not one of them is an audio or transcription model (no `whisper`, no `transcribe`, no `tts`). Transcription stays with Cohere's API, OpenRouter or your own GPU.

The practical split is two hops: transcribe, then summarise the transcript with a cheap text model on the same relay. For 1,000 minutes of speech, the arithmetic is lopsided in the best way:

| 1,000 minutes of audio (≈16.7 hours) | Cost (USD) |
|---|---|
| Transcribe 2 via OpenRouter | $1.50 |
| Transcribe 2 Nano via OpenRouter | $0.48 |
| Post-processing transcript with `gpt-6-luna` on Poixe (8 折: $0.08 / $0.40 per 1M) | ~$0.02 estimated |

The estimate assumes 150 words per minute and about 1.33 tokens per word, so roughly 200,000 input tokens for 1,000 minutes; at $0.08 per million that is $0.016 for the summary prompt. The transcription line is the whole bill, and the LLM that turns it into minutes or bullets is a rounding error. Poixe's minimum top-up is $5, which covers 33,000 minutes of Nano transcription and the post-processing that goes with it.

## So what

Cohere Transcribe 2 is now the honest baseline for open-weight speech recognition: 2.29% AA-WER, 2B parameters, Apache 2.0, and a hosted price of $1.50 per 1,000 minutes (about $0.09 per hour). Pick Nano when you need speed or volume and can accept 2.80%; self-host Nano if your audio cannot leave the building; and check whether you actually need word timestamps, because the whole 25MB-per-file workflow is built around request-level transcription, not streaming.

## Sources

- [Artificial Analysis (@ArtificialAnlys) on X, 2026-12-28: AA-WER, ranks, throughput, OpenRouter pricing](https://x.com/ArtificialAnlys/status/2137424155503218836)
- [Cohere Transcribe 2 speech recognition models — Cohere docs: specs, file types, 25MB limit, timestamps](https://docs.cohere.com/docs/transcribe)
- [Create audio transcription — Cohere API reference (`/v2/audio/transcriptions`)](https://docs.cohere.com/reference/create-audio-transcription)
- [Announcing Cohere Transcribe 2 and Transcribe 2 Nano — Cohere docs changelog](https://docs.cohere.com/changelog/transcribe-2)
- [Cohere Transcribe 2: Open-Weight Speech Recognition — Cohere blog, 2026-12-07](https://cohere.com/blog/transcribe-2)
- [CohereLabs/cohere-transcribe-2.0-nano — Hugging Face model card](https://huggingface.co/CohereLabs/cohere-transcribe-2.0-nano)
- [Cohere Transcribe 2: 2.29% AA-WER, #2 Among Open Weights — orcarouter (rank counts, AA-WER composition)](https://orcarouter.ai/blog/cohere-transcribe-2-aa-wer-ranking-open-weights)
- [Poixe AI pricing](https://poixe.com/pricing) · `/v1/models` (188 IDs, no audio models) and `price_v2` checked 2026-12-29
