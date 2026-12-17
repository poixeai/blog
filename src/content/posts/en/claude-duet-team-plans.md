---
title: "Claude Duet switches on for Team plans today: what the agent does without asking (December 17, 2026)"
pubDatetime: 2026-12-17T18:25:00Z
modDatetime: 2026-12-17T18:25:00Z
description: "Claude Duet left research preview on December 10 and turns on automatically for Team organizations on December 17 unless an owner opts out. What it does on its own, where the admin switch is, what it still asks permission for, and how it spends your plan limits."
tags: [claude-duet, anthropic, ai-agents, product-update]
draft: false
ogImage: "../../../assets/images/blog/claude-duet-team-plans-cover.png"
---

![Claude Duet product page: Make room for your best work](../../../assets/images/blog/claude-duet-team-plans-cover.png)

*claude.com/product/claude-duet, with the morning brief shown inside the app. Screenshot 2026-12-17.*

Today is the date Team admins have been waiting for, or dreading: **Claude Duet turns on for Team plans on December 17, 2026**, in every supported country, unless an organization owner picked "Keep disabled" beforehand. Anthropic's documentation puts the switch under **Organization settings → Products → Claude Duet**, where owners could also turn it on early.

Duet itself left research preview on December 10, with no waitlist, for Pro, Max, Ultra and Team plans in more than 150 countries. Its pitch is unusual: it is not a chat window that waits for you. It checks connected apps on its own, starts work before you ask, and keeps going after you close the app because it runs on its own computer in the cloud.

## What Duet does without being asked

- **A morning brief.** Each day it sends a summary of your day and your top priorities, and can start the first step — drafting replies, for example.
- **Periodic checks.** It goes through your connected apps every few hours, moves work along, and follows up on threads that went quiet.
- **A shared Tasks tab.** You can add a task or accept a suggested one; when a task finishes or needs a decision, it posts in the main thread.
- **Longer jobs produce files.** Ask for a research brief, a financial model, a slide deck or a dashboard and the finished versions land in the **Make** tab.
- **Channels and voice.** One main thread plus separate channels that share the same memory, and you can send voice messages.
- **Its own browser.** For sites with no connector it uses a cloud browser you can take over, and on Mac you can opt into computer use or give it read-only access to selected files.
- **Routines and reminders.** "Every Friday at 3 pm, list what I committed to this week" is a supported request.

## What it still asks you about

Anthropic says the preview version interrupted people too often, and the released build **asks about a third less often** before starting email, calendar and document work. When it does ask, it now comes with a recommendation so the decision is quick.

The boundaries are explicit in the docs:

| Action | Does Duet ask first? |
|---|---|
| Sending an email, making a purchase | Yes |
| Payments and deletions | Yes, always |
| Routine email, calendar and document work | About a third less often than in preview |
| Tasks you scheduled | Not always — it may just run them |
| Trading securities, moving money between accounts | Off-limits even with approval |

You can also give it standing rules, such as posting updates in a specific Slack channel without asking. Anthropic's own framing is honest about the trade-off: "no defense is perfect." On credentials, it says Duet follows the design used by Claude Managed Agents, so it never directly sees your passwords or sign-in tokens.

## Duet now sits above Claude Code

The integration that matters for developers: you can start a project or a **Claude Code session** from the Duet app, and say what it is allowed to read and act on. Duet can message your Claude Code sessions and projects without a permission card each time, while an Auto mode checks each one. Anthropic says it is designed to still ask about significant actions.

## It spends your plan's limits

Duet is not metered separately. Anthropic's help centre says it uses your Claude account settings and plan usage limits, and the pricing page description is blunt about the shared pool: activity across Claude on web, desktop, mobile **and Claude Code** all draws from the same quota. Most accounts reset on a rolling five-hour window, and paid plans add weekly limits on top. There is no fixed message count, so how fast Duet burns quota depends on the model, the length of the work and the features it calls.

For reference, the paid tiers that include it (checked on anthropic.com/pricing, 2026-12-17): Pro at $20 a month ($17 if billed annually), Max at $100 or $200, Ultra at $200.

## Who cannot use it yet

- **Free plan:** no. Duet requires Pro, Max, Ultra or Team.
- **Billed in the EEA, the UK or Switzerland:** not available; Anthropic says it is working on those regions.
- **Enterprise:** private beta only, by request through the account team or sales.
- **Team organizations:** available only if the owner has not disabled it — which is exactly the setting that flips today.

## Sources

- Anthropic — Work has a new rhythm with Claude Duet (December 10, 2026): https://claude.com/resources/articles/claude-duet-waitlist-lifted
- Anthropic — Introducing Claude Duet: https://claude.com/resources/articles/claude-duet
- Anthropic — Claude Duet product page: https://claude.com/product/claude-duet
- Claude Help Center — Get started with Claude Duet: https://support.claude.com/en/articles/17631495-get-started-with-claude-duet
- Anthropic — Pricing: https://www.anthropic.com/pricing
