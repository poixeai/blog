---
title: "Pi Roam: Earendil's open-source 'agentic operating system' lets a team share one long-running agent (public alpha, December 2026)"
pubDatetime: 2026-12-22T14:10:00Z
modDatetime: 2026-12-22T14:10:00Z
description: "On 21 December 2026 Earendil released Pi Roam in public alpha: an open-source workspace where several people build, share and run long-running agents on hardware they own, reachable from a desktop app or any browser. It rides on Pi Durable, ships with a coding app that is itself a plugin, and comes with a $25M seed round led by USV, Accel and Balderton. What it does, what is missing (no sandboxing yet), and what the Hacker News thread pushed back on."
tags: [pi, coding-agent, open-source, agent-os, earendil]
draft: false
ogImage: "../../../assets/images/blog/pi-roam-agent-os-cover.webp"
---

![Pi Roam official product collage: a chat window building an email app and a game for a kid, surrounded by code, design and mobile views](../../../assets/images/blog/pi-roam-agent-os-cover.webp)

*Official Pi Roam illustration from the launch page (pi.dev/roam), 21 December 2026.*

On **21 December 2026**, Earendil — the Vienna company that maintains the Pi coding agent — released **Pi Roam** in public alpha and announced a **$25M seed round** led by USV, Accel and Balderton. The one-line pitch: take the Pi CLI out of the terminal, put it in a workspace that runs on a machine you control, and let other people join.

It is a different product from Pi CLI. Here is what actually shipped, what it costs, and what the launch thread was skeptical about.

## What Pi Roam is

Earendil calls it an *agentic operating system*. Concretely, per the launch post:

- **You run it on your own hardware.** A desktop app connects to it, but the desktop app is a thin wrapper around the same web pages — you can open it from a phone browser too.
- **It is multiplayer at the core.** You send someone a link and they join a session, even without an account. Participants get roles (Viewer up to Admin), and both permissions and UI can differ per person.
- **Everything is a plugin, including the coding app.** A plugin can be an issue tracker, a calendar, a reading list, a plant tracker. In TechCrunch's write-up, a team built a live glyph editor for a font project, and an engineer built a simple FPS game that colleagues played in the office while a new boost could be prompted in and picked up by everyone on refresh.
- **Built on Pi Durable**, Earendil's October 2026 harness for long-running agents that survive crashes, plus an internal system called Chord.

The Pi family now reads: **Pi AI** (TypeScript library for talking to inference providers), **Pi Durable** (harness as a library), **Pi CLI** (the terminal agent), **Pi Roam** (the platform). Earendil says Roam does not replace the CLI, and that Roam has no terminal interface yet.

![Pi Roam multiplayer collage: code diff, vector canvas, inbox and phone game with multiple user avatars per window](../../../assets/images/blog/pi-roam-agent-os-2.webp)

*Pi Roam's "craft anything, with anyone" panel from pi.dev/roam — note the multiple collaborator avatars in each window.*

## The free part, and the business model

Roam is open source and free during the alpha. Remote access is handled by an optional Earendil service called **Radius**: during public alpha, **Radius Roaming is free for all users**. Radius will later sell Roaming, inference, and eventually storage and compute; Earendil has not announced post-alpha pricing. Model inference is a separate bill from day one — Roam does not include tokens.

Earendil is a public benefit corporation, and CEO Colin Daymond Hanna put it plainly in the launch letter: "Radius is how we're going to make money," while Pi "should always work well without Radius."

## The numbers behind a day-one launch

| Metric | Value | As of |
|---|---|---|
| `earendil-works/pi` GitHub stars | 128,329 (MIT, 16,696 forks, v1.11.0) | 22 Dec 2026 |
| `pi-ai` downloads | 64M from mid-Nov to mid-Dec 2026 | Earendil "Looking Ahead" |
| Pi Durable downloads | 2.4M per week | CEO to TechCrunch |
| Seed round | $25M — USV, Accel, Balderton | 21 Dec 2026 |
| Hacker News launch thread | 871 points, 246 comments | 22 Dec 2026 |

Earendil acquired Pi from its author Mario Zechner in April 2026. Companies Earendil lists as integrating or building on Pi include Cloudflare (Agents SDK), DeepSeek (a harness adapter), GitHub Next (Ace, on Pi Durable), Hugging Face, Salesforce, NVIDIA, Adobe and Shopify.

## What it does not do yet

The alpha list from Earendil is unusually candid, and it matters more than the demo:

- **No sandboxing.** Agents run with full access to the machine they work on — "the same yolo mode you know from the CLI." Roles govern what an agent can do inside Roam, not what it can do in a shell.
- **No backups or scheduled tasks** yet; sandboxes and scheduling are on the roadmap.
- **Windows build is experimental**; there is no Linux desktop app (use the web app).
- **No terminal interface** for Roam.

The Hacker News thread (871 points, 246 comments) was split. Some developers saw a promising base for collaborative software; others asked what "agentic operating system" actually means and how much freedom agents get on a shared machine. Zeniteq's launch-day summary also noted the materials describe roles but leave filesystem, command and credential isolation unspecified.

## Why this matters if you rent models by the token

Pi's selling point has always been that it is minimal and **model-agnostic**: the README calls it a minimal, extensible agent harness; it talks to Anthropic, OpenAI, Google, DeepSeek, OpenRouter, local models and any OpenAI- or Anthropic-compatible endpoint through `models.json`. TechCrunch cites a study where Claude Code cost roughly twice as much as Pi for the same coding tasks on the same model, with no statistically significant success difference.

For an API user the practical takeaway is simple: Roam moves the *interface*, not the token bill. You still point it at a provider you pay for. On Poixe AI that is 188 model IDs behind `https://api.poixe.com/v1` (checked 22 Dec 2026), 20% off list price and a $5 minimum top-up — same model IDs whether you drive them from Pi CLI or from a browser tab in Roam. [Our Pi CLI setup guide](/blog/posts/en/pi-cli-poixe-api/) has the `models.json` file.

## Sources

- Earendil, "Pi Goes Roaming" (21 Dec 2026): https://earendil.com/posts/pi-roam/
- Earendil, "Announcing Pi Roam & Our Seed Round": https://earendil.com/posts/announcing-roam-and-seed/
- Earendil, "Looking Ahead": https://earendil.com/posts/looking-ahead/
- Pi Roam product page: https://pi.dev/roam
- TechCrunch, Tim Fernholz (21 Dec 2026): https://techcrunch.com/2026/12/21/earendil-releases-pi-roam-an-open-source-agentic-operating-system/
- Hacker News thread: https://news.ycombinator.com/item?id=50993391
- GitHub API `earendil-works/pi` (stars, license, pushed_at — queried 22 Dec 2026): https://api.github.com/repos/earendil-works/pi
- Zeniteq, "Pi Roam's Open-Source Agent OS Sparks Developer Debate" (22 Dec 2026): https://www.zeniteq.com/news/pi-roam-s-open-source-agent-os-sparks-developer-debate-kt8tr2
- Poixe AI model list and pricing: https://api.poixe.com/v1/models · https://poixe.com/pricing
