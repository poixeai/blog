---
title: "MiniCPM-o 5.5: a 35B-A3B model that listens, watches and speaks while it calls tools — the WebSocket protocol, the benchmark table, and the three numbers ModelBest didn't publish (December 2026)"
pubDatetime: 2026-12-25T04:05:00Z
modDatetime: 2026-12-25T04:05:00Z
description: "ModelBest and OpenBMB announced MiniCPM-o 5.5 on December 23, 2026: a 35B-A3B MoE that keeps a full-duplex audio/video conversation going while it thinks and calls tools. The API is live on one WebSocket endpoint, weights are 'coming soon', and the release has no price. Official benchmark table, the JSON you send to open a session, and the three things still missing."
tags: [minicpm, modelbest, omnimodal, realtime-api]
draft: false
ogImage: "../../../assets/images/blog/minicpm-o-5-5-api-cover.png"
---

![MiniCPM-o 5.5 official banner: the first native full-duplex omnimodal agent](../../../assets/images/blog/minicpm-o-5-5-api-cover.png)

*ModelBest and OpenBMB's launch banner for MiniCPM-o 5.5 (December 2026). Image: OpenBMB/MiniCPM-o repository.*

On December 23, 2026, at its TechDay event in Beijing, ModelBest and OpenBMB announced **MiniCPM-o 5.5** and called it "the world's first native full-duplex omnimodal agent model." The API went live the same day; the weights did not. The repository's own status graphic still reads "model weights, code, and deployment guides are coming soon."

That ordering — API first, open weights later — is the thing to plan around. If you want to try this model today, you are writing a WebSocket client, not adding a model ID to an OpenAI-compatible base URL.

## What the model is

MiniCPM-o 5.5 is a 35B-A3B mixture-of-experts model: about 35 billion parameters in total, roughly 3 billion active per token. The previous generation, MiniCPM-o 4.5, was 9B and could watch, listen and speak at once. 5.5 adds two things on top of that stream: **real-time thinking** and **tool calls that happen mid-conversation**.

The mechanism the README credits is OmniAgent-Flow, an extension of the earlier Omni-Flow design. It keeps time-division multiplexing, so variable-length reasoning and tool calls slot in between audio frames without cutting the conversation. In practice: you keep talking, the model keeps tracking the camera feed, and a function call can come back as a spoken answer plus a tool request in the same turn.

Two device-side numbers are worth repeating because they explain why this runs on a phone at all. Lookahead Expert Scheduling (LES) 2.0 now applies during prefill as well as decoding, which the README says cuts memory from 42.4 GiB to 7.58 GiB and P95 frame-level decision latency from 2.28 s to 0.88 s. Both are ModelBest's own measurements.

## The API: one WebSocket, two session types

There is no `/v1/chat/completions` here. The whole model is exposed through one WebSocket endpoint:

```
wss://api.modelbest.ai/v1/realtime?model=MiniCPM-o-5.5&mode=audio
```

`mode=audio` is audio only; `mode=omni` (the default when omitted) adds video frames. The session type is chosen separately in the first message: ordinary duplex is the default, and **FC duplex** — the one with thinking, tool calls and external events — only turns on when you send `fc_duplex: true`. Neither the mode nor the session type can change after the connection is open.

```json
{
  "type": "session.init",
  "payload": {
    "fc_duplex": true,
    "system": {
      "segments": [
        { "kind": "text", "text": "You are a voice assistant." }
      ]
    },
    "generate_audio": true
  }
}
```

Input arrives as `input.append` messages, one per **Unit**. A Unit is defined strictly: 1 second of 16 kHz mono audio, 16,000 samples of headerless float32 little-endian PCM, base64-encoded — no WAV header, no sample-rate field. Clients send one Unit per second continuously, including silence. In omni mode every Unit must also carry exactly one JPEG frame (no data-URL prefix), at a fixed resolution for the session; a missing or extra frame closes the connection with `input_mode_error`. Output audio is 24 kHz float32 PCM.

Authentication is either a bearer header on the handshake (`Authorization: Bearer YOUR_API_KEY`) for non-browser clients, or the WebSocket subprotocol form `['map.realtime', 'map-api-key.YOUR_API_KEY']` in a browser. Errors before the upgrade use plain HTTP codes: 401 for auth, 402 for quota, 429 for rate limiting, 403 when the model isn't enabled for your account.

## The benchmark table, including the row they lose

These are the numbers in the repository's own comparison table, captured on 2026-12-25. Nobody outside ModelBest has reproduced them.

