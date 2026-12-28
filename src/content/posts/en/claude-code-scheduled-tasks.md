---
title: "Claude Code scheduled tasks: Desktop cron, cloud routines and /loop — how to set one up"
pubDatetime: 2026-12-28T20:10:00Z
modDatetime: 2026-12-28T20:10:00Z
description: "Claude Code Desktop 1.1.5368+ runs recurring tasks on your own machine: six schedule options, cron syntax, missed-run catch-up, permissions, and when cloud routines or /loop is the better pick."
tags: [claude-code, scheduled-tasks, cron, desktop, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-scheduled-tasks-cover.png"
---

![Claude Code docs page "Schedule recurring tasks in Claude Code Desktop" with the local vs cloud task description](../../../assets/images/blog/claude-code-scheduled-tasks-cover.png)

*Claude Code docs: Schedule recurring tasks in Claude Code Desktop, captured 2026-12-29.*

A scheduled task starts a fresh Claude Code session at a time you pick — a 9am code review, a Monday dependency audit, a morning briefing from your calendar and inbox. Anthropic ships three ways to do that, and choosing the wrong one is the usual complaint: **Desktop tasks** only fire while the app is open and the machine awake, **cloud tasks** (formerly routines) run with your computer off, and **`/loop`** only lives inside a session you already have open.

## Cloud, Desktop, or /loop

![Docs comparison table: Cloud vs Desktop vs /loop across nine rows including requires machine on, open session, local files and minimum interval](../../../assets/images/blog/claude-code-scheduled-tasks-2.png)

*The docs' own comparison table, captured 2026-12-29.*

| | Cloud | Desktop | `/loop` |
|---|---|---|---|
| Requires machine on | No | Yes | Yes |
| Requires open session | No | No | Yes |
| Access to local files | No (fresh clone) | Yes | Yes |
| Permission prompts | Auto mode by default | Configurable per task | Inherits from session |
| Minimum interval | 1 hour | 1 min when Claude sets it, 1 hour in the forms | 1 minute |

The short version from the docs: use cloud tasks for work that must run reliably without your laptop, Desktop tasks when the job needs your local files and tools, `/loop` for quick polling inside a session.

## Create a local scheduled task

Local scheduled tasks need **Claude Desktop 1.1.5368 or later**. In the **Code** tab, open **Scheduled** in the sidebar (older builds label it **Routines** → **New routine**), then:

1. **New task** — if a **Local / Cloud** menu appears, pick **Local**.
2. **Name** it. Desktop lowercases it to kebab-case and uses it as the folder name, so it must be unique.
3. **Instructions** — what Claude should do on each run.
4. Expand **Advanced settings → General** and turn on **Only on this computer**. If the switch is greyed out, clear the repository or GitHub event / API trigger — those make it a cloud task.
5. Pick the **Local folder** (Create stays disabled until you do).
6. Choose a **schedule preset**, then a **permission mode** and **model** in the instruction toolbar.

You can also just ask in a local session: "set up a daily code review that runs every morning at 9am" creates the recurring task, and "remind me at 3pm tomorrow to check the deploy" creates a one-time task that disables itself after firing.

## Schedule options and cron syntax

The Trigger card offers Hourly, Daily, Weekdays and Weekly once **Only on this computer** is on. The **Edit** form (and the full-page form) adds **Manual** — run only on **Run now**, useful as a saved prompt — and **Custom**:

- The cron expression is evaluated in **your local time**, e.g. `0 9 * * *`.
- Days of week and months must be **numbers**; names are rejected, and Sunday is `0`, not `7`.
- The form rejects anything that runs **more often than once per hour**.

Claude itself is not held to that limit: asked in a session, it can set a 30-minute interval or a single future run.

## What happens at run time

Desktop polls the schedule **every minute while the app is open** and starts a separate session per run, independent of your manual sessions. Each task gets a deterministic delay of a few minutes after its scheduled time to stagger API traffic.

Nothing runs while the app is closed or the machine is asleep. **Settings → Desktop app → Keep computer awake** prevents idle sleep; closing the lid still sleeps the machine. If a task's model requires usage credits on your plan, Desktop can skip its runs, including **Run now**, until you switch models or approve credits.

## Missed runs: one catch-up only

On launch or wake, Desktop looks back **seven days** and, if a task missed runs, starts **exactly one** catch-up run for the most recent missed time and discards the rest. A daily task that missed six days runs once. Timing-sensitive prompts should defend themselves:

> "Only review today's commits. If it's after 5pm, skip the review and post a summary of what was missed."

## Permissions, stalls and history

Each task has its own permission mode; `allow` rules in `~/.claude/settings.json` still apply. If a run stalls on a prompt, open the run's session from the **History** list on the task's detail page and answer it there. Clicking **Run now** right after creating a task and answering "always allow" once is the fastest way to avoid repeat stalls — revoke approvals later from the **Always allowed** panel. Two traps:

- MCP tools marked `requiresUserInteraction` prompt on every call and have no always-allow, so runs that use them stall every time.
- "Always allow" on a file edit only moves that session to **Accept edits**. Set the task's permission mode to **Accept edits** instead.

History also lists skipped runs and why: machine asleep, previous run still in progress, or other tasks already running.

## Where tasks live on disk

Deleting a task archives its sessions but leaves the folder: `~/.claude/scheduled-tasks/<task-name>/SKILL.md` (or `scheduled-tasks/<task-name>/` under `CLAUDE_CONFIG_DIR`). That file is YAML frontmatter for `name` and `description` plus the prompt as body — edit it and the change applies on the next run. Schedule, folder and enabled state are **not** in the file; change those in the Edit form or by asking Claude. For a task to reschedule itself with the `update_scheduled_task` MCP tool, you approve the call on every run.

## Model choice and what a daily run costs

If your organization pins a model in managed settings, the model menu shows **Default · Sonnet 4.6** (or **Default · Set by admin** when Desktop cannot name it), and keeping **Default** runs with the org's model. A catch-up run that starts when the app opens can use the runtime default instead.

A scheduled run bills tokens like any other session. On Poixe AI, where the level_config is 8.0 折, the three Claude tiers come to:

| Model | Input /M | Cached input /M | Output /M |
|---|---|---|---|
| `claude-haiku-5-5` | $0.08 | $0.008 | $0.40 |
| `claude-sonnet-5-6` | $1.60 | $0.08 | $8.00 |
| `claude-opus-5-6` | $3.20 | $0.16 | $16.00 |

A daily review that reads 60k input tokens and writes 3k output costs about **$0.12 a day on `claude-sonnet-5-6`** ($3.60 per 30 days), or **$0.006 a day on `claude-haiku-5-5`**; with the prefix served from cache, Sonnet drops to roughly $0.03 a day. Prices read from `backend.poixe.com/api/tool/price_v2` on 2026-12-29.

## If Claude Code runs through a relay

Scheduled tasks use whatever credentials the Desktop app has, so a gateway is just two variables: `ANTHROPIC_BASE_URL=https://api.poixe.com` (the Anthropic protocol has **no `/v1`**) plus your token. Auto mode is the default permission setting for cloud tasks, so if you pick it for a local task behind a relay, read [why the classifier notice appears and the February 16, 2027 cutoff](https://poixeai.github.io/blog/posts/en/claude-code-auto-mode-gateway/) and how to [teach the classifier your trusted infrastructure](https://poixeai.github.io/blog/posts/en/claude-code-auto-mode-config/).

## Sources

- Claude Code docs: Schedule recurring tasks in Claude Code Desktop — https://code.claude.com/docs/en/desktop-scheduled-tasks
- Claude Code docs: Automate work with scheduled tasks (cloud) — https://code.claude.com/docs/en/routines · Run prompts on a schedule (`/loop`) — https://code.claude.com/docs/en/scheduled-tasks
- Claude Code docs: Use Claude Code Desktop — https://code.claude.com/docs/en/desktop · Managed settings — https://code.claude.com/docs/en/managed-settings
- Poixe AI: pricing — https://poixe.com/pricing · `backend.poixe.com/api/tool/price_v2` (queried 2026-12-29) · Claude Code setup — https://docs.poixe.com/cn/use-cases/code/claude-code
