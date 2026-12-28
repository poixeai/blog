---
title: "Claude Code WSL setup: running the Desktop Code tab inside WSL 2 (requirements, folder trust, and what's missing)"
pubDatetime: 2026-12-28T17:10:00Z
modDatetime: 2026-12-28T17:10:00Z
description: "Claude Code Desktop can run a Code session inside a WSL 2 distribution so Claude, git and your tools use the Linux toolchain and native paths. The requirements, the two menu paths to start one, per-distribution folder trust, plugins/terminal/connector gaps, and the version cutoffs that fix them."
tags: [claude-code, claude-desktop, wsl, windows, setup]
draft: false
ogImage: "../../../assets/images/blog/claude-code-desktop-wsl-cover.png"
---

![Claude Code docs: Claude Code Desktop in WSL, heading and requirements](../../../assets/images/blog/claude-code-desktop-wsl-cover.png)

*code.claude.com/docs/en/desktop-wsl, captured 2026-12-29: the heading, the two-paragraph rationale and the three requirements.*

If your repository lives inside a WSL 2 distribution, opening it from Windows means going through a network filesystem — slow, and it breaks file watching. Claude Code Desktop has a direct answer: the Code tab can start the session *inside* the distribution instead of on Windows, so the Claude Code process, its tools and `git` all run with the Linux toolchain and native Linux paths.

This is a different thing from running the CLI in a WSL terminal. It is the Desktop app's own environment picker, and a few Desktop features behave differently once you pick it.

## Requirements

- Windows 10 or 11 with **WSL 2**. WSL 1 is not supported.
- At least one installed distribution, for example Ubuntu.
- `git` installed inside the distribution.

## Starting a WSL session

**1. Pick the distribution.** In the Code tab, start a new session, then:

- If the prompt box is in the middle of the window, open the **Runs on** menu (the second control under the box) → **Other machines**.
- If the prompt box is anywhere else, open the environment selector under the box (or above it in the older layout) and look under **WSL**.
- SSH connections and WSL distributions share the **Other machines** submenu.

**2. Choose a folder.** The session starts in the distribution's home directory, and the folder picker browses with Linux paths like `/home/you/project`.

**3. Trust the folder.** The first session in a folder shows the workspace trust dialog. Trust is granted **per distribution and per folder** — trusting `/home/you/project` in Ubuntu does not trust the same path in Debian, nor the Windows path.

Two conveniences: the first session in a distribution takes a little longer while Claude sets up inside it, and you can also open a `\\wsl.localhost\...` folder from the normal folder picker and have it reopen inside that distribution.

## What works

Parallel sessions, side chats, visual diff review, branch and pull request status, and worktrees all work, backed by the git and toolchain inside the distribution. **Open in editor** launches VS Code connected to the distribution through Remote - WSL. Side chats work in WSL sessions, and code review findings arrive as the same **Code review** card grouped by file.

## What is limited or missing

![Claude Code docs: What works in a WSL session, with the four limitations](../../../assets/images/blog/claude-code-desktop-wsl-2.png)

*The four gaps Anthropic lists for WSL sessions (captured 2026-12-29).*

| Feature | In a WSL session |
| --- | --- |
| Integrated terminal, connectors | may be unavailable; cannot be switched on in settings |
| Plugins | not available in WSL sessions |
| File pane editing | works from Desktop v19.28495.1, but view-only with a third-party provider |
| Attachments | if the **+** menu says **Add image** instead of **Add files or photos**, only images attach — @mention other files |

If the terminal or connectors are missing, the fix is a version, not a setting: update Desktop. With a third-party provider, the **Connectors** entry in the **+** menu stays grayed out in WSL sessions before Desktop **v7.37095.0**.

## HTML previews in WSL sessions

Clicking an HTML link in Claude's reply opens it in the Browser pane, with a catch: before Desktop **v4.23118.0** those previews did not run scripts, so charts and tables drawn by JavaScript stay empty. If the notice above the preview says scripts don't run even after updating, restart Desktop; if it persists, an administrator may have set `disableRemotePreviewScripts: true` (file pane support needs v7.37095.0).

A preview that says "Parts may be missing here" is a different case: inline scripts ran, but a chart that loads its library from the web stayed empty. Use the notice's **Export** button and open the saved file in a browser.

## Managed Windows devices

On organisation-managed devices WSL sessions can be switched off for everyone. If a session start fails with a message that the device is managed, that is the administrator's policy, not a local bug. Administrators should note one trap on Windows: creating a managed settings file takes WSL sessions away from users until WSL sessions are explicitly allowed in the deployment settings, and the WSL entry then shows grayed out with **Disabled by your organization**.

Also from the Desktop docs: on a Windows virtual desktop, Cowork and WSL sessions need nested virtualization for the VM each one runs inside.

## Smaller differences worth knowing

- `dontAsk` as the default permission mode in a WSL session needs Desktop **v18.57950.0+** (v5.11492.0+ with a third-party provider).
- **Continue in cloud** cannot move a session that runs over SSH or in WSL.
- Auto memory notes from a WSL session usually stay separate from notes saved outside WSL; `CLAUDE.md` project memory is shared.
- Cross-session messaging does not cross the boundary: a WSL 2 session and a native Windows session on the same computer cannot message each other ([the settings and limits](/blog/posts/en/claude-code-cross-session-messaging/)).

## If you run on a relay key

Two things combine here. The Desktop Code tab reaches a gateway through **Developer > Configure Third-Party Inference** (the six fields and the model-picker rules are in [the Desktop gateway setup guide](/blog/posts/en/claude-code-desktop-gateway/)), and a WSL session with a third-party provider is the exact case where the file pane goes view-only — ask Claude to make the edit instead.

For the CLI inside the distribution, exports have to exist in that shell, so `ANTHROPIC_BASE_URL=https://api.poixe.com` (Anthropic protocol, no `/v1`) and `ANTHROPIC_AUTH_TOKEN` belong in `~/.bashrc` inside the distro, not in Windows environment variables. On Poixe the rate is official list price at 20% off (`level_config` 0.8) against a prepaid USD balance, with 188 model IDs on `/v1/models` on 2026-12-29.

## Sources

- Claude Code docs: Claude Code Desktop in WSL — https://code.claude.com/docs/en/desktop-wsl
- Claude Code docs: Desktop application (HTML previews, terminal, file pane, managed settings) — https://code.claude.com/docs/en/desktop
- Claude Code docs: Admin setup, WSL sessions in Claude Code Desktop — https://code.claude.com/docs/en/admin-setup
- Claude Code docs: Cross-session messaging — https://code.claude.com/docs/en/cross-session-messaging
- Poixe AI: https://poixe.com/pricing · docs https://docs.poixe.com · `GET https://api.poixe.com/v1/models` (188 IDs, queried 2026-12-29) · `price_v2` `level_config` 2000 → 0.8
