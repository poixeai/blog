---
title: "Gemini Live Duplex 1: Google's first full-duplex audio-video model at $0.09 a minute"
pubDatetime: 2026-12-17T06:00:00Z
modDatetime: 2026-12-17T06:00:00Z
description: "Google shipped Gemini Live 1 and Gemini Live Duplex 1 on December 16, 2026. Duplex can see, listen and talk at once, runs on the v1beta Live Interactions API, and bills by session time — $0.09 a minute audio-only."
tags: [gemini, google, model-release, pricing]
draft: false
ogImage: "../../../assets/images/blog/gemini-live-duplex-1-cover.png"
---

![Official Gemini Live 1 and Gemini Live Duplex 1 announcement visual](../../../assets/images/blog/gemini-live-duplex-1-cover.png)

*Google's announcement card for Gemini Live 1 and Gemini Live Duplex 1, published December 16, 2026. Source: blog.google.*

Google's Gemini Live family split into two models on **December 16, 2026**. **Gemini Live 1** replaces the production real-time voice model; **Gemini Live Duplex 1** is Google's first full-duplex model — it can see through your camera, listen and talk at the same time, without waiting for its turn. Both are available in Google AI Studio, both are on the free tier, and both bill differently from a normal text model.

Here is what changed, what Google measured, and what a conversation actually costs.

## What Gemini Live Duplex 1 is

"Full duplex" here is literal: the model listens while it speaks, reacts to what you show it, and can be interrupted naturally. Google says it is built on the foundation of Gemini 4 Live, with warmer voices and real-time video and screen understanding.

- **Language:** primarily optimized for English, with 2,000+ preset voices.
- **Access:** `gemini-live-duplex-1`, released on `v1beta` through the **Live Interactions API** (WebRTC and WebSocket) in AI Studio, with async tool calling and Google Search grounding.
- **Session limit:** idle or detached sessions end automatically after a 60-second `session_idle_timeout`; Google says it is not intended for always-on applications.

## Gemini Live 1: the production tier

Gemini Live 1 (`gemini-live-1`) covers **70+ languages** and 2,000+ voices on the same Live Interactions API plus the `BidiGenerateContent` interface, and it now powers Gemini Live in the mobile Gemini app. Google's headline number for it: **Tau-Bench 3.0 Voice task completion rose to 88.0%, from 79.2%** on the previous model. The docs also call out smoother narration while executing multi-step function calls and stronger multilingual task completion.

## Benchmarks Google published

Google says Gemini Live Duplex 1 debuts at **#1 on the Artificial Analysis Speech-to-Speech Index**, with Gemini Live 1 at #3, and that both lead Hume's Real-World VoiceEQ leaderboard. The company also introduced **LiveAV-Bench**, a benchmark for real-time audio-visual conversation that tests turn-taking and interruption handling while live video is streaming.

![Full-Duplex-Bench v1.5 chart showing Gemini Live Duplex 1 at 88.4% vs GPT-Live-1 at 80.1%](../../../assets/images/blog/gemini-live-duplex-1-2.webp)

*Google's Full-Duplex-Bench v1.5 chart: Gemini Live Duplex 1 (Medium) 88.4% vs GPT-Live-1 80.1%, a 4-task average. Vendor-published figure. Source: blog.google.*

Treat all of these as vendor-reported; the methodology links are on Google's blog post.

## Pricing: two completely different meters

Live 1 is billed like a token model, with audio and video converted to per-minute rates:

| Gemini Live 1 (paid tier) | Price per 1M tokens | Equivalent per minute |
|---|---|---|
| Input, text | $0.75 | — |
| Input, audio | $3.00 | $0.005 |
| Input, video at 1 FPS | $1.00 | ~$0.015 |
| Output, text | $4.50 | — |
| Output, audio | $12.00 | $0.018 |
| Cached input, text / audio / video | $0.0375 / $0.15 / $0.05 | — |

Gemini Live Duplex 1 abandons tokens for the live conversation and bills **by session time, per second**:

| Gemini Live Duplex 1 (paid tier) | Price |
|---|---|
| Session time, audio only | $0.09 per minute ($5.40/hour) |
| Session time, audio + video at 1 FPS | $0.105 per minute ($6.30/hour) |
| Session time, standby | $0.02 per minute (coming soon) |
| Thinking input (text) | $1.50 per 1M tokens |
| Thinking output, including thoughts and function calls | $7.50 per 1M tokens |
| Cached thinking input | $0.075 per 1M tokens |

Two meters run at once: the conversation is charged from connect to disconnect, **including silence while the session stays open**, while background reasoning and tool calls bill as text tokens. Google's own example: a 10-minute audio-only call costs **$0.90** in session time, plus thinking tokens. A WebRTC session that ends with no conversation is charged a 15-second minimum; WebSocket sessions bill exact seconds; failed setups cost $0.

Both models have a **free tier**, and on the free tier Google may use the content to improve its products. Both also support implicit context caching at a 95% discount.

## Can you call them through an API relay?

Not today. An aggregator forwards HTTP chat requests, while Gemini Live runs on real-time WebRTC/WebSocket sessions. A check of Poixe AI's model list on **2026-12-17** found **186 models** and none named `gemini-live-1` or `gemini-live-duplex-1`, so real-time voice sessions have to go through Google AI Studio or the Gemini API directly. Text models such as Gemini 4 Carbon and Neon are on the relay as usual.

## TL;DR

| Question | Answer |
|---|---|
| Release date | December 16, 2026 |
| Model IDs | `gemini-live-duplex-1` (v1beta), `gemini-live-1` |
| How Duplex bills | $0.09/min audio, $0.105/min audio + video, per second |
| How Live 1 bills | $0.75 / $4.50 per 1M text, $0.005 / $0.018 per minute audio in/out |
| On an API relay? | No — not in Poixe's 186-model list on 2026-12-17 |

## Sources

- Google blog: Gemini Live 1 and Gemini Live Duplex 1 (December 16, 2026): https://blog.google/innovation-and-ai/models-and-research/gemini-models/gemini-live-duplex-1/
- Gemini Developer API pricing (Live 1 and Live Duplex 1 rates, free tier, billing examples): https://ai.google.dev/gemini-api/docs/pricing
- Live Interactions API docs: https://aistudio.google.com/docs/live-api/live-interactions
- Gemini Live 1 model page: https://aistudio.google.com/docs/models/gemini-live-1
- Artificial Analysis Speech-to-Speech Index: https://artificialanalysis.ai/speech-to-speech
- Poixe AI model list (186 models, checked 2026-12-17): https://api.poixe.com/v1/models
