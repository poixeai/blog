---
title: "Claude Code hooks: PreToolUse, PostToolUse and settings.json examples (2026)"
pubDatetime: 2026-12-19T06:15:00Z
modDatetime: 2026-12-19T06:15:00Z
description: "How Claude Code hooks work: the 35 lifecycle events, where hooks live, the exact settings.json shape for PreToolUse and PostToolUse, exit codes, JSON decisions, timeouts and why a hook does not fire."
tags: [claude-code, hooks, workflow, settings]
draft: false
ogImage: "../../../assets/images/blog/claude-code-hooks-cover.png"
---

![Automate actions with hooks — Claude Code docs](../../../assets/images/blog/claude-code-hooks-cover.png)

*Claude Code's hooks guide (code.claude.com/docs/en/hooks-guide, captured 2026-12-19).*

A rule in `CLAUDE.md` is a request: Claude usually follows it, but on a long run you are not watching, "usually" is not enough. **Hooks** are Claude Code's answer — code that runs at a fixed point in the agent loop, so Claude cannot skip it. This is the short version of the official reference: events, `settings.json` shape, the two hooks most people actually write, and the reasons a hook silently does nothing.

## What a hook is

A hook is a handler attached to a lifecycle event. When the event fires and a matcher matches, Claude Code passes JSON context about the event to the handler. There are five handler types: `command` (a shell command, reads JSON on stdin), `http` (POSTs the JSON to a URL), `mcp_tool` (calls a tool on an MCP server), `prompt` (single-turn Claude evaluation) and `agent` (a subagent that can use Read/Grep/Glob before deciding; experimental).

Hooks run in the terminal, IDE extensions, the desktop app and cloud sessions. Matching hooks for one event run in parallel.

## The events you will actually use

The docs list 35 events as of December 2026. Most workflows only need a handful:

| Event | Fires when | Can block? |
|---|---|---|
| `PreToolUse` | Before a tool call executes | Yes |
| `PostToolUse` | After a tool call succeeds | No (feedback only) |
| `PostToolUseFailure` | After a tool call fails | No |
| `UserPromptSubmit` | A prompt is submitted | Yes |
| `Stop` | Claude finishes responding | Yes (sends Claude back to work) |
| `SubagentStop` | A subagent finishes | Yes |
| `SessionStart` | A session begins, resumes or compacts | No (context only) |
| `Notification` | Claude needs input or permission | No |
| `PreCompact` / `PostCompact` | Around context compaction | PreCompact: stdout becomes summary instructions |

`PreToolUse` is the only checkpoint that can stop a side effect before it happens: it receives `tool_name`, `tool_input` and `tool_use_id`, and can return `allow`, `deny`, `ask` or `defer`, or rewrite the input with `updatedInput`.

![Hooks reference — Claude Code docs](../../../assets/images/blog/claude-code-hooks-2.png)

*The reference page (code.claude.com/docs/en/hooks) lists every event's input schema and decision fields — needed once you go past the basic examples.*

## Where hooks live

Hooks are JSON settings, nested three levels deep: event → matcher group → handler.

| Location | Scope | Shareable |
|---|---|---|
| `~/.claude/settings.json` | All your projects | No |
| `.claude/settings.json` | One project | Yes, commit it |
| `.claude/settings.local.json` | One project | No, gitignored |
| Managed policy settings | Organization | Admin-controlled |
| Plugin `hooks/hooks.json` | When the plugin is enabled | Bundled with plugin |
| Skill / subagent frontmatter | While loaded / running | In the file |

Entries merge across levels instead of replacing each other. Type `/hooks` in Claude Code to browse what is registered. To switch everything off temporarily, set `"disableAllHooks": true` (or pass `--settings '{"disableAllHooks": true}'` for one run); there is no per-hook on/off switch, you delete the entry.

## Example 1: auto-format after every edit

The classic `PostToolUse` hook. It extracts the edited path with `jq` and runs Prettier:

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "f=$(jq -r '.tool_input.file_path') && npx prettier --write --ignore-unknown \"$f\""
          }
        ]
      }
    ]
  }
}
```

One caveat from the docs: this fires for the `Edit` and `Write` tools only. If Claude reformats a file with `sed` through Bash, the hook does not run. Use `FileChanged` (watch filenames) if you need to catch disk writes from any process.

## Example 2: block edits to protected files

`PreToolUse` with a script that exits 2. Save this as `.claude/hooks/protect-files.sh` and `chmod +x` it:

```bash
#!/bin/bash
INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -er '.tool_input.file_path // ""') || { echo "Blocked: can't read hook input" >&2; exit 2; }
FILE_PATH="${FILE_PATH//\\//}"
for pattern in ".env" "package-lock.json" ".git/"; do
  if [[ "$FILE_PATH" == *"$pattern"* ]]; then
    echo "Blocked: $FILE_PATH matches protected pattern '$pattern'" >&2
    exit 2
  fi
