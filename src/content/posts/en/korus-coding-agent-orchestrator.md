---
title: "Korus review: run Codex, Claude Code, Cursor and Antigravity in one window, from the creator of Witsy (December 2026)"
pubDatetime: 2026-12-19T17:05:00Z
modDatetime: 2026-12-19T17:05:00Z
description: "Korus is a new Apache-2.0 desktop app from the developer behind Witsy: a harness orchestrator that puts Codex, Claude Code, Cursor and Antigravity in one workspace, with staged Missions and per-repository worktrees. Here is what v0.65.2 actually does, how the provider homes work, and how it pairs with a relay key."
tags: [korus, coding-agents, claude-code, codex, tools]
draft: false
ogImage: "../../../assets/images/blog/korus-coding-agent-orchestrator-cover.png"
---

![Korus demo workspace: a Mission called Ship team invitations with tickets across two repositories](../../../assets/images/blog/korus-coding-agent-orchestrator-cover.png)

*Korus' own screenshot from meetkorus.dev: a Mission in progress across two repositories (`orbit-api`, `orbit-web`), two of three tickets done.*

If you have been in the desktop AI assistant scene for a while, the name behind Korus will look familiar. Korus is by the developer of Witsy, the 2k-star open-source Electron assistant. That project has effectively been handed over: witsyai.com now 301-redirects to the GitHub repository, the last Witsy release is v3.5.2 from March 2026, and the README of the author's `nbonamy/witsy` repository is now a single banner reading "Meet Korus, from the creator of Witsy."

Korus itself is young and shipping fast. The repository (`Korus-Dev/korus`, Apache-2.0, TypeScript) was created in June 2026; v0.65.2 was published on 2026-12-18 and the repo was pushed again on 2026-12-19. It had 4 stars when queried on 2026-12-20 — early by any measure.

## What Korus actually is

Its homepage calls it a "harness orchestrator for AI coding agents," which is jargon for a simple idea: Korus does not sell you a model or a subscription. It wraps the coding CLIs you already have and gives them a shared workspace — parallel agents, Git worktrees, design boards, scheduled automations, a code review flow, remote hosts and a companion iPhone app.

The homepage states it plainly: "No Korus subscription or per-agent fee. Provider subscriptions and API usage are separate." Model access comes from the accounts you connect.

## The four engines and what each one needs

| Engine | Runtime Korus uses | Sign-in |
|---|---|---|
| Codex | Installed CLI, or ChatGPT's runtime on macOS | Browser sign-in started from Korus |
| Claude Code | Installed CLI, or Korus' bundled runtime | A command copied from Korus (Claude subscription or Anthropic Console API billing) |
| Cursor | Installed Cursor CLI (the editor alone is not enough) | From Korus; reuses the existing `~/.cursor` setup |
| Antigravity | Antigravity CLI `agy` 1.5.1 or later | Native Google sign-in |

For Antigravity the docs give the install line directly: `curl -fsSL https://antigravity.google/cli/install.sh | bash`, then `agy update` to keep it current. Connecting one engine does not authenticate the others — the docs repeat that warning in several places, and it is the main source of "but it works in my terminal" confusion.

![Korus docs, Provider guides: the engine table and the two conversation setup choices](../../../assets/images/blog/korus-coding-agent-orchestrator-2.png)

*Korus' Provider guides page: what each engine needs and how "Separate Korus chats" differs from "Use existing setup" (screenshot, 2026-12-20).*

## Separate chats or your existing setup

This is the setting that decides whether Korus inherits your configuration or starts clean:

| Choice | Where the engine keeps account, chats and config |
|---|---|
| Separate Korus chats | `~/.korus/codex-home`, `~/.korus/claude-home`, `~/.korus/antigravity-home` |
| Use existing setup | `~/.codex`, `~/.claude`, `~/.gemini` (Antigravity) — shared with your terminal |

New Codex and Claude Code connections default to **Use existing setup**. That is convenient, but it cuts both ways: with the shared home, changes made inside Korus can affect sessions outside Korus, and signing out there signs out the terminal copy too. Cursor has no separate home; it always uses `~/.cursor`. A "Reuse my existing skills" option links skill directories in both directions rather than copying them.

## Where a relay key fits

Korus has no base-URL input box: model access is whatever the connected engine's account and configuration say. So the relay setup you already did is what Korus uses.

