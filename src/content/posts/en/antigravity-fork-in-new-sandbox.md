---
title: "Google Antigravity forks remote agent sessions: Fork in New Sandbox, MCP Apps and synced plugins (December 2026)"
pubDatetime: 2026-12-30T16:10:00Z
modDatetime: 2026-12-30T16:10:00Z
description: "On December 29, 2026 Google's Antigravity account shipped four updates across web and desktop: Fork in New Sandbox copies a running Remote Agent session with its in-progress code, MCP Apps render live dashboards inside remote web chats, Marketplace plugins sync between the app and the web, and the desktop app gets an enhanced file viewer. Availability, the docs discrepancy, and the quota rules."
tags: [antigravity, google, remote-agents, mcp, coding-agent]
draft: false
ogImage: "../../../assets/images/blog/antigravity-fork-in-new-sandbox-cover.png"
---

![Antigravity changelog showing v2.43.0 Enhanced file viewer, custom themes, and Remote Agents on all personal plans](../../../assets/images/blog/antigravity-fork-in-new-sandbox-cover.png)

*Antigravity's official changelog, captured 2026-12-31. v2.43.0 (December 22, 2026) carried three of the four pieces: the enhanced file viewer, plugin sync between desktop and Remote Agents, and Remote Agents on all personal Google Account plans.*

Google's Antigravity account announced **four updates on December 29, 2026**, all aimed at the same gap: a Remote Agent session running in Google's cloud should be as easy to branch, inspect and extend as a local one. Three of the four are for personal Google Accounts only; the desktop file viewer also reaches Workspace and Enterprise.

## What shipped

| Update | Where | What it does |
|---|---|---|
| **Fork in New Sandbox** | Antigravity Web (Remote Agents) | Copies an active remote session into a fresh sandbox with in-progress code and files intact, so two agents work the same starting point in parallel |
| **Interactive MCP Apps** | Remote web chats and side panel | Connected MCP tools render live dashboards, previews and tool UIs instead of raw JSON or text |
| **Synced plugins** | Antigravity app ↔ web | Install and sign in once; installs, enables, disables and uninstalls sync both ways. Plugins with hooks pause for local review on desktop |
| **Enhanced File Viewer** | Antigravity app (desktop) | Side-panel previews of remote agent files — HTML, charts, tables, Markdown, notebooks, images, SVGs, CSV/TSV — with a Preview/Raw toggle |

## Fork in New Sandbox: what it copies

Click **Fork in New Sandbox** on a remote conversation on the web and Antigravity splits it into a fresh copy in a new cloud sandbox. The copy keeps your in-progress code and files, so the original and the fork can try two approaches to the same task without one overwriting the other.

This is the cloud counterpart of a feature that already exists locally. Local conversation forking arrived in app **v2.39.0 (December 8, 2026)**; in the desktop app you can fork from any completed agent turn, the conversation header or the sidebar, and choose **Fork in Current Folder** or **Fork in New Git Worktree** (the latter copies staged, unstaged and untracked changes into a separate worktree). The CLI got `/fork`, alias `/branch`, and `agy acp` gained per-turn session forking in v1.5.28.

## MCP Apps: from JSON to a dashboard