| Benchmark | MiniCPM-o 5.5 | Doubao-Seed-Realtime-1.0 | Gemini 4 Live | Qwen3.8-Omni-Flash-Realtime |
|---|---:|---:|---:|---:|
| Omni-StreamingEval | **75.1** | 61.5 | 48.9 | 38.4 |
| OmniPro | **37.0** | 11.1 | 7.3 | 33.7 |
| OmniInteract | 52.9 | **65.2** | 46.9 | 29.8 |
| FDB v1.5 (audio duplex) | **88.3** | 61.3 | 49.3 | 39.3 |
| FDB v3 | **60.0** | 56.0 | 59.0 | 56.0 |
| OmniLiveAct | **37.0** | 3.7 | 6.3 | 2.3 |

GPT-Live-1 appears in the same table with only two scores — FDB v1.5 at 80.1 and FDB v3 at 45.0 — and N/A everywhere else. The footnotes say FDB v1.5 is a four-task average, FDB v3 and OmniLiveAct are pass@1, and Gemini 4 Live was evaluated at default thinking effort.

Read carefully: MiniCPM-o 5.5 leads the table except on **OmniInteract**, where Doubao-Seed-Realtime-1.0 scores 65.2 against its 52.9. It also leads the last row by a wide margin — but that row is **OmniLiveAct**, a benchmark ModelBest introduced in the same release, described on its own repo as the benchmark for full-duplex omnimodal agents. A first place on a brand-new home-team benchmark is a claim about the problem it chose to measure, not an independent result.

![Official full-duplex benchmark table for MiniCPM-o 5.5](../../../assets/images/blog/minicpm-o-5-5-api-2.png)

*Official full-duplex table, December 2026. Image: OpenBMB/MiniCPM-o repository.*

## Three numbers the release doesn't have

1. **No price.** The platform's model-and-pricing page was last updated November 12, 2026 and still lists the previous generation, `MiniCPM-o-4.5-Realtime`, at 3 credits input / 9 credits output per million tokens. MiniCPM-o 5.5 is not in that table. The launch materials give no rate, no per-minute billing unit and no free quota, which is awkward for a product you control the cost of by the second.
2. **No weights yet.** The README says "coming soon" with no date and no license. The API is the only way in. If your requirement is running it on your own hardware — the pitch the 82% memory cut is built around — you are waiting.
3. **No independent evaluation.** OmniLiveAct is their benchmark, the numbers are their harness, and no third-party leaderboard has this model yet.

One more limitation comes from a check on December 25: Poixe AI's model list has 188 IDs and none of them is a MiniCPM model, so this isn't a case where you can swap a base URL and get it through an OpenAI-compatible gateway. Until someone adds it, you open a WebSocket directly to ModelBest.

## Where it fits

For a real-time voice or camera product, the interesting part is the pairing story. The team also ships CPM-o Desktop, a framework whose README says you can attach agent harnesses like Codex and Claude Code to handle background tasks while staying in a live voice conversation with the model. That's a plausible architecture: a small on-device front model handles ears, eyes and speech; a coding agent behind it does the actual work. If that agent is Claude Code pointed at a gateway, the whole stack stays on your own keys — but as of today the front half of it still has no published price and no weights to download.

## Sources

- OpenBMB/MiniCPM-o repository, README and News (announcement dated 2026-12-23, weights "coming soon", LES 2.0 figures, CPM-o Desktop): https://github.com/OpenBMB/MiniCPM-o
- ModelBest platform docs, "MiniCPM-o 5.5 protocol" (WebSocket URL, mode, `fc_duplex`, Unit definition, error codes; updated 2026-12-24): https://platform.modelbest.ai/console/docs/api/o5_5
- ModelBest platform docs, "Models and pricing" (updated 2026-11-12; MiniCPM-o-4.5-Realtime at 3/9 credits, no 5.5 row): https://platform.modelbest.ai/console/docs/models
- Official benchmark table and radar chart, images in the MiniCPM-o repository: https://github.com/OpenBMB/MiniCPM-o/blob/main/assets/minicpmo5dot5/duplex_table.png
- IT Home, "面壁智能发布 MiniCPM-o 5.5 全模态智能体，后续开源" (2026-12-23, 35B MoE / ~3B active, TechDay): https://www.ithome.com/1/046/442.htm
- Poixe AI `/v1/models` (188 IDs, no MiniCPM entry), checked 2026-12-25: https://api.poixe.com/v1/models
- GitHub API, repository stats for OpenBMB/MiniCPM-o (27,375 stars on 2026-12-25): https://api.github.com/repos/OpenBMB/MiniCPM-o
