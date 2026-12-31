---
title: "Qwen Code 0.35 adds a default-off swarm mode: what v0.35.0 and v0.35.1 change (December 31, 2026)"
pubDatetime: 2026-12-31T03:10:00Z
modDatetime: 2026-12-31T03:10:00Z
description: "Qwen Code v0.35.0 (December 30) adds daemon-first multi-session Swarm orchestration behind a default-off experimental.swarm setting, plus a /swarm command in the Web Shell. v0.35.1 followed on December 31 with SDK permission defaults and OSS backups. What the swarm actually is, how to turn it on, and the limits worth knowing before you let it spawn eight workers."
tags: [qwen-code, coding-agent, cli, open-source]
draft: false
ogImage: "../../../assets/images/blog/qwen-code-0-35-swarm-cover.png"
---

![GitHub release page for Qwen Code v0.35.0 showing the Highlights list, including the default-off experimental.swarm bullet](../../../assets/images/blog/qwen-code-0-35-swarm-cover.png)

*QwenLM/qwen-code release v0.35.0, published 2026-12-30 05:02 UTC. The fifth highlight is the swarm orchestration entry.*

Qwen Code shipped twice in two days. v0.35.0 landed on December 30 at 05:02 UTC with a long highlight list, and v0.35.1 followed on December 31 at 01:38 UTC. Both say "No known breaking changes". npm's `@qwen-code/qwen-code` latest is 0.35.1, and the repo was at 31,721 stars when we checked on December 31.

The headline item in 0.35.0 is the swarm: `packages/serve` now hosts multi-session orchestration, gated behind an `experimental.swarm` setting that is off by default and — per the release note — applies without a daemon restart.

## What the swarm actually is

Qwen Code's design doc (`docs/design/2026-12-26-daemon-swarm-orchestration.md`) describes it as a **coordinator session plus persistent worker sessions** sharing three pieces of state, all stored under the session's runtime directory:

| File | What it holds |
|---|---|
| `board.jsonl` | Append-only, ordered public message board (`#1..#head`) with idempotent request dedup |
| `plan.json` | Revisioned goal, threads, and work items with separate `submissionState` and `verificationState` |
| `roster.json` | Members: name, role, state, session id, model, worktree and read cursors |

Workers are real sub-sessions (`sourceType: sub_session`), not child processes inside one context window. In `branch` mode each worker gets its own git worktree under the workspace's worktree root (default `.qwen/worktrees`) on a branch named `swarm/<swarmId>/<memberName>`; `inherit` mode runs workers in the workspace root. A non-Git workspace rejects `branch` mode with an error.

The tool surface is deliberately asymmetric: the coordinator gets five session-scoped MCP tools (`swarm`, `swarm_plan`, `post_message`, `read_board`, `swarm_wait`), while workers get four and never see `swarm_plan`. Identity is bound in daemon memory, so a worker cannot post as another member.

Two design details are worth knowing because they explain the billing behaviour: `swarm_wait` is **non-blocking** — if there is nothing new it parks the member and returns, so an idle worker burns zero tokens until a post wakes it — and a stall watchdog wakes the coordinator at most once per board head when work items remain unfinished.

## How to turn it on

The switch is the `experimental.swarm` setting, default `false`. In the Web Shell it is a settings toggle, and the slash command handler parses four forms:

```text
/swarm <goal>      start a swarm for this goal
/swarm             overview (same as /swarm status)
/swarm board       show the public message board
/swarm stop        stop the active swarm
```

Two things we could not find on December 31: the setting is not yet in the `experimental.*` table of `docs/users/configuration/settings.md`, and there is no `--swarm` CLI flag in the repo (the only match is a CSS module). So this is a Web Shell / daemon feature today, not something you enable from the interactive CLI.

If the setting is off, the daemon's swarm endpoints fail closed with `403 swarm_disabled` (stopping an already-active swarm is still allowed). If it is on but a session never activates a swarm, the doc says that session pays zero tool tokens and zero background timers.

## The rest of 0.35.0

- Local service status gains **Runtime resources**: search, sort and release idle runtimes individually, by workspace, or across matching pages.
- Managed Agent sessions get **Send now / Send all now** for queued messages, interrupting the in-flight model stream to deliver mid-turn.
- Web Shell shows centred chat dividers for context compaction, model switches and Thinking Effort changes.
- A read-only, bounded **daemon log tail viewer** in the Daemon Status Diagnostics view.
- Learned `SKILL.md` drafts gain controlled, auditable, reversible install and rollback in the workspace.

## What v0.35.1 patched the next day

![GitHub release page for Qwen Code v0.35.1 with its six Highlights bullets](../../../assets/images/blog/qwen-code-0-35-swarm-2.png)

*Release v0.35.1, 2026-12-31 01:38 UTC. No breaking changes; none of the highlights touch the swarm setting.*

- The TypeScript and Python SDKs now default stream-JSON sessions to **Ask Permissions** on supporting CLIs (explicit modes and settings still win).
- The local daemon can schedule **encrypted backups to Alibaba Cloud OSS** alongside directory backups.
- **Auto** skips prompts and classifier calls for routine local reads, searches, listings, image crops, scratch-directory edits and recognised read-only shell commands.
- Session Overview adds a **Running tasks** tab for trusted local daemon workspaces, with confirmed stop.
- Web Shell previews saved **workflows** with inputs and planned phases before running.
- **Cross-workspace delegation** dispatches a target session, relays its single turn and result, and can be stopped.

## Before you let it spawn workers

1. **It is experimental and daemon-only.** You need `qwen serve` and the Web Shell; the release note itself puts it behind a default-off setting.
2. **The default cap is eight workers** (non-killed, excluding the coordinator). Each worker is a separate session with its own model calls, so the token bill scales with the roster — point it at a cheap endpoint when you are testing. Qwen Code takes any OpenAI-compatible base URL, including a relay such as Poixe AI (`https://api.poixe.com/v1`), so worker cost is a billing choice, not a lock-in.
3. **Git worktrees need Git.** `branch` mode fails on a non-Git workspace; `inherit` mode avoids that but lets workers edit the same tree.
4. **Verify the toggle in the UI.** Since `experimental.swarm` is missing from the settings doc table, do not hand-edit JSON from a blog post — flip it in Web Shell settings and check the value took effect.

## Sources

- [QwenLM/qwen-code release v0.35.0 (2026-12-30)](https://github.com/QwenLM/qwen-code/releases/tag/v0.35.0)
- [QwenLM/qwen-code release v0.35.1 (2026-12-31)](https://github.com/QwenLM/qwen-code/releases/tag/v0.35.1)
- [Design doc: Daemon-first swarm orchestration (2026-12-26)](https://github.com/QwenLM/qwen-code/blob/main/docs/design/2026-12-26-daemon-swarm-orchestration.md)
- [packages/web-shell/client/components/swarm/swarm-command-handler.ts](https://github.com/QwenLM/qwen-code/blob/main/packages/web-shell/client/components/swarm/swarm-command-handler.ts)
- [Settings reference: experimental toggles (checked 2026-12-31; no swarm row yet)](https://github.com/QwenLM/qwen-code/blob/main/docs/users/configuration/settings.md)
- [npm: @qwen-code/qwen-code](https://www.npmjs.com/package/@qwen-code/qwen-code) — latest 0.35.1, checked 2026-12-31
