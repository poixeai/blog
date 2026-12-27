---
title: "Higgsfield MCP 3.0 puts /anime, /3d, /use-roblox and /music inside Claude chat: how to connect it and what it costs"
pubDatetime: 2026-12-27T20:30:00Z
modDatetime: 2026-12-27T20:30:00Z
description: "On 27 December 2026 Higgsfield shipped MCP 3.0: five slash commands for long-form anime, 3D models, Roblox games, music and SFX inside Claude chat. How to add the connector at mcp.higgsfield.ai/mcp, the Claude Code install prompt, what the OAuth endpoint returns, and the credit-and-approval flow before you point it at a project."
tags: [higgsfield, mcp, claude, ai-video, claude-code]
draft: false
ogImage: "../../../assets/images/blog/higgsfield-mcp-3-0-claude-chat-cover.png"
---

![Higgsfield MCP page, Claude tab: add a custom connector with mcp.higgsfield.ai/mcp and click Add Higgsfield to Claude](../../../assets/images/blog/higgsfield-mcp-3-0-claude-chat-cover.png)

*Higgsfield's MCP page, Claude tab: the connector is a URL you paste into claude.ai/customize/connectors. Screenshot of higgsfield.ai/mcp, 2026-12-28.*

On **27 December 2026** Higgsfield announced **MCP 3.0** on X with a short, concrete list: "Make films, games and music in Claude chat." The five commands shown were `/anime` (scripts into long-form anime), `/3d` (3D models from photos), `/use-roblox` (builds Roblox games), `/music`, and `/sfx` (sound). It is live now through the same custom connector Higgsfield has been shipping since April.

This is the third major version of the connector in 2026 — third-party trackers date 1.0 to 28 April 2026 and 2.0 to 18 November 2026, the one pitched as "your entire creative studio inside Claude Fable 5.2". Version 3.0 moves the pitch from generating clips to producing whole projects: anime episodes, playable games, sound design.

## What the five commands actually do

Higgsfield's X post is the primary description. Its MCP page lists the same skills under longer names — `/anime-studio`, `/3d`, `/sfx`, `/short-drama`, `/meta-ads` — and publishes the prompt each skill is built on:

| Command | Announced as | What the skill prompt instructs |
|---|---|---|
| `/anime` | turns scripts into long-form anime | Ask about missing details, keep character designs consistent across shots, suggest one camera move and a final frame, show the shot list and **estimated credit cost**, wait for approval |
| `/3d` | makes 3D models from photos | Ask whether it is for a game, web, 3D print or render, whether it needs a skeleton and animation, show settings and credit cost first |
| `/use-roblox` | builds Roblox games | Builds assets and games for Roblox Studio from chat (listed on the dedicated Roblox page) |
| `/music` | adds music | Music bed for the clip |
| `/sfx` | adds sound effects | Maps every visual event (impacts, movement, cuts, on-screen text) to a matching sound on its exact frame, keeps the video's own audio and masters the mix |

The common thread is the approval step: every skill is told to estimate the credit cost and wait before it generates. That is a sensible guardrail when one chat message can kick off minutes of video rendering.

## How to connect it

- **Claude (web, Mac, iOS)**: open `claude.ai/customize/connectors`, add a custom connector, name it Higgsfield, paste `https://mcp.higgsfield.ai/mcp`, then Connect and sign in with a Higgsfield account. The page also offers a one-click "Add Higgsfield to Claude" link with the connector prefilled.
- **Claude Code**: send Claude Code the setup prompt. It runs `npm i -g @higgsfield/cli`, then `higgsfield auth login`, then `npx skills add higgsfield-ai/skills`. Once the CLI is installed and the skills are in place, you ask for images or video from the terminal.
- **Claude Duet**: profile menu → Settings → Plugins → Add custom connector with the same URL.
- **ChatGPT**: go to `chatgpt.com/plugins`, search Higgsfield, click Add, sign in, then mention `@Higgsfield` in a chat.

![Higgsfield MCP social card: Higgsfield MCP in ChatGPT & Claude, available at higgsfield.ai](../../../assets/images/blog/higgsfield-mcp-3-0-claude-chat-2.png)

*Higgsfield's own cover image for the MCP connector. Source: higgsfield.ai/mcp.*

## What the endpoint looks like from outside

The connector is not an API-key paste-in, and you can see that without an account. A JSON-RPC `initialize` POST to `https://mcp.higgsfield.ai/mcp` on 28 December 2026 came back **401 Unauthorized** with:

```
www-authenticate: Bearer resource_metadata="https://mcp.higgsfield.ai/.well-known/oauth-protected-resource/mcp",
  scope="openid email offline_access"
```

The metadata document names `https://higgsfield.ai/_clerk` as the authorization server, supports authorization-code PKCE, and lists `anthropic`, `claude`, `claude-ai`, `claude-code`, `openclaw` and `hermes` as potential clients. In plain terms: a standard OAuth MCP server sitting behind Clerk, with generation billed to the Higgsfield account you sign in with.

## What it costs, and what can go wrong

- **It runs on Higgsfield credits.** There is no free API key and no separate pricing page for MCP; the skills ask for approval and show an estimated credit cost before generation. Higgsfield's blog describes the platform as 40+ image, video and audio models, and the site is currently running a 70% off promotion on plans.
- **Roblox is not one-click.** The Roblox Studio page's own FAQ says you need Roblox Studio and a Higgsfield account, and to work with your scene and skills you also need the local bridge plus a signed-in agent — OpenAI Codex or Claude Code.
- **It is still a rolling product.** The 3.0 announcement is an X post, not a changelog; Higgsfield has not published what changed under the hood from 2.0. Under the announcement, at least one reply reports generation failing repeatedly ("mine got failed 6 times"), which is worth remembering before a deadline render.
- **Version history is third-party.** The 1.0 and 2.0 dates above come from a newsletter and a handbook, not from Higgsfield. The commands and the connector URL are the parts verified on Higgsfield's own pages.

## Who this is for

If you already pay for a Higgsfield plan, MCP 3.0 turns Claude into the front end for it: no tab switching, no downloading assets to re-upload. The anime and Roblox commands are the interesting ones — they chain several generations and need the agent to keep characters consistent, which is exactly what a chat model is good at orchestrating. If you only need one image, keep using the web app; the connector adds a layer, not new models.

## Sources

- [Higgsfield AI on X, 27 December 2026](https://x.com/higgsfield_ai/status/2137247790925578361) — MCP 3.0 announcement
- [Higgsfield MCP page](https://higgsfield.ai/mcp) and [Higgsfield for Roblox Studio](https://higgsfield.ai/roblox-studio-intro) — connect steps, skill prompts, FAQ (read 28 December 2026)
- [`https://mcp.higgsfield.ai/.well-known/oauth-protected-resource/mcp`](https://mcp.higgsfield.ai/.well-known/oauth-protected-resource/mcp) — OAuth metadata, and the 401 `initialize` response
- [How to generate AI videos in Claude with the Higgsfield MCP connector](https://higgsfield.ai/blog/Generate-AI-Videos-From-Claude-with-Higgsfield-MCP)
- [The Reel Stack — Higgsfield MCP 2.0 lands in Claude](https://thereelstack.com/lab/higgsfield-mcp-2-0-claude-hyperframes-avatar-6-studio-0-9-69) and [handbook.reopt.ai — What is Higgsfield MCP](https://handbook.reopt.ai/en/books/higgsfield-mcp-master/overview) — version dates
- [Superobserver daily digest, 27 December 2026](https://superobserver.ai/digest/digest-2026-12-27/)
