---
title: "Claude Code resume session: --resume, --continue, and why the session you want isn't in the picker"
pubDatetime: 2026-12-28T14:10:00Z
modDatetime: 2026-12-28T14:10:00Z
description: "How to resume a Claude Code session: claude --continue vs --resume, what gets restored (and what doesn't), why -p sessions stay out of the picker, where transcripts live, and how resuming behaves after you switch to a relay."
tags: [claude-code, sessions, cli, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-resume-session-cover.png"
---

![Claude Code docs, Resume a session: the seven entry points](../../../assets/images/blog/claude-code-resume-session-cover.png)

*Every way back into an old conversation. Screenshot of code.claude.com/docs/en/sessions, captured 2026-12-28.*

Claude Code writes a session to disk as you work, so closing the terminal or typing `/clear` doesn't end the conversation for good. The command people actually search for — "Claude Code resume session" — maps to seven different entry points, and picking the wrong one is why a session you know exists won't show up. Here is how the mechanics work, straight from Anthropic's session docs.

## The seven ways back in

| Command | What it does |
| --- | --- |
| `claude --continue` | Reopens the most recent session in the current directory |
| `claude --resume` | Opens the interactive session picker |
| `claude --resume <name>` | Resumes a named session directly |
| `claude --resume <session-id>` | Resumes by ID, from any directory |
| `claude --resume <transcript-path>` | Resumes the session stored in that absolute `.jsonl` path |
| `claude --from-pr <number>` | Picker filtered to sessions linked to a pull request |
| `/resume` | Switches sessions from inside a running session |

Short flags work too: `-c` for continue, `-r` for resume. If a session was never named, Claude Code generates a title from your first prompt using a small, fast model — and that title is also a valid resume handle for `--resume` and `/resume`.

## What a resumed session restores

Loading a transcript brings back the conversation history (messages, tool calls, results), the model the session was using, an active goal, and session-scoped scheduled tasks. If the session had been compacted, Claude continues from the last compaction summary plus everything after it. Background subagents, background Bash commands and workflows that were still running when the process died don't come back — they appear in the resumed transcript as a note that they didn't finish.

Two things are deliberately not restored. First, launch flags: `--mcp-config`, `--plugin-dir`, `--add-dir`, `--settings`, `--fallback-model`, and the tool-access flags (`--tools`, `--allowedTools`, `--disallowedTools`) all have to be passed again on `claude --continue` or `claude --resume`. Forget `--add-dir` and the resumed session behaves as if the extra directory was never added. Second, permission mode is conditional: resuming in a terminal restores the mode the session ended in, except that a session that ended in `bypassPermissions` starts in the normal default mode for a new session. To bypass permissions again you re-enable it at launch or via `permissions.defaultMode`. In `-p` mode, a resumed run starts in whatever mode a new `claude -p` run would, with plan mode carrying over only under a narrow set of conditions (a permission prompt tool, no `--permission-mode`, no `--fork-session`).

![Claude Code docs, Flags to pass again when you resume](../../../assets/images/blog/claude-code-resume-session-2.png)

*The flags Claude Code won't remember for you. Screenshot of code.claude.com/docs/en/sessions, 2026-12-28.*

## Why your session isn't in the picker

Sessions are stored per project directory. The picker shows the current worktree plus sessions that added this directory with `/add-dir`; `Ctrl+W` widens it to every worktree of the repo and `Ctrl+A` to every project on the machine. Four more rules explain most "where did my session go" cases:

- Sessions started with `claude -p` or the Agent SDK are left out of the picker and skipped by `claude --continue`. Resume them by passing the ID to `claude --resume <session-id>`, or use `claude -p --continue`, which does include them.
- Sessions whose first prompt was `/loop` are also hidden from the picker.
- Archived sessions are skipped by `claude --continue` until you restore them with `Ctrl+S` in the picker.
- Transcripts age out. `cleanupPeriodDays` defaults to 30, and the deletion sweep runs silently after a session starts, so an older session simply disappears from `/resume`. Set it to a large number such as `3650` if you want long retention.

If none of that is it, you may be in a nested session Claude opened in a terminal of its own: those don't appear in pickers of terminals you started yourself. Pass the session ID from the transcript file name instead.

## Branch instead of sharing one transcript

Resuming the same session in two terminals, or in two `claude -p` runs, has both processes writing to one transcript — and messages from one of them can be missing when you come back. Use `--fork-session` with `--resume` or `--continue`, or `/branch` inside a session, to get a copy with its own session ID. Note that `/branch` keeps the current process's "allow for this session" grants, while `--fork-session` starts a fresh process and asks again.

## Where the files actually sit

Transcripts live at `~/.claude/projects/<project>/<session-id>.jsonl`, where `<project>` is the working directory path with non-alphanumeric characters replaced by `-`. Each line is a JSON object, but the format is internal and changes between versions, so scripts should prefer `--output-format json`, `/export`, or the `transcript_path` field that hooks receive. `CLAUDE_CONFIG_DIR` moves storage off `~/.claude`, and `--no-session-persistence` (print mode) skips writing the transcript entirely, which also means you can't resume that run.

## Resuming across a relay

A session transcript stores the conversation, not your credentials. Switch `ANTHROPIC_BASE_URL` and `ANTHROPIC_API_KEY` to a gateway and `--resume` works as before:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com   # no /v1
export ANTHROPIC_API_KEY=sk-...
claude -p --resume <session-id> --output-format json "summarize what we changed"
```

One flag is worth knowing if you moved from a subscription login to an API key: when `claude -p` with `--resume` or `--continue` stops with a `This session was started with` message, add `--allow-account-switch` (v2.1.341+) to continue on your current sign-in. Also, since a resumed first message can re-read the whole saved conversation, Claude Code may show a "Resume this conversation?" dialog estimating how much of your 5-hour limit that will use — a detail that only matters on subscription plans, not on a relay billed per token.

On Poixe the Anthropic base URL is the bare host without `/v1`, billing is 8 折 against vendor list price with a $5 minimum top-up, and `GET https://api.poixe.com/v1/models` returned 188 model IDs on 2026-12-28.

## Sources

- Claude Code docs, Manage sessions — https://code.claude.com/docs/en/sessions
- Claude Code docs, CLI reference (`--resume`, `--continue`, `--fork-session`, `--allow-account-switch`) — https://code.claude.com/docs/en/cli-reference
- Claude Code docs, Settings reference (`cleanupPeriodDays`, default 30) — https://code.claude.com/docs/en/settings-reference
- Poixe AI: https://poixe.com/pricing · docs https://docs.poixe.com · model list `GET https://api.poixe.com/v1/models` (188 IDs, queried 2026-12-28)
