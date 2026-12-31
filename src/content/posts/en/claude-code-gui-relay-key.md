---
title: "Claude Code GUIs that take a relay API key: Vibe Kanban, CloudCLI, Happy and opcode (December 2026)"
pubDatetime: 2026-12-31T02:20:00Z
modDatetime: 2026-12-31T02:20:00Z
description: "Four open-source Claude Code GUIs and how each one gets an Anthropic-compatible relay key: Vibe Kanban's per-profile env vars, CloudCLI forwarding host env, Happy's --claude-env flag, opcode's missing release binaries, plus the ~/.claude/settings.json env block that works everywhere. Stars and licenses checked 2026-12-31."
tags: [claude-code, api-key, api-gateway, open-source, tools]
draft: false
ogImage: "../../../assets/images/blog/claude-code-gui-relay-key-cover.png"
---

![GitHub repository page for siteboon/claudecodeui (CloudCLI), 15.2k stars, AGPL-3.0](../../../assets/images/blog/claude-code-gui-relay-key-cover.png)

Claude Code is a terminal tool, so people keep wrapping it in a GUI: a Kanban board, a web UI you can open on your phone, a desktop app. None of these apps has its own model or its own key. They launch the `claude` CLI, or the Claude Agent SDK that ships with it, and the CLI uses whatever auth it finds. That is why they all work on an API key from a relay such as Poixe — and why the only question that matters is *where you put the key*.

The answer differs per app, and it is not always the place you would guess: a desktop app launched from the macOS Dock never sees the `export` lines in your `~/.zshrc`. Here is what each of the four popular wrappers documents or does in its source, checked on December 31, 2026.

## The four, side by side

| App | Stars (Dec 31) | License | Install | Where the relay key goes |
|---|---|---|---|---|
| Vibe Kanban | 29.1k | Apache-2.0 | `npx vibe-kanban` | Settings → Agents → **Environment variables** per profile (documented) |
| CloudCLI (Claude Code UI) | 15.2k | AGPL-3.0 | `npx @cloudcli-ai/cloudcli` | Env of the server process; the SDK inherits it |
| Happy | 25.2k | MIT | `npm install -g happy` | `--claude-env ANTHROPIC_BASE_URL=...` |
| opcode | 22.5k | AGPL-3.0 | Build from source (no release binaries yet) | Claude Code CLI's own config |

Star counts come from the GitHub API on 2026-12-31. All four are wrappers: they add a UI, session history, worktrees or a phone view, and none of them changes how billing works.

## Vibe Kanban: one profile per endpoint

Vibe Kanban is the most explicit. Its docs have a page called *Agent Profiles & Configuration*, and the Environment Variables section says each agent profile can inject variables "at launch", which is the supported way to point Claude Code at a third-party provider. In the screenshot below, the field is called **Environment variables** with `KEY` and `value` inputs:

![Vibe Kanban Settings → Agents form with the Environment variables section highlighted](../../../assets/images/blog/claude-code-gui-relay-key-2.png)

The docs ship ready-made tables for Z.ai and OpenRouter. The generic recipe is three rows:

| Variable | Value |
|---|---|
| `ANTHROPIC_BASE_URL` | `https://api.poixe.com` |
| `ANTHROPIC_AUTH_TOKEN` | your Poixe token |
| `ANTHROPIC_API_KEY` | `""` (empty string) |

That last row matters. Vibe Kanban's own docs say an empty `ANTHROPIC_API_KEY` "prevents Claude Code from falling back to Anthropic's servers" when you use `ANTHROPIC_AUTH_TOKEN`. Poixe's Claude Code page uses `ANTHROPIC_API_KEY` instead, so either pair works — do not set both to different keys.

Two details from the same page: profile variables **override** anything already exported in your shell, and profiles are isolated, so you can keep a DEFAULT profile on your Claude login and switch to a RELAY profile from the agent dropdown when you create a task. Vibe Kanban also lists Codex, Gemini, Amp, Cursor, OpenCode, Qwen Code and Droid tabs, each with their own flags.

## CloudCLI: export it before you start the server

CloudCLI, still better known as Claude Code UI, is the web/mobile one: `npx @cloudcli-ai/cloudcli` needs Node 22+, serves on `http://localhost:3001`, and discovers existing sessions. It drives five agents (Claude Code, Cursor CLI, Codex, OpenCode, Antigravity).

