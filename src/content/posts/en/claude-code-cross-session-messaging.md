---
title: "Claude Code cross-session messaging: how sessions message each other, the inbound settings, and the line an API key can't cross"
pubDatetime: 2026-12-28T17:10:00Z
modDatetime: 2026-12-28T17:10:00Z
description: "Cross-session messaging lets one Claude Code session message another (v2.1.224+). How SendMessage and ListAgents work, the @mention syntax, crossSessionInbound accept/hold/refuse, why an API key only reaches sessions on the same machine, and the limits that bite."
tags: [claude-code, multi-session, parallel-agents, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-cross-session-messaging-cover.png"
---

![Claude Code docs: Message your other Claude Code sessions, with the version note](../../../assets/images/blog/claude-code-cross-session-messaging-cover.png)

*The docs page for Claude Code cross-session messaging, captured 2026-12-29: the version note sits above the fold.*

Two terminals are open. One is refactoring a schema, the other is still writing queries against the old column name. Normally you notice the mismatch a few prompts too late and copy-paste an explanation between windows. Cross-session messaging is the feature that skips the copy-paste: Claude in one session writes a message to the Claude in another, and the receiving session picks it up on its own.

It is documented under "Message your other Claude Code sessions", and it needs nothing enabled once your version is new enough.

## What it is, and what it is not

- Requires Claude Code **v2.1.224 or later** on macOS and Linux (including Linux inside WSL 2), **v2.1.234 or later** on native Windows. When a session meets the requirement, messaging is on.
- A message is **plain text one Claude writes to another** — never the sender's conversation history or files. To move context, resume the session instead.
- The tools behind it are `ListAgents` (find a target) and `SendMessage` (send). You never call either yourself; Claude does, sometimes without being asked.

Same-machine messaging works on every provider, including Amazon Bedrock, Claude Platform on AWS, Google Cloud's Agent Platform and Microsoft Foundry, and in sessions where feature-flag fetching is turned off. Those sessions need **v2.1.248 or later** for it. Reaching sessions on other machines or in the cloud is a different story — see below.

## Sending one

Ask in plain language and let Claude word it:

```text
Ask the session running in my other terminal whether the migration finished
```

Or name the target with an @mention: type `@` plus the first letters of the session name and pick it from the typeahead (requires **v2.1.232+**). Names with spaces or punctuation go in quotes, `@"release notes"`. A cloud session or a session on another machine only shows up in the typeahead after Claude has listed your sessions beyond this machine once.

To see what Claude can reach, run `/list-agents` (alias `/peers`). It lists subagents, the current session's agent-team teammates, your other local sessions including background ones, cloud sessions while this session is connected to Remote Control, and Remote Control sessions on other machines. While Remote Control is connected, some local detail (working directories, unattributable session names) is withheld from the listing.

## What arrives on the other side

A message lands between tool calls during an active turn; an idle session gets a new turn started with it. It arrives as plain text — an `@file` mention inside it attaches nothing, though Claude can still open that path with its own tools.

You see a dim one-line preview such as `› Message from @api-worker: Schema migration finished (ctrl+o to expand)`. `Ctrl+O` opens the transcript with the full text, `--verbose` prints it in full, and a message waiting for a busy Claude shows under "Waiting to be delivered" (v2.1.309+).

The cost detail people miss: **once delivered, a message counts toward usage like a prompt you typed.**

## Inbound control: accept, hold, refuse

![Claude Code docs: crossSessionInbound table with accept, hold and refuse](../../../assets/images/blog/claude-code-cross-session-messaging-2.png)

*`crossSessionInbound` has three values, not a boolean. Captured 2026-12-29.*

`crossSessionInbound` decides what a session does with messages from your other sessions:

| Value | Behavior |
| --- | --- |
| `accept` | delivers each message to Claude |
| `hold` | shows a notice, does not deliver; released if an `accept` later applies |
| `refuse` | drops each message without delivering it |

You can set it in `~/.claude/settings.json`, or in the `/config` row **Messages from your other sessions** (v2.1.232+). The shorthand `/config crossSessionInbound=value` is rejected.

When no value applies, the default is computed from the two sessions' permission modes. If the receiving session prompts for permissions, messages are delivered, and one is held only when the sender is in a bypass class. If the receiving session bypasses permissions, everything is held until you approve, and only a sender that also bypasses gets through. Plan mode counts as bypassing in interactive terminal sessions where bypass permissions are available; `auto`, `acceptEdits` and `dontAsk` count as prompting.

A held message in a terminal opens an approval dialog — Approve or Deny — with a `dialogExpiry` deadline of five minutes by default. A `-p` session cannot show the dialog, and neither can the Desktop app, so a held message there simply expires at the deadline. `dialogExpiry: "never"` keeps it. At most **100 messages** are held; past that the oldest is dropped.

Two safety rules hold regardless: a message from another session can never approve a permission prompt for you, and a command written in the message text (like `/compact`) arrives as text and never runs.

## Where a message can travel

| Target | Path |
| --- | --- |
| Session on this machine | per-session socket (macOS/Linux) or named pipe (native Windows), never through Anthropic servers |
| Session on another of your machines | through Anthropic servers, over that machine's Remote Control connection |
| Cloud session | through Anthropic servers, straight to the cloud session |

Boundaries are hard: a session in a container and one on the host cannot reach each other, and neither can a WSL 2 session and a native Windows session on the same computer. Two sessions inside the same container can still talk. A cloud session cannot answer with `SendMessage`; read its reply at claude.ai/code.

## What an API key gets you

Beyond-this-machine messaging depends on Remote Control, which requires a **claude.ai sign-in** as the session's active authentication. Anthropic's docs are explicit that Claude cannot find those sessions with an API key, or on Bedrock, Google Cloud's Agent Platform, Microsoft Foundry and Claude Platform on AWS.

So on a relay — `ANTHROPIC_BASE_URL=https://api.poixe.com` (Anthropic protocol, no `/v1`) plus `ANTHROPIC_AUTH_TOKEN` — you keep same-machine messaging only. That is still the interesting half: parallel worktrees and long-running `-p` workers on one box.

Two things to keep in mind if you run this on a prepaid gateway:

- **Messages are billable.** A slow back-and-forth between two sessions can go on for thousands of messages without asking you, and each delivered message is charged like a prompt.
- **You can post into a session from a script.** `/status` shows the session's own inbox under `Peer address` (`uds:...`), and hooks see it as `CLAUDE_CODE_MESSAGING_SOCKET` with `CLAUDE_CODE_MESSAGING_TOKEN`. On native Windows the first line must be `{"type":"auth","token":"<token>"}`; on macOS and Linux it is optional. On Poixe the price is official list price at 20% off (`level_config` 0.8), against a USD balance, with 188 model IDs live on `/v1/models` on 2026-12-29.

## Turning it off

- Stop receiving: `crossSessionInbound: "refuse"`.
- Stop sending and listing: permission deny rules for `SendMessage` and `ListAgents`.
- Keep it local: `isolatePeerMachines: true` forces approval before a message leaves the machine, even in `bypassPermissions`.
- Organisation-wide, in managed settings:

```json
{
  "permissions": { "deny": ["SendMessage", "ListAgents"] },
  "crossSessionInbound": "refuse"
}
```

A refusing session looks unchanged in `/status`, so confirm by reading the settings files rather than the status row.

## Limits worth knowing

Plain text only — agent-team protocol messages stay inside a team. A message to a session on this machine is refused once it passes roughly a million characters. Rapid bursts get refused at the sender, repeated messages are throttled in the receiver, and at most 50 accepted messages queue for Claude to read. If a session reports "Not delivered: this session keeps answering other sessions", typing a prompt in that session resumes sending.

## Sources

- Claude Code docs: Message your other Claude Code sessions — https://code.claude.com/docs/en/cross-session-messaging
- Claude Code docs: settings reference (`crossSessionInbound`, `isolatePeerMachines`, `dialogExpiry`) — https://code.claude.com/docs/en/settings-reference
- Claude Code docs: Remote Control (requirements) — https://code.claude.com/docs/en/remote-control
- Claude Code docs: Managed settings — https://code.claude.com/docs/en/managed-settings
- Poixe AI: https://poixe.com/pricing · docs https://docs.poixe.com · `GET https://api.poixe.com/v1/models` (188 IDs, queried 2026-12-29) · `price_v2` `level_config` 2000 → 0.8
