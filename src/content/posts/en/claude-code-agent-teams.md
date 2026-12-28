---
title: "Claude Code agent teams: how to enable teammates, split panes with tmux, and the four settings that keep them from appearing"
pubDatetime: 2026-12-28T18:06:00Z
modDatetime: 2026-12-28T18:06:00Z
description: "Agent teams are Claude Code's experimental multi-session mode: CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1, a team lead plus teammates with their own context, tmux or iTerm2 split panes, mailbox files under ~/.claude/teams, how teammates pick a model, and the limitations that come with it."
tags: [claude-code, agent-teams, parallel-agents, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-agent-teams-cover.png"
---

![Claude Code docs: Orchestrate teams of Claude Code sessions, with the experimental warning box](../../../assets/images/blog/claude-code-agent-teams-cover.png)

*The docs page for Claude Code agent teams, captured 2026-12-29. The feature is off until you set one environment variable.*

One Claude Code session that spawns helpers and waits for their reports is a subagent. Agent teams is the noisier sibling: several full Claude Code sessions, each with its own context window, talking to each other through mailboxes and pulling work off a shared task list while one of them — the lead — delegates.

It is experimental, disabled by default, and documented under "Orchestrate teams of Claude Code sessions". Here is what actually has to be set, what the docs bury, and where the feature currently breaks.

## Enable it (and the side effect nobody reads)

```json
{
  "env": {
    "CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS": "1"
  }
}
```

That goes in `~/.claude/settings.json`, or export the variable in your shell.

The side effect: once agent teams are on, Claude Code launches **any subagent that Claude names** as a teammate. Claude starts naming subagents on its own so it can message them later, so teams can form during ordinary delegation you never framed as team work. If that is not what you want, set the variable to `0`. You do not have to restart the session — Claude Code reapplies settings-file `env` values on save, and rereads the variable each time it spawns a subagent. Careful with precedence: project settings, local settings and a `--settings` payload override your user file, and managed settings apply last of all.

Spawning teammates also requires an **interactive** session. With `-p` (headless) or an Agent SDK session, Claude does not spawn teammates even when the flag is on; a named subagent just runs as a subagent.

## In-process vs split panes

Teammates run **in-process** by default — inside your main terminal, listed in an agent panel below the prompt. Up/down selects a teammate, Enter opens its transcript and lets you type to it directly, Esc clears the selection (and interrupts that teammate's turn if you are viewing it). A teammate row that vanishes after 30 seconds idle has been hidden, not stopped.

For one pane per teammate, set:

```json
{ "teammateMode": "auto" }
```

With `"auto"`, panes open when you run Claude Code inside tmux or iTerm2, and teammates stay in-process everywhere else. `"tmux"` and `"iterm2"` force a mode. Per-session there is a `--teammate-mode` flag, which is experimental and does not appear in `claude --help`. iTerm2 needs the `it2` CLI and its Python API switched on. Windows needs Claude Code and tmux inside WSL.

![Official diagram: Subagents fan out and report back to the main agent, while agent teams coordinate through a shared task list and message each other](../../../assets/images/blog/agent-teams-diagram.png)

*Anthropic's own comparison: subagents report up the tree, teammates talk sideways and claim tasks themselves.*

## Where teammates come from, and which model they get

A teammate is launched when Claude calls the Agent tool with a `name` while teams are enabled — unless the call is a fork or passes `isolation`. There is no confirmation prompt.

Model selection runs down this list:

| Order | Source |
| --- | --- |
| 1 | The model your spawn prompt names for that teammate |
| 2 | The `model` field of the subagent definition you invoked (`inherit` = the lead's model) |
| 3 | `CLAUDE_CODE_SUBAGENT_MODEL`, if set to anything other than `inherit` |
| 4 | The lead's current model |

`CLAUDE_CODE_SUBAGENT_MODEL_FORCE=1` (v2.1.257+) skips the first two. `teammateDefaultModel` was removed in v2.1.234 and a leftover value is ignored. If the chosen model is blocked by your `availableModels` allowlist, Claude Code substitutes another family version or falls back to the lead's model.

## Tasks, mailboxes and the files on disk

Agents that have the Task tools share a list with three states (pending, in progress, completed) plus dependencies, and a dependent task shows as blocked until its parent finishes. The lead assigns, or a teammate self-claims the next free task after finishing one. Anthropic's advice is 5–6 tasks per teammate and 3–5 teammates total.

A team is stored under a session-derived name (`session-` plus the first eight characters of the session ID):

- Team config: `~/.claude/teams/{team-name}/config.json` — removed when the lead exits normally. Do not edit it; it holds session IDs and tmux pane IDs.
- Mailboxes: `~/.claude/teams/{team-name}/inboxes/{agent-name}.json` — a message is reported as sent only when the write to that file succeeds.
- Task list: `~/.claude/tasks/{team-name}/` — stays after the session; retention follows `cleanupPeriodDays`.

There is no project-level equivalent. A `.claude/teams/teams.json` in your repo is treated as an ordinary file.

Three hooks enforce quality: `TeammateIdle`, `TaskCreated` and `TaskCompleted`. Exit code 2 sends feedback — and for the latter two it blocks the action.

## The cost and permission traps

Teams are not free parallelism. Each teammate has its own context window and billing, so token use scales with the number of active teammates. The part that surprises people on a prepaid balance: an in-process teammate's requests fall outside the main conversation's cache TTL bucket, so its prompt cache holds **five minutes** by default, even on a Claude subscription. `subagentPromptCacheTtl: "1h"` extends it and costs more on the write.

Permissions are inherited, not negotiated. A new teammate starts in the lead's mode, including `bypassPermissions` if you launched with `--dangerously-skip-permissions`; if the lead is in `dontAsk`, teammates start in Manual instead (split-pane teammates need v2.1.317+ for that). An in-process teammate that is not in plan mode keeps running in the lead's `acceptEdits`, `auto` or `bypassPermissions` mode even after you switch it to Manual — switching the lead to Manual is what makes it ask. Teammate permission prompts surface in the lead's session. And a `SendMessage` from another agent can never answer a permission prompt for you; in auto mode the classifier treats relayed approvals as untrusted input.

On a relay like Poixe (`ANTHROPIC_BASE_URL=https://api.poixe.com`, no `/v1`, plus `ANTHROPIC_AUTH_TOKEN`), the practical math is per-model: `claude-sonnet-5-6` is $2/$10 per million before the platform's 20% `level_config` discount, i.e. $1.60 input / $8.00 output, cache read $0.08, against a USD balance. Three teammates on Sonnet multiply the input side of every turn by roughly four.

## Current limitations

- Exiting and resuming leaves in-process teammates stopped; tell the lead to spawn a new one.
- Task status can lag — a teammate forgets to mark a task complete and dependent tasks sit blocked.
- Shutdown is cooperative and slow: a teammate finishes its current tool call first.
- One team per session, no nested teams, lead fixed for the session's life.
- In-process teammates cannot run background subagents; the call errors or silently runs in the foreground.
- Split panes require tmux or iTerm2; iTerm2 panes without tmux lose usage tags.

Leftover panes after the lead exits live in a tmux server named `claude-swarm-<lead-pid>`. If the process is gone, `tmux -L claude-swarm-<pid> kill-session -t claude-swarm` cleans it up.

## Sources

- Claude Code docs: Orchestrate teams of Claude Code sessions — https://code.claude.com/docs/en/agent-teams
- Claude Code docs: Subagents — https://code.claude.com/docs/en/sub-agents · Cross-session messaging — https://code.claude.com/docs/en/cross-session-messaging
- Claude Code docs: Settings reference (`teammateMode`, `subagentPromptCacheTtl`, `cleanupPeriodDays`) — https://code.claude.com/docs/en/settings-reference
- Claude Code docs: Hooks (`TeammateIdle`, `TaskCreated`, `TaskCompleted`) — https://code.claude.com/docs/en/hooks
- Poixe AI: https://poixe.com/pricing · `GET https://api.poixe.com/v1/models` (188 IDs, queried 2026-12-29) · `price_v2`: `claude-sonnet-5-6` 2/0.1/10, `level_config` 2000 → 0.8