[MCP Apps](https://antigravity.google/docs/mcp-apps/) are an extension of the Model Context Protocol where a tool ships an interactive HTML interface (`ui://`) alongside its plain-text result. Antigravity implements the open `io.modelcontextprotocol/ui` spec and adds its own `com.google.antigravity/ui` entrypoints for inline chat cards, side panels, full pages and custom file viewers.

MCP App support landed in the Antigravity app in **v2.34.0 (November 20, 2026)**. The December 29 update brings the same views into **remote agents on the web**: a connected tool can show a release board, a deployment card or a chart in the chat and side panel instead of a wall of JSON. Clients without a UI surface — the CLI, the IDE extension — still call the same tool as plain text, so server authors are told to return readable text alongside `structuredContent`.

## Plugin sync, with a checkpoint

Install and sign in to a Marketplace plugin once and it stays synced between the desktop app and remote agents on the web, including uninstalls. The guardrail: plugins that carry **hooks** pause before activating on desktop and wait for a local review. The changelog entry for **v2.43.0 (December 22, 2026)** lists plugin sync, `/theme` custom theme plugins and the enhanced file viewer together.

## Who gets it, and what it costs

- **Availability:** the four updates are live for personal Google Accounts on the web and in the latest Antigravity app. The enhanced file viewer is also live for Workspace and Enterprise plans in the app.
- **Remote Agents on every personal plan:** since v2.43.0 (December 22, 2026). That includes Free and Google AI Plus, which run on a **weekly** rate limit and only **Gemini Helium and Gemini Hydrogen**.
- **Paid tiers:** Google AI Pro and Ultra refresh quota **every 5 hours** (up to a higher weekly limit), unlock frontier models (Gemini Neon, Carbon, Helium, Hydrogen) and paid third-party models, and can buy AI credits for overages.
- **Work accounts:** a standard Google Workspace subscription does not include Antigravity usage or higher limits; Workspace and Enterprise access runs through Gemini Team, Workspace pay-as-you-go or Gemini Enterprise.

Google still does not publish a token or prompt count for the Free and AI Plus weekly quota. The plans page says limits scale with how much work the agent does per prompt.

![Antigravity docs Fork conversations page with a callout saying forking is local-only](../../../assets/images/blog/antigravity-fork-in-new-sandbox-2.png)

*The docs page for forking, captured 2026-12-31: it still says conversation forking in the App and `/fork` in the CLI are "available in local sessions only and aren't supported in remote conversations yet."*

## Three things to check before you fork

1. **The docs lag the announcement.** As of December 31, 2026, `antigravity.google/docs/fork/` still carries a callout saying forking is local-only and not supported in remote conversations, while the December 29 announcement describes Fork in New Sandbox on the web. Treat the web button as the source of truth and expect the docs page to catch up.
2. **A fork is a second agent on the same quota.** Both branches draw on the same plan allowance, and the copied in-progress edits mean both can touch the same files. Fork when you want to compare two approaches, not to double your weekly budget.
3. **Hooks get a human checkpoint.** Synced plugins with hooks wait for approval on desktop. Read what a plugin's hooks run before approving them; a synced plugin is still code executing on your machine.

## If the weekly quota runs out

Antigravity's quota is not a metered API bill. When the free weekly allowance is gone, the same Gemini models are sold per token elsewhere: **Gemini Helium** is on [Poixe AI](https://poixe.com/pricing) as `gemini-helium` at **$1.20 / $6.00 per million input/output tokens** (20% off Google's $1.50 / $7.50 list), and one key reaches **188 model IDs** (checked 2026-12-31) with a **$5** minimum top-up. Calls go to the OpenAI-compatible `https://api.poixe.com/v1/chat/completions` or the Gemini-native `https://api.poixe.com/v1beta/models/gemini-helium:generateContent` with an `x-goog-api-key` header. That is a separate path from Antigravity's plan quota — useful for scripts and your own agents, not a plug-in for the cloud agent.

**Bottom line:** Antigravity's remote sessions now branch like local ones, and MCP tools can draw a UI instead of dumping JSON — but remote forking is web-only and still undocumented, it doubles your quota draw, and the only plan anyone can check numbers for is the paid one.

## Sources

- Antigravity Changelog (v2.43.1 Dec 24, v2.43.0 Dec 22, v2.39.0 Dec 8, v2.34.0 Nov 20, 2026): https://antigravity.google/docs/changelog/
- Antigravity Docs, "Fork conversations": https://antigravity.google/docs/fork/
- Antigravity Docs, "MCP Apps (interactive UI)": https://antigravity.google/docs/mcp-apps/
- Antigravity Docs, "Plans and AI credits": https://antigravity.google/docs/plans/
- Antigravity on X, four updates announcement (December 29, 2026): https://x.com/antigravity/status/2138005673271075090
- TestingCatalog, "Google adds remote forking and plugin sync to Antigravity" (December 29, 2026): https://www.testingcatalog.com/google-adds-remote-forking-and-plugin-sync-to-antigravity
- The Independent AI, "Google Antigravity lets you fork agent sessions" (December 30, 2026): https://theindependentai.com/news/2026-12-30/google-antigravity-lets-fork-agent-sessions
- Poixe AI pricing and `/v1/models` (188 model IDs, 2026-12-31): https://poixe.com/pricing
