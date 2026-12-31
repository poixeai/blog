---
title: "Midjourney API: there is no official API, no key and no per-image price (December 2026)"
pubDatetime: 2026-12-31T10:05:00Z
modDatetime: 2026-12-31T10:05:00Z
description: "Midjourney's own Community Guidelines say it does not provide an API, and its Terms of Service ban automated access and resale. What 'Midjourney API' services are really selling, what the four subscriptions cost, and what a 1K image costs on a real API — measured, not estimated."
tags: [midjourney, image-generation, pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/midjourney-api-no-official-api-cover.png"
---

![A 1K illustration generated through Poixe AI's nano-banana-2 alias, 2026-12-31](../../../assets/images/blog/midjourney-api-no-official-api-cover.png)

*A 1:1, 1K image generated through Poixe AI with the `nano-banana-2` alias on 2026-12-31. The API reported 1,120 image tokens, which works out to about $0.054 after the platform discount.*

"Midjourney API" is one of the most-completed searches in image generation, and it has an unusually clean answer at the end of 2026: **there is no official Midjourney API, no API key, and no official per-image price.** Every page that shows you an endpoint, a key and a price list is a third-party service, and Midjourney's own rules say those services are not allowed.

Here is what the official docs actually say, what the resellers are selling, and — if you need an HTTP call this week — what a real image API costs per picture.

## Does Midjourney have an API? No, and the docs are explicit

Midjourney's help center has no developer section: no endpoints, no keys, no per-token billing. The statement that settles it sits in the Community Guidelines, under "Unauthorized automation and third party apps are not allowed":

> "With a few rare exceptions that are explicitly granted, Midjourney does not provide an API, nor provide third-party apps or scripts, and automating interactions with Midjourney service is strictly prohibited according to our Terms of Service. Accounts who do not comply with these rules may be blocked."

The Terms of Service (version effective May 27, 2026) say the same thing in contract language:

> "You may not use automated tools to access, interact with, or generate Assets through the Services. You may not resell or redistribute the Services or access to the Service. Only one user may use the Services per registered account."

Both pages were checked on 2026-12-31. Nothing in the help center offers an enterprise endpoint or a waitlist — so "a few rare exceptions" is not a program you can sign up for.

## What a "Midjourney API" service is actually selling

Almost all of them automate ordinary subscriptions: a pool of paid accounts driven by unofficial scripts against the Discord bot or the web app, with a REST wrapper and a credit markup in front. Some also offer a bring-your-own-subscription mode that links your own account. Either way you are renting access to an account, not to a product:

- **It breaks the rules you just read.** Automation and resale are prohibited, and the guidelines say non-compliant accounts may be blocked. Your production pipeline depends on nobody noticing.
- **There is no contract.** No SLA, no versioning, no deprecation notice. A third-party reseller can change image counts per job, credit expiry or price without telling you.
- **Ownership gets murky.** Midjourney's Terms say you own your assets to the fullest extent permitted, but also that a company with more than $1M in annual revenue needs a Pro or Mega plan to own them — on a reseller's pooled account, you are not the subscriber.

## What Midjourney does sell: four human subscriptions

From the official "Comparing Midjourney Plans" page (checked 2026-12-31):

| Plan | Monthly | Annual | Fast GPU time | Relax mode | Concurrent fast jobs | Stealth |
|---|---|---|---|---|---|---|
| Basic | $10 | $96 ($8/mo) | 3.3 hr (200 min) | — | 3 | — |
| Standard | $30 | $288 ($24/mo) | 15 hr | Unlimited images | 3 | — |
| Pro | $60 | $576 ($48/mo) | 30 hr | Unlimited images & SD video | 12 | Yes |
| Mega | $120 | $1,152 ($96/mo) | 60 hr | Unlimited images & SD video | 12 | Yes |

Extra GPU time is $4/hour on every tier. Unlimited Relax generation is the best deal in image generation — **if a person is sitting there prompting**. It is not a programmatic plan: the Terms ban automation, so an app cannot legally lean on Relax, and concurrency caps at 3 or 12 jobs anyway.

## If you need an HTTP call: per-image cost on a real API

Poixe AI serves Google's Gemini image models behind one OpenAI/Gemini-compatible key. Images are billed on a separate "image output" line per million tokens, and the whole bill gets the platform's 8.0 discount (0.8×). The per-image numbers below use Google's token counts per 1K image:

| Poixe alias | Official model | Image output $/1M (list → 8折) | 1K image (list) | 1K image after discount |
|---|---|---|---|---|
| `nano-banana` | gemini-2.5-flash-image | 30 → 24 | ~$0.039 (1,290 tokens) | **~$0.031** |
| `nano-banana-2` | gemini-3.1-flash-image | 60 → 48 | $0.067 (1,120 tokens) | **~$0.054** |
| `nano-banana-pro` | gemini-3-pro-image | 120 → 96 | $0.134 (1,120 tokens) | **~$0.108** |

`GET https://api.poixe.com/v1/models` returned 188 model IDs on 2026-12-31, and the only banana aliases are those three — `gemini-nano-banana-3` (Google's newer $0.0336-per-1K-image model) is not on the gateway yet. Prices above are the `price_v2` snapshot from the same day; top-ups start at $5.

## The call, and the bill I actually got

The Gemini Content route works on Poixe's `/v1beta` path:

```bash
curl -s -X POST "https://api.poixe.com/v1beta/models/nano-banana-2:generateContent" \
  -H "x-goog-api-key: $POIXE_API_KEY" -H "Content-Type: application/json" \
  -d '{
    "contents": [{"role": "user", "parts": [{"text": "A simple flat illustration of an orange cat sitting on a windowsill"}]}],
    "generationConfig": {"responseModalities": ["Text", "Image"], "imageConfig": {"aspectRatio": "1:1", "imageSize": "1K"}}
  }'
```

Skipping `"role": "user"` returns `400 Please use a valid role: user, model.` — I hit that first. With it, the request returned 200 and one `inlineData` image/png part. The metadata: `modelVersion: gemini-3.1-flash-image`, `finishReason: STOP`, and

```json
{"promptTokenCount": 20, "candidatesTokenCount": 1120, "totalTokenCount": 1140,
 "candidatesTokensDetails": [{"modality": "IMAGE", "tokenCount": 1120}]}
```

So one 1K square image = 1,120 image tokens × $60/1M = $0.0672 list, **$0.0538 with the 0.8 discount**, plus 20 input tokens at $0.50/1M (a hundredth of a cent). The cover image is that output; the second figure is the docs page listing the three aliases.

![Poixe docs page for Nano Banana showing the three model aliases](../../../assets/images/blog/midjourney-api-no-official-api-2.png)

*Poixe docs, "Nano Banana 图片生成" (captured 2026-12-31): the alias table maps `nano-banana`, `nano-banana-2` and `nano-banana-pro` to the official Gemini model names.*

## Then again, where Midjourney still wins

If a designer generates 600 images a month by hand, the metered bill is $0.054 × 600 = $32.4, so Standard at $30 with unlimited Relax is cheaper — and Midjourney's house style is a real reason people stay. Pro adds Stealth mode, Pro/Mega include SD video in Relax, and there is no equivalent of "just keep clicking" on a metered API.

What you cannot get from Midjourney is everything that makes an API an API: a stable endpoint, per-image billing, batch runs at 3am, a changelog, a contract. For a product feature, use an image API and budget around $0.03–$0.13 per 1K image. For a person making art, buy the subscription.

## Sources

- Midjourney, Community Guidelines (rule 4, "Unauthorized automation and third party apps are not allowed"): https://docs.midjourney.com/hc/en-us/articles/32013696484109-Community-Guidelines
- Midjourney, Terms of Service, version effective May 27, 2026: https://docs.midjourney.com/hc/en-us/articles/32083055291277-Terms-of-Service
- Midjourney, Comparing Midjourney Plans: https://docs.midjourney.com/hc/en-us/articles/27870484040333-Comparing-Midjourney-Plans
- Google, Gemini API image generation docs (SynthID note, per-image token counts): https://ai.google.dev/gemini-api/docs/image-generation
- Google, Gemini Developer API pricing: https://ai.google.dev/gemini-api/docs/pricing
- Poixe docs, Nano Banana 图片生成: https://docs.poixe.com/cn/docs/models-pricing/nano-banana
- Poixe pricing and live price feed: https://poixe.com/pricing · `https://backend.poixe.com/api/tool/price_v2` (snapshot 2026-12-31)
- Poixe `/v1/models` (188 IDs, snapshot 2026-12-31) and a `nano-banana-2` `generateContent` request made 2026-12-31 10:06 UTC
