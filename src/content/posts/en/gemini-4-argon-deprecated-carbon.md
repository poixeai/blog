---
title: "Gemini 4 Argon is deprecated: requests now route to Gemini 4 Carbon (December 2026)"
pubDatetime: 2026-12-17T00:12:00Z
modDatetime: 2026-12-17T00:12:00Z
description: "Google's December 15 release notes deprecated gemini-4-argon: existing projects auto-route to gemini-4-carbon at Carbon rates and new projects can't call it. What to change in your model string, what Carbon costs, and the Neon and Hydrogen alternatives."
tags: [gemini, deprecation, api-gateway, google]
draft: false
ogImage: "../../../assets/images/blog/gemini-4-argon-deprecated-cover.png"
---

![Google AI Studio: Gemini deprecations page showing the gemini-4-argon notice](../../../assets/images/blog/gemini-4-argon-deprecated-cover.png)

*Google AI Studio's Gemini deprecations page, captured 2026-12-17: `gemini-4-argon` is deprecated and routes to `gemini-4-carbon` from December 15, 2026.*

If you have `gemini-4-argon` hard-coded in a script, a workflow or a gateway config, it is still answering — just not with Argon. Google's December 15 release notes deprecated the model, and existing projects calling it are now silently routed to Gemini 4 Carbon at Carbon rates. New projects cannot call Argon at all.

## What Google changed on December 15

From the release notes and the deprecations page:

| Before December 15, 2026 | After |
|---|---|
| `gemini-4-argon` selectable in Google AI Studio | Deprecated; no longer available in AI Studio |
| Existing projects calling `gemini-4-argon` | Automatically route to `gemini-4-carbon` at Gemini 4 Carbon rates |
| New projects | Cannot call `gemini-4-argon` |
| Recommended replacement | `gemini-4-carbon`; Google suggests `gemini-4-neon` for faster responses |

The deprecations table adds the dates: Argon was released October 13, 2026, and its listed shutdown date is **December 15, 2026**. Because the endpoint still answers via automatic routing, a broken call is unlikely to tell you anything — the model that replies is simply a different one, priced at Carbon's rate.

## What Gemini 4 Carbon costs

From Google's Gemini Developer API pricing page (Standard tier, per 1M tokens in USD):

| Item | Gemini 4 Carbon |
|---|---|
| Input | $4.00 |
| Output (includes thinking tokens) | $20.00 |
| Context caching | $0.20 (implicit caching only; explicit caching not supported) |
| Batch tier | $2.00 / $10.00 |
| Free tier | Not available |

Every token the model processes is billed, including thinking tokens and internal tool instructions when you use grounding. Two details from the same page are worth flagging: Carbon is not available on the free tier at all, and starting **January 12, 2027** cache writes on all Gemini 4 models will cost 1.25x your tier's base input rate, with a default minimum 5-minute TTL for the 95% read discount (0.05x). You can opt out of cache writes before then.

## The same models on Poixe AI

Poixe AI lists every Gemini 4 text model under its upstream ID and applies a flat 20% platform discount (8.0 折) on top of the official rate. Snapshot from its model list and pricing endpoint on 2026-12-17:

| Model ID | Official input / output (per 1M) | Poixe AI (8.0 折) |
|---|---|---|
| `gemini-4-carbon` | $4.00 / $20.00 | $3.20 / $16.00 |
| `gemini-4-neon` | $3.00 / $15.00 | $2.40 / $12.00 |
| `gemini-4-hydrogen` | $1.50 / $7.50 | $1.20 / $6.00 |
| `gemini-4-argon` | $4.00 / $20.00 | $3.20 / $16.00 |

Note that `gemini-4-argon` is still present in the catalog — all 186 models were returned by `GET https://api.poixe.com/v1/models` on 2026-12-17. Presence in a model list is not the same as Google supporting it: pin `gemini-4-carbon` explicitly so that what you pay for and what you read in logs stay the same thing.

## What to change in your code

It is a one-string change. If you call the Gemini API directly, set the model to `gemini-4-carbon`:

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gemini-4-carbon","messages":[{"role":"user","content":"hi"}]}'
```

If you go through a gateway or a tool, model IDs are bare (`gemini-4-carbon`, no `google/` prefix on Poixe). Check `GET /v1/models` once, replace the string everywhere it appears — scripts, `.env` files, agent configs — and rerun one test request. The migration guide Google links to from the deprecation notice covers the reasoning-mode differences between Argon and Carbon.

## Should you move to Neon or Hydrogen instead?

Google's own note suggests `gemini-4-neon` when you want faster responses; Neon is 25% cheaper than Carbon on both input and output. Hydrogen is cheaper again at $1.50 / $7.50 official. The trade-off is capability and speed: Carbon is described as Google's most capable reasoning model, built for complex software engineering, maths and long multi-step agents, while Neon is positioned for faster responses and Hydrogen is the budget tier. For batch jobs and high-volume summarization the cheaper IDs usually win; for agent loops doing deep work, Carbon is the one Argon users were moved to.

## Other Gemini API changes this week

| Date | Change |
|---|---|
| December 16 | `gemini-live-1` generally available on both Free and Paid tiers; `gemini-live-duplex-1` released on `v1beta` |
| December 16 | Live Interactions API adds WebRTC and WebSocket streaming endpoints |
| December 15 | `gemini-decision-2` released on the Decisions API (`v1beta`), zero output tokens, returns yes/no probabilities |
| December 15 | Lyria 4 (`lyria-4`) generally available: $0.10 per request including each edit turn, paid tier only, no free tier |

![Google AI Studio release notes, December 16, 2026](../../../assets/images/blog/gemini-4-argon-deprecated-2.png)

*Google AI Studio release notes, December 16, 2026: Gemini Live 1 and Gemini Live Duplex 1.*

If your stack is text-only, the Argon routing is the item that affects your bill this week; the rest is worth knowing if you use voice or audio endpoints.

## Sources

- Google AI Studio — Gemini API release notes, December 15, 2026: https://aistudio.google.com/docs/changelog (checked 2026-12-17)
- Google AI Studio — Gemini deprecations: https://aistudio.google.com/docs/deprecations (checked 2026-12-17)
- Google AI Studio — Gemini Developer API pricing: https://aistudio.google.com/docs/pricing (checked 2026-12-17)
- Google AI Studio — Gemini 4 Carbon migration guide: https://aistudio.google.com/docs/whats-new-gemini-4-carbon
- Poixe AI model list: https://api.poixe.com/v1/models (186 models, checked 2026-12-17)
- Poixe AI pricing: https://poixe.com/pricing
- Poixe docs — Pricing and discounts: https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe docs — Base URL: https://docs.poixe.com/en/api-reference/introduction/base-url
