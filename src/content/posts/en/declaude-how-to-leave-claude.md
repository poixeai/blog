---
title: "How to leave Claude: export your chats, delete the account, uninstall Claude Desktop and remove Claude Code (2026)"
pubDatetime: 2026-12-29T22:10:00Z
modDatetime: 2026-12-29T22:10:00Z
description: "The Umber Finch device-check test set off a wave of Claude cancellations. The exact order that does not lose your data: verify whether the check ran, export before the 24-hour link expires, cancel the plan, delete the account, uninstall Claude Desktop and Claude Code, and what you can keep using."
tags: [anthropic, claude, privacy, claude-code]
draft: false
ogImage: "../../../assets/images/blog/declaude-how-to-leave-claude-cover.png"
---

![DeClaude community tracker homepage, Time to DeClaude](../../../assets/images/blog/declaude-how-to-leave-claude-cover.png)

*The DeClaude tracker at de-claude.net, captured 30 December 2026 (CST). It collects Claude policy changes, cancellations and alternatives.*

Anthropic's admission that a "fraud prevention test" called umber-finch ran inside Claude Desktop from **15 to 27 December** on fewer than 10% of Free, Pro, Max and Ultra accounts turned into a leaving movement. On Hacker News the thread "Anthropic engineer confirms putting a trojan in Claude Desktop" reached 3,062 points and 807 comments; "Time to DeClaude" had 2,015 points; a thread alleging banned researcher accounts had 2,039. Communities launched a cancellation tracker and a data-backup checklist.

If you are actually leaving, **the order of operations matters**: deleting the account first destroys the data export, and cancelling a paid plan does not refund the month you already paid. This is the checklist, using Anthropic's own support pages and the open-source check script.

## 0. Did the device check run on your computer?

Anthropic says the test ran on Claude Desktop only — never on Team or Enterprise plans, API accounts or Claude Code in the terminal — and that the iOS and Android apps carried related, now-disabled code that updates will remove. The company says it is deleting the collected data and that a file named umber-finch on disk is not proof of collection: the app wrote it when asking the server for permission to run.

To see what happened locally, run the read-only **Umber-Finch-check** script (GitHub: LayoutXML/Umber-Finch-check, 418 stars on 30 December, created 28 December; Python 3.9+, makes no network calls):

```bash
python3 umber_finch_check.py
```

It reads the app's records and logs and reports one of four traces:

| Record / log line | What it means |
|---|---|
| No trace | Nothing found in the current records and logs |
| `umber-finch.json` | The check started: the server switch was on for your account |
| `[umber-finch] worker forked`, `umber-finch-2.json` | The module activated with a key from the server |
| `umber-finch-3.json` | A report was accepted by the server |

Affected builds shipped between 15 and 28 December across four series: 19.28495.x, 19.39161.0–.7, 19.56994.x and 20.3155.0–.1, with 20.5529.0 for Windows also reported. The fix landed in **20.3155.2** on the stable channel (20.9373.0+ on the "latest" channel, 19.39161.8+ on staggered). The script's author notes that "no trace" is not proof something did not run — logs rotate — and that the check does not apply to Claude Code in a terminal, which keeps its files in `~/.claude`.

## 1. Export your data before anything else

Data export is only available on the **web app or Claude Desktop**, not in the iOS or Android apps:

1. Go to **Settings > Privacy** (claude.ai/settings/data-privacy-controls).
2. Click **Export data**.
3. Wait for the emailed download link — it is sent to the account's address, **expires after 24 hours** and may work only once. Download it while still signed in.

What the export covers: conversation data, account data and voice recordings shared with Anthropic. What it does **not** cover: the original files you uploaded, your Personal Finance dashboard, and the contents of artifacts — artifacts are listed as links, and those links need a signed-in account. If only `manifest.json` arrives, open it and fetch each file link one at a time. Newer chats may come as separate ZIP files; unzip each into its own folder.

## 2. Cancel the paid plan first, then wait it out

For Pro, Max or Ultra, Anthropic's deletion page says: cancel in **Billing settings** first, then **wait until the end of the current subscription period** (or the gift's end date for a gifted plan) before deleting the account. Remaining usage credits are lost when the account goes, so using them up first is the only way to get value from them.

## 3. Check what else signs in with your Claude account

If you use "Sign in with Claude" on other apps, add another login method to each of them **before** deleting — otherwise you lock yourself out of those accounts. The help page for third-party sign-in is linked in Anthropic's deletion article.

## 4. Delete the account

- **Web:** click your initials at the lower left, **Settings > Account**, **Delete account**, follow the prompts.
- **iOS:** side menu, gear or photo, **Profile** (or Account), **Delete account**.
- **Android:** menu, gear, **Profile** (or Account), **Delete account**, confirm.

