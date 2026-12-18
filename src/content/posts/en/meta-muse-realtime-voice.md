---
title: "Meta's Muse Realtime Voice costs $0.02 a minute: what Meta Model API bills, and how it compares with GPT-Live and Gemini Live"
pubDatetime: 2026-12-18T01:10:00Z
modDatetime: 2026-12-18T01:10:00Z
description: "Muse Realtime Voice opened on Meta Model API on December 17, 2026 at $0.02 per minute of connected session time — silence included, no standby rate. How the session meter works, the limits to design around, and the per-hour maths against OpenAI GPT-Live and Gemini Live 1."
tags: [meta, voice-agents, realtime-api, api-pricing, gemini]
draft: false
ogImage: "../../../assets/images/blog/meta-muse-realtime-voice-cover.png"
---

![Meta Muse Realtime Voice launch image](../../../assets/images/blog/meta-muse-realtime-voice-cover.png)

*Meta's launch image for Muse Realtime Voice (dev.meta.ai, December 17, 2026).*

On December 17, 2026, Meta put a speech-to-speech model on its Meta Model API: **Muse Realtime Voice** (`muse-realtime-voice-1.0`), a WebSocket model at `wss://api.meta.ai/v1/voice/realtime` that holds a spoken conversation and hands the actual work off to an agent or a second model. The headline number is the price: **$0.02 per minute** of session time, metered per second from the handshake to the socket close.

That price tag is unusually simple for voice, and also easy to misread — the meter runs while nobody is talking. Here is what Meta actually bills, what the session limits are, and how it stacks up against OpenAI's GPT-Live and Google's Gemini Live 1.

## What Muse Realtime Voice does

The model is a speech layer for an agent you already run. It handles turn-taking and conversation itself (over 200 voices, 11 languages: English, French, German, Spanish, Portuguese, Italian, Mandarin, Japanese, Korean, Hindi, Malay), and when a request needs a lookup, reasoning or an action it **delegates**.

Two delegation modes:

- **Client-side** — the voice model hands the request to your own agent; your tools, policies and workflow stay where they are.
- **Server-side** — you give a Muse model your tools through the Responses API, and it does the work while the voice model keeps talking. Tools include function tools your app runs and `web_search`, which the Muse model runs itself.

Delegation is off unless `session.delegation` is set in the handshake — without it the model answers from its own knowledge and cannot look anything up. Delegated work runs in the background and the voice model delivers the result in its own words on a later turn. Transcripts of both sides arrive as events.

## What the meter actually charges

| Item | Price |
|---|---|
| Session time | $0.02 per minute, metered per second, handshake → socket close |
| Silence | Billed at the same rate (no standby price) |
| Server-side delegation | Muse model tokens at that model's rates |
| Web search (server-side) | $2.50 per 1,000 queries |
| Muse Voice Transcribe (batch speech-to-text) | $0.18 per hour of audio |

A connected hour is **$1.20**, a 10-minute session is $0.20. For comparison, Meta's own transcription model costs $0.18 per hour — realtime speech costs about 6.7x more than transcribing the same audio, which is the premium for holding a live conversation.

Delegation adds tokens on top, at the chosen Muse model's list prices: Muse Spark is $1.25 input / $4.25 output per 1M tokens, Muse Ember 1.1 is $0.07 / $0.35, Muse Wonder is $4.00 / $20.00. A single 300K-input + 4K-output delegation call on Muse Spark is $0.392 — small next to a long session, large next to a short one.

## Limits to design around

The docs list hard session limits that matter more than the price for production apps:

- **60 minutes per session**, then the server closes the socket with code `1008`.
- **No resume token** — to go past an hour you open a new session and pass recent turns or a summary in `session.preseeded_history`.
- **Idle drop**: if your client sends nothing for about two minutes the connection closes without a close frame. Send silence while the user is quiet — it is billed anyway.
- **Real-time audio only**: sending audio much faster than real time (e.g. a whole recording) closes the session.
- **Handshake within 30 seconds** of connecting.
- Context limits: `session.instructions` 16,384 tokens, `session.delegation_instructions` 4,096, `session.preseeded_history` 8,192, text in one item 1,024 tokens.

