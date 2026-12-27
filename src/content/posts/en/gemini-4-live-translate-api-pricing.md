---
title: "Gemini 4 Live Translate API pricing: $0.0368 a minute, WebSocket only, 60-minute cap (2026)"
pubDatetime: 2026-12-27T22:15:00Z
modDatetime: 2026-12-27T22:15:00Z
description: "gemini-4-live-translate bills $3.50 per 1M audio input tokens and $21 per 1M output tokens at a fixed 25 tokens a second — about $0.0368 per minute, $2.21 per hour. The free tier, the 60-minute session cap, what the endpoint refuses to do, and the 41x cheaper way to get meeting notes."
tags: [gemini, google, api-pricing, speech-translation]
draft: false
ogImage: "../../../assets/images/blog/gemini-4-live-translate-api-pricing-cover.png"
---

![Google's announcement card for Gemini 4 Live and Gemini 4 Live Translate](../../../assets/images/blog/gemini-4-live-translate-api-pricing-cover.png)

*Google's header image for the December 2, 2026 launch of Gemini 4 Live and Gemini 4 Live Translate. Source: blog.google.*

Google's real-time translation model is `gemini-4-live-translate`, and unlike a chat model it is priced by the second of audio. The Google AI Studio model page, checked on **2026-12-28**, lists **$3.50 per 1M audio input tokens** and **$21.00 per 1M audio output tokens**, which works out to roughly **$0.0368 a minute** and **$2.21 an hour** — five times the price of regular Gemini 4 text tokens and about 40x the cost of summarizing the same conversation after the fact.

Here is the full bill, the limits you hit, and what the endpoint simply refuses to do.

## Gemini 4 Live Translate in one table

| Item | `gemini-4-live-translate` |
| :--- | :--- |
| Audio input | $3.50 / 1M tokens, or **$0.0053 / min** |
| Audio output | $21.00 / 1M tokens, or **$0.0315 / min** |
| Effective price | **~$0.0368 / min**, **$2.21 / hour** |
| Free tier | Free of charge; Google may use the content to improve its products |
| Token limits | 16,384 input / 32,768 output |
| Max session | 60 minutes (server sends `GoAway` ~50 s before the cut) |
| Idle timeout | 120 seconds, then WebSocket `1008` / HTTP `409 ABORTED` |
| Protocol | Live API over WebSocket (`BidiGenerateContent`) only, audio input only |
| Latest update | December 2026 |

## Where $0.0368 comes from

Google bills audio at a flat **25 tokens per second** in both directions, so a minute of conversation is 1,500 input tokens and 1,500 output tokens:

- input: 1,500 ÷ 1,000,000 × $3.50 = **$0.00525**
- output: 1,500 ÷ 1,000,000 × $21.00 = **$0.0315**
- total: **$0.03675 per minute**

Two things follow. First, **86% of the bill is the translated audio coming back**, not the speech going in — optimizing what you send barely moves the number. Second, 1M tokens is only about **667 minutes** of audio (11 hours), so a busy support line burns a million tokens in a week.

| Session length | Cost |
| :--- | ---: |
| 1 minute | $0.037 |
| 10 minutes | $0.37 |
| 30 minutes | $1.10 |
| 60 minutes (the cap) | $2.21 |

## What you get for it

Google's December 2 announcement says the model translates across **70+ languages (4,900+ language pairs)**, starts speaking in **under two seconds** (roughly half the wait of Gemini 3.5 Live Translate), and ships **2,000+ preset voices**. By default it mirrors each speaker's tone and pacing through instant voice replication, and you can pin one preset voice for the whole session in `speechConfig`. Improved echo handling helps it ignore its own translated audio on speakers and wearables. Voices created through the Voices API (`POST /v1beta/voices`) are not supported here.

![Google's Time to First Audio chart on Big Bench Audio](../../../assets/images/blog/gemini-4-live-translate-api-pricing-2.webp)

*Google's Time to First Audio chart on Big Bench Audio: Gemini 4 Live (High) at 0.39 s against 1.18 s for Gemini 3.8 Live. The chart measures the voice model, not translate; Google's own number for Live Translate startup is "under two seconds".*

## What it refuses to do

This is a narrow streaming endpoint, not a general model. Per the model card:

| Feature | `gemini-4-live-translate` |
| :--- | :--- |
| `generateContent` / `streamGenerateContent` | **400** — not supported |
| Interactions API | **400** — not supported |
| Function calling / tools | Not supported |
| Context caching | Not supported |
| Google Search grounding | Not supported |
| Thinking / reasoning levels | Not supported |
| Structured outputs, code execution, image output | Not supported |
| Batch, Flex, Priority inference | Not supported |

So you cannot, in one session, translate a call and also call a tool to write the summary. The translation has to come out as text and audio, and a second plain text call does everything else.

## Session limits that bite

- **60 minutes per session.** The server sends `GoAway` about 50 seconds early, so a two-hour meeting is at least two translations with a visible join in the middle.
- **120 seconds of client silence closes the socket** with `1008` (or HTTP `409 ABORTED`) and no `GoAway`, so your reconnect logic has to handle a hard drop, not a graceful one.
- **The token window is short.** 16,384 input tokens is roughly 11 minutes of audio at 25 tokens a second, and 32,768 output tokens about 22 minutes, far below the 60-minute session cap. Long sessions depend on the server trimming history, not on you resending context.
- **Free tier exists**, but Google says free-tier content may be used to improve its products. For customer calls that is usually disqualifying.

## Migrating from Gemini 3.5 Live Translate

The swap is one string: replace `gemini-3.5-live-translate-preview` with `gemini-4-live-translate`. Google says token pricing is unchanged and Tier 2/Tier 3 TPM limits go up, with no code changes required. Optionally call `GET /v1beta/voices?type=prebuilt` to pick a fixed voice.

## Can you call it through a relay?

Not today. Live Translate only answers on a WebSocket audio session, while relay gateways like Poixe forward HTTP chat requests. Checking Poixe's `GET /v1/models` on **2026-12-28** returned **188 IDs** and not one containing `live`.

What Poixe does serve is the Gemini 4 text family, at 80% of the list price in its `price_v2` feed:

| Model ID | Price before discount (in / out per 1M) | Poixe 8折 |
| :--- | ---: | ---: |
| `gemini-4-carbon` | $4.00 / $20.00 | **$3.20 / $16.00** |
| `gemini-4-neon` | $3.00 / $15.00 | **$2.40 / $12.00** |
| `gemini-4-hydrogen` | $1.50 / $7.50 | **$1.20 / $6.00** |

And the arithmetic is lopsided. Take a one-hour meeting transcribed elsewhere (about 15,000 tokens in) and ask for structured notes (1,500 tokens out) on `gemini-4-neon` at 8折: 15,000 ÷ 1M × $2.40 = $0.036, plus 1,500 ÷ 1M × $12 = $0.018 — **$0.054 an hour**, or **41x cheaper** than the $2.21 an hour of live translation. That path is not real-time and does not include speech-to-text, but for "record, then summarize" products it is the sane default. Reserve the live model for conversations where the other side is waiting to hear the translation.

## The catches

- **You are buying output, at 6x the input rate.** $21/M against $3.50/M means answers with long translated speech dominate the invoice.
- **Silence is not free in the free tier.** Free-tier audio can train Google's products; paid tier is where the no-training terms are.
- **No tools on the same socket.** Plan an extra text call, and budget it.
- **Two clocks run.** The 60-minute session cap and the ~11-minute input token window are different limits; hitting the second one mid-call is the one that produces garbage.

## Sources

- Gemini API model page, Gemini 4 Live Translate (pricing, limits, capabilities, migration): https://aistudio.google.com/docs/models/gemini-4-live-translate
- Gemini Developer API pricing (Gemini 4 Live Translate row, free tier, 25 tokens/second note): https://aistudio.google.com/docs/pricing
- Google blog, "Introducing Gemini 4 Live and Gemini 4 Live Translate" (December 2, 2026): https://blog.google/innovation-and-ai/models-and-research/gemini-models/gemini-4-live-gemini-4-live-translate
- Gemini 4 Live model page (TTFA chart, voice library, Proactive Video): https://aistudio.google.com/docs/models/gemini-4-live
- Poixe: https://poixe.com/pricing · `GET https://api.poixe.com/v1/models` (188 IDs, 2026-12-28) · `https://backend.poixe.com/api/tool/price_v2`
