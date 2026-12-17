---
title: "GitHub Copilot in Xcode 27.3: GA, setup path, and adding your own API key (2026)"
pubDatetime: 2026-12-17T14:10:00Z
modDatetime: 2026-12-17T14:10:00Z
description: "GitHub Copilot is now generally available inside Xcode 27.3 — where the switch lives, which plans work, and how to add a Chat Completions provider such as Poixe with your own API key."
tags: [github-copilot, xcode, ai-coding, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/github-copilot-xcode-ga-cover.png"
---

![GitHub Copilot in the Xcode agent picker](../../../assets/images/blog/github-copilot-xcode-ga-cover.png)

*GitHub's announcement image for Copilot in Xcode's coding assistant. Source: GitHub Changelog, 2026-12-16.*

**GitHub Copilot** is now generally available inside Xcode 27.3. GitHub published the change in [its changelog](https://blog.github.com/changelog/2026-12-16-github-copilot-in-xcode-now-in-stable-ga/) on December 16, 2026, and Xcode 27.3's release notes list "GitHub Copilot is now available in the coding assistant" as a new feature. You no longer need a beta build of Xcode.

There are two separate things with confusingly similar names, so keep them apart:

| Thing | Status |
|---|---|
| Copilot inside Xcode's built-in coding assistant | GA since December 16, 2026, in Xcode 27.3 |
| Public preview | November 4, 2026, with Xcode 27.3 beta (macOS Tahoe 26.6 or later) |
| Copilot for Xcode extension (`github/CopilotForXcode`) | Still available as a separate option |
| Plans | GitHub says all Copilot plans are supported |

## Turn Copilot on in Xcode 27.3

1. Update to Xcode 27.3. It needs a Mac running macOS Tahoe 26.6 or later, and ships Swift 6.4 with the iOS 27.3 / macOS 27.3 SDKs.
2. Open **Xcode > Settings** and select **Intelligence** in the sidebar.
3. Configure **GitHub Copilot** there. GitHub's changelog points to Apple's "Setting up coding intelligence" documentation for the details.

Once an agent is enabled, you pick it in the coding assistant and prompt as usual. GitHub describes the workflow as writing code, exploring your codebase and making changes across files. Xcode 27.3 also adds a `macos-touch-gestures` Coding Intelligence skill for projects that need gesture recognizers on touch-capable Macs.

## What else is in the Intelligence panel

This is the part that matters if you already pay for tokens somewhere else. Apple's [Setting up coding intelligence](https://developer.apple.com/documentation/xcode/setting-up-coding-intelligence) page documents four routes into the assistant:

- **Agents** — installable, signed in with your account. *Add an Agent* registers any external agent that speaks the Agent Client Protocol (ACP).
- **ChatGPT in Xcode** — with or without an account, plus a reasoning-level picker for some models.
- **Claude Sonnet & Opus** — via Anthropic sign-in.
- **Add a Chat Provider** — "Internet Hosted" or "Locally Hosted". This is the plain API-key box.

The dialog for that last option has four fields, per Apple's screenshot: **URL**, **API Key**, **API Key Header** (default `x-api-key`) and **Description**.

![Add a Model Provider dialog in Xcode](../../../assets/images/blog/github-copilot-xcode-ga-2.png)

*The Add a Model Provider dialog in Xcode. Source: Apple Developer Documentation.*

## Point Xcode at your own key (Poixe example)

Apple's docs are explicit about what a custom provider must answer:

- `{Model provider URL}/v1/models`
- `{Model provider URL}/v1/chat/completions`

So the whole setup is:

| Field | Value |
|---|---|
| URL | `https://api.poixe.com` (no `/v1` — Xcode appends it) |
| API Key | your Poixe API token |
| API Key Header | `x-api-key` (leave the default) |
| Description | anything, e.g. `Poixe` |

Keeping `x-api-key` works because Poixe accepts three auth headers on any protocol: `Authorization: Bearer <key>`, `x-api-key: <key>` and `x-goog-api-key: <key>`. Send two *different* keys in two headers and the gateway returns 400 with a "conflicting API keys" error, so don't add a second one "just in case".

One side effect to expect: Xcode reads the model list from `/v1/models`, and an aggregator returns everything it hosts. Poixe listed 185 model IDs when we checked on December 17, 2026, including `claude-sonnet-5-5`, `claude-opus-5-5`, `gpt-6.3-astra`, `gemini-4-neon`, `deepseek-flash`, `grok-4.7` and `kimi-k3`. That number moves daily, so the endpoint is the source of truth.

One caveat for long sessions: `api.poixe.com` sits behind Cloudflare with a **120-second forced timeout**. For requests that could run longer, the [base URL docs](https://docs.poixe.com/en/api-reference/introduction/base-url) point to the bare-metal secondary endpoints (`api-eu-central-1-dc8.poixe.com` and `dc15`), which drop the CDN cap and allow roughly 600 seconds.

## Copilot subscription or your own key?

They are two different purchases, not competitors:

- **Copilot** brings the agent integration GitHub shipped: the picker entry in the coding assistant, across all Copilot plans.
- **A custom chat provider** brings your own token billing. Poixe charges official list price with a platform discount applied — its [pricing docs](https://docs.poixe.com/en/docs/models-pricing/pricing) use 20% off as the example, so a $1/M model bills at $0.80/M — keeps the balance in USD, and accepts top-ups online through Stripe or manually when you need an invoice or a contract.

Xcode does not turn your key into a Copilot subscription, and Copilot does not touch your Poixe balance. Whichever entry is active in the Intelligence panel is what answers the prompt.

## Sources

- GitHub Changelog — GitHub Copilot is now generally available in Xcode (2026-12-16): https://blog.github.com/changelog/2026-12-16-github-copilot-in-xcode-now-in-stable-ga/
- GitHub Changelog — Copilot in Xcode's coding assistant, public preview (2026-11-04): https://blog.github.com/changelog/2026-11-04-github-copilot-is-now-available-in-xcodes-coding-assistant/
- Apple Developer Documentation — Xcode 27.3 Release Notes: https://developer.apple.com/documentation/xcode-release-notes/xcode-27_3-release-notes
- Apple Developer Documentation — Setting up coding intelligence: https://developer.apple.com/documentation/xcode/setting-up-coding-intelligence
- Poixe docs — Protocols: https://docs.poixe.com/en/api-reference/introduction/protocols
- Poixe docs — Auth headers (conflicting API keys): https://docs.poixe.com/en/api-reference/introduction/errors/common/auth-header-conflict
- Poixe docs — Base URL: https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe docs — Pricing: https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe model list (185 IDs on 2026-12-17): https://api.poixe.com/v1/models
