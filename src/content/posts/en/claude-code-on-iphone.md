---
title: "Claude Code on iPhone: the Claude app's Code tab, Remote Control, and Devin's new iOS app (December 2026)"
pubDatetime: 2026-12-24T07:20:00Z
modDatetime: 2026-12-24T07:20:00Z
description: "There is no separate Claude Code iPhone app: Claude Code lives in the Code tab of the Claude app for iOS and Android, either as a cloud session or through Remote Control to a session on your own computer. Both need a claude.ai account, and Claude Code switches Remote Control off whenever ANTHROPIC_BASE_URL is not api.anthropic.com, so relay API keys are out. On 22 December 2026 Cognition added a third option, a Devin iOS app (free, iOS 26+, Pro $25.99 / Max $259.99 in-app)."
tags: [claude-code, claude-app, iphone, remote-control, devin]
draft: false
ogImage: "../../../assets/images/blog/claude-code-on-iphone-cover.png"
---

![Devin Mobile official promo: Devin on the App Store, a phone thread with an Oncall bot and a pull request card](../../../assets/images/blog/claude-code-on-iphone-cover.png)

*Cognition's official Devin Mobile banner from devin.ai/mobile, 24 December 2026: the app went live on the App Store on 22 December.*

If you search "Claude Code on iPhone" you will find no Anthropic app by that name, and that is not an accident. Claude Code on a phone means the **Code tab inside the Claude app** (iOS and Android) — either a session running on Anthropic's cloud machines or a window into a session on your own computer through **Remote Control**. Since 22 December 2026 there is a second, unrelated option from a competitor: Cognition's **Devin** is now a free iPhone/iPad app. Here is what each one actually runs, and the one setting that decides whether any of this works for you.

## The three ways to run an agent from a phone

| Option | Where the code runs | What you need | Price |
|---|---|---|---|
| Claude app → **Code** tab | Anthropic-managed cloud machine | claude.ai account, GitHub connected | included in Pro / Max / Ultra / Team; Enterprise with a Claude Code seat |
| Claude app → **Remote Control** | Your own computer (local files, MCP servers) | claude.ai sign-in, computer awake with Claude Code or Desktop running | included in the same plans |
| **Devin iOS** (from 22 Dec 2026) | Devin's cloud computer | Devin account, iOS 26 or iPadOS 26 | app free; Pro $25.99/mo, Max $259.99/mo in-app ($20 / $200 on the web) |

Google's [Antigravity mobile app](/blog/posts/en/antigravity-mobile-app/) (21 December) is a close cousin of the first row: remote agents and Remote Control pairing on Android 14 and iOS 26.

![Claude Code on mobile docs page: the Code tab, the /mobile QR tip, and the note that cloud sessions and Remote Control are not reachable with an API key](../../../assets/images/blog/claude-code-on-iphone-2.png)

*Anthropic's "Claude Code on mobile" page, captured 24 December 2026: step 2 is the catch — cloud sessions and Remote Control are not reachable with an API key or from a third-party provider.*

## What Anthropic's own mobile setup does

