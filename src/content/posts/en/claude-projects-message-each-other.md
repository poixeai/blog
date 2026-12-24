---
title: "Claude Projects can message each other: how the beta works, who gets it, and how to turn it off (December 2026)"
pubDatetime: 2026-12-24T08:35:00Z
modDatetime: 2026-12-24T08:35:00Z
description: "Anthropic's changelog on 22 December 2026 added cross-project messaging: one Claude project can ask another and bring the answer back to your chat. Beta on Pro, Max and Ultra in the Claude apps, permission on first contact with Allow once / Always allow, and one settings toggle to switch it off. What it is not, and the catches."
tags: [claude-code, claude-app, claude-projects, beta]
draft: false
ogImage: "../../../assets/images/blog/claude-projects-message-each-other-cover.jpg"
---

![Claude app screenshot: the Website launch project asking the Newsletter project a question](../../../assets/images/blog/claude-projects-message-each-other-cover.jpg)

*Anthropic's own demo frame from the 23 December announcement: in the **Website launch** project, the user asks Claude to check with the **Newsletter** project.*

If you keep more than one Claude project, you can now let one project message your other projects. Anthropic added the feature to its changelog on **22 December 2026** as a beta for **Pro, Max and Ultra** plans, and the Claude Devs account posted a short demo the next day. The point is narrow but useful: each project keeps its own context, so instead of copy-pasting between them you ask Claude to fetch the answer.

Here is what the docs and changelog actually say, who can use it, and the places where it bites.

## What changed at a glance

| Item | What the changelog says |
|---|---|
| Feature | A project can send a message to another of your projects and bring the reply back |
| Status | Beta, "may change during the beta" |
| Plans | Pro, Max and Ultra (account type: Individual) |
| Where | The Claude apps: [claude.ai/code](https://claude.ai/code), the Code tab of the desktop app, and the mobile app |
| First contact | Claude shows the outgoing message and asks: **Allow once**, **Always allow** or **Deny** |
| Off switch | Project settings → General → "Let this project and other projects message each other" |

![Anthropic changelog page for Projects can now message each other, dated 22 December 2026](../../../assets/images/blog/claude-projects-message-each-other-2.png)

*The changelog entry itself, captured on 24 December 2026.*

## How it works

There is no new button. You stay in the project conversation where you already are, say what to send, and name the project it should go to. The docs give three examples:

- "Tell my Payments API project that the v2 endpoint is live"
- "Ask my Docs site project which pages still mention the old endpoint"
- "Send this stack trace to my Mobile app project and ask for a fix"

When Claude in the other project replies, that reply shows up in the conversation you sent the message from — you do not have to switch tabs and read the other project's thread. Note that the project conversation is the coordinator: Claude decides what becomes a thread, and it sees what threads report back rather than every step they take.

## The permission prompt is per project pair

The first time one project messages another, Claude shows you the exact outgoing message before anything leaves. Your three choices are **Allow once**, **Always allow**, and **Deny**. "Always allow" applies to that pair of projects from then on, so you are not approving every message one by one.

## How to turn messaging off

In [claude.ai/code](https://claude.ai/code) or the desktop app, open **Project settings → General** and turn off **Let this project and other projects message each other**. The docs are explicit about a side effect: this also clears the project's existing **Always allow** choices. So if you re-enable it later, expect the permission prompt to come back.

## What this is not

Three things are easy to mix up here.

**It is not classic projects.** The older "projects" in claude.ai chat and Cowork group conversations and reference files but have no threads. The Projects this feature belongs to are the newer ones with a project conversation and parallel threads, currently in public beta.

**It is not a Team or Enterprise feature yet.** Projects themselves are available on Pro, Max, Ultra, Team and Enterprise, but messaging between projects is listed as Pro, Max and Ultra only, with the changelog tagging the account type as **Individual**.

**It is not an API feature.** Project threads are cloud sessions that need a claude.ai account and a connected GitHub account for code work. A relay key or a custom `ANTHROPIC_BASE_URL` in a local Claude Code session does not unlock them.

## Catches before you rely on it

- **Rollout is gradual.** On Pro, Max and Ultra, Projects are still rolling out. If you don't see the Projects item in the sidebar (or under **More**), the official path is a waitlist at `claude.com/form/projects`.
- **It draws on your plan, and projects burn faster.** Anthropic's own cost page says you reach your usage limits sooner with a project than with a single session, especially on Pro. A project conversation, its running threads and threads watching a pull request each consume plan usage.
- **Cloud threads do not inherit your machine.** They read the repositories' `CLAUDE.md` and the project's instructions and memory, but not the repo's `.mcp.json` servers or `.claude/settings.json` hooks, permission rules and `env`.
- **Everything is beta.** The changelog says the behaviour may change during the beta, and the docs page still marks Projects as public beta.

## If you want Claude models in a terminal instead

The cross-project messaging lives inside the Claude apps and runs on a claude.ai subscription. The other way to run Claude Code is with an API key against an Anthropic-compatible endpoint — that path works with any provider speaking Anthropic Messages, and it bills per token instead of against a plan window. On [Poixe AI](https://poixe.com/pricing) the Anthropic-protocol base URL is the bare host, with no `/v1`:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=$POIXE_API_KEY
claude --model claude-sonnet-5-6
```

`GET https://api.poixe.com/v1/models` listed 188 model IDs on 24 December 2026, including `claude-opus-5-6` and `claude-sonnet-5-6`; the docs note a 120-second Cloudflare timeout on the main endpoint for long agent turns, with secondary nodes listed on the base-url page. Whichever route you pick, the trade is the same: subscription features like Projects and cross-project messaging come with the plan, while API keys give you the model without the surrounding workspace.

## The short version

If you already live in several Claude projects, ask for an answer in plain language and let Claude forward it — approve the pair once with **Always allow**, and remember the toggle in Project settings if you later want the two sides silent. It is a beta, it is individual-plan only for now, and it spends your plan faster than a single chat.

## Sources

- Anthropic changelog — Projects can now message each other (dated 22 December 2026): https://claude.com/changelog/projects-can-message-each-other
- Claude Code docs — Let Claude coordinate ongoing work with Projects (section "Message another project"): https://code.claude.com/docs/en/claude-projects#message-another-project
- Claude Code docs — Usage and cost: https://code.claude.com/docs/en/claude-projects#usage-and-cost
- Claude support — What are projects: https://support.claude.com/en/articles/9517075-what-are-projects
- Claude Devs announcement post, 23 December 2026: https://x.com/ClaudeDevs/status/2135828462955081861
- Poixe AI docs — Anthropic-compatible endpoints: https://docs.poixe.com/en/api-reference/introduction/protocols
- Poixe AI pricing: https://poixe.com/pricing
- Model list: https://api.poixe.com/v1/models (checked 2026-12-24)