The deletion is permanent: conversations, projects, profile and remaining credits are gone. If you are in a Team or Enterprise org and only want your personal account closed, there is a separate "Close your personal account" option that leaves the organisation intact.

## 5. Uninstall Claude Desktop and clear its local records

Updating removes the inactive test code: **20.3155.2** on stable, **20.9373.0+** on the latest channel, **19.39161.8+** on staggered. Linux users who installed with apt run `sudo apt update && sudo apt upgrade`.

If you are leaving entirely, uninstall the app the usual way for your OS and delete its data folder, which holds local records and logs:

- macOS: `~/Library/Application Support/Claude`
- Windows: `%LOCALAPPDATA%\Claude-Data` or `%APPDATA%\Claude` (older versions)
- Linux: `~/.config/Claude`

![Umber-Finch-check repository on GitHub, 418 stars](../../../assets/images/blog/declaude-how-to-leave-claude-2.png)

*The Umber-Finch-check repository, captured 30 December 2026. It only reads local files and lists the affected builds.*

## 6. Remove Claude Code, method by method

The official setup page lists the uninstall command for each install type. Pick the one you used:

| Install method | Command |
|---|---|
| Native installer (macOS/Linux) | `rm -f ~/.local/bin/claude && rm -rf ~/.local/share/claude` |
| Native installer (Windows) | Remove `%USERPROFILE%\.local\bin\claude.exe` and `%USERPROFILE%\.local\share\claude` |
| Homebrew | `brew uninstall --cask claude-code` (or `claude-code@latest`) |
| WinGet | `winget uninstall Anthropic.ClaudeCode` |
| npm (deprecated install path) | `npm uninstall -g @anthropic-ai/claude-code` |
| apt / dnf / apk | `sudo apt remove claude-code` plus the repo list and keyring files |

Configuration and session history live in `~/.claude`, `~/.claude.json`, and per project `.claude/` and `.mcp.json`. Deleting them removes settings, allowed tools, MCP server configs and session history — and the VS Code extension, JetBrains plugin and Desktop app recreate the folder if they are still installed, so remove those first.

## What you can keep using

None of this forces you off the model. Two softer exits:

- **Keep Claude Code, change the billing.** Claude Code supports `ANTHROPIC_BASE_URL` + `ANTHROPIC_AUTH_TOKEN` against an Anthropic-compatible gateway, so the client stays and you pay per token instead of per seat. See [Claude Code without a subscription](https://poixeai.github.io/blog/posts/en/claude-code-without-subscription/).
- **Swap the agent.** Codex CLI, [Antigravity CLI](https://poixeai.github.io/blog/posts/en/antigravity-cli-api-key/) and [OpenCode](https://poixeai.github.io/blog/posts/en/opencode-vs-claude-code/) read the same repositories; the [Claude Code alternatives roundup](https://poixeai.github.io/blog/posts/en/claude-code-alternatives-2026/) compares them. On Poixe AI a single key covers 188 model IDs across Claude, GPT and Gemini, at 20% off list with a $5 minimum top-up, so you can compare your exported conversations against another model before committing.

## Four things people regret

1. **Deleting before exporting.** The email link is valid for 24 hours and links may stop working once the account is gone.
2. **Assuming the export is complete.** Uploaded files, artifact contents and the Personal Finance dashboard are not included — download those separately.
3. **Forgetting the account is a login.** Third-party apps that use Claude sign-in need another login method first.
4. **Reading "no trace" as all-clear.** Logs rotate, and Anthropic says a leftover umber-finch file is not evidence the check ran; conversely, the script cannot tell you what a report contained.

## Sources

- Anthropic Support, Removing a fraud prevention test from Claude: https://support.claude.com/en/articles/19289096-removing-a-fraud-prevention-test-from-claude
- Anthropic Support, Export your Claude data: https://support.claude.com/en/articles/9450526-export-your-claude-data
- Anthropic Support, Delete your Claude account: https://support.claude.com/en/articles/9028421-delete-your-claude-account
- LayoutXML/Umber-Finch-check (README, affected versions, local record paths): https://github.com/LayoutXML/Umber-Finch-check
- The Verge, Anthropic removes Claude feature that silently scanned your devices (29 December 2026): https://www.theverge.com/ai-artificial-intelligence/1063167/anthropic-claude-umber-finch-module-device-scanner
- Claude Code docs, Advanced setup (uninstall and config paths): https://code.claude.com/docs/en/setup
- Hacker News threads, 28–29 December 2026: https://news.ycombinator.com/item?id=51080837 · https://news.ycombinator.com/item?id=51086611 · https://news.ycombinator.com/item?id=51093837
- DeClaude community tracker: https://de-claude.net/
- Poixe AI models and pricing (188 IDs, checked 2026-12-30): https://api.poixe.com/v1/models · https://poixe.com/pricing