## How it compares with GPT-Live and Gemini Live

| Voice product | How it is billed | Rate | 60 minutes connected |
|---|---|---|---|
| Meta Muse Realtime Voice | Per second of session time | $0.02 / min (silence included) | $1.20 |
| OpenAI GPT-Live 1.1 | Per second, two rates | $0.05 / min active, $0.02 / min standby | $3.00 active, $1.20 standby |
| Google Gemini Live 1 | Per minute of audio (token rates) | $0.005 / min audio in + $0.018 / min audio out | ~$1.38 |

A few caveats on that table. OpenAI's GPT-Live bills the backend model and tools separately, and its token-billed GPT-Realtime line (gpt-realtime-2.1 at $32 input / $64 output per 1M audio tokens) is a different product from GPT-Live's per-minute meter. Gemini Live 1 is billed per audio token ($3.00 per 1M in, $12.00 per 1M out, which Google also quotes as $0.005 and $0.018 per minute), supports 70+ languages and 2,000+ preset voices, and has a free tier. Meta's model has 200+ voices, 11 languages and no free tier listed.

The interesting difference is not the headline rate but the shape of the meter. OpenAI charges less for standby than for active generation; Meta charges one flat rate whether the user is talking, the agent is talking or nobody is. In a 10-minute session with 3 active minutes, GPT-Live comes to $0.29 (3 × $0.05 + 7 × $0.02) while Meta's flat meter stays at $0.20 — Meta wins on talk-heavy sessions, GPT-Live wins on long silent ones. If your client can close the socket promptly when a conversation ends, Meta's simple meter is the cheaper default.

## Wiring a brain to the voice layer

Because Muse Realtime Voice only holds the conversation, the reasoning model is a separate line item — and a separate choice. With client-side delegation you call the model yourself, so any OpenAI-compatible or Responses-compatible backend works. Poixe AI, for example, exposes Responses at `https://api.poixe.com/v1/responses` (base `https://api.poixe.com/v1`) plus Chat Completions, Anthropic Messages and Gemini Content, 185 models as of December 18 and a flat 8 折 off official list prices.

Cost of a 300K-input + 4K-output delegation call:

| Brain | Official | Poixe at 8 折 |
|---|---|---|
| Muse Spark (Meta, list) | $0.392 | not sold on Poixe |
| gpt-6-luna (long-context tier) | $0.063 | $0.050 |
| gemini-3.7-flash | $0.24 | $0.19 |

One honest caveat: Poixe AI does not resell realtime audio — its 185 models are text and image. The voice minute is always billed by Meta; only the thinking behind it can come from a relay. Meta also confirms on its pricing page that Muse Wonder, Muse Spark and Muse Ember 1.1 have no long-context premium, which keeps delegation maths predictable.

Finally, availability: Meta Model API is not served in every region. Requests from our network got a "Not available in your region" page on December 18, 2026, so check coverage and latency from your own deployment before designing around it.

## Sources

- Meta Model API — Speech to speech with Muse Realtime Voice (session flow, limits, pricing): https://dev.meta.ai/docs/muse-realtime-voice
- Meta Model API — Pricing and rate limits (session time, Muse model token prices, web search, transcription): https://dev.meta.ai/docs/pricing-rate-limits
- Meta — Introducing Muse Realtime Voice (December 17, 2026): https://dev.meta.ai/resources/blog/introducing-muse-realtime-voice
- Meta Model API overview (model ID, endpoint): https://dev.meta.ai/docs/overview
- OpenAI API pricing — GPT-Live per-minute rates and GPT-Realtime audio token rates: https://developers.openai.com/api/docs/pricing
- Google Gemini Developer API pricing — Gemini Live 1 audio pricing: https://ai.google.dev/gemini-api/docs/pricing
- Poixe docs — pricing logic (official fee, then platform discount): https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe model list: https://api.poixe.com/v1/models (185 models, checked 2026-12-18)
