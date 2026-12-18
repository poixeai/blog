---
title: "MOSS-Live 1.1: the Chinese full-duplex voice model that cuts false interruptions to 2%, free API until December 21"
pubDatetime: 2026-12-18T15:10:00Z
modDatetime: 2026-12-18T15:10:00Z
description: "MOSS AI (模思智能) shipped MOSS-Live 1.1 on December 14 — standby mode, proactive vision, adjustable turn-taking and 14 languages. Here are the vendor benchmarks, the WebSocket/WebRTC setup, and the post-free pricing."
tags: [moss, voice-ai, model-release]
draft: false
ogImage: "../../../assets/images/blog/moss-live-1-1-cover.png"
---

![MOSS-Live product page on moss.cn](../../../assets/images/blog/moss-live-1-1-cover.png)

*MOSS-Live's product page on moss.cn, captured 2026-12-18.*

On December 14, 2026, Shanghai-based MOSS AI (模思智能) released **MOSS-Live 1.1**, an update to its full-duplex real-time interaction system. The headline feature is the same one every voice-agent vendor is chasing: talking and listening at the same time. On the company's own benchmark charts the model posts a **2.00% false-interruption rate** on off-target speech, against 68%–88% for the five comparison systems — and until **December 21, 15:00 Beijing time**, the API is free.

Here is what changed in 1.1, what the numbers actually say, and what it costs after the free window.

## What MOSS-Live 1.1 adds

The 1.0 system already handled real-time audio-visual understanding and interrupts. Version 1.1 leans into always-on devices:

| Feature | What it does |
|---|---|
| **Standby mode** | After a configurable pause (5–60 s), the session drops into a cheaper standby state — voice or video — and wakes on the next utterance without restarting the conversation. Off by default. |
| **Adjustable turn-taking** | Developers pick an eager, normal or cautious response style per scenario |
| **Proactive vision** | Reacts to camera or shared-screen content faster, with rules for alerts, inspection or narration |
| **Multi-person handling** | Identifies who is being addressed in group conversations; can reply, chime in or stay quiet |
| **14 reply languages** | Specified per session or auto-detected |
| **New APIs** | Image search from camera frames, session history management, playback progress, app-initiated announcements |

The architecture stays foreground-background: a foreground model handles real-time listening and speaking, a background model does reasoning, tool calls and long tasks, and the two share memory, context and task state — so you can keep talking while the background works.

## The benchmarks: strong on rhythm, not first everywhere

MOSS published results across six public suites (FDB v1, v1.5, v2, v3, Big-Bench Audio, τ-Voice), 36 metrics in total, against GPT Realtime 2.1, GPT-Live-1, Doubao SeedDuplex and two Qwen Audio 3.0 variants. A Chinese media tally of the same tables counts MOSS-Live first in 14 of 36 metrics (2 ties) and top-two in 24.

![Official MOSS-Live full-duplex benchmark charts](../../../assets/images/blog/moss-live-1-1-chart.jpg)

*Official MOSS-Live full-duplex benchmark chart. Source: moss.cn/models/moss-live (retrieved 2026-12-18).*

A few rows tell the story:

| Metric | MOSS-Live | GPT Realtime 2.1 | GPT-Live-1 | Doubao SeedDuplex |
|---|---|---|---|---|
| FDB v1 — pause takeover rate (excl. backchannel), lower is better | **1.44%** | 3.83% | 10.37% | 14.29% |
| FDB v1.5 — off-target speech response rate, lower is better | **2.00%** | 72.00% | 68.00% | 75.00% |
| FDB v1.5 — unrelated-interrupt rejection, higher is better | **68.00%** | 5.00% | 21.00% | 13.00% |
| FDB v3 — tool-use success rate | **51.00%** | 39.00% | 45.00% | **51.00%** |
| τ-Voice — multi-turn task success | 57.93% | 49.39% | **67.68%** | 17.38% |
| Big-Bench Audio — overall accuracy | 88.40% | 90.10% | 80.80% | **90.50%** |

Two caveats worth repeating: these are vendor-published figures with no sample sizes or error bars, and the weaknesses are visible in the same table. GPT-Live-1 still wins multi-turn task completion (67.68% vs 57.93%), and Doubao edges Big-Bench Audio. MOSS-Live is best at deciding *when* to speak — not at everything else.

## Connecting: WebSocket or WebRTC

The platform exposes two paths, both at `api.mosi.cn`:

- **WebSocket** (`wss://api.mosi.cn/v1/realtime?model=moss-live-1.1`) — for server-side audio plus camera or screen sharing. Send 16 kHz, mono, headerless PCM S16LE binary frames at real-time pace; keep sending silence after you stop talking so the model can judge the pause. API key goes in the handshake header as `Authorization: Bearer`.
- **WebRTC** (`POST /v1/realtime/rtc/grants` from your server) — for desktop Chrome/Safari voice calls, with the official `@mossai/mosslive` SDK handling playback, barge-in and reconnects. Camera/video input is WebSocket-only.

Model ID is `moss-live-1.1` (snapshot `moss-live-1.1-2026-12-03`; the old `moss-live-1.0` alias maps to 1.1). Limits: 3 concurrent connections per user across WebSocket and WebRTC, 60 minutes per connection.

## Pricing after the free window

The platform banner on December 18 says the free period runs until **December 21, 15:00**, during which realtime sessions and in-session WebSearch cost ¥0. List prices per minute:

| Item | Price |
|---|---|
| Active voice | ¥0.25 / min |
| Active video | ¥0.40 / min |
| Voice standby | ¥0.05 / min |
| Video standby | ¥0.08 / min |
| WebSearch | ¥0.02 / call |

Standby bills at 20% of the active rate, and billing runs from `session_attached` to `session.close` — so the new standby mode is really a cost feature for always-on hardware.

One practical note: MOSS-Live is not on Poixe's model list — a check of `api.poixe.com/v1/models` on December 18 returns no moss or realtime-audio entries — so trying it means registering on MOSS's platform directly. If your stack only needs the text half (planning, tool calls, summarisation), Poixe covers those models behind one key at 0.8× official list price with a $5 minimum top-up.

## Sources

- MOSS AI, [MOSS-Live product page](https://www.moss.cn/models/moss-live) and [MOSS-Live-1.1 model docs](https://platform.moss.cn/docs/models/moss-live-1.1) (read 2026-12-18)
- MOSS API docs, [Realtime audio/video conversation](https://platform.moss.cn/docs/scenarios/moss-live) (read 2026-12-18)
- MOSS AI press release, [MOSS-Live 1.1](https://www.globenewswire.com/news-release/2026/12/18/3424445/0/en/moss-ai-introduces-moss-live-1-1-with-faster-responses-to-visual-cues-and-customizable-turn-taking.html) (December 18, 2026)
- OpenMOSS, [MOSS-Live benchmark README](https://github.com/OpenMOSS/MOSS-Live) (read 2026-12-18)
- Poixe AI, [`/v1/models`](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing) (checked 2026-12-18)
