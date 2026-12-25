---
title: "Claude Code /batch command: split one change across 5–30 parallel agents (2026)"
pubDatetime: 2026-12-25T13:10:00Z
modDatetime: 2026-12-25T13:10:00Z
description: "Claude Code's /batch command is a bundled skill that researches the repo, cuts one large change into 5 to 30 independent units, and runs each in its own git worktree with a background subagent. How it works, the version and git requirements, how the token bill adds up, and the worktree traps."
tags: [claude-code, batch, parallel-agents, worktree, api-tips]
draft: false
ogImage: "../../../assets/images/blog/claude-code-batch-command-cover.png"
---

![Claude Code docs, Commands reference: the /batch row](../../../assets/images/blog/claude-code-batch-command-cover.png)

*Claude Code Docs, Reference → Commands (captured 2026-12-25): `/batch <instruction>` is listed as a bundled skill.*

You have one of those changes: 40 files to move from JavaScript to TypeScript, or a logging call to rewrite across every service. One Claude Code session will do it, slowly, while its context fills up with file contents you will never look at again. `/batch` is the shortcut Anthropic built for exactly that: type `/batch migrate src/ from JavaScript to TypeScript`, approve a plan, and the session splits the work into parallel subagents in separate git worktrees.

The feature got a demo on 24 December 2026 as day 24 of Anthropic developer advocate Ado's Advent of Claude series, and it is documented in the Commands reference. Here is how the command behaves, what it costs, and where it bites.

## What /batch actually does

The docs describe it in four steps:

