---
title: "TTS API pricing in January 2027: Gemini 3.8 Flash TTS doubles on January 1, OpenAI's TTS models die on January 6, and what a minute of speech costs (December 2026)"
pubDatetime: 2026-12-30T12:25:00Z
modDatetime: 2026-12-30T12:25:00Z
description: "Google's Gemini 3.8 Flash TTS goes from $0.50/$9 to $1/$18 per million tokens on January 1, 2027, and tts-1, tts-1-hd and gpt-4o-mini-tts stop working on January 6. Cost per minute of audio across Gemini, OpenAI, Deepgram, ElevenLabs and Qwen-Audio-4 — and why Chinese is several times cheaper per minute on per-character billing."
tags: [tts, api-pricing, gemini, openai, speech]
draft: false
ogImage: "../../../assets/images/blog/tts-api-pricing-january-2027-cover.png"
---

![Google AI Studio pricing page, Gemini 3.8 Flash TTS, captured 2026-12-30](../../../assets/images/blog/tts-api-pricing-january-2027-cover.png)

*Google AI Studio's pricing page on 30 December 2026: `gemini-3.8-flash-tts` is $0.50 text / $9.00 audio per million tokens through 31 December, then $1.00 / $18.00. The footnote gives the conversion: 25 audio tokens per second.*

If you ship text-to-speech on an API, two dates land in the next week. On **January 1, 2027** Google's promotional TTS price ends and `gemini-3.8-flash-tts` doubles. On **January 6, 2027** OpenAI shuts down `tts-1`, `tts-1-hd` and `gpt-4o-mini-tts`. After that, the cheap-sounding per-character rates on Deepgram and ElevenLabs become the baseline — and the vendor that looked cheapest per second is not necessarily cheapest per minute of Chinese.

## January 1: Gemini 3.8 Flash TTS doubles

`gemini-3.8-flash-tts` has been on Google's price list since its 22 September 2026 release. The paid-tier numbers per million tokens, copied from the pricing page on 30 December 2026:

| `gemini-3.8-flash-tts` (Standard) | Through Dec 31, 2026 | From Jan 1, 2027 |
|---|---|---|
| Text input | $0.50 | **$1.00** |
| Audio output | $9.00 | **$18.00** |
| Google's per-10-second equivalent | $0.00225 | **$0.0045** |
| Batch / Flex (text, audio) | $0.25 / $4.50 | $0.50 / $9.00 |
| Priority (text, audio) | $0.90 / $16.20 | $1.80 / $32.40 |
| Free tier | Free of charge | Free of charge |

The smaller sibling moves on the same schedule: `gemini-3.8-flash-lite-tts` is **$0.50 / $6.00** through 31 December and **$1.00 / $12.00** from 1 January ($0.0015 → $0.003 per 10 seconds of audio). The free tier is still listed as "Free of charge" — with one line that matters: on the free tier, Google's page says your data is "Used to improve our products: Yes"; the paid tier says "No".

Google's footnote fixes the arithmetic: **audio tokens correspond to 25 tokens per second**, so a minute of output is 1,500 tokens. At $9 per million that is $0.0135 a minute today and $0.027 from January 1. The cost depends on the audio length, not on the language or the character count.

## January 6: OpenAI's TTS models stop

OpenAI's deprecations page marks `tts-1`, `tts-1-hd` and `gpt-4o-mini-tts` (including the 2025-03-20 and 2025-12-15 snapshots) as deprecated since 1 October 2026, with a shutdown date of **6 January 2027** and a single recommended replacement: `gpt-realtime-2.1-mini`. Today's list prices are $15 per million characters for `tts-1`, $30 for `tts-1-hd`, and for `gpt-4o-mini-tts` $0.60 per million text tokens in plus $12 per million audio tokens out.

The replacement is a realtime model, not a one-shot TTS endpoint: audio on `gpt-realtime-2.1-mini` is $10 in / $20 out per million tokens (cached audio $0.30), text $0.60 / $2.40. Budget a migration test rather than a URL swap.

One more date: Google retires `gemini-3.1-flash-tts-preview`, `gemini-2.5-flash-preview-tts` and `gemini-2.5-pro-preview-tts` on **30 January 2027**, pointing all three at the 3.8 TTS pair.

## What a minute of speech actually costs

Gemini's numbers come straight from Google's 25 tokens/second; per-character vendors are converted at **900 characters ≈ 1 minute of English** (150 words × 6 characters — treat it as an estimate, not a guarantee).

