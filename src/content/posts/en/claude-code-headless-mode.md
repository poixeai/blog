---
title: "Claude Code headless mode: claude -p flags, JSON output, and the permission assumptions that break in CI"
pubDatetime: 2026-12-28T13:10:00Z
modDatetime: 2026-12-28T13:10:00Z
description: "How Claude Code headless mode works: -p vs --bare, text/json/stream-json output with costs and schemas, --allowedTools syntax, --permission-prompts none for cron jobs, and the 10-minute background wait that makes a run exit 0 with an incomplete answer."
tags: [claude-code, headless, cli, ci, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-headless-mode-cover.png"
---

![Claude Code docs, Programmatic usage: the basic `claude -p` invocation](../../../assets/images/blog/claude-code-headless-mode-cover.png)

*The entry point to headless Claude Code: `-p` with a prompt and the flags you need. Screenshot of code.claude.com/docs/en/headless, captured 2026-12-28.*

Claude Code headless mode is the same binary with `-p` (or `--print`) in front of the prompt. Anthropic documents it under "Run Claude Code programmatically", and it is what people actually mean when they say they want Claude Code in a cron job, a Git hook, or a CI step. The hard part is not the flag. It is that `-p` has no human to answer a permission prompt, no trust dialog, and a few quiet defaults about what it loads from the repository.

## What `-p` does, and what it refuses

```bash
claude -p "Find and fix the bug in auth.py" --allowedTools "Read,Edit,Bash"
```

Exit code is 0 on success and non-zero on failure. Invalid flags fail before the run starts on stderr, but some in-run failures such as missing authentication are printed as the result on **stdout** — so a script that only checks the exit code can read an error message as the answer. Not every option combines with `-p`: Claude Code rejects `--bg`, and rejects `--cloud` with a task description, naming the conflict.

## `--bare` is the flag that matters in CI

Without `--bare`, a `claude -p` run discovers and loads hooks, skills, custom commands, subagents, MCP servers, auto memory and `CLAUDE.md` exactly like an interactive session. Anthropic's own warning is blunt: in a folder you have never trusted, `-p` will still run hooks from the project's `.claude/settings.json` and connect MCP servers from `.mcp.json`, with no workspace trust dialog and no per-server approval.

`--bare` skips all of that discovery. It still reads settings files and their permission rules, and `--add-dir` directories still load `.claude/skills/` only. What you lose is equally explicit: hooks passed via `--settings` don't run, background commands and background subagents are off, and Claude gets no system reminders. The docs call `--bare` the recommended mode for scripted and SDK calls and say it will become the default for `-p` in a future release; the strict version of these limits shipped in v2.1.286.

Bare mode also does not use your claude.ai login, your Console login, or `CLAUDE_CODE_OAUTH_TOKEN`. It needs `ANTHROPIC_API_KEY` in the environment, or an `apiKeyHelper` in the `--settings` JSON.

![Claude Code docs, Start faster with bare mode: the --bare warning and the flags that replace auto-discovery](../../../assets/images/blog/claude-code-headless-mode-2.png)

*Bare mode removes discovery, so context has to arrive as flags. Screenshot of code.claude.com/docs/en/headless, 2026-12-28.*

| To load | Use |
| --- | --- |
| System prompt additions | `--append-system-prompt`, `--append-system-prompt-file` |
| Settings | `--settings <file-or-json>` |
| MCP servers | `--mcp-config <file-or-json>` |
| Custom agents | `--agents <file-or-json>` |
| A plugin | `--plugin-dir <path>`, `--plugin-url <url>` |

## Output formats your script can parse

| `--output-format` | Shape |
| --- | --- |
| `text` (default) | Plain answer |
| `json` | One object: `result`, `session_id`, `total_cost_usd`, per-model cost breakdown |
| `stream-json` | Newline-delimited events; add `--verbose` and `--include-partial-messages` |

Two fields save debugging time. `is_error` is `true` when an API error such as a failed sign-in or a rate limit ended the run, and in that case `subtype` is still `"success"` — check `is_error` before trusting `result`. And if background work starts another turn, `result` holds only the last turn's text; v2.1.353+ adds `earlier_results` with the earlier answers, oldest first.

For schema-constrained output, pair `--output-format json` with `--json-schema`. The structured value lands in `structured_output`, and it is simply absent when the run ends without valid output, so check for the key. Cost numbers are client-side estimates and can differ from the invoice.

In `stream-json`, the `system/init` event reports tools, MCP servers and plugins, plus `mcp_server_errors` and `plugin_errors` arrays that are omitted when empty — a clean gate for CI. Note that startup warnings of this kind only reach stderr when a terminal is attached; a CI runner sees them in JSON only.

## Permissions with nobody at the keyboard

`--allowedTools` takes permission-rule syntax, and the space matters: `Bash(git commit *)` matches `git commit` with or without arguments, while `Bash(git commit*)` would also match `git commit-tree`. Anything not listed still runs if it needs no approval; a call that would prompt is **denied** in a `-p` run unless a `PermissionRequest` hook or `--permission-prompt-tool` answers it. Since v2.1.302, `-p` starts in Manual mode when nothing sets a permission mode.

For scheduled jobs, `--permission-prompts none` (v2.1.259+) is the flag to add: the run stops waiting on a permission host, denies anything unresolved, and Claude is told nobody can approve. It lasts one run; `permissions.denyInsteadOfPrompting` in settings makes it permanent. Baseline modes work too — `--permission-mode auto` sends most actions through a classifier, `dontAsk` denies everything that would prompt, `acceptEdits` auto-approves file edits and a few filesystem commands.

## The traps that make a green run wrong

- **10 MB stdin cap.** Piped input over that exits with a clear error; write the content to a file and reference the path instead.
- **Background work at exit.** After the last turn, a run waits for background commands, subagents and `/loop` wakeups by default up to 10 minutes, then discards partial results and still exits 0. Stderr carries `Background tasks still running ...`; raise `CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS` (0 means no cap) or `BASH_DEFAULT_TIMEOUT_MS` for long subagent commands.
- **Signals.** SIGTERM exits 143 and leaves the turn unfinished; send SIGINT first if you want the turn wrapped up. `CLAUDE_CODE_RESUME_INTERRUPTED_TURN=1` makes the next resume continue that turn.
- **Sandbox and credentials.** With Bash sandboxing on (v2.1.341+), credential locations such as `~/.ssh` and `~/.aws` are hidden from commands, so `aws` or an SSH-signed `git commit` fails, and the unsandboxed retry needs an approval nobody is there to give.

## Running it through a relay

The bare-mode rule — no subscription login, `ANTHROPIC_API_KEY` only — is what makes headless Claude Code a natural fit for an API gateway. Point the three environment variables at a relay and the same flags work:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com   # no /v1
export ANTHROPIC_API_KEY=sk-...
export ANTHROPIC_MODEL=claude-sonnet-5-5
claude --bare -p "Summarize README.md" --allowedTools "Read" --output-format json
```

On Poixe the base URL is the bare host without `/v1`, billing is 8 折 against vendor list price with a $5 minimum top-up, and `GET https://api.poixe.com/v1/models` returned 188 model IDs on 2026-12-28. Because `-p` mode has no interactive login, a key is the whole authentication story — which is also why a leaked key in a CI log is worth treating as a real incident.

## Sources

- Claude Code docs, Run Claude Code programmatically (headless) — https://code.claude.com/docs/en/headless
- Claude Code docs, CLI reference — https://code.claude.com/docs/en/cli-reference
- Claude Code docs, Permissions — https://code.claude.com/docs/en/permissions
- Claude Code docs, Permission modes — https://code.claude.com/docs/en/permission-modes
- Claude Code docs, Environment variables (`CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS`, `BASH_DEFAULT_TIMEOUT_MS`) — https://code.claude.com/docs/en/env-vars
- Poixe AI: https://poixe.com/pricing · docs https://docs.poixe.com · model list `GET https://api.poixe.com/v1/models` (188 IDs, queried 2026-12-28)