If you have pointed your local Claude Code and Codex installs at Poixe AI with one key — `ANTHROPIC_BASE_URL` and `ANTHROPIC_AUTH_TOKEN` for Claude Code, `base_url = "https://api.poixe.com/v1"` in `config.toml` for Codex — then leaving Korus on **Use existing setup** carries that configuration straight into the workspace. One key, both engines, one window. If you instead pick "Separate Korus chats", you get a clean home that has to be configured and signed in again.

Poixe's terms (checked 2026-12-20) are the same as in our other setup guides: 186 models on `https://api.poixe.com/v1/models`, about 106 of them free, billing at official list price × 0.8, and a $5 minimum top-up. Claude Code connection dialogs also distinguish a Claude subscription from Anthropic Console API billing, so pick the one that matches how you pay.

## What else is in the box

- **Missions.** A five-stage pipeline: Requirements, Tickets, Implementation, Review, Ship. You approve the brief and the ticket list, Korus creates one worktree per affected repository, ticket workers run sequentially inside a repository, and you can opt into "Allow parallel agents in the same repository" when tickets are independent. Ship opens a GitHub pull request, a GitLab merge request or a local merge. Completion means a PR or merge exists, not that anything was deployed.
- **Design canvas.** Type `/design` and the agent produces three directions on separate artboards; you comment, tweak properties, press Play to click through a prototype, then "Build this → Send for coding" hands a saved snapshot to the agent.
- **Everything else.** A built-in browser, a Visualize panel, scheduled automations, Computer Use and AppShots (macOS only), remote hosts over SSH, and a Skills tab that installs packs such as Security audit, Web design guidelines, Impeccable and Superpowers.
- **Platforms.** macOS (Apple silicon), Windows x64 (unsigned, so expect a SmartScreen warning), Linux x64/ARM64 in DEB, RPM or ZIP, plus an iPhone companion on iOS 26 or later that pairs with the desktop app.

One privacy note worth reading before you install: local analytics stay on your machine and anonymous usage sharing is described as off at the start, but the FAQ says a panel appears at the top of the conversation where **Close** enables sharing immediately and **Cancel** keeps it off — and if you do not answer, sharing turns on after one minute while the app is visible and focused. Reports are hourly aggregates of turns, tokens and estimated API-equivalent cost, with no prompts or IP addresses, but it is opt-out by inaction rather than opt-in.

## Who it is for

Korus is early: 0.65.x version numbers, daily builds, a four-star repository, and a Windows installer that is not yet signed. It is also the most developed thing to come out of the Witsy author since Witsy stalled, and it solves a real annoyance for anyone juggling two or three coding agents.

If you already run Claude Code and Codex against one relay key, Korus is worth a weekend: open a small local repository, leave the provider homes on **Use existing setup**, connect both engines, and try one Mission before trusting it with a monorepo. If you only use one agent and one terminal, a plain CLI is still less machinery.

## Sources

- [Korus homepage](https://meetkorus.dev/) (positioning, "Free to use", "No Korus subscription or per-agent fee", download links; checked 2026-12-20)
- [Korus docs — Provider guides](https://meetkorus.dev/docs/providers/) (engine table, separate vs existing homes, skills sharing, `~/.korus/*` paths)
- [Korus docs — Installation](https://meetkorus.dev/docs/getting-started/installation) (platforms, unsigned Windows build, iPhone app, setup choices)
- [Korus docs — Missions](https://meetkorus.dev/docs/workflows/missions) and [Design](https://meetkorus.dev/docs/features/design) (stages, worktrees, parallel agents, artboards, shipping)
- [Korus docs — FAQ](https://meetkorus.dev/docs/troubleshooting/faq) (analytics and telemetry behaviour, agent setup questions)
- [Korus GitHub repository](https://github.com/Korus-Dev/korus/releases) (Apache-2.0, v0.65.2 on 2026-12-18; queried 2026-12-20)
- [Witsy GitHub repository](https://github.com/Kochava-Studios/witsy) (2.0k stars, v3.5.2 in March 2026) and [nbonamy/witsy README](https://github.com/nbonamy/witsy) (Korus banner)
- [Poixe AI models](https://api.poixe.com/v1/models) and [Poixe pricing](https://poixe.com/pricing) (186 models, ~106 free, ×0.8, $5 minimum; checked 2026-12-20)
- Related on this blog: [One API key for Claude Code and Codex CLI](/blog/posts/en/using-one-api-key-for-claude-code-and-codex-cli/), [Codex CLI setup](/blog/posts/en/codex-cli-poixe-ai-setup/), [OpenHands custom model setup](/blog/posts/en/openhands-custom-model/)
