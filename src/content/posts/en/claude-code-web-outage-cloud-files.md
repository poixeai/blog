---
title: "Claude Code on the web outage (December 27): cloud session files may be missing, and Anthropic says keep the old session"
pubDatetime: 2026-12-27T17:40:00Z
modDatetime: 2026-12-27T17:40:00Z
description: "An Anthropic status incident on 27 December 2026 left Claude Code on the web and Claude Cowork sessions unresponsive for about two hours. The resolved update says some files in cloud sessions may be missing or damaged, asks users to check sessions, chats and project threads used between 10:40 and 11:30 UTC, to continue in a new session, and not to delete or archive the old one. Here is the timeline, the checklist, and why local Claude Code sessions and API-key setups were never on that infrastructure."
tags: [claude-code, outage, data-loss, claude-cowork, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/claude-code-web-outage-cloud-files-cover.png"
---

![Claude Status incident page: Some Claude Code on the web and Claude Cowork sessions unresponsive](../../../assets/images/blog/claude-code-web-outage-cloud-files-cover.png)

*Screenshot: status.claude.com incident report, captured 2026-12-28 01:05 CST.*

Anthropic's status page opened an incident at **11:21 UTC on 27 December 2026** titled "Some Claude Code on the web and Claude Cowork sessions unresponsive". It closed at 13:14 UTC. Between those two timestamps, the company moved from "we are investigating" to a warning that some **cloud session files may be missing or damaged**.

If you ran Claude Code in a browser session, a project thread or Claude Cowork that morning, this is the post to read before you clean up your session history.

## The timeline Anthropic published

| UTC time (27 Dec) | Stage | What the page said |
|---|---|---|
| 11:21 | Investigating | Some existing Claude Code on the web and Claude Cowork sessions became unresponsive |
| 11:37 | Monitoring | "The upstream cloud provider issue ... is recovering"; some recent files in cloud sessions may be missing or damaged |
| 12:13 | Update | Sessions working normally again; "a small share of sessions that were active between 10:54 and 11:30 UTC" may have missing or damaged files, including files written since |
| 13:14 | Resolved | Issue resolved; check files from sessions, chats and project threads used between 02:40 PT / 10:40 UTC and 03:30 PT / 11:30 UTC |

"This incident affected: Claude Code and Claude Cowork." The cause named on the page is an **upstream cloud provider** issue; the provider is not identified. Anthropic has not published a number for how many sessions were hit, only "a small share".

## What Anthropic asks you to do

The resolved notice is short and specific:

1. **Check files** from sessions, chats and project threads you used between **02:40 PT / 10:40 UTC and 03:30 PT / 11:30 UTC** on 27 December.
2. Look at **files written since** — the 12:13 update says damage is not limited to files created during the outage window.
3. If files look missing or damaged, **continue in a new session**.
4. **Do not delete or archive the old session.** It is the evidence, and presumably the only copy of whatever survived.

The last point is the one people get wrong by reflex: tidying up session history right after an incident removes the record. Leave it.

## Which sessions this touches, and which it doesn't

The status page says "Claude Code on the web" and "Claude Cowork", not "Claude Code". That distinction matters, and the docs spell out the boundary: "A cloud session is a Claude Code session that runs on cloud infrastructure. By default it runs on infrastructure Anthropic manages."

![Claude Code docs page "Use Claude Code in the cloud"](../../../assets/images/blog/claude-code-web-outage-cloud-files-2.png)

*Screenshot: code.claude.com/docs/en/claude-code-on-the-web, captured 2026-12-28 01:05 CST.*

Cloud sessions are available on Pro, Max, Ultra and Team plans (and Enterprise seats that include Claude Code), and you start them from:

- **Browser**: claude.ai/code, also called Claude Code on the web;
- **Mobile**: the Code tab in the Claude app;
- **Desktop app**: an environment under **Cloud**;
- **Terminal**: `claude --cloud`;
- **Cloud scheduled tasks**.

Sessions in your terminal, IDE or Desktop app with **Local** selected run on your machine, and files they edit live in your working directory. The same is true of Claude Code pointed at an API key — including a relay such as Poixe — because there is no Anthropic-managed cloud session in that path. The docs also note cloud sessions count toward your plan's usage limits and there is no separate charge for the VM.

A quick check on 28 December 01:11 CST: `POST https://api.poixe.com/v1/messages` with `claude-sonnet-5-5` and a one-word prompt returned HTTP 200 in 3.6 seconds, so the API route was healthy at that moment. Poixe's list price for that model is $1.60 / $8.00 per million tokens after the platform's 0.8 multiplier.

## A 10-minute checklist

- Open claude.ai/code and list the sessions and project threads you touched on 27 December between 10:40 and 11:30 UTC.
- For each one, open the files it wrote and compare with the branch or PR state. A cloud session clones a GitHub remote and can push branches, so anything already pushed is safe.
- Check `git status` and the diff view for the session; the docs have a troubleshooting entry for a missing file in the diff view.
- If a file is gone or truncated, start a **new** session and ask it to recreate the work from the diff, the PR or the remaining files.
- Copy out anything that exists only in the cloud session, then leave the old session alone instead of deleting or archiving it.

## Prevention, in one line

Pushed commits survive a session failure; uncommitted cloud files might not. The docs say the cloud VM clones your current directory's GitHub remote at your current branch, "so push first if you have local commits". For long cloud runs, push more often than feels natural; for work you cannot afford to lose, run **Local** sessions with an API key and keep the files on your own disk.

## Sources

- [Claude Status — Some Claude Code on the web and Claude Cowork sessions unresponsive](https://status.claude.com/incidents/vvbkfxvwkx5m) (27 December 2026, read 2026-12-28)
- [Claude Code docs — Use Claude Code in the cloud](https://code.claude.com/docs/en/claude-code-on-the-web) (cloud session definition, entry points, `--cloud` behaviour)
- Poixe AI — live check on 2026-12-28 01:11 CST: `POST https://api.poixe.com/v1/messages`, `claude-sonnet-5-5`, HTTP 200 in 3.6 s; pricing row `claude/anthropic/claude-sonnet-5-5` ($2 / $10 list, × 0.8)
- [Poixe Docs — Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url), [Model pricing](https://docs.poixe.com/en/docs/models-pricing/pricing)
