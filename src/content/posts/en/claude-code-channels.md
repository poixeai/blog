---
title: "Claude Code channels: push Telegram, Discord and iMessage messages into a running session (setup + the feature-flag traps)"
pubDatetime: 2026-12-28T16:15:00Z
modDatetime: 2026-12-28T16:15:00Z
description: "Claude Code channels are MCP servers that push events into the session you already have open. Install steps for Telegram, Discord and iMessage, the pairing and allowlist flow, and the two settings that silently stop channels from registering (feature-flag fetching and a gateway token with no API key)."
tags: [claude-code, channels, mcp, plugins, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-channels-cover.png"
---

![Claude Code docs: Supported channels, with the Telegram setup steps](../../../assets/images/blog/claude-code-channels-cover.png)

*The Telegram tab of the channels docs: create a bot, install the plugin, configure the token. Screenshot of code.claude.com/docs/en/channels, captured 2026-12-28.*

Most Claude Code "remote" features either start a new cloud session or wait for you to ask. **Channels** do neither: they are MCP servers that push an event into the session you already have open, so a message from your phone or a webhook from CI lands where Claude still remembers what you were debugging. It is a research preview, and the parts that fail are not the ones people expect.

## What a channel actually is

A channel is an MCP server that runs alongside your session and speaks back through the same pipe. Telegram, Discord and iMessage ship as official plugins; a local demo channel called `fakechat` runs a chat UI on `http://localhost:8787` with no credentials, which is the fastest way to see the shape of it.

Two behaviours to know before you wire a real platform:

- **Events only arrive while the session is open.** There is no queue and no cloud fallback. For an always-on bridge you run Claude in a background process or a persistent terminal.
- **You don't see the reply in the terminal.** The terminal prints the inbound line (`← fakechat · web: what's in my working directory?`) and a tool call confirmation like "sent"; the model receives it as a `<channel source="plugin:fakechat:fakechat">` event and writes the answer back through the channel's `reply` tool.

Every channel plugin needs [Bun](https://bun.sh) — the prebuilt plugins are Bun scripts.

![Claude Code docs: How channels compare — cloud sessions, Claude Tag, MCP servers, Remote Control](../../../assets/images/blog/claude-code-channels-2.png)

*Channels are the only one of these that pushes non-Claude events into an already-running local session. Screenshot of code.claude.com/docs/en/channels, 2026-12-28.*

## Setup, per platform

| Channel | What you need first | Install | Pair / allow |
| --- | --- | --- | --- |
| Telegram | A bot token from BotFather (`/newbot`) | `/plugin install telegram@claude-plugins-official` | Send the bot a message, then `/telegram:access pair <code>`, then `/telegram:access policy allowlist` |
| Discord | Bot token, **Message Content Intent** on, bot invited with the listed permissions | `/plugin install discord@claude-plugins-official` | DM the bot, then `/discord:access pair <code>`, then `/discord:access policy allowlist` |
| iMessage | macOS, Full Disk Access for your terminal | `/plugin install imessage@claude-plugins-official` | Text yourself (bypasses the gate); add others with `/imessage:access allow +155****4567` |

The Telegram flow end to end: `/telegram:configure <token>` (writes `~/.claude/channels/telegram/.env`, or set `TELEGRAM_BOT_TOKEN` in your shell), exit, restart with

```bash
claude --channels plugin:telegram@claude-plugins-official
```

then send any message to the bot and pair with the code it replies. If the bot stays silent, the usual cause is that Claude Code is not running with `--channels` — the bot can only answer while the channel is active. You can pass several plugins to `--channels`, space-separated.

## The traps: why a channel "installs" but never delivers

**1. Feature-flag fetching has to be on.** Channels are flag-gated, and Claude Code skips the flag fetch when you set `CLAUDE_CODE_DISABLE_FEATURE_FLAGS`, `DISABLE_TELEMETRY`, `DO_NOT_TRACK` or `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC`, on third-party providers (Bedrock, Google Cloud's Agent Platform, Microsoft Foundry), in a Claude apps gateway session, or in a VS Code session with telemetry off. With fetching off, channels are unavailable — the same list also kills Remote Control, MCP events, `/ship`, `/notifications` and a dozen other commands. Plenty of relay guides tell you to export `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1`; that single line is what breaks this feature.

**2. A gateway token with no API key has no credential to fetch flags with.** The docs are explicit: if you authenticate with `ANTHROPIC_AUTH_TOKEN` and no API key, and `ANTHROPIC_BASE_URL` points somewhere other than Anthropic, Claude Code cannot fetch its flags. If you run Claude Code through a relay, set `ANTHROPIC_API_KEY` (not just the auth token) so the flag fetch still works, and expect the first session after install to run without freshly fetched flags — restart once.

**3. `--channels` only accepts allowlisted plugins.** Being listed in `.mcp.json` is not enough. Pass something outside the Anthropic-maintained allowlist and Claude Code starts normally, the MCP tools still work, but the channel never registers, and the startup notice says why. Admins replace the allowlist with `allowedChannelPlugins`; an empty array blocks everything on it, and to also block `--dangerously-load-development-channels` (the local test flag) you leave `channelsEnabled` unset rather than `true`.

**4. Team and Enterprise are off by default.** claude.ai Team/Enterprise needs an Owner to enable **Organization settings → Claude Code → Channels**, or `channelsEnabled: true` in managed settings. Console organizations authenticating with an API key are permitted by default unless they deploy managed settings. On Pro, Max and Ultra, no switch is needed.

One more quirk: neither `--channels` nor `--dangerously-load-development-channels` appears in `claude --help` while the feature is in preview. The flags work anyway.

## Permissions while you're away

If Claude hits a permission prompt with nobody at the terminal, the session waits. A channel that declares the permission-relay capability can forward the prompt to your chat so you can approve or deny remotely — which also means anyone on the allowlist can approve tool use in your session. Keep the allowlist to yourself. For unattended runs, `-p` disables tools that need terminal input (multiple-choice questions, plan-mode approval) so the session never stalls; `--dangerously-skip-permissions` exists but belongs only in environments you trust.

## Does it work through a relay?

Channels add no tokens by themselves — each inbound message is an ordinary turn plus a `reply` tool call, billed like any other request. Anthropic's note says channels "require Anthropic authentication through claude.ai or a Console API key, and are not available on Amazon Bedrock, Google Cloud's Agent Platform, or Microsoft Foundry"; a third-party relay key is not mentioned either way, so treat it as untested rather than promised. What is documented is the flag-fetch condition above: `ANTHROPIC_BASE_URL=https://api.poixe.com` (no `/v1` suffix) with `ANTHROPIC_API_KEY`, no `DISABLE_*` variables, and one restart. Poixe bills Anthropic-compatible traffic at 8 折 against vendor list price, minimum top-up $5, and `GET https://api.poixe.com/v1/models` returned 188 model IDs on 2026-12-28.

## Sources

- Claude Code docs: Push events into a running session with channels — https://code.claude.com/docs/en/channels
- Claude Code docs: Channels reference — https://code.claude.com/docs/en/channels-reference
- Claude Code docs: Environment variables (features that need feature-flag fetching) — https://code.claude.com/docs/en/env-vars
- Claude Code docs: Managed settings — https://code.claude.com/docs/en/managed-settings
- Poixe AI: https://poixe.com/pricing · docs https://docs.poixe.com · model list `GET https://api.poixe.com/v1/models` (188 IDs, queried 2026-12-28)
