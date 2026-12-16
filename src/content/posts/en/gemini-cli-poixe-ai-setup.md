---
title: "Gemini CLI + Poixe AI: two environment variables, no Google login"
pubDatetime: 2026-12-16T14:22:00Z
modDatetime: 2026-12-16T14:22:00Z
description: "Point Gemini CLI at Poixe AI with GOOGLE_GEMINI_BASE_URL and GEMINI_API_KEY — install, /auth, model list and the three mistakes that leave you stuck on a login screen."
tags: [gemini-cli, api-gateway, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/gemini-cli-poixe-cover.png"
---

![Gemini CLI terminal session](../../../assets/images/blog/gemini-cli-poixe-cover.png)

*Gemini CLI poster from the Poixe docs Gemini CLI page, captured 2026-12-16.*

Gemini CLI is Google's open-source terminal coding agent: it reads your repo, edits files, runs commands, and works both as an interactive TUI and in scripted (headless) mode. Because it talks to a Gemini endpoint over HTTP, you can point it at an OpenAI-compatible-style gateway instead of Google's own endpoint — you only swap the auth and the request target.

This is the Poixe AI setup, checked against the official docs page on 2026-12-16.

## What you need

| Requirement | Detail |
|---|---|
| Node.js | Whatever version the official Gemini CLI docs require |
| Terminal | macOS / Linux / WSL, or Windows PowerShell |
| A Poixe token | Must support the **Google Gemini Content** protocol |
| A project | A Git repo is recommended |

Create the token in the Poixe dashboard, then export it. Nothing else about how you use `gemini` changes.

## Install

```bash
npm install -g @google/gemini-cli
gemini -v
gemini --help
```

## Set the two environment variables

macOS / Linux / WSL:

```bash
export GOOGLE_GEMINI_BASE_URL="https://api.poixe.com"
export GEMINI_API_KEY="$POIXE_API_KEY"
```

Windows PowerShell:

```powershell
setx GOOGLE_GEMINI_BASE_URL "https://api.poixe.com"
setx GEMINI_API_KEY "$env:POIXE_API_KEY"
```

To persist it in zsh:

```bash
echo 'export GOOGLE_GEMINI_BASE_URL="https://api.poixe.com"' >> ~/.zshrc
echo 'export GEMINI_API_KEY="$POIXE_API_KEY"' >> ~/.zshrc
source ~/.zshrc
```

| Variable | Value | Why it matters |
|---|---|---|
| `GOOGLE_GEMINI_BASE_URL` | `https://api.poixe.com` | Gateway origin only — **no `/v1beta`**. Gemini CLI appends `/v1beta/models/<model>:generateContent` itself |
| `GEMINI_API_KEY` | your Poixe token | Sent as `x-goog-api-key`; the token must allow the Gemini Content protocol |

## First run

1. Start it: `gemini`
2. Type `/auth`, pick **Use Gemini API Key** when it asks how you want to authenticate for this project.
3. Test the pipe:

```bash
gemini "hi"
```

Then use it normally inside a project:

```bash
cd ~/projects/my-app
gemini "scan this repo, explain what it does, then propose a minimal plan to add a health check endpoint"
```

The same prompt works in one-shot form without entering the TUI — handy for scripts and CI-style checks.

![Poixe Docs: Gemini CLI setup page](../../../assets/images/blog/gemini-cli-poixe-docs.png)

*The Poixe docs Gemini CLI page (docs.poixe.com/cn/use-cases/code/gemini-cli), screenshot 2026-12-16.*

## The three things that break it

| Symptom | Cause | Fix |
|---|---|---|
| Still asks you to log in, or says you lack permission | An earlier official Google login is still active, or the env vars aren't in this shell | Check both variables, restart the terminal; the API-key path is the one the docs recommend |
| 404 on every request | `GOOGLE_GEMINI_BASE_URL` includes `/v1beta` or `/v1` | Set it to the bare origin `https://api.poixe.com` |
| 401 / "protocol not supported" | The token doesn't carry the Gemini Content protocol, or you exported `$POIXE_API_KEY` in a different shell | Create a token with that protocol enabled and re-export |

## Two caveats worth knowing

**Permissions are real.** Gemini CLI can read, write and execute. Stay inside repos you trust, and approve deletions, bulk edits and script execution one step at a time. If a task is risky, ask it for a plan and a diff first.

**Gateways make trade-offs.** Poixe is a relay: stability, risk control, billing and tool capabilities all differ slightly from a direct Google connection. If a feature is missing or behaves oddly, check the docs' compatibility-and-differences section before assuming you configured something wrong.

## Who this is for

If you already pay for a multi-model gateway, running Gemini CLI against it means one token and one bill for your terminal agent alongside Claude Code and Codex CLI. You keep the CLI you like, and the model list is no longer tied to a single vendor account.

## Sources

- [Poixe Docs — Gemini CLI](https://docs.poixe.com/en/use-cases/code/gemini-cli) (checked 2026-12-16)
- [Poixe Docs — Google Gemini Content protocol](https://docs.poixe.com/en/api-reference/text-api/google-gemini-content/overview)
- [Poixe Docs — Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url)
- [Gemini CLI official repo](https://github.com/google-gemini/gemini-cli)