| Provider / model | Billing unit | List price | ≈ per minute (EN) | After Jan 1 |
|---|---|---|---|---|
| Gemini 3.8 Flash TTS | 1M audio tokens | $9.00 | $0.0135 | **$0.027** |
| Gemini 3.8 Flash-Lite TTS | 1M audio tokens | $6.00 | $0.009 | **$0.018** |
| OpenAI `tts-1` (ends Jan 6) | 1M characters | $15.00 | $0.0135 | — |
| OpenAI `tts-1-hd` (ends Jan 6) | 1M characters | $30.00 | $0.027 | — |
| Deepgram Aura-1 | 1k characters | $0.0150 | $0.0135 | unchanged |
| Deepgram Aura-2 | 1k characters | $0.030 | $0.027 | unchanged |
| Deepgram Flux TTS | 1k characters | $0.0450 | $0.0405 | unchanged |
| ElevenLabs Starter, Eleven v4/v3 (1 credit/char) | $6/mo for 30k credits | ~$0.20/1k chars | $0.18 | unchanged |
| ElevenLabs Starter, Flash/Turbo (0.5 credit/char) | same credits | ~$0.10/1k chars | $0.09 | unchanged |
| Qwen-Audio-4-TTS | price not published | — | — | — |
| mili-tts | self-hosted, 5.1 MB | $0 + your GPU | — | — |

![ElevenLabs pricing page, December 2026: Free 10k, Starter 30k, Creator 121k, Pro 600k credits per month](../../../assets/images/blog/tts-api-pricing-january-2027-2.png)

*ElevenLabs' pricing page on 30 December 2026. Its FAQ says API calls on Eleven v4, v3 and Multilingual v2 cost 1 credit per character; Turbo, Flash and v3 Conversational cost 0.5.*

For English, the field is tighter than the price tags suggest: `gemini-3.8-flash-tts` today, `tts-1`, `Aura-1` and ElevenLabs' Flash tier all land between $0.009 and $0.09 a minute. After the two January dates, Gemini Flash-Lite at $0.018 beats Aura-2 ($0.027) and matches `tts-1`'s old $0.0135 closely, but Deepgram's Aura-1 stays at $0.0135 — cheap, and no longer a category below everyone else.

## Chinese is a different bill on per-character vendors

Chinese is spoken at roughly **250 characters a minute**, not 900, so per-character meters run about a third of the English rate. At 250 characters per minute:

| Model | Chinese cost per minute |
|---|---|
| Gemini 3.8 Flash-Lite TTS | $0.009 → **$0.018** (audio length, not characters) |
| OpenAI `tts-1` (until Jan 6) | $0.0038 |
| Deepgram Aura-1 | $0.0038 |
| Deepgram Aura-2 | $0.0075 |
| Deepgram Flux TTS | $0.0113 |
| ElevenLabs Starter, Eleven v4 | $0.05 |

Read the first row carefully: Gemini bills 25 audio tokens per second regardless of language, so a minute of Mandarin costs the same as a minute of English. Once OpenAI's `tts-1` goes away on January 6, a Mandarin workload that used to cost $0.0038 a minute on `tts-1` is cheapest on **Deepgram Aura-1 ($0.0038)** or **Aura-2 ($0.0075)** — 2x to 5x below Gemini Flash-Lite at $0.018. The opposite is true for long English narration, where Gemini's $0.0135 (rising to $0.027) competes directly with `tts-1-hd` and Aura-2.

Two more options on the list: Alibaba's **Qwen-Audio-4-TTS**, which tops Artificial Analysis' TTS leaderboard as of 30 December 2026 but has no published per-token price yet, and **mili-tts**, a 5.1 MB offline Chinese TTS with no API and no per-minute fee. If you need a vendor-neutral gateway, Poixe AI's `/v1/models` returned 188 IDs on 30 December 2026 and none of them are speech models, so TTS stays a second contract.

## Sources

- Google AI Studio, [Gemini Developer API pricing](https://ai.google.dev/gemini-api/docs/pricing) (accessed 2026-12-30; TTS sections, 25 audio tokens/second footnote)
- Google AI Studio, [Model deprecations](https://ai.google.dev/gemini-api/docs/deprecations) (accessed 2026-12-30; TTS preview shutdowns on 2027-01-30)
- OpenAI, [Pricing](https://developers.openai.com/api/docs/pricing.md) and [Deprecations](https://developers.openai.com/api/docs/deprecations.md) (accessed 2026-12-30)
- Deepgram, [Pricing](https://deepgram.com/pricing) (accessed 2026-12-30; text-to-speech rates per 1,000 characters)
- ElevenLabs, [Pricing](https://elevenlabs.io/pricing) (accessed 2026-12-30; plan credits and credit-per-character FAQ)
- Poixe AI, [`/v1/models`](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing) (pulled 2026-12-30; 188 IDs, 8.0 折, $5 minimum top-up)