1. **Researches the codebase.** The session reads the repo to understand what the change touches.
2. **Decomposes the work into 5 to 30 independent units** and presents a plan.
3. **After you approve**, spawns one background subagent per unit, each in an isolated [worktree](https://code.claude.com/docs/en/worktrees).
4. Each subagent implements its unit, runs tests, and opens a PR or reports what happened.

The docs are careful to call `/batch` a **skill** — "a packaged use of subagents and worktrees, not a separate coordination style." That matters when you compare it with the rest of Claude Code's parallel features:

| Approach | What it gives you | Worktree isolation |
|---|---|---|
| Subagents | Side tasks in their own context, summary returned | Optional |
| `/batch` | One big change cut into 5–30 units, one subagent each | Yes, per unit |
| Agent teams (experimental, off by default) | Coordinated sessions with a shared task list | No — partition by file |
| Agent view | One screen to dispatch and monitor background sessions | Yes, on dispatch |
| Dynamic workflows | A script that runs many subagents and cross-checks results | Per workflow |

## Requirements and versions

`/batch` needs a **git repository**, or a `WorktreeCreate` hook that creates worktrees for your version control system. Outside a git repo the command requires **Claude Code v2.1.281 or later**; there, each subagent publishes through your project's VCS commands instead of opening a PR. Check your build with `claude --version` before you plan around it — if `/batch` is missing from the `/` menu, you are on an older release.

![Claude Code docs, Run agents in parallel overview](../../../assets/images/blog/claude-code-batch-command-2.png)

*Claude Code Docs, "Run agents in parallel" (captured 2026-12-25): the docs flag that running several subagents at once multiplies token usage.*

## What it costs, and how to cap it

The docs say it plainly: "Running several sessions or subagents at once multiplies token usage." Three details make that concrete:

- Every subagent sends its own requests on top of the main conversation's, and those requests draw on your usage.
- The cost figure in `/usage`'s Session block **covers the main conversation only, not subagents**. The attribution breakdown is where the subagent share shows up.
- `CLAUDE_CODE_SUBAGENT_MODEL` sets the default model for subagents, teammates and workflow agents that aren't assigned one another way; `CLAUDE_CODE_SUBAGENT_MODEL_FORCE=1` (v2.1.257+) forces a single model onto all of them. Two sources still win over it: a model Claude passes when spawning the agent, and a `model` field in the agent definition, including `inherit`.

On [Poixe AI](https://poixe.com/pricing) the list price is discounted to 80% (checked 2026-12-25 against `backend.poixe.com/api/tool/price_v2`):

| Model ID | List input / cached / output | After 0.8× |
|---|---|---|
| `claude-haiku-5-5` | $0.10 / $0.01 / $0.50 | $0.08 / $0.008 / $0.40 |
| `claude-sonnet-5-6` | $2 / $0.10 / $10 | $1.60 / $0.08 / $8 |
| `claude-opus-5-6` | $4 / $0.20 / $20 | $3.20 / $0.16 / $16 |

Arithmetic example, not a measured run: 10 units, each burning 150k input tokens (30k fresh, 120k cache hits) and 6k output tokens.

| Model for the 10 subagents | Cost per unit | 10 units |
|---|---|---|
| `claude-sonnet-5-6` | $0.1056 | **$1.06** |
| `claude-opus-5-6` | $0.2112 | **$2.11** |
| `claude-haiku-5-5` | $0.0058 | **$0.06** |

Memory files, system prompts and `CLAUDE.md` push the cached share up; test runs that dump stack traces into the subagent's context push it down. The takeaway is that a 5–30 agent batch is priced per agent, so pinning the subagent model is the one lever that moves the bill by an order of magnitude.

## The worktree traps

- **Ignored files stay behind.** Worktrees are created under `.claude/worktrees/` and branch from the remote default branch by default. Gitignored files are not copied unless you list them in `.worktreeinclude` — and only files that both match a pattern and are gitignored get copied.
- **Clean worktrees go away; dirty ones linger.** An unnamed session's clean worktree is removed automatically. Changed files or new commits keep it until a periodic sweep clears worktrees older than `cleanupPeriodDays`.
- **`-p` runs leave locks.** Claude Code takes a `git worktree lock` on each worktree it creates for an agent; non-interactive runs have no exit prompt, so the worktrees and their locks stay until a later stale-lock sweep. Run `git worktree unlock`, then `git worktree remove`.
- **Agent teams do not get worktrees.** If you run teammates instead of `/batch`, split the work by file so two agents never own the same path.

## Running it against a relay

If you bill Claude Code through an Anthropic-compatible gateway, `/batch` is just the same session running more requests. On Poixe AI the base URL has no `/v1` and the key goes in `ANTHROPIC_API_KEY`:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-6
export CLAUDE_CODE_SUBAGENT_MODEL=claude-haiku-5-5
claude
```

`/v1/models` listed 188 model IDs on 2026-12-25, Claude IDs included; top-ups start at $5. If you switch the subagent model to something non-Claude, remember the Anthropic Messages endpoint on Poixe wants the provider prefix in the model string (for example `deepseek/deepseek-flash`).

## Sources

- [Claude Code Docs: Commands reference](https://code.claude.com/docs/en/commands) — the `/batch <instruction>` entry, version requirement, example (read 2026-12-25)
- [Claude Code Docs: Run agents in parallel](https://code.claude.com/docs/en/agents) — how `/batch` relates to subagents, agent teams and dynamic workflows
- [Claude Code Docs: Isolate sessions with worktrees](https://code.claude.com/docs/en/worktrees) — `.worktreeinclude`, locks, cleanup, non-git hooks
- [Claude Code Docs: Costs](https://code.claude.com/docs/en/costs) — subagent attribution, `/usage` coverage
- [Claude Code Docs: Environment variables](https://code.claude.com/docs/en/env-vars) — `CLAUDE_CODE_SUBAGENT_MODEL`, `CLAUDE_CODE_SUBAGENT_MODEL_FORCE`
- [Ado, Advent of Claude 2026 Day 24: Claude Code `/batch`](https://www.threads.com/@adocomplete/video/DhV53SJgF_6/) — the 24 December demo (JS → TS migration split into 5–30 parts)
- Poixe AI: [pricing](https://poixe.com/pricing) · [models](https://api.poixe.com/v1/models) · [docs](https://docs.poixe.com)
