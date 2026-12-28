---
title: "Codex Cloud now previews iPhone and iPad apps: what works and what still needs Xcode"
pubDatetime: 2026-12-28T22:12:00Z
modDatetime: 2026-12-28T22:12:00Z
description: "OpenAI added live iPhone and iPad app previews to Codex Cloud on December 28, 2026: which ChatGPT plans qualify, how the private preview link works on a phone, and the parts that still require a Mac with Xcode."
tags: [codex, openai, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/codex-cloud-ios-preview-cover.jpg"
---

![Codex Cloud chat showing the prompt "Add backflips to my iOS game", an edit to Tricks.swift and the reply](../../../assets/images/blog/codex-cloud-ios-preview-cover.jpg)

*OpenAI's own demo, December 28, 2026: one prompt, one edited Swift file, one reply. Source: @OpenAIDevs demo video.*

You can now describe an iOS app in Codex, watch it run in a phone-shaped preview next to the chat, and keep editing without installing Xcode. OpenAI's developers account announced live iPhone and iPad previews in Codex Cloud on December 28, 2026, and the help center page was updated the same day.

The feature is narrower than the headline suggests — and more useful than it looks for anyone prototyping on a phone. Here is exactly what shipped.

## What OpenAI shipped

In a Codex cloud task, you describe the app you want to build and ask Codex to show a preview. The preview renders in the browser next to the thread; you tap the controls, then tell Codex in plain language what to change. In the demo OpenAI published, the user typed "Add backflips to my iOS game" into a project called `powderline-ios` with `GPT-6.3 Astra Medium` selected, got a `Tricks.swift` edit (+7 −1), and a reply that said "I added a button! Tap Flip in midair."

The same task runs on OpenAI's own machines, so it continues while your laptop is asleep. A cloud environment — repositories, dependencies, tools, credentials — is created and published on desktop or web once, then reused from the phone.

## Which plans qualify

- **ChatGPT Plus, Pro or Business**, with Codex Cloud access enabled. Free is not on the list.
- In a managed workspace, an administrator additionally controls whether Codex Cloud is available at all. Being workspace owner does not override the plan requirement.
- The preview opens on a phone as a **private link** in the chat. You have to be signed in with the account that owns the cloud environment.

If you cannot see the cloud controls at all, the help center's first suggestion is boring and usually right: confirm the account and workspace, then confirm the plan actually includes Codex Cloud.

## What the preview is — and what it is not

![The live preview running inside the mobile frame: a snowboarding game with a FLIP button](../../../assets/images/blog/codex-cloud-ios-preview-2.jpg)

*The live preview inside the phone frame. It is a browser render of your SwiftUI app, not an installed app.*

This is a browser preview, not a simulator session. 9to5Mac reports that the preview supports a subset of SwiftUI — enough for prototypes and UI loops, not a promise that your app behaves identically when compiled for a device. OpenAI's help page states plainly that opening the preview link does not install the app, and that building, signing and installing the native binary still requires a Mac with Xcode.

Other limits worth knowing before you plan around it:

- Android and Apple Watch previews are not supported. An OpenAI engineer answered "Coming soon!" about Android under the announcement.
- Exporting to TestFlight, pushing to the App Store and handing you an Xcode project are all things the same thread said would "follow" — not available today.
- Preview is scoped to the task it was created in. Starting a new cloud task creates a fresh workspace, so uncommitted changes do not travel with you; commit before you switch.
- Saved VM state stays recoverable for up to **7 days** after the last start of a turn or resume, according to the help center. That window is about VM state, not conversation history.

## How to try it

1. On desktop or web, open Codex, choose **Work in > Cloud**, pick or publish an environment, and send a task such as "build a two-screen to-do app in SwiftUI and show me a preview".
2. When the preview appears in the thread, interact with it there.
3. To try it on a phone, open Codex in the ChatGPT app, choose the same cloud environment, continue the task, and open the private link while signed in to the same account.

Two legacy notes: Code Review, Security Review and the existing Linear and GitHub integration workflows still run on Codex Cloud (Legacy) during the transition, and migrating a legacy environment is something you start yourself — the original environment stays unchanged.

## If you are on API keys instead of a ChatGPT plan

Codex Cloud is a ChatGPT-plan product. Self-directed Codex CLI sessions authenticate against whatever endpoint you point them at, which is how most people get Codex working on a third-party gateway: set the base URL and key, pick a model ID from the catalog, and skip the plan gate entirely. At the time of writing that catalog on one such gateway, Poixe AI, returned 188 model IDs at list price × 0.8 with a $5 minimum top-up. Preview is a different problem, though — no relay sells you OpenAI-managed Macs and Xcode, so the "no Xcode" part stays a ChatGPT-only convenience.

For the record, nobody has shipped a way to build, sign and install the binary without macOS yet. Codex Cloud previews shorten the loop between idea and clickable prototype. It does not remove the last mile.

## Sources

- [OpenAI Developers announcement on X, December 28, 2026](https://x.com/OpenAIDevs/status/2137619257206976604)
- [OpenAI Help Center: Using Codex Cloud](https://help.openai.com/en/articles/20001545-using-codex-cloud)
- [OpenAI Codex Cloud documentation](https://learn.chatgpt.com/docs/cloud)
- [9to5Mac: Codex Cloud lets you preview iPhone apps without a Mac](https://9to5mac.com/2026/12/28/codex-cloud-iphone-ipad-app-previews/)
- [Poixe AI model catalog and pricing](https://poixe.com/pricing)
