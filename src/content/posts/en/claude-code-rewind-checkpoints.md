---
title: "Claude Code /rewind and checkpoints: the six menu actions, the 100-checkpoint limit, and the edits restore can't undo"
pubDatetime: 2026-12-28T15:08:00Z
modDatetime: 2026-12-28T15:08:00Z
description: "How Claude Code checkpoints work: one per prompt, 100 per session, deleted by the 30-day retention sweep. What /rewind (alias /undo, /checkpoint) and Esc Esc actually restore, why Bash edits, subagent edits and symlinks are not restored, and the error messages that explain it."
tags: [claude-code, checkpointing, rewind, cli, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-rewind-checkpoints-cover.png"
---

![Claude Code docs, Checkpointing: the rewind menu with its six actions](../../../assets/images/blog/claude-code-rewind-checkpoints-cover.png)

*`/rewind` opens a menu with six actions, not one. Screenshot of code.claude.com/docs/en/checkpointing, captured 2026-12-28.*

Claude Code has a built-in undo that is not Git: checkpoints. It snapshots the files Claude edits, attaches them to your prompts, and lets you roll code, conversation, or both back to any earlier point in the session. Most people know `/rewind` exists and stop there — which is how you end up surprised that a Bash `sed` survived the rollback, or that a checkpoint from last month won't restore.

## What a checkpoint is

Claude Code tracks changes made by its file editing tools. Every prompt you send that starts a turn creates a new checkpoint. It keeps file snapshots for the **100 most recent checkpoints in a session**; discarding an older one deletes snapshots no remaining checkpoint references, except the first snapshot of each file. Snapshots are saved together with the conversation, so `/rewind` still works after `--resume`. They are local state, not version history: the retention sweep deletes them roughly 30 days after the session last saved one (the `cleanupPeriodDays` setting), and rewinding to a checkpoint whose snapshots are gone fails with `No files were restored`.

## The rewind menu

Run `/rewind` (aliases `/checkpoint` and `/undo`), or press `Esc` twice when the prompt input is empty. In vim mode that's `Esc` twice from NORMAL. Outside vim mode, if you already typed something, double `Esc` clears the input instead — the text goes into input history, so press `Up` to get it back after you close the menu.

| Action | What it does |
| --- | --- |
| Restore code and conversation | Roll both files and chat back to that point |
| Restore conversation | Rewind the chat, keep the current files |
| Restore code | Revert file changes, keep the conversation |
| Summarize from here | Compress everything after this message into a summary |
| Summarize up to here | Compress everything before this message, keep later ones |
| Never mind | Close without changes |

The two code options only appear when the selected checkpoint has tracked file changes. Summarize doesn't touch anything on disk and leaves the original messages in the transcript; it's a targeted `/compact`. You can steer it by highlighting the option and typing instructions at the **add context (optional)** prompt before pressing Enter. After a conversation restore or **Summarize from here**, the original prompt is put back in the input so you can edit and re-send it; **Summarize up to here** leaves you at the end with an empty input. Either way a **Summarized conversation** marker shows where text was compressed. If you want to try a different path without losing this one, use `/branch` or `claude --continue --fork-session` instead.

## Three behaviours people complain about

Rewound messages are not deleted. They stay in the session transcript until the retention sweep, and your prompts stay in prompt history. To actually wipe a project's local data, run `claude purge`.

Rewound messages can come back. If you rewind and then exit Claude Code before sending your next prompt, the messages you rewound past may reappear on resume. Fix: run `/rewind` again, pick the same prompt, choose **Restore conversation** — and send a prompt before exiting. Restored files stay as the rewind left them.

Rewinding past `/clear` needs the menu. If you ran `/clear` earlier in the same process, the rewind list gets a top entry labelled `/resume <session-id> (previous session)` that resumes the conversation from before the clear. It exists only until you exit or resume something else.

## VS Code has its own version

Hover a message in the VS Code chat panel and click the rewind button: **Rewind code to here**, **Fork session from here**, **Fork session and rewind code**, or **Rewind session to here**. The last one replaces the session with a copy that stops before that message while keeping your code, and needs Claude Code v2.1.339 or later with the **New Look** setting on.

## What restore does not undo

This is the part worth reading before you rely on it:

![Claude Code docs, Checkpointing: the Limitations section](../../../assets/images/blog/claude-code-rewind-checkpoints-2.png)

*Bash-only edits, subagent edits, external changes: three of the gaps that send you back to Git. Screenshot of code.claude.com/docs/en/checkpointing, 2026-12-28.*

- **Bash-only edits.** A file that only shell commands changed is not tracked and stays as it is. If Claude edited the file with its tools first, later Bash changes to that file do get undone.
- **Subagent edits.** Only a foreground forked skill (`context: fork`, `background: false`) has its edits restored. Any other subagent — including the default background fork and a background `/code-review --fix` — keeps edits to files Claude hadn't touched in your own conversation.
- **External changes.** If you or another session edited a tracked file after the checkpoint, restoring code discards those changes. Commit first.
- **Mid-turn messages.** A message typed while Claude was still working shows as **No code restore**; step back to the prompt that started the turn instead.
- **Symlinks and hard links.** Tracked paths that are or became links are skipped with `Restored the code, but skipped N files`. Run `/debug` before restoring and the log at `~/.claude/debug/<session-id>.txt` names each skipped path.

Two more error strings worth knowing: `No files were restored: N files failed (backup missing, or the file could not be updated)` means the backup is gone or the write was blocked — fix permissions or fall back to Git; running `/rewind` again fails the same way. `The file backups are still being copied. Nothing was changed.` shows up when you rewind right after `/branch`; wait and pick the point again.

## Why this matters on a relay

Checkpoints are pure local file snapshots and transcript state — rewinding itself makes no API call. What does cost money is the prompt you send after a rewind: the restored conversation goes back to whichever endpoint `ANTHROPIC_BASE_URL` points at, and every experiment gets billed again. That makes cheap per-token pricing useful for exactly the "try five approaches" loop checkpoints encourage. On Poixe the Anthropic-compatible base URL is `https://api.poixe.com` without `/v1`, billing is 8 折 against vendor list price with a $5 minimum top-up, and `GET https://api.poixe.com/v1/models` returned 188 model IDs on 2026-12-28.

## Sources

- Claude Code docs: Checkpointing — https://code.claude.com/docs/en/checkpointing
- Claude Code docs: Commands (`/rewind` aliases) — https://code.claude.com/docs/en/commands
- Claude Code docs: Errors (rewind warnings and errors) — https://code.claude.com/docs/en/errors
- Claude Code docs: Sessions — https://code.claude.com/docs/en/sessions
- Poixe AI: https://poixe.com/pricing · docs https://docs.poixe.com · model list `GET https://api.poixe.com/v1/models` (188 IDs, queried 2026-12-28)
