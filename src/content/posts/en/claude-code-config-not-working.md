---
title: "Claude Code settings not working? Run /context, /doctor, /hooks and /mcp to see what actually loaded"
pubDatetime: 2026-12-28T19:20:00Z
modDatetime: 2026-12-28T19:20:00Z
description: "When CLAUDE.md, a hook, an MCP server or a skill is ignored in Claude Code, the file usually never loaded or a closer scope overrode it. Here is the exact checklist: /context, /status, /doctor, claude doctor, /hooks, /mcp, --safe-mode, and a clean CLAUDE_CONFIG_DIR session."
tags: [claude-code, troubleshooting, settings, mcp, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-config-not-working-cover.png"
---

![Claude Code docs page "Debug your configuration" with the /context section](../../../assets/images/blog/claude-code-config-not-working-cover.png)

*The official Debug your configuration page, captured 2026-12-29.*

You wrote a `CLAUDE.md`, added a hook, registered an MCP server, and Claude Code acts like none of it exists. Anthropic has a page for exactly this, "Debug your configuration", and it starts from one assumption: the file did not load, it loaded from somewhere you did not expect, or a closer scope overrode it.

## Start with /context, not your editor

`/context` shows what is occupying the context window, by category: system prompt, system tools, MCP tools, custom subagents with their source, memory files, skills, messages. If your `CLAUDE.md` or skill is missing there, the problem is loading, not obedience. In fullscreen mode the breakdown is collapsed — use `/context all`. Subdirectory `CLAUDE.md` files load on demand and never appear at session start.

For one category, use the dedicated command: `/memory`, `/skills`, `/hooks`, `/mcp`, `/permissions`, `/doctor` (installation health, invalid settings files, duplicate subagent names, fix proposals), `/debug [issue]` (debug logging), `/status` (active settings sources, including managed settings).

## Precedence: your value is there, it just lost

Settings merge across managed, user, project and local scopes. Managed applies first; then local beats project, project beats user. Command-line flags and environment variables are another override layer on top. Two file names do most of the damage:

- `~/.claude.json` holds app state and UI toggles. `permissions`, `hooks` and `env` belong in `~/.claude/settings.json` — they are different files, and rules in the first one silently do nothing.
- `settings.local.json` overrides `settings.json`, and both override `~/.claude/settings.json`.

Run `claude doctor` in the terminal for read-only diagnostics without starting a session; `/doctor` inside a session proposes fixes and asks first.

## Hooks: four ways a hook never fires

![Claude Code docs table: Check common causes, with symptom, cause and fix rows](../../../assets/images/blog/claude-code-config-not-working-2.png)

*The docs' symptom / cause / fix table. Hooks take up the first four rows.*

1. `matcher` must be a **single string**. An array is reported as an invalid setting, and if it sits under `PreToolUse`, `PermissionRequest` or `PreSkillShellCommand`, none of that file's other hooks load either.
2. Multiple tools go in one string: `"Edit|Write"`. A comma works since v2.1.191; before that, `"Edit,Write"` matched nothing.
3. Matching is case-sensitive — `"bash"` matches nothing; the names are `Bash`, `Edit`, `Write`, `Read`.
4. Hooks live under `"hooks"` in a settings file. There is no standalone project hook file; only plugins load `hooks/hooks.json`. A hook in a skill's frontmatter shows up in `/hooks` only after that skill is invoked.

Edits to `settings.json` are picked up in a running session after a brief stability delay (no restart), including a `.claude/` folder created after the session started (v2.1.257+).

## MCP: location, approval, zero tools

Project config goes at the repository root as `.mcp.json` under the `mcpServers` key — not inside `.claude/`, not under `servers` (that is VS Code's key), and `settings.json` does not read an `mcpServers` key at all.

- Pending approval? Restart and approve; if you rejected it once, run `claude mcp reset-project-choices`.
- Relative paths in `command` or `args` resolve against the directory you launched from. Use absolute paths for local scripts; `npx` and `uvx` are fine.
- Connected with zero tools: hit **Reconnect** in `/mcp`, then `claude --debug=mcp` and read the server's stderr in `~/.claude/debug/<session-id>.txt`.
- Missing env vars: stdio servers get Claude Code's environment minus stripped variables. Set per-server `env` in the `.mcp.json` entry.

## Skills and CLAUDE.md that loaded but still fail

- Skills are folders: `.claude/skills/name/SKILL.md`. A bare `name.md` never appears.
- Listed in `/skills` but never invoked? `disable-model-invocation: true` in the frontmatter makes it user-only; otherwise the description may not match your phrasing.
- The built-in Explore and Plan subagents skip `CLAUDE.md` at startup, as does any custom subagent with `omitClaudeMd`. For the rest, put critical instructions in the agent file body (it becomes the system prompt).
- If it loaded and Claude still ignores it, the problem is the writing: vague wording, conflicting files, or a file long enough that rules lose attention. And `CLAUDE.md` is not a policy engine — use permissions or a `PreToolUse` hook to block actions. A Bash deny rule like `Bash(rm *)` matches the literal string, so it does not stop `/bin/rm` or `find -delete`.

## Safe mode and a clean session

`claude --safe-mode` disables `CLAUDE.md`, skills, plugins, hooks, MCP servers, custom commands and agents, output styles, keybindings, auto memory, workflows, themes, LSP servers and the status line. Auth, model choice, built-in tools and permissions still work. If the bug vanishes there, it is in something that got turned off. Managed policy and managed hooks stay active.

To run with none of your own config:

```bash
CLAUDE_CONFIG_DIR=~/claude-clean/config claude --setting-sources user
```

First-run setup reappearing is the sign it worked. If the problem persists, the cause is outside your config: `/status` for managed settings, then your shell environment variables.

## If you run Claude Code through a gateway

Every variable above is also an override layer, which is how relay setups break quietly. A gateway like Poixe uses `ANTHROPIC_BASE_URL` plus a token — on the Anthropic protocol the URL has **no `/v1`** (`https://api.poixe.com`). If the same variable sits in `~/.claude/settings.json` under `env` *and* in `~/.bashrc`, the shell wins. Check `/status` and `echo $ANTHROPIC_BASE_URL` before blaming the gateway.

## Sources

- Claude Code docs: Debug your configuration — https://code.claude.com/docs/en/debug-your-config
- Claude Code docs: Settings precedence — https://code.claude.com/docs/en/settings · Environment variables — https://code.claude.com/docs/en/env-vars
- Claude Code docs: Hooks — https://code.claude.com/docs/en/hooks · MCP — https://code.claude.com/docs/en/mcp · Skills — https://code.claude.com/docs/en/skills · Memory — https://code.claude.com/docs/en/memory
- Claude Code docs: Permissions, Bash rule limits — https://code.claude.com/docs/en/permissions
- Poixe AI: Claude Code setup — https://docs.poixe.com/cn/use-cases/code/claude-code · pricing — https://poixe.com/pricing · `GET https://api.poixe.com/v1/models` (188 IDs, queried 2026-12-29)
