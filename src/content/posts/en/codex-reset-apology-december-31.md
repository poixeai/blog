---
title: "OpenAI's Codex lead apologises for December's reset chaos — another rate-limit reset is scheduled for December 31 (December 2026)"
pubDatetime: 2026-12-31T08:28:00Z
modDatetime: 2026-12-31T08:28:00Z
description: "At 04:13 UTC on December 31, Thibault Sottiaux published an apology for OpenAI's December usage-limit messaging, confirmed that resets are a human decision he made himself, and said another reset was already scheduled when he called the last one 'the last of the year'. What is confirmed, what is not, and how to read your own reset — with the official limit rules."
tags: [codex, openai, rate-limits, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/codex-reset-apology-december-31-cover.png"
---

![codex-reset.com tracker on December 31 2026: last global reset 31 hours ago, Tibo's apology quoted as the latest reset signal](../../../assets/images/blog/codex-reset-apology-december-31-cover.png)

*Third-party tracker codex-reset.com on 2026-12-31: last global reset listed as 31 hours earlier (Dec 30, 09:37 GMT+8), with the apology post quoted as the latest signal. Image: screenshot of codex-reset.com.*

OpenAI's Codex lead apologised publicly on December 31 for how the company communicated usage-limit resets through December — and admitted that when he announced what he called the last reset of the year, another one was already on the calendar.

The post went up at **04:13 UTC on December 31** from Thibault "Tibo" Sottiaux (@thsottiaux), who runs Codex at OpenAI. By 08:05 UTC it had about 2.7 million views and 37.5k likes on X (counts via the fxtwitter API for post `2138488687654748540`).

## What the post actually says

> "I want to say that we're sorry. The amount of stuff we shipped in December is something we should have been way more transparent about. … We gave you 3X the usage on Astra. I then noticed that number was going down as you used it and intervened on several occasions."

Two lines in it are the informative ones for anyone planning work around Codex:

> "Humans here decide when to reset your rate limits. In this particular case, that human was me. Having reviewed the logs, I can confirm the rate limit worked exactly as intended until I disabled it."

> "In the interest of full transparency, at the time of announcing the last reset of the year, I had already scheduled another one. See you tomorrow."

"See you tomorrow" was posted at 20:13 Pacific time on December 30, so in his own timezone the next reset is due **December 31, Pacific time**. A reply an hour and a half later (05:36 UTC) repeated it: "Tomorrow = Reset".

## The December timeline, in UTC

| When (UTC) | Post / event |
|---|---|
| Dec 29, 00:58 | Reply: "We will reset again tomorrow" |
| Dec 30, 00:08 | "OK. We're going, will be propagated by 6pm PST. Last one for a bit, make it count and happy holidays to you all." |
| Dec 30, ~01:37 | Reset propagated (tracker timestamps; codex-reset.com lists this as the last global reset) |
| Dec 31, 00:10 | Reply: "Not today, not today" |
| Dec 31, 04:13 | The apology, ending "See you tomorrow." |
| Dec 31, 05:36 | Reply: "Tomorrow = Reset" |

The December 30 post is the one he now calls "the last reset of the year". Note that it is a promise about propagation, not a scheduled product feature: the December resets have been announced ad hoc on X. Two third-party trackers count the history differently — codex-reset.com lists 70 global resets at a pace of about one every 1.3 days; opentherank lists 84 with a median gap of 2.8 days.

## Confirmed vs. not confirmed

Confirmed: an apology was posted; resets are decided by people, not a fixed schedule; a further reset was scheduled when the previous one was announced; OpenAI has not changed its published prices or limits.

Not confirmed as of 08:20 UTC on December 31: the exact time, which plans or accounts qualify, and whether the reset clears the five-hour window, the weekly meter or both. Several trackers list a "January 1, 08:00 UTC" slot; no OpenAI or Tibo post gives that time, so treat it as a guess. The trackers that put a number on it are modelling a promise, not quoting a deadline — one gives 93% for "before the end of Thursday (Pacific)".

## What the limits look like in OpenAI's own docs

From the official Codex pricing page (checked 2026-12-31):

- Plus, Pro and Business share one allowance between ChatGPT and Codex. Plain Instant replies do not count toward it; higher reasoning or an image generation does. Check **Settings → Usage** for the remaining allowance and reset times.
- The published message estimates are "local messages per five-hour period for Plus and Standard Business. **Pro plans currently have no five-hour limit.**" Weekly limits may also apply.
- When you hit the limit mid-turn, Plus and Pro can fall through to credits you already own; extra credits are sold without changing plans.
- **API-key sessions use separate API pricing, not the ChatGPT allowance** — and "all users may also run extra local chats using an API key, with usage charged at standard API rates."

That last line is the escape hatch when a reset slips into January: run the same work through an API key.

![OpenAI's Codex pricing docs, captured 2026-12-31: shared allowance note, Settings > Usage, credits and API-key billing](../../../assets/images/blog/codex-reset-apology-december-31-2.png)

*OpenAI's official Codex pricing page on 2026-12-31: the shared ChatGPT/Codex allowance, the Settings → Usage pointer and the separate API-key billing note. Image: learn.chatgpt.com/docs/pricing.*

## What an API-key hour costs instead

If you want to stop depending on whether a stranger on X pressed a button, the API route is metered and predictable. On Poixe AI's price sheet on 2026-12-31, `gpt-6.3-astra` lists at **$8 input / $40 output per million tokens**, with cached input at $0.40. Poixe applies a uniform 0.8 discount (8.0 折) to official prices — the same rate shown on its pricing page — which works out to **$6.40 / $32 per million** for that model.

Codex CLI accepts an OpenAI-compatible provider, so an API-key session is a config edit, not a rewrite. The trade-off is real: your subscription allowance is flat-rate and the API is per-token, so a long agentic session can cost more than a month of Plus. The point is that the choice exists — and it does not depend on "tomorrow" landing on time.

## Sources

- Tibo (@thsottiaux) on X, apology post, 2026-12-31 04:13 UTC: https://x.com/thsottiaux/status/2138488687654748540 (metrics queried through the fxtwitter API at 08:05 UTC; mirror of the same text: https://tiboreset.com/X-posts/2026-12-31)
- Related posts: 2026-12-30 00:08 UTC https://x.com/thsottiaux/status/2138086935554113935; 2026-12-31 00:10 UTC https://x.com/thsottiaux/status/2138427656140116438; 2026-12-31 05:36 UTC https://x.com/thsottiaux/status/2138509638547222619
- OpenAI Codex pricing / usage limits: https://learn.chatgpt.com/docs/pricing
- Third-party reset trackers (not affiliated with OpenAI): https://codex-reset.com/ and https://si-reset.com/codex
- Poixe AI price sheet — `chatgpt/default/gpt-6.3-astra` (`price_config` $8 / $0.4 / $40, `level_config` 0.8): https://backend.poixe.com/api/tool/price_v2, queried 2026-12-31; discount explained at https://docs.poixe.com/cn/docs/models-pricing/pricing and https://poixe.com/pricing
