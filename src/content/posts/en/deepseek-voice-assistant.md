---
title: "DeepSeek's app now takes voice calls: four voices, and the two its API actually sells (December 2026)"
pubDatetime: 2026-12-19T11:25:00Z
modDatetime: 2026-12-19T11:25:00Z
description: "DeepSeek's mobile app has a 语音助手 call mode with four sea-named voices, a smart-search switch and lock-screen controls, per a December 17 hands-on. What the app shows, and what the official TTS and ASR APIs actually offer developers."
tags: [deepseek, voice, api, news]
draft: false
ogImage: "../../../assets/images/blog/deepseek-voice-assistant-cover.jpg"
---

![DeepSeek's voice assistant on the 'connecting' screen, screenshot via IT Home, 2026-12-17](../../../assets/images/blog/deepseek-voice-assistant-cover.jpg)

*The voice assistant's connecting screen. Screenshot: IT Home, 2026-12-17.*

On December 17, 2026, IT Home reported after testing it that DeepSeek's mobile app now has a **语音助手** (voice assistant) mode: you tap a phone icon in a chat and talk to it like a call. DeepSeek has not published an announcement for the feature, has not said which model or speech stack powers it, and is rolling it out in stages — so not every account sees the entry point yet.

That makes it a different story from the company's developer releases, which are documented in detail. Here is what the app adds, and what you can actually call yourself.

## What the app does, per IT Home

| Item | What IT Home found |
|---|---|
| Entry | Phone icon in the chat screen; the assistant announces 接通中 before the call connects |
| Uses | Chat, questions, searching for information, writing help, analysis |
| Voices | 贝壳 (lively), 白浪 (bright and firm), 海星 (playful and sweet), 暗潮 (low and deep) |
| Search | A separate 智能搜索 switch controls whether the assistant searches the web mid-call |
| iPhone | Runs in the Dynamic Island and Live Activities — mute or hang up from the lock screen |
| Android | Hooks into Honor's 灵动胶囊 and Xiaomi's 超级岛 |

The four voice names continue DeepSeek's sea theme, matching the blue whale logo. The feature is not new: on September 12, 2026, IT Home reported a gray-scale test of voice conversation with the same four 朗读音色 options. This week's version adds the call UI and the system-level controls, and is the first time it has appeared outside a limited test.

![DeepSeek's voice selection panel showing 贝壳 and the 智能搜索 toggle, screenshot via IT Home](../../../assets/images/blog/deepseek-voice-assistant-2.jpg)

*The voice picker: four voices (the dots under 贝壳), plus the 智能搜索 switch. Screenshot: IT Home, 2026-12-17.*

## The developer side: two voices, not four

DeepSeek opened its app toolset to developers on November 13, 2026, and that release includes **standalone speech endpoints**. The official docs describe them precisely:

| | Text to speech (TTS) | Speech to text (ASR) |
|---|---|---|
| Endpoint | `POST https://api.deepseek.com/v1/tools/tts` (batch) · `wss://api.deepseek.com/v1/tools/tts` (streaming) | See the ASR guide; uploads a 16-bit PCM WAV or Ogg Opus file |
| Voices | `stella` (海星, female, default) and `tide` (暗潮, male) | n/a |
| Limit | 10,000 billable characters per request (64 KiB), audio up to 30 minutes | files up to 8 MiB |
| Formats | `wav` (default), `pcm` (24 kHz, 16-bit, mono) or `opus` over WebSocket | — |
| Price | ¥3 per 10,000 characters, limited-time 50% off → ¥1.5 | ¥0.78 per hour of audio, 50% off → ¥0.39 |

So the two voices people are hearing about in app reviews — 海星 and 暗潮 — are the only two the API lists. 贝壳 and 白浪 have no published `voice_id`. Other details from the TTS guide: ten languages are detected automatically (Mandarin, Cantonese, English, Japanese, Korean, Malay, Arabic, Indonesian, Thai, Vietnamese), `filter_markdown` defaults to true, there is no speed control and no resume after a drop, and each account can run 50 concurrent requests. A WebSocket session ends after 60 seconds without text and is capped at 30 minutes. Chinese characters count as two billing characters, other characters as one.

## Can a relay carry the voice part?

Poixe AI's `/v1/models` listed 186 IDs on 2026-12-19, including `deepseek-flash`, `deepseek-v4-flash` and `deepseek-v4-pro` — chat models. There are no TTS or ASR endpoints, so the speech calls have to go to DeepSeek directly for now. The text side is where a relay still helps: `deepseek-v4-flash` is in Poixe's free tier, and `deepseek-flash` (DeepSeek's alias for the V4.1-Flash-1214 build from December 14) is listed at $0.30 / $1.19 per million tokens, or $0.24 / $0.96 at Poixe's 80% pricing.

## What is still unanswered

- **No official announcement.** Everything about the app feature comes from IT Home's hands-on; DeepSeek has not confirmed availability, pricing or which model answers.
- **Two separate products.** The app's four voices and the API's two voices are not the same list, and nothing suggests the app runs on the public TTS endpoint.
- **Staged rollout.** The entry point appears per account; if the phone icon is missing, the app version is not the only variable.

## Sources

- IT Home, December 17, 2026: https://ithome.com/1/043/783.htm
- IT Home, September 12, 2026 gray-scale test: https://ithome.com/1/001/498.htm
- DeepSeek API docs, 语音合成 (TTS): https://api-docs.deepseek.com/zh-cn/guides/tts/
- DeepSeek API docs, 语音识别 (ASR): https://api-docs.deepseek.com/zh-cn/guides/asr/
- DeepSeek API docs, pricing: https://api-docs.deepseek.com/zh-cn/quick_start/pricing
- DeepSeek API changelog (November 13, 2026 app-toolset release): https://api-docs.deepseek.com/zh-cn/updates
- Poixe AI models: https://api.poixe.com/v1/models · pricing: https://poixe.com/pricing
