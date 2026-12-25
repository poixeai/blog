---
title: "Things 3.26 adds MCP: connect your to-do list to Claude Code, Codex CLI and ChatGPT (beta)"
pubDatetime: 2026-12-25T14:20:00Z
modDatetime: 2026-12-25T14:20:00Z
description: "Things 3.26 (December 22, 2026) ships two MCP servers as a public beta: a local Mac server that can read and edit everything, and a cloud server for adding to-dos from ChatGPT, Claude or Grok. Here are the exact setup commands, what each server can and can't do, and the privacy trade-off."
tags: [mcp, things, claude-code, codex-cli]
draft: false
ogImage: "../../../assets/images/blog/things-3-26-mcp-cover.jpg"
---

![Official Things MCP launch art (Cultured Code)](../../../assets/images/blog/things-3-26-mcp-cover.jpg)

*Cultured Code's launch art for the Things MCP public beta, December 2026.*

Cultured Code shipped **Things 3.26 on 2026-12-22** with Model Context Protocol support in public beta. It is the first mainstream to-do app with a first-party MCP server, and it is a genuinely useful one: your AI assistant can process your Inbox, create projects with headings, reschedule to-dos and mark them done. There are two separate servers, and choosing the wrong one is the easiest way to be disappointed.

## Two servers, two different jobs

| | Local MCP server | Cloud MCP server |
|---|---|---|
| Runs where | inside Things for Mac 3.26 | Things Cloud |
| Can do | create, edit, schedule, complete to-dos; create projects with headings; read and process any list; change Things settings | create to-dos and projects only (data entry) |
| Can read existing data | Yes | No |
| Works from | AI apps on your Mac | ChatGPT, Claude, Grok — on iPhone, iPad and the web |
| Setup | one command per AI app | once, in your Things Cloud account |

The local server is the powerful one. The cloud server is deliberately narrow: it is for adding things while you are away from the Mac, and it cannot tell your assistant what is already in your Inbox.

## Setup: one command for Claude Code or Codex CLI

If you already live in a terminal, the local server is the shortest path. Update Things for Mac to 3.26, then run:

```bash
# Claude Code
claude mcp add --scope user things -- /Applications/Things3.app/Contents/MacOS/thingscli mcp

# Codex CLI
codex mcp add things -- /Applications/Things3.app/Contents/MacOS/thingscli mcp
```

The Codex command also makes the local server available to the ChatGPT desktop app. For any other MCP client, the server command is the same binary with the `mcp` argument: `/Applications/Things3.app/Contents/MacOS/thingscli mcp`.

![Things support page: Using AI Apps with Things (Beta)](../../../assets/images/blog/things-3-26-mcp-2.png)

*Things' support page walks through both servers and offers a copy-paste prompt that lets an AI app do the setup for you.*

For the cloud server, update Things to 3.26 on every device first, then follow the setup flow in your [Things Cloud account settings](https://culturedcode.com/things/3/account/). It is configured once and then shows up in the supported AI apps across your devices. The support page currently lists only ChatGPT, Claude and Grok for the cloud server, and warns that Grok connections are flaky on Grok's side and should be set up from grok.com rather than inside the app.

## Worth knowing: the MCP server is local, the model doesn't have to be

MCP tool calls run on the machine where the client runs, so the Things server is not tied to any model vendor. If you run Claude Code or Codex CLI through an OpenAI- or Anthropic-compatible gateway instead of a direct subscription — Poixe AI, for example, documents [Claude Code with `ANTHROPIC_BASE_URL=https://api.poixe.com`](https://docs.poixe.com/en/use-cases/code/claude-code) — the Things tools behave exactly the same, because the CLI executes them locally and only ships the results to whichever endpoint answers. What changes is who receives the text of your to-dos.

## What people will actually do with it

- **Inbox zero by asking.** "Go through my Inbox, group anything that belongs to the Q1 planning project, and schedule the rest for next week." The local server can read every list and rewrite them, which is the workflow Cultured Code itself demonstrates.
- **Reorganize when plans change.** A project slipping a month means rescheduling a dozen to-dos; that is a single sentence now.
- **Draft a project from a conversation.** "Turn what we just discussed into a project with headings and to-dos" works on both servers.
- **Capture from a phone.** The cloud server's only job, and it is enough for "add 'renew passport' to my Inbox on Friday".

## The privacy trade-off, stated plainly

All AI connections are off until you enable them, and connections can be reviewed and revoked from your Things Cloud settings. But once enabled, the AI provider can read the contents of your to-dos and projects, and whatever the model retrieves becomes part of that chat history on the provider's servers. For the local server that means the provider sees whatever you ask about, not your whole database — unless you ask it to read everything.

Cultured Code also warns about third-party MCP servers for Things: if you have used an unsafe connection method and see crashes, you may need to restore from a backup. Stick with the built-in `thingscli` server or the cloud one.

## Limits to expect in the beta

- Local server requires Things for Mac 3.26; there is no Linux or Windows version, obviously.
- Cloud server cannot read existing data, so no "what's on my plate today?" from your phone.
- Things 3.26 must be installed on every device before the cloud server works.
- This is a public beta, released the same month Things won the App Store Award for Mac App of the Year. Expect rough edges, and send them to Cultured Code rather than to the model.

## Sources

- [Hi There MCP — Things Blog](https://culturedcode.com/things/blog/2026/12/hi-there-mcp/) — Cultured Code, December 22, 2026
- [Using AI Apps with Things (Beta) — Things Support](https://culturedcode.com/things/support/articles/8842121/) — setup commands, version requirements, privacy note
- [Things Cloud account settings](https://culturedcode.com/things/3/account/) — revoke AI connections
- [App Store Award 2026 — Things Blog](https://culturedcode.com/things/blog/2026/12/app-store-award-2026/) — Mac App of the Year, December 10, 2026
