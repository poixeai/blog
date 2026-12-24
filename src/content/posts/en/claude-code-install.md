---
title: "Claude Code install guide: 3 commands, Linux packages, the desktop app and how to uninstall (December 2026)"
pubDatetime: 2026-12-24T17:10:00Z
modDatetime: 2026-12-24T17:10:00Z
description: "How to install Claude Code in December 2026: the native curl/irm commands for macOS, Linux and Windows, Homebrew, WinGet, apt/dnf/apk, npm, the Code tab in Claude Desktop (Linux beta included), plus auto-update controls and the exact uninstall steps."
tags: [claude-code, install, linux, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-install-cover.png"
---

![Claude Code docs: the Install Claude Code section with the native install commands](../../../assets/images/blog/claude-code-install-cover.png)

*Screenshot: code.claude.com/docs/en/setup, captured 2026-12-25. Native install is the recommended path; npm still exists but is no longer the default.*

Claude Code has four install routes now, and picking the wrong one is why half of the "command not found" threads exist. This is the install page compressed: the three native commands, the package managers, the desktop app (which is the Code tab in Claude Desktop, Linux beta included), how updates behave on each channel, and the uninstall lines — all from the official docs as of 2026-12-25.

## What you need first

| Item | Requirement |
|---|---|
| OS | macOS 13.0+, Windows 10 1809+ / Server 2019+, Ubuntu 20.04+, Debian 10+, Alpine 3.19+ |
| Hardware | 4 GB+ RAM, x64 or ARM64 |
| Shell | Bash, Zsh, PowerShell or CMD |
| Region | an Anthropic supported country |
| Extras | ripgrep (bundled; fix via search troubleshooting if it breaks), git 2.31+ optional |

## The three native commands

Native install is the recommended method, and the only one that auto-updates by default.

```bash
# macOS, Linux, WSL
curl -fsSL https://claude.ai/install.sh | bash

# Windows PowerShell (prompt shows PS C:\)
irm https://claude.ai/install.ps1 | iex

# Windows CMD (prompt shows C:\)
curl -fsSL https://claude.ai/install.cmd -o install.cmd && install.cmd && del install.cmd
```

The installer prints nothing while it downloads. When it finishes, open a new terminal and run `claude --version` — a working install prints something like `2.1.211 (Claude Code)` (the npm registry listed 2.1.358 on 2026-12-25). If the shell answers `command not found`, the install directory simply is not on PATH yet; the docs' Fix your PATH section covers it. Two error strings tell you that you used the wrong shell, not the wrong command: `The token '&&' is not a valid statement separator` means PowerShell, `'irm' is not recognized` means CMD.

Alpine and other musl distros need `apk add bash curl` first — neither ships by default, so the install command dies with `not found`.

## The other install channels

| Channel | Command | Auto-updates? |
|---|---|---|
| Homebrew (stable, ~1 week behind) | `brew install --cask claude-code` | No — `brew upgrade claude-code` |
| Homebrew (latest) | `brew install --cask claude-code@latest` | No — `brew upgrade claude-code@latest` |
| WinGet | `winget install Anthropic.ClaudeCode` | No — `winget upgrade Anthropic.ClaudeCode` |
| apt / dnf / apk | signed repos, `stable` and `latest` channels | No — system upgrade |
| npm (Node 18+) | `npm install -g @anthropic-ai/claude-code@latest` | Yes on native binary |

Two npm traps: never use `sudo npm install -g` (Claude Code runs npm without sudo when it self-updates, so a sudo install cannot update), and if `npm --version` starts with `12`, follow the docs' npm 12 fix instead. Upgrading an npm install means rerunning `npm install -g @anthropic-ai/claude-code@latest`, not `npm update -g`.

## The desktop app is the Code tab

If you do not want a terminal, Claude Code lives inside the Claude Desktop app as the **Code** tab: macOS (universal, Intel + Apple Silicon), Windows (x64, and ARM64 on Windows 11), and a Linux beta installed via apt or .deb on Ubuntu/Debian. It gives you parallel sessions in a sidebar, diff review, a browser pane that previews your running app, and an iOS Simulator pane.

![Claude Code desktop docs: the three download cards for macOS, Windows and Linux beta](../../../assets/images/blog/claude-code-install-2.png)

*Screenshot: code.claude.com/docs/en/desktop, captured 2026-12-25. Linux is still labelled beta and ships as apt/.deb.*

Native Windows has one real limitation: sandboxing is not supported there. Use WSL 2 if you want sandboxed command execution.

## Verify, then sign in

```bash
claude --version   # prints the version
claude doctor      # read-only install + settings diagnostics
```

Authentication needs a Pro, Max, Ultra, Team or Enterprise plan, a Claude Console account, or a cloud provider (Bedrock, Google Cloud's Agent Platform, Microsoft Foundry). The free claude.ai plan does not include Claude Code. If `ANTHROPIC_API_KEY` is exported, Claude Code asks whether to use it and skips the login prompt.

For a relay or gateway, set the base URL and a credential instead of signing in with an account:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com     # Anthropic Messages: no /v1 suffix
export ANTHROPIC_AUTH_TOKEN=sk-poixe-...
claude
```

Poixe AI lists 188 models through that endpoint at 0.8× the listed price, with a $5 minimum top-up and roughly 106 free models per its free page. While a gateway credential is active, your claude.ai subscription limits do not apply — traffic is billed per token to whoever owns the credential. More on that in [Claude Code API billing](https://poixeai.github.io/blog/posts/en/claude-code-api-billing/) and [settings.json precedence](https://poixeai.github.io/blog/posts/en/claude-code-settings-json/).

## Updates: three switches, not one

- `autoUpdatesChannel`: `"latest"` (default) or `"stable"` (~one week behind, skips bad releases). Set in `/config` or `~/.claude/settings.json`.
- `minimumVersion`: stops a move to `stable` from downgrading you; updates never install below it.
- `DISABLE_AUTOUPDATER=1` in the `env` block stops the background check only — `claude update` still works. `DISABLE_UPDATES` blocks every path, including manual updates.
- On macOS/Linux the native installer manages `~/.local/bin/claude` as a symlink into `~/.local/share/claude/versions/`. Replace it with your own launcher and Claude Code keeps every version on disk instead of pruning.

Run `claude update` for an immediate update; `claude doctor` shows the last attempt and whether auto-updates are enabled. On shared network storage the docs warn about `Bus error` crashes mid-session when another machine upgrades in place — pin versions per directory and set `DISABLE_UPDATES`.

## Uninstall cleanly

```bash
rm -f ~/.local/bin/claude && rm -rf ~/.local/share/claude   # native, macOS/Linux/WSL
brew uninstall --cask claude-code                            # Homebrew
winget uninstall Anthropic.ClaudeCode                        # WinGet
sudo apt remove claude-code && sudo rm /etc/apt/sources.list.d/claude-code.list /etc/apt/keyrings/claude-code.asc
npm uninstall -g @anthropic-ai/claude-code                   # npm
```

Deleting `~/.claude/` also erases settings, allowed tools, MCP servers and session history — and the VS Code extension, JetBrains plugin and Desktop app recreate it if they are still installed.

## Sources

- Claude Code docs, Advanced setup (install, verify, update, uninstall): https://code.claude.com/docs/en/setup.md (accessed 2026-12-25)
- Claude Code docs, Quickstart: https://code.claude.com/docs/en/quickstart.md (accessed 2026-12-25)
- Claude Code docs, Desktop application: https://code.claude.com/docs/en/desktop.md (accessed 2026-12-25)
- Claude Code docs, Other LLM gateways: https://code.claude.com/docs/en/llm-gateway.md (accessed 2026-12-25)
- npm registry, `@anthropic-ai/claude-code` latest version 2.1.358 (2026-12-25)
- Poixe AI `GET https://api.poixe.com/v1/models` → 188 IDs; pricing at 0.8×: https://docs.poixe.com/cn/docs/models-pricing/pricing.md (accessed 2026-12-25)
