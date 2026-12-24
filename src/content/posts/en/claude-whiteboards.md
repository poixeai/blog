---
title: "Claude Whiteboards is now on every plan, including Free: how the shared board works, its limits and the admin switch (December 2026)"
pubDatetime: 2026-12-24T10:15:00Z
modDatetime: 2026-12-24T10:15:00Z
description: "Claude Whiteboards left beta on December 17 and is rolling out to Free, Pro, Max, Ultra, Team and Enterprise. What the board does, the 3,000-item limit, the Free-plan catch and the Enterprise January 6 switch."
tags: [claude, whiteboards, ai-apps, product-news]
draft: false
ogImage: "../../../assets/images/blog/claude-whiteboards-cover.png"
---

![Claude changelog: Claude Whiteboards is now generally available, Dec 17, 2026](../../../assets/images/blog/claude-whiteboards-cover.png)

*Anthropic's changelog entry, December 17, 2026: Whiteboards is out of beta and rolling out to every plan, Free included. Source: claude.com/changelog, captured 2026-12-24.*

Claude Whiteboards, the shared board where you and your team think out loud with Claude, left beta on **December 17, 2026** and is rolling out to **Free, Pro, Max, Ultra, Team and Enterprise** — on web, Claude Desktop and Claude Mobile. That's the short version. The useful part is what the board actually does, what the Free plan does not get, and the settings administrators should look at before January.

## What a whiteboard is

A whiteboard is an artifact: you, your team and Claude work on the same canvas. Claude draws what you describe with shapes, arrows and sections; anyone on the board can rearrange them. The intended moment is before the answer exists — planning a launch, laying out options with trade-offs, running a retro. When the structure settles, Claude turns the board into a doc or a deck.

Every board is saved in the **Artifacts** tab.

## How to start one

Three routes are documented, and two of them are faster than hunting for a button:

- **From any chat**: "Start a whiteboard to plan our product launch", "Put the options for this decision on a whiteboard, with the trade-offs of each", "Map this process on a whiteboard from start to finish."
- **From the Artifacts tab**: open Artifacts → the Whiteboards tile labeled "Whiteboard" → describe or dictate what you want to work through.
- **Dictation**: talk through a messy plan into the chat box beside the board. Claude groups related ideas, orders the steps and connects the ones that depend on each other.

Once the board exists, the interesting commands are conversational: ask Claude to regroup by theme or turn it into a timeline, ask what is missing between two steps, or right-click an empty area, pick "Comment on an area…" and draw a box around the region you want to discuss. Claude reads the whole board and can use the connected apps, web search and files available in that chat.

![Claude Whiteboards help article: availability, Free plan limits and how the board works](../../../assets/images/blog/claude-whiteboards-2.png)

*The help-center availability block is the part worth reading before you promise the feature to a class. Source: support.claude.com, captured 2026-12-24.*

## Team work, and getting the board out

Everyone on a board edits it live and can follow a teammate around the canvas. Sharing is an explicit step: open the board, click **Share**, invite by email — people outside your organisation can join if invited, and on Team and Enterprise plans the **Email invitations outside your organization** toggle in Organization settings > Artifacts has to be on.

Outputs are the part that saves the meeting: ask Claude to turn the board into a doc or deck, use **Send to** for Lucid, Miro or Zoho Vani, or click Share → Export → PNG. You can add pictures and video to a board, but you cannot import an existing board from a file. Boards also count toward your plan's usage limits like any other work in Claude.

## The limits worth knowing

| Limit | Detail |
|---|---|
| Board size | Up to **3,000 items**, arrows included, about **3.5 MB** of content |
| Free plan | Boards are private; no sharing by link or invite |
| "Ask Claude" | On the board toolbar on web and Desktop; not on Claude Mobile, so ask in chat there |
| External invitees | Most people invited from outside your organisation don't get "Ask Claude" |
| Data controls | Not available to HIPAA-ready configurations; Claude for Teachers doesn't have it yet |

There is one more data point that matters to engineering orgs: if your organization has zero data retention configured for Claude Code, Whiteboards is available in chat and Cowork, isn't covered by ZDR, and isn't available in Claude Code at all.

## What admins should check before January 6, 2027

- **Team**: on by default. If you don't want it, switch it off in **Organization settings > Artifacts**.
- **Enterprise**: turns on by default on **January 6, 2027** for eligible organizations that haven't saved a setting. Since **December 18**, an Owner or Primary Owner can pick **Keep disabled** in the same settings page.
- **CMEK and org-wide ZDR**: off by default.
- **K-12 terms and hybrid deployments**: not available.
- **Claude for Teachers**: not yet.

## One caveat for API users

Whiteboards is a Claude app artifact, not an API product. Anthropic's help page documents it for claude.ai, Claude Desktop and Claude Mobile only — nothing that a model API key unlocks. If your team reaches Claude only through an API gateway such as [Poixe AI](https://poixe.com/pricing) (188 model IDs listed on 2026-12-24, 106 of them free, billed at 20% off list price), Whiteboards won't appear in your workflow; a Mermaid or diagram request in chat is still where the whiteboard ends up on disk. That's also worth checking if you are deciding whether a Claude subscription pays for itself: boards, Artifacts and shared canvases live on the subscription side.

## Sources

- Claude changelog, "Claude Whiteboards is now generally available" (December 17, 2026): https://claude.com/changelog/claude-whiteboards-is-now-generally-available
- Claude changelog, "Claude Whiteboards is now available in beta" (November 2026): https://claude.com/changelog/claude-whiteboards-beta
- Claude support, "Get started with Claude Whiteboards": https://support.claude.com/en/articles/18324319-get-started-with-claude-whiteboards
- Anthropic resource article, "Claude Whiteboards, Claude Sheets, and Claude Data": https://claude.com/resources/articles/sheets-whiteboards-data
- Poixe AI pricing and model list (8.0 折, 188 models, 106 free, 2026-12-24): https://poixe.com/pricing · https://api.poixe.com/v1/models
