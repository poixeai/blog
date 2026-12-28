---
title: "Claude Code permissions: 6 modes, allow/deny rules and how to stop the prompts (December 2026)"
pubDatetime: 2026-12-28T09:15:00Z
modDatetime: 2026-12-28T09:15:00Z
description: "Claude Code permissions are enforced by the client, not the model. The six modes (default, acceptEdits, plan, auto, dontAsk, bypassPermissions), the deny-then-ask-then-allow order that surprises people, wildcards like Bash(npm run *), and where 'don't ask again' actually writes the rule."
tags: [claude-code, configuration, security, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-permissions-guide-cover.png"
---

![Claude Code docs: the six permission modes](../../../assets/images/blog/claude-code-permissions-guide-cover.png)

*The permission modes table in Claude Code's documentation, captured 2026-12-28 (code.claude.com/docs/en/permissions).*

Every Claude Code session eventually runs into the same wall: a prompt asking whether it may run `npm test`, edit a file, or fetch a URL. Approving things one by one is fine for ten minutes and miserable for a day, so people go looking for "allow all" and find five different switches that sound the same. Here is how the permission system actually works, taken from Claude Code's own documentation on 28 December 2026.

One thing worth stating up front, because the docs are blunt about it: permission rules are enforced by **Claude Code, not the model**. Instructions in your prompt or `CLAUDE.md` shape what Claude tries to do, but they do not change what is allowed. Only `/permissions`, rules, a permission mode, or a `PreToolUse` hook do.

## What gets asked by default

In Manual mode (`default`), the split looks like this:

| Tool type | Example | Approval required |
|---|---|---|
| Read-only | File reads, Grep | No, within the working directory |
| Bash commands | Shell execution | Yes, except a built-in set of read-only commands |
| File modification | Edit/write files | Yes, except Claude Code's own plan and auto-memory files |
| Web fetch | WebFetch | Yes, except preapproved documentation domains |
| Web search | WebSearch | Yes |

The **"Yes, and don't ask again"** option behaves differently per row, and this is where most confusion starts. For a Bash command or a WebFetch domain the approval is saved permanently — written into `.claude/settings.local.json` at the root of the git repository, resolved through worktrees, so it applies to future sessions anywhere in that repo. For file edits the approval lasts only until the session ends. Nothing is written to the file at all.

## The six permission modes

| Mode | What it does |
|---|---|
| `default` | Prompts before most edits, shell commands and network requests. Labeled Manual in the CLI; `manual` is an alias |
| `acceptEdits` | Auto-accepts file edits and common filesystem commands (`mkdir`, `touch`, `mv`, `cp`) inside the working directories |
| `plan` | Read-only exploration; Claude reads files and runs shell commands as the session allows |
| `auto` | Runs without routine prompts; a background classifier reviews shell commands and network requests first |
| `dontAsk` | Auto-denies every call that would otherwise prompt — only pre-approved tools and in-directory reads run |
| `bypassPermissions` | Skips permission prompts, apart from actions no mode auto-approves |

Set a default per project with `defaultMode` in a settings file, or start one session with `claude --permission-mode plan`. `--dangerously-skip-permissions` is just an alias for `--permission-mode bypassPermissions`.

Two warnings from the docs. `bypassPermissions` also skips the prompt for writes to protected paths such as `.git` and `.claude`, so it belongs in containers or VMs, not on a laptop with production credentials in the environment. And `dontAsk` still denies `AskUserQuestion` and several other calls even if you added them to `permissions.allow`.

To stop a whole team from reaching those two modes, set `permissions.disableBypassPermissionsMode` or `permissions.disableAutoMode` to `"disable"` — in managed settings they cannot be overridden.

## Rules: deny first, and specificity does not save you

Rules look like `Tool` or `Tool(specifier)`. There are three lists — `allow`, `ask`, `deny` — and they are evaluated in that fixed order: **deny, then ask, then allow**. The first match decides. Rule specificity does not change the order.

That means a broad `Bash(aws *)` deny blocks everything starting with `aws`, even if a narrower `Bash(aws s3 ls)` is in `allow`. An allow rule cannot carve an exception out of a deny rule. The same applies between ask and allow: a matching ask rule still prompts when a more specific allow rule matches too.

A bare tool name in a deny rule is stronger than a scoped one. `"deny": ["Bash"]` removes the tool from Claude's context entirely, so the model never sees it — and if you add that mid-session, it is gone from the next tool call. `Bash(rm *)` keeps the tool but blocks matching calls.

```json
{
  "permissions": {
    "allow": ["Bash(npm run *)", "Bash(git commit *)", "Read"],
    "deny": ["Bash(git push *)", "Read(./.env)", "mcp__*"]
  }
}
```

`/permissions` opens a dialog listing every active rule and which settings file it came from — the fastest way to find out why something is still (or no longer) prompting. Changes you make there take effect from Claude's next tool call, even mid-turn.

## Bash wildcards: the pitfalls

A `*` matches any text, including spaces. A rule with no `*` matches one exact command. The catch is that Claude Code matches everything before the first `*` literally, so the words before it define the scope.

| Rule | Matches | Doesn't match |
|---|---|---|
| `Bash(npm run build)` | `npm run build` | `npm run build --watch` |
| `Bash(npm run *)` | `npm run build`, `npm run test --watch` | `npm install` |
| `Bash(git log * main)` | `git log --oneline main` | `git log main`, `git push origin main` |
| `Bash(git * main)` | `git merge main`, **`git push origin main`**, `git -c … diff main` | `git log` |
| `Bash(ls *)` | `ls -la`, `ls` | `lsof` |
| `Bash(ls*)` | `ls -la`, `lsof` | — |

Three of those rows are worth remembering. `Bash(git * main)` is not "git commands about main" — it allows `git push origin main` too, which is why Claude Code warns at startup about a `*` placed before the subcommand. The space before a trailing `*` is part of the rule, so `Bash(ls *)` does not match `lsof` but `Bash(ls*)` does. And `:*` is only a synonym for a trailing ` *`: `Bash(ls:*)` equals `Bash(ls *)`, while `Bash(git:* push)` treats the colon as a literal character and matches nothing.

![Claude Code docs: wildcard warning and JSON example](../../../assets/images/blog/claude-code-permissions-guide-2.png)

*The wildcard section of the same page, including the warning about `*` before the subcommand (code.claude.com/docs/en/permissions, 2026-12-28).*

## Working directories and workspace trust

Claude can only read files in the directory where you launched it, plus extras added with `--add-dir <path>`, `/add-dir`, or `permissions.additionalDirectories`. Files there get the same treatment as the main directory.

One gotcha for teams: `permissions.allow` rules and `additionalDirectories` entries in a project's `.claude/settings.json` are only applied after you accept the workspace trust dialog for that folder. Deny and ask rules are not affected, because they only restrict. If you want file tools to refuse paths outside the working directories in *every* mode — including `bypassPermissions` — set `permissions.blockReadsOutsideWorkingDirectories` to `true`.

## Hooks and sandboxing are separate layers

A `PreToolUse` hook can deny, force a prompt, or allow a call before the permission prompt appears. It does not override the rules: deny and ask rules are still evaluated regardless of what the hook returned. A hook that exits with code 2 blocks the call before permission rules run, so it also beats an allow rule.

Sandboxing is a different mechanism again — OS-level filesystem and network isolation for Bash and PowerShell commands. With `sandbox.autoAllowBashIfSandboxed` set to `true`, sandboxed Bash commands run without prompting, even under a bare `Bash` ask rule. Content-scoped ask rules like `Bash(git push *)` still prompt. The docs also say plainly that sandboxing is not a security boundary.

## Unattended sessions, and why a relay changes nothing

For scripts and CI:

```bash
claude --permission-mode dontAsk --allowedTools "Bash(npm test)" "Read"
```

`--allowedTools` pre-approves specific rules for the run. `permissions.denyInsteadOfPrompting: true` in user or managed settings makes any call that would wait on a prompt get denied instead, so an unattended session keeps moving. `--restricted` goes further and removes WebFetch and the built-in tools that run commands or code, confining the file tools to the working directories.

None of this is touched by where the model calls go. If you point Claude Code at a relay instead of Anthropic's API, permissions, hooks and sandboxing all still run locally in the client — only the endpoint changes:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
```

Poixe AI exposes the Anthropic Messages protocol at `https://api.poixe.com` (no `/v1`), bills list prices at 0.8x, and tops up from $5. The settings-file precedence rules are unchanged: a rule saved in `.claude/settings.local.json` above applies no matter which gateway the session talks to.

## Sources

- [Claude Code — Configure permissions](https://code.claude.com/docs/en/permissions) — tiered permission table, modes, deny → ask → allow order, wildcard tables, working directories, hooks, sandboxing (checked 2026-12-28)
- [Claude Code — Permission modes](https://code.claude.com/docs/en/permission-modes) — classifier, protected paths, `dontAsk`, `bypassPermissions`
- [Claude Code — CLI reference](https://code.claude.com/docs/en/cli-reference) — `--permission-mode`, `--dangerously-skip-permissions`, `--allowedTools`, `--restricted`
- [Claude Code — Settings](https://code.claude.com/docs/en/settings) — where `.claude/settings.local.json` lives and how it merges
- [Poixe AI — Claude Code setup](https://docs.poixe.com/cn/use-cases/code/claude-code) and [Base URL](https://docs.poixe.com/cn/api-reference/introduction/base-url), checked 2026-12-28
