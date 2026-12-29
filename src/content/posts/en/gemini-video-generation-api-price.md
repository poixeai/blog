---
title: "Gemini video generation API price in 2026: Omni 1.2 Flash costs ~$0.07 a second at 720p, and a usable clip costs about 3x that"
pubDatetime: 2026-12-29T01:12:00Z
modDatetime: 2026-12-29T01:12:00Z
description: "Google's video model in the Gemini API is now gemini-omni-1.2-flash after the Veo 3.1 preview endpoints shut down on October 22, 2026. The price is billed by output tokens: $12 per million video tokens, 5,792 tokens per second at 720p. Here is the per-second table by resolution, the cost of a clip you can actually use with retries, and the request settings that move the bill."
tags: [gemini, video-generation, api-pricing, google]
draft: false
ogImage: "../../../assets/images/blog/gemini-video-generation-api-price-cover.png"
---

![A frame from Google's official Gemini Omni 1.2 Flash sample video: misty mountain forest at sunrise](../../../assets/images/blog/gemini-video-generation-api-price-cover.png)

*A frame from Google's own Gemini Omni 1.2 Flash sample clip (`omni_misty_mountains_1080p.mp4`), published in the Omni docs. Image: Google.*

If you searched for **Gemini video generation API price**, the number people quote is "$0.07 per second". That is right for one specific setting: 720p output, first attempt, no retries. Everything below is the math from Google's own pricing page and Omni docs, read on December 29, 2026, plus the settings that change the bill.

First, the model. Veo 3.1 preview endpoints in the Gemini API were shut down on **October 22, 2026**, and Google's recommended replacement is **`gemini-omni-1.2-flash`**. Old `gemini-omni-1.1-flash` requests are routed to 1.2 and billed at 1.2 rates. There is no free tier: the pricing table lists "Not available" for the free column on input and output.

## The official price table

| Feature | Free tier | Paid tier, per 1M tokens (USD) |
| --- | --- | --- |
| Input (text / image / video) | Not available | $1.50 |
| Output — text (including thinking tokens) | Not available | $9.00 |
| Output — video | Not available | $12.00 |
| Used to improve Google's products | Yes | No |

Google does not sell seconds; it bills output tokens and converts at a fixed rate per resolution. Its own footnote gives the conversion: **5,792 tokens per second of 720p video**, 1,931 at 360p, 8,688 at 1080p with upsampling, 17,376 at 4K with upsampling.

![Google AI Studio docs: Gemini Omni 1.2 Flash pricing table and the footnote converting $12 per million video tokens into about $0.07 per second](../../../assets/images/blog/gemini-video-generation-api-price-2.png)

*The pricing table and footnote on Google AI Studio's Gemini Omni Flash docs page, captured 2026-12-29. Image: Google.*

## Cost per second and per clip

Multiplying tokens × $12 per million:

| Resolution | Tokens / sec | $ / sec | 8s clip | 10s clip | 15s clip |
| --- | --- | --- | --- | --- | --- |
| 360p | 1,931 | $0.023 | $0.19 | $0.23 | $0.35 |
| 720p (default) | 5,792 | $0.070 | $0.56 | $0.70 | $1.04 |
| 1080p (upsampled) | 8,688 | $0.104 | $0.83 | $1.04 | $1.56 |
| 4K (upsampled) | 17,376 | $0.209 | $1.67 | $2.09 | $3.13 |

Two things to notice. The default is **720p and 10 seconds**, so the default request is about $0.70 of video output — not $0.07. And 1080p and 4K are upscaled outputs: you pay 1.5x or 3x the 720p token rate for the same clip length.

## What a usable clip costs

Nobody ships the first attempt. If you budget three generations per finished shot (one pick plus two rejects), output cost triples:

| Setting | 10s × 3 attempts | 15s × 3 attempts |
| --- | --- | --- |
| 360p | $0.70 | $1.04 |
| 720p | $2.09 | $3.13 |
| 1080p | $3.13 | $4.69 |
| 4K | $6.26 | $9.38 |

Scale it up: 200 finished shots at 10 seconds, 720p, three attempts each, is 6,000 generated seconds — 34.75 million video tokens, or about **$417** of output before input tokens. At 4K the same job is roughly $1,252. Batching doesn't help; there is no batch discount for video output on this page.

## Settings that move the bill

From the Omni docs (December 29, 2026):

- **Resolution.** `response_format.resolution` takes `360p`, `720p` (default), `1080p`, `4k`. Drafting at 360p and finishing at 720p costs about a third of the 720p rate for the draft.
- **Duration.** `duration` accepts any whole second from 3 to 15; the default is 10. Asking for more than 15 returns an invalid argument error. First-and-last-frame interpolation and per-turn video extension are limited to 3–10 seconds, with extension up to 30 seconds total.
- **Reference inputs.** Up to 6 reference images across all durations. Clips of 11–15 seconds accept one reference video of up to 3 seconds; clips of 3–10 seconds accept up to 3 reference videos.
- **Input tokens are extra.** Text, image and video inputs are billed at $1.50 per million. Sending a 15-second source video for editing, or feeding six reference images into every take, adds to the line item on top of the output math above.
- **Calling it.** Omni runs on the Interactions API, not the classic `generateContent` call:

```python
from google import genai

client = genai.Client()
interaction = client.interactions.create(
    model="gemini-omni-1.2-flash",
    input="A marble rolling fast on a chain reaction style track, continuous smooth shot.",
)
```

The response carries the video as base64 (`interaction.output_video.data`), and the model also emits text — billed at the $9 per million text output rate, inside the same interaction.

## Where the cheap parts of the pipeline should run

Google's $0.07 a second is fair for the video itself and hard to beat with rented GPUs. The surrounding work — expanding a one-line idea into a shot list, writing prompts per shot, captioning and scoring takes, keeping a consistent character description across 20 generations — is plain text work, and paying $1.50 / $9.00 per million tokens for it is wasteful when cheaper models do it.

On Poixe AI, the same Gemini family is available at the platform's 8.0 折 rate: `gemini-helium` is **$1.20 per million input tokens and $6.00 per million output** (official $1.50 / $7.50), `gemini-4-neon` is $2.40 / $12.00, and Nano Banana image generation runs on the same key from $0.24 per million input after the discount. One caveat, stated plainly: Poixe's public model list (188 models on December 29, 2026) contains text and image models, **no video generation model** — the Omni calls above still go to Google with a Google API key and are billed in USD. What Poixe replaces is the text and image side of the same pipeline, at 8.0 折 with a $5 minimum top-up.

## Sources

- [Gemini API pricing — Gemini Omni 1.2 Flash](https://aistudio.google.com/docs/pricing#gemini-omni-1.2-flash) (read 2026-12-29)
- [Gemini Omni Flash model page (limits, versions, pricing footnote)](https://aistudio.google.com/docs/models/gemini-omni-flash) (read 2026-12-29)
- [Generate and edit videos with Gemini Omni Flash](https://aistudio.google.com/docs/omni) (resolution, duration, reference limits, Interactions API sample)
- [Gemini API deprecations — Veo models shut down October 22, 2026](https://aistudio.google.com/docs/deprecations#veo-models)
- [Official Omni sample clip used for the cover frame](https://storage.googleapis.com/generativeai-downloads/videos/omni_misty_mountains_1080p.mp4)
- Poixe AI price table: `https://backend.poixe.com/api/tool/price_v2` and `https://api.poixe.com/v1/models` (queried 2026-12-29)
- [Poixe AI pricing](https://poixe.com/pricing)
