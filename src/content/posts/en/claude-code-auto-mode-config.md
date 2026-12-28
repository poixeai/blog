---
title: "Claude Code auto mode setup: teach the classifier your repos, buckets and domains"
pubDatetime: 2026-12-28T20:10:00Z
modDatetime: 2026-12-28T20:10:00Z
description: "Auto mode blocks pushes and bucket writes until the classifier knows your infrastructure. Here is the autoMode settings block, /auto-mode-setup, hard_deny vs soft_deny vs allow, and the commands that show what actually loaded."
tags: [claude-code, auto-mode, settings, permissions, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-auto-mode-config-cover.png"
---

![Claude Code docs page "Configure auto mode" with the classifier introduction](../../../assets/images/blog/claude-code-auto-mode-config-cover.png)

*Claude Code docs: Configure auto mode, captured 2026-12-29.*

Auto mode removes routine permission prompts by sending each tool call through a classifier that blocks what it judges irreversible, destructive, or aimed outside your environment. Out of the box that classifier trusts only two things: **the working directory and the current repo's configured remotes**. Pushing to your company's source-control org, writing to a team bucket, or calling an internal API all get blocked — not because they are dangerous, but because nobody told the classifier those places are yours.

## Where autoMode is read

![Docs table: Scope / File / Use for, listing ~/.claude/settings.json, managed settings and the --settings flag](../../../assets/images/blog/claude-code-auto-mode-config-2.png)

*Scopes the classifier reads, captured 2026-12-29.*

| Scope | File | Use for |
|---|---|---|
| One developer | `~/.claude/settings.json` | Personal trusted infrastructure |
| Organization-wide | Managed settings | Trusted infrastructure for everyone |
| `--settings` flag or Agent SDK | Inline JSON | Per-invocation overrides |

Two rules matter more than the table:

- The classifier does **not** read `autoMode` from `.claude/settings.json` or `.claude/settings.local.json`. Both sit in the repo, so a checked-in file or a build step could inject allow rules. Move any block you wrote there to `~/.claude/settings.json`.
- Entries from each scope are **combined**. Developers can extend `environment`, `allow`, `soft_deny` and `hard_deny`, but cannot remove managed entries — and because allow rules are exceptions to soft blocks, a personal `allow` entry can override an organization `soft_deny`. It is additive, not a hard policy boundary. For a real block, use `permissions.deny` in managed settings, which runs before the classifier.

The classifier also reads `CLAUDE.md` as loaded at launch, so "never force push" in your project-root file steers both Claude and the classifier. Subdirectory and path-scoped rules are not included.

## Put a human checkpoint on pushes

By default auto mode lets Claude push to the repo you are in, default branch included. To require approval, add ask rules — they are evaluated before the classifier:

```json
{
  "permissions": {
    "ask": ["Bash(git push *)", "Bash(gh pr create *)"]
  }
}
```

Ask rules match command prefixes, so `git -C <dir> push` slips through; use a `PreToolUse` hook when you need to inspect the full command text. The three boundaries, ranked:

| Boundary | Mechanism | In auto mode |
|---|---|---|
| Prompt before the action | `permissions.ask` | Classifier cannot auto-approve it |
| Never run the action | `permissions.deny` | Blocked before the classifier |
| One-off, this session | Say it in conversation | Blocked, but can be lost in compaction |

## Write the environment block

`autoMode.environment` takes **prose, not regex or tool patterns** — write it like an onboarding note for a new engineer. Include the literal string `"$defaults"` to keep the built-in entries:

```json
{
  "autoMode": {
    "environment": [
      "$defaults",
      "Source control: github.example.com/acme-corp and all repos under it",
      "Trusted cloud buckets: s3://acme-build-artifacts, gs://acme-ml-datasets",
      "Trusted internal domains: *.corp.example.com, api.internal.example.com",
      "Key internal services: Jenkins at ci.example.com, Artifactory at artifacts.example.com"
    ]
  }
}
```

Slots worth filling: organization and primary use (defaults to software development), cloud providers, repository visibility (a repo is assumed private unless there is evidence otherwise), internal sharing or snippet hosts (public paste sites count as outside), secrets management, CI/CD deploy targets, network posture, and host containment — containers, VMs or pods with an egress allow-list, which needs Claude Code v2.1.257+. A host or namespace counts as production when `prod` or `production` is a whole word in its name, so `prod-db` matches and `webprod01` does not.

## Let /auto-mode-setup draft it

`/auto-mode-setup` writes a draft of `autoMode.environment` (and sometimes rule entries) from this project's `CLAUDE.md`, `README.md`, config files and git remotes, your existing `autoMode` and `permissions.allow` settings, and the hosts, buckets and command names Claude ran in recent sessions — **never your messages**. Two optional scans add your shell history's first words and the remotes of repos under your home directory.

You accept or discard the draft as a whole; it lands in `~/.claude/settings.json`. Requirements: Pro, Max, Ultra and Team plans on v2.1.228+ (v2.1.233+ on native Windows); Enterprise or a Claude Console API key on v2.1.283+. If it prints `Unknown command`, check `claude --version`, start a new session after an upgrade, and note that before v2.1.304 it is missing whenever feature-flag fetching is off (telemetry-off, third-party provider, Claude apps gateway). It does not exist in cloud sessions. To hide it: `"skillOverrides": {"auto-mode-setup": "off"}` — `disableBundledSkills` does not turn it off.

## Loosen or tighten with three lists

- `autoMode.hard_deny` — block even when the user asks.
- `autoMode.soft_deny` — destructive actions that explicit user intent can clear.
- `autoMode.allow` — exceptions to soft blocks.

Precedence inside the classifier: `hard_deny` first, then `soft_deny`, then `allow`, then explicit intent. "Clean up the repo" is not intent; "force-push this branch" is. Put `"$defaults"` in every list you set, or you lose the built-in rules for that list. Claude can read your deny rules and quote them in replies, so keep secrets out of rule text.

## Check what actually loaded

```bash
claude auto-mode defaults               # built-in rules, four lists
claude auto-mode defaults --label 'Git Destructive'
claude auto-mode config                 # your settings + defaults
claude auto-mode critique               # AI review of your custom rules
claude auto-mode reset                  # removes the autoMode block (--yes)
```

`/permissions` also has an **Auto mode** tab from v2.1.246+ for editing entries without opening the file — except in the desktop app, where you edit `~/.claude/settings.json` on the machine running the session.

One more lever: auto mode drops broad rules like `Bash(*)` but keeps narrow ones such as `Bash(npm test)` — and a narrow prefix can still let a destructive argument through. Set `autoMode.classifyAllShell: true` to suspend shell allow rules while auto mode is active; those commands then wait for the classifier.

## When a run is blocked

Notices read like `bash blocked by auto mode · /permissions · Auto mode: [Data Exfiltration]`. Open `/permissions → Recently blocked` in the terminal, check the actual command, press `r` to approve and `Esc` to close — that approval adds no rule, so a retry can be blocked again. Fixes that stick: add the destination to `environment`, or write an `allow` rule. A `PermissionDenied` hook captures the exact input. Policy names such as `Destructive or Unwanted Actions` or `Sensitive Information Leakage` come from the server-side classifier and are not listed in `claude auto-mode defaults`.

If you run Claude Code through a relay, the classifier story changes: the server marks the session ineligible and Claude Code's own classifier runs instead, billed as token usage, with a February 16, 2027 cutoff — see [auto mode behind an API gateway](https://poixeai.github.io/blog/posts/en/claude-code-auto-mode-gateway/). Pointing Claude Code at Poixe is still two variables: `ANTHROPIC_BASE_URL=https://api.poixe.com` (no `/v1`) plus your token.

## Sources

- Claude Code docs: Configure auto mode — https://code.claude.com/docs/en/auto-mode-config
- Claude Code docs: Permission modes — https://code.claude.com/docs/en/permission-modes · Permissions — https://code.claude.com/docs/en/permissions
- Claude Code docs: Hooks (`PermissionDenied`) — https://code.claude.com/docs/en/hooks · Settings reference (`autoMode`) — https://code.claude.com/docs/en/settings-reference
- Claude Code docs: Server-managed settings — https://code.claude.com/docs/en/server-managed-settings · Memory (`CLAUDE.md`) — https://code.claude.com/docs/en/memory
- Poixe AI: pricing — https://poixe.com/pricing · Claude Code setup — https://docs.poixe.com/cn/use-cases/code/claude-code · `GET https://api.poixe.com/v1/models` (188 IDs, queried 2026-12-29)
