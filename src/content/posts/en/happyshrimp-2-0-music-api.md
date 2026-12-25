---
title: "Alibaba's HappyShrimp 2.0 generates 10-minute songs at ¥0.2 each — and edits one lyric line without regenerating the track (December 2026)"
pubDatetime: 2026-12-25T17:20:00Z
modDatetime: 2026-12-25T17:20:00Z
description: "Alibaba released HappyShrimp 2.0 (快乐虾米) on December 25, 2026: vocal cloning with duet control, up to three reference audio clips, second-level lyric and melody edits, and 10-minute compositions. The API is live on the Qwen AI Platform as happyshrimp-2.0 at ¥0.2 per song, ¥0.4 with reference audio, 200 RPM, no free trial."
tags: [alibaba, happyshrimp, music-generation, api, pricing]
draft: false
ogImage: "../../../assets/images/blog/happyshrimp-2-0-music-api-cover.png"
---

![Alibaba's HappyShrimp-2.0 model page on the Qwen AI Platform, showing ¥0.2 per song without reference audio and ¥0.4 with](../../../assets/images/blog/happyshrimp-2-0-music-api-cover.png)

*The official model page on the Qwen AI Platform: ¥0.2 per song without reference audio, ¥0.4 with it, 200 RPM, no free trial. Screenshot taken 2026-12-25.*

Alibaba released **HappyShrimp 2.0** (快乐虾米) on **December 25, 2026**, an upgrade to its music-generation model that ships on web, Android and — new this version — as a paid API on the Qwen AI Platform. The pitch is less "type a prompt, get a song" and more "keep the track, fix the one line you hate", which is where most AI music tools still fall down.

## What 2.0 actually changes

| Capability | What it does |
|---|---|
| **Vocal cloning** | Copies not just timbre but phrasing, articulation and regional accent; supports two-voice duets where natural language assigns verses, choruses and harmonies |
| **Multi-reference (up to 3 clips)** | Pick which element comes from which clip — melody, vocal, genre, motif, sample, rhythm, arrangement — and fuse them into a new track |
| **Fine-grained editing** | Rewrite a lyric line or adjust a melody at second-level precision without regenerating the song; timbre, arrangement and structure stay put |
| **Long form** | Up to **10 minutes** per generation, with section-by-section planning (intro length, instrument, vocal entry, key change, fade-out) |

Alibaba's own description on [the model page](https://www.qianwenai.com/models/happyshrimp-2.0) covers text-to-music and reference-to-music, up to three reference clips, a 10-minute ceiling and second-level lyric/melody edits — so the feature list is the vendor's, not a third-party reading of a demo.

![HappyShrimp 2.0 launch poster: precise vocal imitation, reference-based creation, tracks up to 10 minutes](../../../assets/images/blog/happyshrimp-2-0-music-api-2.jpg)

*Alibaba's launch poster for HappyShrimp 2.0, via IT之家 (December 25, 2026).*

## The API: ¥0.2 a song, ¥0.4 with reference audio

The model page lists model ID `happyshrimp-2.0`, deployed in mainland China (cn-beijing), with:

- **Music generation, no reference audio: ¥0.2 per song**
- **Music generation, with reference audio: ¥0.4 per song**
- **200 RPM**, input text + audio, output audio + text
- **No free trial quota** — the page states the model has no free allowance
- Page last updated **2026-12-25**

Because billing is per song, not per second, a 3-minute track and a 10-minute track cost the same ¥0.2. Calls are asynchronous: the endpoint is `https://cn-beijing.maas.qianwenaiapi.com/api/v1/services/aigc/music-generation/music-synthesis`, you authenticate with `Authorization: Bearer <DASHSCOPE_API_KEY>` and send `X-DashScope-Async: enable`, then poll the returned task ID — the standard DashScope async-job pattern used across Alibaba's generation models. The model page's "调用 API" button generates the request body for you; third-party coverage also reports a 5-job concurrency limit and a 500-task async queue, which is worth checking against your own rate limits before you build a batch pipeline.

## Three catches worth knowing

**No published benchmarks.** There is no third-party blind listening test or Elo ranking for HappyShrimp 2.0 at launch — every quality claim here is Alibaba's. If you are choosing a music model for a product, generate the same ten prompts on two models and judge them yourself.

**Vocal cloning is a rights question, not a feature.** The page and press materials celebrate copying a singer's phrasing and accent. Cloning a named artist's voice is where Chinese copyright and personality-rights disputes actually start; the safe use is your own voice or licensed reference audio.

**It is not on every gateway yet.** Music models are a separate category from chat models. Checking Poixe AI's live list on 2026-12-25 returned 188 model IDs, all text/multimodal — no music model — so for now HappyShrimp runs on Alibaba's own key. On the text side (lyrics, prompts, song descriptions), [Poixe AI](https://poixe.com/pricing) still covers the LLM half on one key at 20% off list from $5 via `https://api.poixe.com/v1`.

## Who should care

If you produce short dramas, vlogs or podcasts and currently pay a per-generation subscription, ¥0.2 per song with second-level editing is the cheapest workflow yet — the edit step is what saves money, because you no longer burn a whole generation to change one line. If you are making a music product, the interesting part is the async API: at 200 RPM and a 500-task queue, it is sized for batch background music rather than one-off demos.

HappyShrimp 2.0 is live on happyshrimp.cn, on Android, and through partners including 鲸锐 AI, 万镜一刻, updream, MVLAND, 跳跃视界 and Tunee as of launch day.

## Sources

- Qwen AI Platform — HappyShrimp-2.0 model page (capabilities, ¥0.2 / ¥0.4 per song, 200 RPM, no free trial, updated 2026-12-25): https://www.qianwenai.com/models/happyshrimp-2.0 — screenshot and HTML checked 2026-12-25
- IT之家 — 阿里快乐虾米 HappyShrimp 2.0 音乐模型发布，可对音色、旋律、歌词进行精细化编辑与组合 (2026-12-25 16:52): https://www.ithome.com/1/047/576.htm
- AICoder News — Alibaba releases HappyShrimp 2.0 with 10-minute tracks and DashScope API at 0.2 RMB/song (2026-12-25): https://aicoder.com/news/news-20261225-alibaba-happyshrimp-2-0-music-model-api
- Poixe AI model list, checked 2026-12-25: `GET https://api.poixe.com/v1/models` → 188 ids, no music-generation model
- Poixe AI pricing: https://poixe.com/pricing
