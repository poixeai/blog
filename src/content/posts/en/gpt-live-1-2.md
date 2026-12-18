---
title: "GPT-Live-1.2: OpenAI's voice model can listen, speak and see on a live camera (December 18, 2026)"
pubDatetime: 2026-12-18T18:20:00Z
modDatetime: 2026-12-18T18:20:00Z
description: "GPT-Live-1.2 adds full-duplex video to ChatGPT voice: listen, speak and see at once. It is the default for Plus, Pro, Business and Enterprise, GPT-Live-1.2 Quip for Free and Go, and the API model gpt-live-1.2 runs on v1/live/sessions at $0.05 per minute, $0.07 with video."
tags: [openai, gpt-live, voice-api, news]
draft: false
ogImage: "../../../assets/images/blog/gpt-live-1-2-cover.jpg"
---

![Live video in ChatGPT Voice — OpenAI announcement image for GPT-Live-1.2](../../../assets/images/blog/gpt-live-1-2-cover.jpg)

*OpenAI's announcement image for GPT-Live-1.2, published December 18, 2026.*

On December 18, 2026 OpenAI released **GPT-Live-1.2**, the third model in its GPT-Live full-duplex voice line. The headline feature is native video: during a voice conversation ChatGPT can now listen, speak and see a live camera feed or a shared phone screen at the same time. Point the camera at a piece of furniture you are assembling, or at a street sign, and the model can comment on it mid-conversation.

The camera is off until you turn it on. In the ChatGPT app on iOS or Android, start a voice conversation and tap the video icon in the top right; screen sharing sits in the `+` menu under "Share screen". OpenAI says turning on video does not use the voice allowance any faster for Plus, Pro and Business users.

## Who gets which model

GPT-Live-1.2 is now the default voice model in ChatGPT for **Plus, Pro, Business and Enterprise**, and it also powers voice in Codex and calls with your dot. **Free and Go** users get **GPT-Live-1.2 Quip**, which OpenAI describes as an upgrade over GPT-Live-1.1 in intelligence, audio perception and instruction following. Live video and screen sharing are limited to the paid plans.

The release also adds 15 voices in ChatGPT — English (UK, India, Australia, Ireland), Egyptian Arabic, Mandarin Chinese, Spanish (Spain) and Turkish — for a total of 41 voices across 11 languages. Live video and screen sharing no longer run on Advanced Voice, which OpenAI retired earlier in December.

## Benchmarks and what partners reported

OpenAI's own evaluation tables put GPT-Live-1.2 higher than, or tied with, every model it tested on 4 of 5 video benchmarks, and higher than every other model on 4 of 5 voice benchmarks. The post publishes percentages per benchmark but no single headline score; competitor numbers come from their own publications or original papers.

The customer quotes are more concrete: Fin says hallucination in voice generation dropped by an order of magnitude versus GPT-Live-1.1, with answer reliability up about 20%; HubSpot says 79 of 80 spoken requests were delegated correctly to its CRM assistant Breeze; Sable reports its AI employee timed browser clicks correctly 94% of the time; noon says interruptions and mid-sentence corrections were handled more cleanly; and accessibility app Be My Eyes is testing the model for real-time visual assistance. The post also links a system card describing new video-input safety training and video safety evaluations.

## The API: gpt-live-1.2 on v1/live/sessions

Developers get the same model under the ID `gpt-live-1.2`, served on the Live endpoint `v1/live/sessions`. It accepts audio, text and video, returns audio or text, and supports streaming and function calling. Microphone audio and video travel over the same WebRTC connection, and the caller can turn the camera on and off without restarting the session.

Three details from the API changelog and guides:

- **`speech_eagerness`** is new: `low`, `medium` (default) or `high`. It controls how readily the model starts speaking during a pause and is set when the session starts — it cannot be changed mid-session. `low` gives callers more time; `high` suits quick yes/no exchanges.
- **Ten new API voices** (40 total), including `tanyang` and `bailin` for Mandarin, `senda` and `lino` for Spanish, `yaz` and `orkun` for Turkish, `sandeul` for Korean, `aabha` for Indian English, and `yomna` and `nader` for Egyptian Arabic. They are selected with `session.audio.output.voice`.
- **Audio with delegation:** with Responses delegation, setting `session.delegation.responses.include_input_audio` to `true` sends the caller's audio from the latest turn along with the transcript.

![OpenAI Developers model page for GPT-Live-1.2 with pricing, captured 2026-12-19](../../../assets/images/blog/gpt-live-1-2-2.jpg)

*The OpenAI Developers model page for GPT-Live-1.2: audio, text and video input, `v1/live/sessions`, and the per-minute prices. Screenshot 2026-12-19.*

## What it costs

| Mode | Price |
|---|---|
| Active session, audio | $0.05 / minute |
| Active with video | $0.07 / minute ($0.05 audio + $0.02 video) |
| Standby | $0.02 / minute |

Sessions are billed per second, and the $0.02 video surcharge applies only while the caller is sharing video. Backend model and tool usage — everything delegated to a frontier model — is billed separately. OpenAI's WebRTC guide also notes that creating a WebRTC session bills 15 seconds of voice duration at initialization, credited back against duration charges once the session starts.

## Limitations and the retirement clock

OpenAI lists the known weak spots: the model may miss quick movements, misread small text, or claim you completed a step you skipped. The WebRTC guide adds that GPT-Live samples and resizes incoming frames, so high-resolution video does not fix those errors by itself. Video is input only — the model never sends video back.

GPT-Live-1, the July model, was marked deprecated on December 1, 2026 and shuts down June 1, 2027; GPT-Live-1.1 stays at $0.05 per minute with no video tier.

## Where you can call it on December 19

Checking `GET https://api.poixe.com/v1/models` on December 19, 2026 (00:00 UTC) returned 185 models, about 106 of them free, and no GPT-Live entry yet — the Live endpoint is a separate protocol from the Chat Completions, Responses and Anthropic Messages paths a relay maps. If you want to try GPT-Live-1.2 today, it means an OpenAI API key on `v1/live/sessions`; for the text and audio models Poixe already carries, prices are billed at official list price × 0.8 with a $5 minimum top-up.

## Sources

- OpenAI, [Introducing GPT-Live-1.2 with full-duplex video](https://openai.com/index/introducing-gpt-live-1-2) (published 2026-12-18)
- OpenAI Developers, [GPT-Live-1.2 model page](https://developers.openai.com/api/docs/models/gpt-live-1.2) (read 2026-12-19)
- OpenAI Developers, [API changelog, December 18, 2026](https://developers.openai.com/api/docs/changelog) (read 2026-12-19)
- OpenAI Developers, [GPT-Live pricing → Live session duration](https://developers.openai.com/api/docs/pricing#live-session-duration) (read 2026-12-19)
- OpenAI Developers, [Live conversations guide](https://developers.openai.com/api/docs/guides/live-conversations) and [Voice with WebRTC → Share video](https://developers.openai.com/api/docs/guides/voice-webrtc?api=live#share-video) (read 2026-12-19)
- OpenAI Developers, [Deprecations](https://developers.openai.com/api/docs/deprecations) (`gpt-live-1`, shutdown June 1, 2027; read 2026-12-19)
- Poixe AI, `GET https://api.poixe.com/v1/models` and [Pricing](https://poixe.com/pricing) (checked 2026-12-19)
- Related on this blog: [Gemini Live Duplex 1](/blog/posts/en/gemini-live-duplex-1/), [MOSS-Live 1.1](/blog/posts/en/moss-live-1-1/), [Meta Muse Realtime Voice](/blog/posts/en/meta-muse-realtime-voice/)
