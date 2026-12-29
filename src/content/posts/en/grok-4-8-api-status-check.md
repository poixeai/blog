---
title: "Grok 4.8 API is still not in the docs: grok-4.7 remains latest on December 29, and three ways to check before you build"
pubDatetime: 2026-12-29T14:15:00Z
modDatetime: 2026-12-29T14:15:00Z
description: "Musk promised a Grok 4.8 beta shortly after Christmas. On December 29 the xAI developer docs still list grok-4.7 as the newest model at $2/$6 per million tokens, the newest release note is about 429 ramp limits, and Poixe AI's /v1/models shows 17 grok IDs with no grok-4.8. Here is how to check the docs and a model list yourself."
tags: [grok, xai, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/grok-4-8-api-status-check-cover.png"
---

![Grok developer documentation Models page showing Grok 4.7 as the flagship model with 500k context, $2.00 input and $6.00 output per 1M tokens](../../../assets/images/blog/grok-4-8-api-status-check-cover.png)

*The Grok API Models page as of December 29, 2026: grok-4.7 on top, 500k context, $2.00 input / $6.00 output per million tokens. No grok-4.8 card, no 4.8 pricing.*

On December 24, 2026, Elon Musk posted that xAI would "release at least a beta version of" the 1.8T looped Grok 4.8 "shortly after Christmas." Today is December 29 — five days past Christmas — and the developer documentation has not moved.

We checked two pages directly on **December 29, 2026**:

| Checked | Result |
|---|---|
| Newest model on the Models page | `grok-4.7` (labelled Latest in the sidebar) |
| grok-4.7 context | 500K tokens |
| grok-4.7 price (< 200K prompt tokens) | $2.00 input / $0.50 cached / $6.00 output per 1M tokens |
| grok-4.7 price (≥ 200K prompt tokens) | $4.00 / $1.00 / $12.00 |
| Any mention of `grok-4.8` or `grok-4.9` | None |
| Newest release-notes entry | December — "Ramp limits" (429 with code `slow_down`) |
| Poixe AI `/v1/models` (Dec 29) | 17 grok IDs, newest `grok-4.7`, no `grok-4.8` |

## What the docs say this week

The December release note is not a model launch. It is a rate-limit note: sudden sharp increases in usage on a model can return a `429` with code `slow_down`. Useful if you are retry-looping, but not a Grok 4.8 entry.

The other entries above the fold are equally unexciting: `grok-build-0.1` reached end of life on November 19; `grok-imagine-image-quality` and `grok-imagine-image-pro` now route to `grok-imagine-image-2.0-low`; in October, Grok Voice 3.0 replaced 2.0 and `grok-voice-latest` was repointed. That is what a quiet release log looks like five days after a promised beta.

## Three ways to check it yourself before you build

1. **Read the models page as markdown.** The docs ship a `.md` copy for LLM crawlers, which is also the fastest way to diff prices without a browser:
   ```bash
   curl -s https://docs.grok.com/developers/models.md | head -20
   curl -s https://docs.grok.com/developers/release-notes.md | head -20
   ```
   If a Grok 4.8 card exists, it will be the first row of the Text API Pricing table.
2. **Grep your gateway's model list.** On Poixe AI:
   ```bash
   curl -s https://api.poixe.com/v1/models | grep -o '"id":"[^"]*grok[^"]*"' | sort
   ```
   On December 29 this returns 17 IDs — `grok-4.7`, `grok-4.6`, `grok-4.5`, `grok-4.3`, `grok-4`, `grok-4-latest`, the dated `grok-4-0709`, and the older `grok-3` family. No `grok-4.8`.
3. **Watch the alias, not the rumour.** The docs explain aliases: `<modelname>` and `<modelname>-latest` track the latest stable version, while `<modelname>-<date>` pins a release. If xAI ships 4.8 as a beta, expect a new explicit ID rather than a silent swap — pin the dated ID once it appears.

## What you should not do with "Grok 4.8" right now

There is no published context window, no price, no rate-limit tier and no date. The only number on the record is the 1.8T looped architecture Musk described on December 24 and the cluster of Artificial Analysis scores around it. Anything that quotes a Grok 4.8 API price today is extrapolating, not reporting. This also does not mean 4.8 is cancelled or delayed indefinitely: a beta can reach testers before documentation catches up, and a consumer app can get a model before the API does.

## The safe thing to build on today

If you need Grok now, `grok-4.7` is the documented newest model, and on Poixe AI its list price carries the platform's **8.0 折**: $1.60 input / $0.40 cached input / $4.80 output per million tokens, with long-context prompts (200K+) at $3.20 / $0.80 / $9.60. Base URL is `https://api.poixe.com/v1` (OpenAI-compatible); the minimum top-up is $5.

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"grok-4.7","messages":[{"role":"user","content":"hi"}]}'
```

When 4.8 shows up in `/v1/models`, switching is a one-line change to the `model` field. Until then, the docs are the source of truth, and the docs still say 4.7.

## Sources

- [Grok developer documentation: Models (checked 2026-12-29)](https://docs.grok.com/developers/models) and its [markdown copy](https://docs.grok.com/developers/models.md)
- [Grok developer documentation: Release notes (checked 2026-12-29)](https://docs.grok.com/developers/release-notes)
- [@elonmusk on X, December 24, 2026: "We decided to go with the 1.8T looped model for Grok 4.8…"](https://x.com/elonmusk/status/2136222634945790377)
- [Poixe AI model list](https://api.poixe.com/v1/models) (17 grok IDs, checked 2026-12-29)
- [Poixe AI pricing](https://poixe.com/pricing)
