---
title: "Meta Muse Video 2 and Muse Image 2: 30-second clips with sound for $2.40, images at $0.01 (2026)"
pubDatetime: 2026-12-17T07:10:00Z
modDatetime: 2026-12-17T07:10:00Z
description: "Meta's Muse Video 2 makes 4–30 second 720p clips with synchronized audio at $0.08 per second; Muse Image 2 costs $0.01 per image. Specs, price math, endpoints — and whether an API relay carries it yet."
tags: [meta, video-generation, image-generation, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/meta-muse-video-2-image-2-cover.png"
---

![A stylized plush character walking down a street at golden hour, from Meta's Muse Image 2 announcement](../../../assets/images/blog/meta-muse-video-2-image-2-cover.png)

*From Meta's announcement art for Muse Image 2: one of the images the model produced for the launch. Image: Meta Newsroom.*

Meta announced **Muse Video 2** and **Muse Image 2** on December 16, 2026 — its most capable models for making and editing video and images, according to the newsroom post. Clips run 4 to 30 seconds at 720p, and the sound comes with the picture instead of being an extra step. The developer docs landed at the same time, and they are unusually specific about price: **$0.08 per second of video, $0.01 per image**, no platform fee mentioned.

## What Meta shipped

![Muse Image 2 editing a photo of a dog on a snowfield with a one-line prompt](../../../assets/images/blog/meta-muse-video-2-image-2-2.png)

*The developer blog's header: an existing photo plus "give me back the exact same image, but it's now golden sunset light." Image: Meta Model API blog.*

Muse Video 2 builds a clip from text, reference images, input video, or input audio. It can continue a clip from its final frame, restyle an existing one, and reuse a voice or a music line across shots. The defaults and limits from the docs:

| | Muse Video 2 | Muse Image 2 |
|---|---|---|
| Model ID | `muse-video-2.0` | `muse-image-2.0` |
| Endpoint | `POST /v1/videos` (job + poll) | `POST /v1/images/generations`, `/v1/images/edits` |
| Price | $0.08 per second generated; input video also $0.08 per second | $0.01 per image |
| Output | MP4, H.264 24 fps, AAC audio | webp / png / jpeg, base64 |
| Size | 4–30 s, 720p, six ratios (16:9, 9:16, 4:3, 3:4, 1:1, 21:9) | up to ~4.6 MP, 1:4–4:1, 1–10 images per request |
| References | up to 20 images, 5 videos, 5 audio clips | up to 10 input images |
| Notes | render takes ~1–4 min, file kept 30 days | no history between calls; send the edited image back |

The audio track and reference images are included in the video price. Sending an input video — whether you edit it or continue it — is billed at the same $0.08 per second, so a 10-second clip that you edit costs $0.80 to send in and $0.80 for the output.

## What it costs in practice

The arithmetic is boring, which is the point:

| Job | Math | Cost |
|---|---|---|
| Shortest clip, 4 s | 4 × $0.08 | $0.32 |
| Default clip, 10 s | 10 × $0.08 | $0.80 |
| 20-second ad cut | 20 × $0.08 | $1.60 |
| Max-length 30 s clip | 30 × $0.08 | $2.40 |
| 10 images | 10 × $0.01 | $0.10 |
| 30-s story as three 10-s clips | 3 × 10 × $0.08 | $2.40 |

Meta's docs say **about 10 seconds is the sweet spot** for quality and prompt-following; longer single takes hold one continuous action well but drop beats from a detailed script. So the realistic budget for a 30-second story is several 10-second generations, not one 30-second one — and every retake costs a full generation. Muse Image 2 is almost an afterthought at a cent: generating the character sheets, locations and first frames the video model conditions on costs a few cents.

## The engineering details worth knowing

- **Images are easy to wire up.** The endpoints share paths with the OpenAI Images API, so the OpenAI SDK works when pointed at `https://api.meta.ai/v1`. Muse Image 2 is *not* available through Responses or Chat Completions.
- **Video is not SDK-friendly.** `POST /v1/videos` returns a job, you poll `GET /v1/videos/{id}` until `completed`, then download the MP4 from `/content`. The docs warn that the OpenAI SDK's `videos.create` sends a multipart form the endpoint rejects — call it over plain HTTP.
- **Input video is checked strictly.** MP4 or MOV, exactly one of the listed 720p sizes, exactly 24 fps, no rotation metadata, at least 4 seconds each and at most 30 seconds in total. A phone clip with a rotation flag fails the request; the docs suggest an ffmpeg pre-pass.
- **Agents get markdown skill files.** The dev blog tells you to point any coding agent (Muse Code included) at `dev.meta.ai/docs/skills/image-generation.md`, `…/muse-video-2-guide.md`, `…/muse-image.md` and `…/muse-video.md` and let it follow the prompting rules. That is the same pattern Meta used for its earlier models: the "prompting guide" is now a file a tool reads.
- **Muse Code** itself installs with a one-line script (`curl -fsSL https://dev.meta.ai/install.sh | bash` on macOS and Linux, plus Windows), and the models also show up in the Muse app, Meta AI, Instagram, Edits, WhatsApp and Messenger, and on fal, Higgsfield and Runway. Adobe Firefly says it is coming soon.
- **Limits Meta admits:** characters stay *approximately* consistent, voices can change from clip to clip, music may not carry over when you continue a clip, and the only resolution is 720p. Outputs carry Meta's Content Seal invisible watermark.

## Is it on an API relay yet?

No. Poixe AI's `GET /v1/models` returned **186 models on 2026-12-17** and none of them is a `muse-*` ID; the model list has no video models at all. Its image coverage is the Gemini image family (`gemini-3-pro-image-preview`, `gemini-3.1-flash-image*`, `gemini-2.5-flash-image`, `gemini-3-pro-image`), where the cheapest option sits at $0.039 per image according to our [Nano Banana guide](https://poixeai.github.io/blog/posts/en/nano-banana-api-guide/) — four times Muse Image 2's $0.01, though on a different platform with a different model.

That's the practical split right now: Meta's models are cheaper per image and the only way to get 30-second clips with sound from a single API call, but the key, the billing and the $0.08-per-second meter are all Meta's own at `api.meta.ai`. A relay like Poixe is where you go for one key across Gemini, Claude, GPT and DeepSeek text and image models — not for this one yet. If Meta lists Muse on aggregators the way it did with its earlier media models, this comparison gets more interesting; until then, sign up with the Meta Model API directly and keep the video jobs at 10 seconds.

## Sources

- Meta Newsroom — Tell Your Story With New Muse Image and Video Features (Dec 16, 2026): https://about.fb.com/news/2026/12/introducing-muse-image-2-muse-video-2-new-ai-features/
- Meta Model API blog — Start creating with Muse Image 2 and Muse Video 2: https://dev.meta.ai/resources/blog/build-with-muse-image-2-and-muse-video-2
- Meta Model API docs — Image generation with Muse Image: https://dev.meta.ai/docs/muse-image.md
- Meta Model API docs — Video generation with Muse Video 2: https://dev.meta.ai/docs/muse-video.md
- Meta Model API docs — Pricing and rate limits: https://dev.meta.ai/docs/pricing-rate-limits
- Poixe AI model list: https://api.poixe.com/v1/models (186 models, checked 2026-12-17)
- Poixe AI blog — Nano Banana API on Poixe AI: https://poixeai.github.io/blog/posts/en/nano-banana-api-guide/