done
exit 0
```

Then register it in `.claude/settings.json`:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          { "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/protect-files.sh" }
        ]
      }
    ]
  }
}
```

Stderr becomes the reason Claude sees, so it can adjust its approach. Claude can still touch `.env` through a shell command — pair this with `Edit(/.env)` deny rules in `permissions.deny` and sandboxing if it has to be airtight.

## Exit codes and JSON decisions

| Outcome | Meaning |
|---|---|
| Exit 0 | Success. Any JSON you printed is applied |
| Exit 2 | Blocking error. Claude Code stops the action, stderr goes to Claude |
| Any other code | Non-blocking error. The action proceeds |

For finer control, exit 0 and print one JSON object (nothing else on stdout). Universal fields include `continue: false` + `stopReason`, `systemMessage` and `terminalSequence` (hooks have no `/dev/tty`, so use this for desktop notifications). Event-specific fields live in `hookSpecificOutput` with `hookEventName`: `permissionDecision` + `permissionDecisionReason`, `updatedInput`, `additionalContext`. `Stop` and `PostToolUse` use a top-level `decision: "block"` with a `reason`. When several `PreToolUse` hooks vote, the most restrictive wins: `deny` > `defer` > `ask` > `allow`.

## Timeouts and failure

Defaults: `command`, `http` and `mcp_tool` hooks get 600 seconds; `prompt` 30; `agent` 60; `UserPromptSubmit` 30; `SessionEnd` shares a 1.5-second budget. Set `timeout` per handler. On most events a timed-out hook renders no decision — so a `PreToolUse` guard that hangs lets the call through. Add `"onFailure": "block"` (v2.1.295+) to block when the hook crashes or times out. A long formatter can run with `"async": true`; `asyncRewake: true` wakes Claude on exit 2. Prompt and agent hooks run at most 12 at once.

## Matchers and the `if` field

- `"*"`, `""` or omitted matches everything.
- Only letters, digits, `_`, `-`, spaces, `,` and `|` → exact match or list: `Bash`, `Edit|Write`, `Edit, Write`.
- Anything else is an unanchored JavaScript regex: `Edit.*` matches `NotebookEdit` too; write `^Edit$` for whole-string.
- Tool events also accept `if` (permission-rule syntax), such as `"Bash(git *)"` or `"Edit(*.ts)"`; one rule per handler, no `&&`.
- MCP tools are `mcp__<server>__<tool>`; match a whole server with `mcp__memory__.*` (the trailing `.*` is required).

## Why your hook is not firing

1. Run `/hooks` and confirm the entry is registered.
2. Check the matcher — a `matcher` on an event without matcher support is silently ignored.
3. Use absolute paths or `"$CLAUDE_PROJECT_DIR"`; scripts must be executable.
4. If JSON output seems ignored, check for shell-profile echo on stdout before the JSON — anything other than one JSON object makes it plain text. Debug logs show the parse error.
5. Exit 1 is not a block. Use exit 2.
6. A `Stop` hook that keeps blocking is overridden after 8 consecutive blocks; check `stop_hook_active` in the input and exit early if it is true.

Hooks run locally, so they work the same whether Claude Code talks to the official API or a relay. Through Poixe AI, `ANTHROPIC_BASE_URL=https://api.poixe.com` with your Poixe key is the only change in the environment, and the Claude models used by Claude Code cost 20% less than list (8 折) — as of 2026-12-19:

| Model | List (input/output per 1M) | Poixe 8 折 |
|---|---|---|
| claude-haiku-5-5 | $0.10 / $0.50 | $0.08 / $0.40 |
| claude-sonnet-5-5 | $2.00 / $10.00 | $1.60 / $8.00 |
| claude-opus-5-5 | $4.00 / $20.00 | $3.20 / $16.00 |

Poixe's `/v1/models` listed 185 models on 2026-12-19 (about 106 of them free), with a $5 minimum top-up. Hooks do not change billing — every turn still spends tokens as usual.

## Sources

- [Claude Code docs — Hooks reference](https://code.claude.com/docs/en/hooks)
- [Claude Code docs — Automate actions with hooks](https://code.claude.com/docs/en/hooks-guide)
- [Claude Code docs — Permissions](https://code.claude.com/docs/en/permissions)
- [Poixe AI pricing](https://poixe.com/pricing) and [models endpoint](https://api.poixe.com/v1/models)
- [Poixe AI docs](https://docs.poixe.com)