The [Claude Code on mobile docs](https://code.claude.com/docs/en/mobile) are short:

- Run `/mobile` (or `/ios` / `/android`) inside a session and the terminal prints a QR code for `claude.ai/mobile`, which opens the right app store. Or just install the Claude app and tap **Code**.
- **Cloud sessions** clone a GitHub repo and run on Anthropic infrastructure; they keep working after you close the laptop. **Remote Control** keeps execution on your machine — `claude remote-control` on the computer, then pick the session under **Devices** in the app. Files, MCP servers and paths stay local, and photos or files you attach in the app are handed to the local session.
- Push notifications arrive when a long task finishes or Claude needs a decision. You can also ask for one in a prompt — the docs' example is `notify me when the tests finish`.
- You can pre-fill a session from a link: `https://claude.ai/code/new?repo=acme/web-gateway&mode=plan&q=Find%20why%20the%20deploy%20failed`. The `model` parameter needs the iOS app 1.261109+ or Android 1.261118+.
- Limits: local-only commands such as `/resume` do not work from the app, and you cannot pick Bypass permissions there. Cloud sessions offer Accept edits, Plan and Auto; Remote Control offers Manual, Accept edits, Plan and Auto.

Requirements matter more than features. Anthropic's feature table lists cloud sessions on Pro, Max, Ultra, Team and Enterprise (with a Claude Code seat), and Remote Control on the first four plus Owner-enabled on Team/Enterprise.

## The catch for relay users

Two lines in Anthropic's docs disqualify API-key setups, and they are worth reading before you download anything:

1. "Cloud sessions and Remote Control require a claude.ai account, so they aren't reachable with an Anthropic Console API key or from a third-party provider such as Amazon Bedrock."
2. "Whenever `ANTHROPIC_BASE_URL` points at a host other than `api.anthropic.com`, Claude Code turns off features such as Remote Control, whatever the gateway forwards."

So if your Claude Code runs on a relay key — for example Poixe's Anthropic endpoint `https://api.poixe.com` with `ANTHROPIC_AUTH_TOKEN`, official list price × 0.8, top-ups from $5 — the Code tab will not see that session. It is an account feature, not a model or price feature. What still works from a phone in that setup: SSH into the machine running Claude Code, or **Channels**, the research-preview bridge that pushes Telegram, Discord or iMessage messages into an open session. Channels need Anthropic authentication through claude.ai or a Console API key, so a relay key is neither.

## What Devin's iPhone app actually adds

Cognition shipped Devin for iPhone and iPad on **22 December 2026**, after a waitlisted beta that TechCrunch says started on 28 September. Apple's listing (version 1.0.1, updated 22 December) shows a free download, iOS 26.0 minimum, and a 5.0 rating from 14 ratings at the time of writing.

The app is a remote control for Devin's cloud computer, not a local runtime:

- Start a session by typing or talking; Devin keeps building and testing after the app is closed.
- Push notifications when a session needs input, and a **Needs** section that collects everything from Devin's Bots waiting on a decision, with the pull request attached. Devin can review a PR and merge it.
- **Devin Voice**: live voice sessions, documented as a way to talk through an idea or hand off work away from the keyboard.
- One of Devin's own bots built the Android app, which is in open testing on Google Play.

The pricing has a mobile tax. In-app purchases are **$25.99/month for Pro and $259.99/month for Max**, against $20 and $200 on devin.ai/pricing — TechCrunch attributes the difference to App Store fees. Devin's plan comparison also lists **Devin Bots only on Max and Teams** (Teams is a flat $80/month for up to 100 members), so the cheaper Pro tier gets the phone app without the always-on bot team. Cognition's context: a $78 billion valuation and an annualised revenue run rate above $1.4 billion, per TechCrunch.

## Picking one

- **You pay for a Claude subscription:** install the Claude app, tap Code. Nothing else to buy.
- **Your work needs local files or MCP servers:** Remote Control, with your computer awake.
- **You want a cloud PR bot with voice on the go:** Devin Max — check the price against a Claude plan first.
- **You run Claude Code on a relay API key:** the Code tab is not available to you; use SSH or Channels instead.

## Sources

- Claude Code Docs, [Claude Code on mobile](https://code.claude.com/docs/en/mobile), [Remote Control](https://code.claude.com/docs/en/remote-control), [Feature availability](https://code.claude.com/docs/en/feature-availability) and [Channels](https://code.claude.com/docs/en/channels) (read 2026-12-24)
- Apple App Store, [Devin listing](https://apps.apple.com/us/app/devin/id6803634474) and iTunes Lookup API for id 6803634474 (version 1.0.1, released 2026-12-22, minimum iOS 26.0, checked 2026-12-24)
- TechCrunch, [Cognition brings its AI coding agent Devin to iPhone and iPad](https://techcrunch.com/2026/12/22/cognition-brings-its-ai-coding-agent-devin-to-iphone-and-ipad/) (22 December 2026)
- Cognition, [Devin Mobile](https://devin.ai/mobile) and [Plans and pricing](https://devin.ai/pricing) (read 2026-12-24)
- Poixe AI, [Pricing](https://poixe.com/pricing) and `GET https://api.poixe.com/v1/models` (checked 2026-12-24)
- Related on this blog: [Google Antigravity mobile app](/blog/posts/en/antigravity-mobile-app/) and [Claude Code without a subscription](/blog/posts/en/claude-code-without-subscription/)
