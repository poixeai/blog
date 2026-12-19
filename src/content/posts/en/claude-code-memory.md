---
title: "Claude Code memory: CLAUDE.md, .claude/rules and auto memory explained (2026)"
pubDatetime: 2026-12-19T04:30:00Z
modDatetime: 2026-12-19T04:30:00Z
description: "Where Claude Code memory lives, how CLAUDE.md files load, what auto memory saves to MEMORY.md, how AGENTS.md and .claude/rules fit, and how to fix instructions Claude ignores."
tags: [claude-code, memory, claude-md, workflow]
draft: false
ogImage: "../../../assets/images/blog/claude-code-memory-cover.jpg"
---

![Claude Code docs: How Claude remembers your project](../../../assets/images/blog/claude-code-memory-cover.jpg)

*Claude Code's memory documentation (code.claude.com/docs/en/memory, captured 2026-12-19): CLAUDE.md files versus auto memory.*

Every Claude Code session starts with an empty context window. What carries over is the **memory system**: files you write, and notes Claude writes for itself. It is the difference between re-explaining your conventions every morning and having the agent already know them.

The official page is long and a little scattered across four mechanisms — CLAUDE.md, AGENTS.md, `.claude/rules/` and auto memory. Here is the condensed version, with the exact paths, sizes and settings.

## CLAUDE.md vs auto memory

| | CLAUDE.md files | Auto memory |
|---|---|---|
| Who writes it | You | Claude |
| What it holds | Instructions and rules | Learnings and patterns |
| Scope | Project, user or org | Per repository, shared across worktrees |
| Loaded into | Every session | Sessions with auto memory on: first 200 lines or 25 KB of `MEMORY.md` |
| Best for | Coding standards, workflows, architecture | Your preferences, corrections, context the code cannot reveal |

Neither one is enforced configuration. Claude treats both as context, so a vague rule may be ignored; if something must never happen, use a PreToolUse hook instead.

## Where Claude Code memory files live

CLAUDE.md files load in this order, broadest to most specific:

| Scope | Location | Shared with |
|---|---|---|
| Managed policy | macOS `/Library/Application Support/ClaudeCode/CLAUDE.md`; Linux/WSL `/etc/claude-code/CLAUDE.md`; Windows `C:\Program Files\ClaudeCode\CLAUDE.md` | Everyone on the machine |
| User | `~/.claude/CLAUDE.md` (or `$CLAUDE_CONFIG_DIR/CLAUDE.md`) | Only you, all projects |
| Project | `./CLAUDE.md` or `./.claude/CLAUDE.md` | Team, via git |
| Local | `./CLAUDE.local.md` (add to `.gitignore`) | Only you, this project |

Files in the working directory and its parents load at launch; files in subdirectories load on demand, the first time Claude reads, writes or edits another file in that folder. All discovered files are concatenated rather than overriding each other, top directory first, with `CLAUDE.local.md` appended after `CLAUDE.md` at the same level.

![CLAUDE.md load order](../../../assets/images/blog/claude-code-memory-2.jpg)

*How nested CLAUDE.md files load: green files load at launch when you start in `shop/api/`; the `tests/CLAUDE.md` in the dashed box loads only after Claude touches a file there (source: Claude Code docs).*

## Writing CLAUDE.md files that actually get followed

- **Keep it under 200 lines.** Longer files cost context and reduce adherence. Files over 4 MiB are skipped entirely.
- **Be verifiable.** "Use 2-space indentation" and "run `npm test` before committing" beat "format code properly".
- **Use imports to organize, not to save context.** `@docs/git-instructions.md` expands inline, up to four hops deep, relative to the importing file. Paths with spaces need backslashes; code fences and backticks are not imported; block-level HTML comments are stripped before the file reaches Claude.
- **Audit conflicts.** Run `/doctor prompt-audit` (v2.1.283+) and Claude will flag instructions written for older models, dead file paths and contradictions.
- **Check what loaded.** `/context all` lists the files under **Memory files**. `/memory` opens them in your editor, including files that do not exist yet.

A practical entry for team repos: if everyone runs Claude Code through the same relay, write the gateway and model choices straight into the project CLAUDE.md. Poixe AI, for example, exposes 185 models at 20% off list prices (8 折) behind `ANTHROPIC_BASE_URL=https://api.poixe.com`, so a single line in the repo saves every teammate from reconfiguring.

