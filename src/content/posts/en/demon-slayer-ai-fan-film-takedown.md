---
title: "Sony took down a 103-minute AI Demon Slayer film: 5 days, 200,000 Kling credits, about $2,000"
pubDatetime: 2026-12-29T02:24:00Z
modDatetime: 2026-12-29T02:24:00Z
description: "One person turned the unadapted Demon Slayer finale into a 103-minute film in five days with Kling 4.5, Antigravity, Claude and Suno. It drew 17.1 million views before Sony Music Entertainment Japan had it removed on December 28. Here is what the creator said, what the credits actually cost per finished second, and why non-profit did not protect it."
tags: [ai-video, kling, copyright, ai-anime]
draft: false
ogImage: "../../../assets/images/blog/demon-slayer-ai-fan-film-takedown-cover.jpg"
---

![Official still from Demon Slayer: Kimetsu no Yaiba Infinity Castle showing Shinobu Kocho](../../../assets/images/blog/demon-slayer-ai-fan-film-takedown-cover.jpg)

*An official still from Demon Slayer: Kimetsu no Yaiba Infinity Castle (Aniplex / ufotable, via Deadline). The AI fan film adapted the manga arc that comes after this film.*

A solo creator on X, **@Ezjie2**, posted a 103-minute AI-generated film on **December 26, 2026** that adapted the "Sunrise Countdown" arc — the final arc of Demon Slayer that ufotable has not turned into a movie yet. By **December 28** it was gone: Sony Music Entertainment Japan, the parent of Aniplex, had it removed from X and YouTube for copyright infringement.

Before it came down, the film had **17.1 million views and about 21,000 likes** on IGN's count, and had landed in trade press (Variety, Deadline, IGN) less than 48 hours after posting.

## What the creator said it took

From the announcement post, as quoted by Variety:

> "I made the entire 'Demon Slayer Sunrise Countdown' finale into a 103-minute movie by myself. No team, took about 5 days and nearly 200k credits with Kling 4.5, Antigravity, Claude and original music made in Suno. 1,519 generated clips in total, and that's not even counting all the failed runs. Full Japanese voice acting and EN/JP subs."

So the stack was: Kling 4.5 for video, Antigravity (Google's coding agent) and Claude for the build and writing, Suno for the songs. Following the takedown, Ezjie posted two of the original songs with visuals made in **Gemini Omni 1.2 Flash**, noting he was "completely out of Kling credits".

## The cost math

| Item | Figure |
| --- | --- |
| Runtime | 103 minutes = 6,180 seconds |
| Kling credits used | ~200,000 |
| Credits at the creator's own ~$2,000 valuation | ~$0.01 per credit |
| Generated clips | 1,519 (failed runs excluded) |
| Average clip length | 4.1 seconds |
| Cost per finished second | ~$0.32 |
| Cost per finished minute | ~$19.40 |
| Cost per million views | ~$117 |

Read the per-second number next to Google's list price for video. Gemini Omni 1.2 Flash bills $12 per million video output tokens, which works out to about **$0.07 per second at 720p** — so 6,180 seconds of accepted clips at Google's rate would be roughly **$433**. The fan film's $2,000 is about 4.6x that, and it is not an apples-to-apples comparison: the $2,000 includes every failed generation, and Kling prices in credits, not tokens. What it shows is how fast retries dominate a long project: the creator said the 1,519 clips are the ones that made it in.

## Why it came down

Sony Music Entertainment Japan (Aniplex's parent) filed the removal; X replaced the video with the notice "This media has been disabled in response to a report by the copyright owner," and the YouTube upload was removed too, according to IGN. Variety noted that reuploads were still circulating on YouTube.

The creator's own follow-up, quoted by Deadline and IGN:

> "It got taken down by the rights holders. Not gonna lie, it stings a bit after 5 nonstop days and a decent chunk of my own money went into it. Still, I borrowed a world and characters that aren't mine, so that's completely on me... Expensive lesson, worth what it taught me. Next project is going to be my own story from scratch. At least next time, it'll actually belong to me."

The announcement had called it "purely a non-profit fan animation" made "for fun while we wait for the official movies." Non-profit intent does not change who owns the characters or the right to request a takedown, and the commercial stakes explain the speed of the response: the previous film, *Demon Slayer: Kimetsu no Yaiba Infinity Castle*, opened to **$70.6 million** in North America and grossed close to **$794 million worldwide** (Deadline). The replies quoted by IGN were not sympathetic either — one accusing the project of disrespecting the animators and voice actors, while Ezjie answered "fair enough".

![Official still from Demon Slayer: Kimetsu no Yaiba Infinity Castle showing Tanjiro Kamado](../../../assets/images/blog/demon-slayer-ai-fan-film-takedown-2.jpg)

*Tanjiro in an official still from Infinity Castle (Aniplex / ufotable, via Variety).*

## Where the money actually went

Almost all of the $2,000 was video credits. The text work — breaking the arc into shots, writing 1,519 prompts, keeping character descriptions consistent, translating subtitles — is the cheap end of the pipeline, and it is the part an API gateway can cover. Running 100,000 output tokens through `claude-sonnet-5-6` on Poixe AI costs about **$0.80** at the platform's 8.0 折 rate ($1.60 input / $8.00 output per million tokens); Poixe also lists `gemini-4-neon` at $2.40 / $12.00 and `claude-opus-5-6` at $3.20 / $16.00 per million tokens, with $5 minimum top-up.

Be clear about the boundary: Poixe's public model list (**188 models on 2026-12-29**) covers text and image models, **not video generation**. The video half of this project still meant buying Kling credits or Google's Omni tokens directly. What Poixe replaces is the writing, prompt and subtitle side, at 20% off list.

## What the week showed

A single person shipped 103 minutes in five days for about $2,000, and two million-plus people watched it in 48 hours before a rights holder pulled it. The production bar fell; the ownership problem did not move. The creator's own summary is the useful takeaway for anyone planning an AI film on someone else's characters: next time, it'll actually belong to him.

## Sources

- [Variety: Sony Takes Down 'Demon Slayer' AI-Generated Fan Movie Due to Copyright Infringement](https://variety.com/2026/film/news/sony-takes-down-demon-slayer-ai-fan-movie-1236985222/) (2026-12-28)
- [IGN: Sony Takes Down AI-Generated Demon Slayer Movie, Creator Responds](https://www.ign.com/articles/sony-takes-down-ai-generated-demon-slayer-movie-creator-responds) (updated 2026-12-29)
- [Deadline: Sony Music Entertainment Japan Pulls Down AI Fan-Made 'Demon Slayer' Pic](https://deadline.com/2026/12/demon-slayer-ai-fan-film-sony-pulled-1237259291/) (2026-12-28)
- Creator posts on X: [@Ezjie2 announcement](https://x.com/Ezjie2/status/2136947595197214846) (no longer available; quoted via Variety), [follow-up statement](https://x.com/Ezjie2/status/2137168501357875650), [takedown update](https://x.com/Ezjie2/status/2137626265913905273)
- [Gemini API pricing — Gemini Omni 1.2 Flash](https://aistudio.google.com/docs/pricing#gemini-omni-1.2-flash) and [Omni model page](https://aistudio.google.com/docs/models/gemini-omni-flash) (per-second conversion, read 2026-12-28)
- Poixe AI pricing: `https://backend.poixe.com/api/tool/price_v2` and `https://api.poixe.com/v1/models` (queried 2026-12-29)
- [Poixe AI pricing page](https://poixe.com/pricing)
