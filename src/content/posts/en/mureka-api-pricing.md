---
title: "Mureka API pricing: $0.03 to $0.50 per song, a $10 minimum top-up, and two songs by default (December 2026)"
pubDatetime: 2026-12-31T04:10:00Z
modDatetime: 2026-12-31T04:10:00Z
description: "Mureka publishes its full API rate card: $0.03 per song on V7.6, $0.045 on O2/V8/V9, $0.15 on V9.5/V9.6, and $0.50 for prompt-to-song on V9.5. Top-ups run from $10 (1 concurrent request) to $30,000 (150), and each request asks for two songs by default. Verified on platform.mureka.ai, December 31, 2026."
tags: [mureka, music-api, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/mureka-api-pricing-cover.png"
---

![Mureka API pricing table for lyrics to song, showing $0.03, $0.045 and $0.15 per song by model](../../../assets/images/blog/mureka-api-pricing-cover.png)

*Image: platform.mureka.ai/pricing, Song Generation table (checked December 31, 2026).*

Most music-generation APIs hide their prices behind a sign-in. Mureka does not: `platform.mureka.ai/pricing` lists a price for every endpoint and model, in dollars, per song. What it does not put in one place is how those numbers add up — billing is per generated song, requests return two songs by default, and your concurrency limit is tied to how much you topped up in a single purchase.

Here is the whole rate card, checked on **December 31, 2026**.

## Mureka API pricing per song (official table)

Prices are per generated result, not per API call. The same model costs more on the prompt-to-song route than when you supply lyrics yourself.

| Route | Models | Price |
|---|---|---|
| Lyrics to song | V7.6 | $0.03 / song |
| Lyrics to song | O2, V8, V9 | $0.045 / song |
| Lyrics to song | V9.5, V9.6 | $0.15 / song |
| Prompt to song | V7.6, O2, V8, V9 | $0.30 / song |
| Prompt to song | V9.5, V9.6 | $0.50 / song |
| Instrumental (BGM) | V7.6 / V8, V9 / V9.5, V9.6 | $0.03 / $0.045 / $0.15 per track |
| Soundtrack (image or video to music) | V7.6, V8, V9, V9.5 | $0.10 / song |
| Lyrics only | lyric model | $0.009 / set, $0.002 / line |
| Extend song | V7.6 / V8 | $0.036 / $0.10 per song |
| Remix | V8 / V9.5 | $0.20 / $0.50 per song |
| Region editing | V8 | $0.10 / song |
| Single track (accompaniment) | V8 | $0.09 / song |
| Recognize song / Describe song | — / analysis model | $0.01 / $0.10 per song |
| Music transcription | transcribe model | $0.20 / song |

The add-ons are where a per-song budget quietly grows: stem export runs $0.06 (5 stems), $0.20 (vocal + instrumental) or $0.70 (12 stems) per song, vocal cloning is listed at $5 and $3.50 per voice, MIDI singing is $1.50 per minute ($0.025 per second), text-to-speech is $4.90 per hour, and SkyAudio — dialogue, music and effects together — is $9 per hour ($0.0025 per second). Music video is billed per **output second**, $0.013 to $0.62 depending on the model, so a 30-second clip can outprice a hundred songs.

## What one request actually costs

The pricing page states it plainly under every song route: *"Generate up to 3 songs per time (Default is 2)."* That default is the number to watch. On V9.5, a lyrics-to-song request with no `n` set is two results at $0.15 — **$0.30 a request**. Same shape elsewhere: $0.09 on V9, $0.06 on V7.6, and $1.00 for a default prompt-to-song call on V9.5. If you only want one take, pass `n` explicitly.

Duration is automatic unless you ask otherwise, and only V9.5 and V9.6 support it: 2 to 5 minutes, via the `duration` parameter (changelog, November 17, 2026). Out-of-range values, or `duration` on a model that does not support it, return HTTP 400 with no task created and no charge.

## The top-up tiers are your concurrency limit

There is no monthly subscription. You buy credits, and the size of the single purchase sets how many generation tasks can run at once.

| Top-up | Concurrent requests |
|---|---|
| $10 (TRIAL, one-time per account) | 1 |
| $1,000 | 5 |
| $3,000 | 15 |
| $5,000 | 25 |
| $30,000 | 150 |

Mureka's own purchase note is the trap: concurrency is counted **per purchase, not cumulatively**. Buying $1,000 five times leaves you at 5 concurrent requests, not 25. Credits are valid for 12 months from your last recharge, a new recharge extends the validity of all existing balance, and refunds are not supported. The API platform is also billed separately from a Mureka consumer membership — website credits do not carry over.

## Getting a key and making the first call

Keys live under **API Keys** in the dashboard. The base URL is `https://api.mureka.ai`, authentication is a bearer token, and generation is asynchronous: you create a task, then poll a query endpoint.

```bash
curl https://api.mureka.ai/v1/song/generate \
  -H "Authorization: Bearer $MUREKA_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"lyrics":"[Verse]\n...","model":"auto","prompt":"r&b, slow, passionate, male vocal"}'
```

The response is `{id, created_at, model, status, trace_id}` with `status: "preparing"`. In the docs the pricing labels (V7.6, O2, V9.5) map to API model strings like `mureka-7.6`, `mureka-o2`, `mureka-9.5`, and the quickstart example accepts `"auto"`. There is also an official skill bundle if you want to drive it from a coding agent: `npx skills add Mureka-ai/mureka-skills -g --skill '*'`.

![Mureka API quickstart page showing the base URL, bearer authentication and a curl request to /v1/song/generate](../../../assets/images/blog/mureka-api-pricing-2.png)

*Image: platform.mureka.ai/docs/en/quickstart.html (December 31, 2026).*

## Things the pricing page does not tell you

- **Region blocks.** The error-code page lists `403 Forbidden` for "accessing the API from an unsupported region" as a separate case from a bad key. If your calls fail with 403, test from another network before blaming the token.
- **Two different 429s.** One means you exceeded your concurrent-request limit; the other means you are out of credits. Same status code, opposite fix.
- **Remix changed defaults.** Since November 12, 2026, remix requests without a `model` field default to `mureka-9.5` ($0.50/song); send `"model": "mureka-8"` to stay on the $0.20 route.
- **No refunds, 12-month clock.** Credits expire 12 months after your last recharge and expired balance is not refundable, per the FAQ.
- **Commercial rights are included** on paid API calls: the FAQ grants full usage rights for commercial products, ads and video.

## Does Poixe AI carry Mureka?

No. Poixe's `/v1/models` lists 188 model IDs (checked December 31, 2026) and none of them are music models — Poixe is a text/image/voice LLM gateway with flat 20% off list prices and a $5 minimum top-up, not a music API reseller. So a music pipeline still pays Mureka directly. Where Poixe fits is the rest of the stack: lyric writing, prompt rewriting and captioning for soundtrack requests can run on the same key as your coding Agent, at 8折 list price.

## Sources

- Mureka API pricing — https://platform.mureka.ai/pricing (checked December 31, 2026)
- Mureka API quickstart — https://platform.mureka.ai/docs/en/quickstart.html
- Mureka API changelog — https://platform.mureka.ai/docs/en/changelog.html
- Mureka API FAQ and error codes — https://platform.mureka.ai/docs/en/faq.html , https://platform.mureka.ai/docs/en/error-codes.html
- Poixe AI model list and pricing — https://api.poixe.com/v1/models , https://poixe.com/pricing