There is no "custom endpoint" form. The source answers the question directly — the function that builds the CLI environment is commented "Forwards all host env vars (e.g. ANTHROPIC_BASE_URL)", and the SDK call spreads `process.env` into the child process. So export the variables in the same shell that starts CloudCLI (or put them in the systemd unit if it runs as a service):

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=sk-poixe-...
cloudcli
```

Because it is a server, the key is visible to anyone who can reach port 3001 — put it behind a tunnel or auth if the machine is remote.

## Happy: the mobile view with a `--claude-env` flag

Happy (`npm install -g happy`, then `happy claude`) wraps the Claude Code and Codex harnesses in the terminal and syncs the session to an iOS/Android app through an end-to-end encrypted relay. Its built-in help has a line made for this article:

```text
happy --claude-env ANTHROPIC_BASE_URL=http://127.0.0.1:3456
                     Use a custom API endpoint (e.g., claude-code-router)
```

The flag takes `KEY=VALUE` pairs and appends them to the spawned CLI's environment, so the same pattern works with Poixe's base URL and token. Happy is MIT-licensed, the active repo among the four (last push December 31, 2026), and it also supports Codex, Gemini and generic ACP agents.

## opcode: 22.5k stars, no release binaries

opcode is the Tauri desktop app formerly known as Claudia: custom agents, background agents, MCP management. Its README says under Installation that release executables "will be published soon" — the way in today is building it from source with Rust, Bun and Node, and the repository was last pushed on November 6, 2026. It requires the Claude Code CLI installed, so it inherits the CLI's configuration, but there is no documented endpoint field. Worth knowing before you pick it on stars alone.

## The one setting that follows you into every GUI

If you do not want to configure each app, put the variables in Claude Code's own settings file. The docs define an `env` key: "Set environment variables for every session and for the subprocesses Claude Code starts from it." Anything that launches the CLI picks it up:

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.poixe.com",
    "ANTHROPIC_API_KEY": "sk-poixe-...",
    "ANTHROPIC_MODEL": "claude-sonnet-5-6"
  }
}
```

Two caveats from the precedence rules: a shell export for a paired variable (`ANTHROPIC_MODEL`, for example) still beats the file, and an app that sets `CLAUDE_CODE_PROVIDER_MANAGED_BY_HOST` gets to override the model keys. Run `/status` inside a session to see which endpoint and model are actually active.

## What the key costs on Poixe

Poixe bills Anthropic Messages at 8.0 折 of list, with a $5 minimum top-up and the Anthropic-format base URL `https://api.poixe.com` (no `/v1`). List prices and the discounted rate for the models a GUI session usually runs:

| Model (ID) | List in / out | Poixe 8.0 折 in / out | Cache read (8.0 折) |
|---|---|---|---|
| `claude-opus-5-6` | $4 / $20 | $3.20 / $16.00 | $0.16 |
| `claude-sonnet-5-6` | $2 / $10 | $1.60 / $8.00 | $0.08 |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 | $0.008 |

Prices per 1M tokens, from the Poixe price feed on 2026-12-31; `/v1/models` listed 188 IDs the same day.

## The traps, briefly

- **GUI apps do not read your shell profile.** On macOS, apps opened from the Dock inherit a minimal environment. Use the app's own field, `~/.claude/settings.json`, or launch the app from a terminal.
- **Two key variables, one blank.** Pick `ANTHROPIC_API_KEY` or `ANTHROPIC_AUTH_TOKEN`, and if you choose the latter, set the former to an empty string.
- **A logged-in subscription can win.** If the CLI is signed in, check `/status`; a key in the environment is not always what a session uses.
- **Wrappers lag the CLI.** Vibe Kanban's last commit was a month ago, opcode's two. Feature coverage (new models, permission modes) follows the CLI, so expect a gap after Claude Code updates.
- **Licenses differ.** Apache-2.0 for Vibe Kanban, MIT for Happy, AGPL-3.0 for CloudCLI and opcode — relevant if you fork or redistribute.

If all you need is a phone view of a session, Happy or CloudCLI are one command away. If you want parallel task attempts with per-task profiles, Vibe Kanban's env-var profiles are the most direct route to a relay key.

## Sources

- Vibe Kanban docs, Agent Profiles & Configuration: https://github.com/BloopAI/vibe-kanban/blob/main/docs/settings/agent-configurations.mdx (and https://vibekanban.com/docs)
- CloudCLI README and `claude-runtime.provider.ts` (`buildClaudeSdkEnv`): https://github.com/siteboon/claudecodeui
- Happy README and `packages/happy-cli/src/index.ts` help text: https://github.com/slopus/happy
- opcode README: https://github.com/winfunc/opcode
- Claude Code settings reference, `env`: https://code.claude.com/docs/en/settings-reference#env
- Poixe docs, Claude Code: https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe pricing feed (2026-12-31): https://backend.poixe.com/api/tool/price_v2 and https://poixe.com/pricing
- GitHub REST API repo metadata, 2026-12-31
