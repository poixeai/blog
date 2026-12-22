---
title: "Google Antigravity mobile app: Android 14 and iOS 26 requirements, Remote Control pairing, and what phones still can't do (December 2026)"
pubDatetime: 2026-12-22T02:30:00Z
modDatetime: 2026-12-22T02:30:00Z
description: "Google released a native Antigravity app for Android and iOS on 21 December 2026. Here is what runs on the phone (Remote Agents, Remote Control, diffs, approvals), what does not (terminal, file tree, Git UI, live voice), the OS and host version requirements, the regions excluded (EEA, UK, Switzerland), and the Turbo default that approves commands without asking."
tags: [antigravity, google, mobile-app, ai-agents, remote-control]
draft: false
ogImage: "../../../assets/images/blog/antigravity-mobile-app-cover.jpg"
---

![Antigravity Mobile running a cloud agent and a Review Changes diff on iOS and Android](../../../assets/images/blog/antigravity-mobile-app-cover.jpg)

*Antigravity Mobile on iOS and Android: a live agent run next to a syntax-highlighted Review Changes diff. Image: Antigravity official docs.*

Google shipped a native **Antigravity mobile app for Android and iOS** on **21 December 2026**. The blog post is short and the framing is deliberate: the phone app is "mission control for managing agents" — start a run, watch it, approve it — not a pocket IDE. If you were hoping to edit a repo on the train, the docs are blunt about what is missing.

Here is the practical version, pulled from the official announcement and the two docs pages that go with it.

## Two ways to run an agent from the phone

| | Remote Agents | Remote Control |
|---|---|---|
| Where the task runs | Google-managed isolated cloud sandbox | Your own Antigravity desktop app, Googlebook, or Antigravity CLI host |
| Laptop has to stay on | No | Yes, the host must be online |
| How you connect | Start a run in the app; optionally connect a GitHub repo and branch | Scan a QR code, open an `antigravity.google.com/r/` link, or pick **Connect a Computer…** in the device switcher |
| Network path | Google cloud | Encrypted WebRTC from the phone to the host |

Remote Control also protects the pairing by default: Android asks for biometrics or your screen lock, iOS for Face ID, Touch ID or the device passcode. You can change that under **Settings → Connected machines**.

## Requirements before you install

- **Android 14 / API 34 or later.**
- **iOS 26 / iPadOS 26 or later.**
- **Remote Control host versions:** Antigravity desktop app **2.11.0+** (**2.40.0+** for work accounts), Googlebook **2026.11.30+**, Antigravity CLI **1.1.18+** (**1.5.28+** for work accounts). Older hosts will not pair.

The Google Play listing (`com.google.android.apps.antigravity`) is the same one that serves Googlebook desktop, so the store page picks the right build for your device.

## Getting your first run going

1. Install the app, sign in with a personal Google Account (`@gmail.com`) or an eligible Google Workspace account, and tap **Turn on notifications** during onboarding.
2. On the Home dashboard, tap the composer. Leave **Remote** selected in the device picker to run in the cloud, or open the device switcher and pair a host for Remote Control.
3. For Remote Agents, pick a project (connect GitHub through in-app OAuth on a personal account) or start with no project. Optionally choose a model, a thinking level and a permission preset, attach up to 10 files or photos (8 MiB each), and send.
4. Step away. Notifications fire only when the agent needs input or finishes.

![Antigravity Mobile welcome screens on iOS and Android showing cloud agents, live diffs and approval](../../../assets/images/blog/antigravity-mobile-app-2.jpg)

*The Antigravity Mobile welcome screens: cloud agents or remote control, live steps and diffs, and you approve before anything ships. Image: Antigravity official docs.*

## What the phone can and can't do

| Capability | Mobile | Desktop / CLI |
|---|---|---|
| Live dashboard, grouped by status or project, **Needs you** filter | Yes | Yes |
| Remote Agents and Remote Control, QR pairing, branch and worktree picker | Yes | Yes |
| **Review Changes** diffs, HTML/SVG/PDF/video previews, interactive HTML and `localhost` previews | Yes | Yes |
| Approve or deny terminal commands, answer clarifying questions | Yes | Yes |
| Skill commands, `@` mentions, `/` commands, voice dictation | Yes | Yes |
| Subagent and Swarm board (read-only transcripts, stop control) | Yes | Yes |
| Model and thinking effort picker (Low to Max, where supported) | Yes | Yes |
| File tree, terminal, Git UI | **No** | Yes |
| Live voice mode | **No** (composer dictation only) | Yes |
| Editing rules, MCP config, hooks, forks | **No** | Yes |

The notification setup has two separate channels: **Needs you** (the agent asked a question or wants approval) and **Finished runs**. On the lock screen, approval summaries and prompt details are redacted by default, so repo names and code stay hidden until you unlock.

## Who can use it, and where it doesn't work

- **Personal plans:** Free, Google AI Plus, Google AI Pro and Google AI Ultra all get Remote Agents, with higher limits and more models on Pro and Ultra.
- **Work accounts:** eligible Google Workspace accounts can use it on **Android**; iOS and iPadOS are listed as coming soon. Hosted remote agents must be enabled by an admin. GitHub repo connections and OAuth Marketplace plugins on Remote Agents need a personal Google Account.
- **Excluded accounts:** Gemini Enterprise accounts are not eligible.
- **Regions:** everywhere Antigravity is available **except the EEA, the UK and Switzerland** (including associated territories).

## Gotchas worth knowing before you rely on it

1. **Remote runs default to Turbo.** The permission preset for new remote runs is **Turbo**, which lets the agent act without stopping for approval. If you want a gate before commands run, switch to **Request review** in Settings → Permissions.
2. **Upgrade the host first.** A desktop app below 2.11.0, Googlebook below 2026.11.30 or a CLI below 1.1.18 simply will not pair over Remote Control.
3. **The OS floor is hard.** Android 13 or iOS 18 devices are out of luck; there is no fallback build.
4. **Your phone is for triage, not editing.** Approving a diff or answering a clarifying question works well; anything that needs the terminal, the file tree or Git UI still sends you back to a computer.

## If you only want the models behind it

Antigravity's own runs draw on your Google plan quota. When you want the same class of models in your own scripts or agents, [Poixe AI](https://poixe.com/pricing) exposes 186 model IDs behind one key (checked 22 December 2026), with list prices at 20% off and a $5 minimum top-up. Calls use the OpenAI-compatible endpoint `https://api.poixe.com/v1/chat/completions` or the Gemini-native `https://api.poixe.com/v1beta/models/<model>:generateContent` with an `x-goog-api-key` header. That is a separate metered path, not a way to extend the Antigravity plan quota.

**Bottom line:** the mobile app is a solid approval and monitoring tool — the docs are honest that the terminal, file tree and Git UI stay on the desktop. Switch off Turbo, update the host, and check that your country and plan are eligible before you download.

## Sources

- Google Antigravity Blog, "Introducing Google Antigravity on Android and iOS" (2026-12-21): https://antigravity.google/blog/antigravity-mobile/
- Antigravity Docs, "Antigravity Mobile overview": https://antigravity.google/docs/mobile/overview/
- Antigravity Docs, "Get started with Antigravity Mobile": https://antigravity.google/docs/mobile/getting-started/
- Poixe AI pricing and models (186 model IDs, checked 2026-12-22): https://poixe.com/pricing
