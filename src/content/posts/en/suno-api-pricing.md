---
title: "Suno API pricing in 2027: no public price list, a sign-in-gated portal, and third-party routes from $0.06 a request"
pubDatetime: 2026-12-30T23:10:00Z
modDatetime: 2026-12-30T23:10:00Z
description: "Suno has no public API price list: platform.suno.com is a sign-in-only portal and suno.com/pricing never mentions an API. Here are the consumer plan numbers, what six third-party Suno API routes charge per request, and the official alternatives (Lyria 4 at $0.10 a song, HappyShrimp at ¥0.2)."
tags: [suno, music-generation, api-pricing, third-party]
draft: false
ogImage: "../../../assets/images/blog/suno-api-pricing-cover.png"
---

![Suno pricing page showing Free, Pro, Premier and Platinum plans](../../../assets/images/blog/suno-api-pricing-cover.png)

*Image: suno.com/pricing, with the Annual toggle on (checked December 31, 2026). None of these plans includes API access.*

Search "Suno API price" and you get numbers that disagree by 5x. The reason is boring: **Suno does not publish an API price list**. Its consumer pricing page has no API line at all, and its developer portal sits behind a sign-in. Everything else — $0.06, $0.10, $0.29 per song — comes from third-party resellers who wrap the same model family.

Here is what each of those numbers actually means, checked on **December 31, 2026**.

## Does Suno have an official API?

Yes, but it is not self-serve in the way OpenAI or Anthropic are. `platform.suno.com` now advertises "Make music with the Suno API — generate original songs, covers, and mashups from a single prompt — Suno's music generation engine behind a simple REST API." The only thing you can do without an account is read that headline.

![Suno Platform sign-in gate: make music with the Suno API, sign in with Google or an email code](../../../assets/images/blog/suno-api-pricing-2.png)

*Image: platform.suno.com (December 31, 2026) — every path, including /docs and /pricing, resolves to this sign-in gate.*

We checked `/`, `/docs`, `/pricing`, `/models`, `/api/overview` and `/llms.txt` on December 31: all six returned the same sign-in page (Google account or emailed code). There is no public doc, no public model list, and no public price. Third-party guides dating from December 2026 describe the API as a partner beta; whatever the current access rules are, you cannot read them without signing in — and you should not assume a Suno subscription unlocks a developer key. It does not appear to.

## What Suno charges consumers (not API prices)

These numbers are real and readable on `suno.com/pricing`, and they are the source of a lot of the confusion: people quote a consumer plan as if it were API pricing.

| Plan | Monthly | Annual | Credits / month | Downloads / month | Commercial rights |
|---|---|---|---|---|---|
| Free | $0 | $0 | 50 credits / day | none | no |
| Pro | $10 | $8 ($96/yr) | 2,500 | 20 | yes |
| Premier | $30 | $24 ($288/yr) | 10,000 | 60 | yes |
| Platinum | $120 | $100 ($1,200/yr) | 15,000 (+20,000 visual credits) | 120 | yes |

Suno's help center says a Free plan's 50 daily credits make about 10 songs, which puts a song near 5 credits. Run that against the download caps and you get the real per-song figure for a subscription: Pro at 20 downloads a month is roughly **$0.50 per exported song**; Premier at 60 downloads is also about $0.50. Unused monthly credits expire. And none of it can be driven from code.

## What third-party "Suno API" routes actually charge

The third-party market is where the search results come from. Billing units differ — per completed request, per generation, per returned track — so a table with one column is misleading. These are each vendor's own published rates, checked December 31, 2026:

| Route | Price | Unit | Notes |
|---|---|---|---|
| reAPI | $0.06 | completed request | returns 2 takes; 60 credits at $0.001/credit; 19 async operations |
| SunoAPI.com | $0.1111 | request | $20 credit pack = 3,600 credits = 180 requests |
| SunoAPI.com (monthly) | $0.10 | request | $20/mo = 4,000 credits; annual $192 = $0.08/request |
| BeatAPI | $0.10 | call | flat across suno-v6, v6-mini, v6-wild; 1–2 tracks |
| MusicAPI | $0.11–$0.30 | generation | 15 credits per generation, rate depends on tier |
| Apiframe / EvoLink / Atlas Cloud / CometAPI | $0.11 / $0.118 / $0.132+ / $0.144 | call | figures from BeatAPI's comparison table |

BeatAPI also lists the add-ons, which is where budgets break: `replace_section` $0.042, 2-stem split $0.084, 12-stem split $0.42, WAV and lyrics $0.0033. reAPI prices its 19 operations individually ($0.06 for a song request or for `suno-speech`; sound effects deduct 13 credits, about $0.013). The cheapest headline, $0.06 for two takes, is **$0.03 per returned track** — but only if both takes are usable.

## The official alternatives, at published prices

If what you want is a music model with *public* pricing and no reseller in front of it, there are two:

- **Google Lyria 4** (`lyria-4`) on the Gemini API: **$0.10 per song**, billed per request, and each editing turn is another request. No free tier. 48 kHz stereo, up to 5 minutes.
- **Alibaba HappyShrimp 2.0** (快乐虾米) on the Qwen AI Platform: **¥0.2 per song**, ¥0.4 with reference audio, up to 10-minute songs (December 25, 2026).

Both are documented. Neither requires you to trust an anonymous "Suno API" reseller's SLA.

## The catches nobody puts in the price table

1. **No Suno SLA on reseller routes.** The resellers themselves say they run on unofficial or beta paths without a copyright indemnity from Suno. Fine for a prototype, a risk for anything you ship commercially.
2. **Per-call is not per-song.** A generation call often returns 1–2 tracks; a regeneration is another call; stems and WAV are billed separately. A "cheap" $0.06 route with a 12-stem workflow is no longer $0.06 per finished asset.
3. **Your consumer credits cannot become API credits.** Separate billing units, separate expiry rules.
4. **Async only.** These wrappers all work as submit-a-task-then-poll; plan retries and idempotency keys, because failed tasks may be refunded or reserved.

## Can you call Suno through a relay like Poixe AI?

Checked on **December 31, 2026**: Poixe AI's `/v1/models` returned **188 models** and none of them were Suno, Lyria or HappyShrimp IDs, so music generation is not available through that gateway today. Its 8.0 折 pricing and free tier cover text, coding and image work; for a music project you'd buy music generation directly from Google, Alibaba, or one of the resellers above, and keep the text side (lyrics, prompts, metadata) on the cheaper key.

## Sources

- Suno pricing page — https://suno.com/pricing (checked 2026-12-31)
- Suno Platform sign-in portal — https://platform.suno.com (checked 2026-12-31)
- reAPI Suno API pricing — https://reapi.ai/blog/suno-api-pricing (updated Nov 2026)
- BeatAPI Suno API pricing — https://beatapi.io/blog/suno-api-pricing (updated 2026-12-23)
- SunoAPI.com pricing — https://sunoapi.com/pricing (checked 2026-12-31)
- MusicAPI Suno API pricing — https://musicapi.ai/suno-api-pricing (checked 2026-12-31)
- Gemini API pricing, Lyria 4 — https://ai.google.dev/gemini-api/docs/pricing (checked 2026-12-31)
- Poixe AI model list — https://api.poixe.com/v1/models (188 models, 2026-12-31)