## Path-scoped rules with `.claude/rules/`

For bigger repos, split instructions into `.claude/rules/*.md` (subdirectories allowed). Rules without frontmatter load at launch alongside `.claude/CLAUDE.md`. Add a `paths` list to load a rule only when Claude works on matching files:

```markdown
---
paths:
  - "src/api/**/*.ts"
  - "tests/**/*.test.ts"
---

# API rules
- Validate every input
```

Brace expansion works; each rule has a budget of 1,000 expanded patterns and 4 MiB. Personal rules go in `~/.claude/rules/` and load before project rules. On-demand files have a smaller cap: 40,000 characters with a 200K context window, 200,000 on a 1M window with Opus 4.6 / Sonnet 4.6, and 150,000 on later 1M models.

## AGENTS.md: when Claude reads it

If a repo already has `AGENTS.md`, Claude Code can use it directly (v2.1.277+), but by default only when there is **no** `CLAUDE.md` or `CLAUDE.local.md` in the working directory or above it. Change this in `/config` → **Project instructions**:

- `claude-md-or-agents-md` — default: CLAUDE.md if present, otherwise AGENTS.md
- `claude-md-and-agents-md` — read both
- `claude-md` — CLAUDE.md only
- `managed-only` — managed CLAUDE.md plus auto memory only

To share one file across tools, put `@AGENTS.md` at the top of `CLAUDE.md` (works on Windows, unlike a symlink) or run `/init` / `/import`, which pull in `.cursor/rules`, `.github/copilot-instructions.md` and, with `CLAUDE_CODE_NEW_INIT=1`, `.clinerules`, `.windsurf/rules` and `.devin/rules`.

## Auto memory: what Claude saves by itself

Auto memory is on by default in local sessions. Claude saves four types of notes — `user`, `feedback`, `project`, `reference` — and skips anything it can derive from the code or that your CLAUDE.md already says.

- **Location:** `~/.claude/projects/<project>/memory/`, shared across worktrees of the same repo. Override with `autoMemoryDirectory`.
- **Shape:** a `MEMORY.md` index plus one markdown file per memory. Only the first 200 lines or 25 KB of `MEMORY.md` load at startup; topic files are read on demand.
- **Controls:** `/memory` toggles it (writes `autoMemoryEnabled` to `~/.claude/settings.json`); `CLAUDE_CODE_DISABLE_AUTO_MEMORY=1` disables it by env var.
- **Retention:** memory files are excluded from the `cleanupPeriodDays` sweep.

## Troubleshooting "Claude ignores my CLAUDE.md"

1. Run `/context all`. If the file is not under **Memory files**, it did not load — check the location and the load rules above.
2. Subdirectory CLAUDE.md files never appear there; they load on demand and print a `Loaded` line when they do.
3. If you use `CLAUDE_CONFIG_DIR` on v2.1.347+, add `@~/.claude/CLAUDE.md` to `$CLAUDE_CONFIG_DIR/CLAUDE.md`.
4. Check for contradictions between user, project and rules files — Claude may follow either.
5. Claude-written commit rules can compete with your own; adjust `includeGitInstructions` or `attribution` in settings.
6. In a monorepo, skip other teams' files with the `claudeMdExcludes` setting.

One more thing worth knowing: project-root CLAUDE.md survives `/compact` — Claude re-reads it from disk afterwards. Nested CLAUDE.md files and path-scoped rules reload on demand. An instruction that disappears after compaction was probably only typed in chat; put it in CLAUDE.md.

## Sources

- [Claude Code docs — How Claude remembers your project](https://code.claude.com/docs/en/memory)
- [Claude Code docs — Context window and compaction](https://code.claude.com/docs/en/context-window)
- [Claude Code docs — Errors reference](https://code.claude.com/docs/en/errors)
- [Claude Code docs — Settings reference](https://code.claude.com/docs/en/settings-reference)
- [Poixe AI models endpoint](https://api.poixe.com/v1/models) and [docs.poixe.com](https://docs.poixe.com)
- [Poixe AI pricing](https://poixe.com/pricing)
