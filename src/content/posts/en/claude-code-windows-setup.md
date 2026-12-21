---
title: "Claude Code on Windows in 2026: native PowerShell install vs WSL 2, the Git Bash trap, and the three env vars for a relay"
pubDatetime: 2026-12-21T21:10:00Z
modDatetime: 2026-12-21T21:10:00Z
description: "Install Claude Code on Windows with irm https://claude.ai/install.ps1 | iex, or run it in WSL 2 if you need sandboxing. Anthropic's docs explain the native-vs-WSL trade-off, why Git for Windows changes which shell tool Claude uses, the four 'wrong shell' error messages, and where to set ANTHROPIC_BASE_URL and ANTHROPIC_AUTH_TOKEN on Windows (settings.json or PowerShell) to point Claude Code at a relay like Poixe AI."
tags: [claude-code, windows, wsl, claude-code-setup, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/claude-code-windows-setup-cover.png"
---

![Claude Code documentation section 'Set up on Windows' with the native Windows vs WSL comparison table and the Git Bash path setting](../../../assets/images/blog/claude-code-windows-setup-cover.png)

*The official "Set up on Windows" section of the Claude Code docs, captured 2026-12-22. [Source: code.claude.com](https://code.claude.com/docs/en/setup).*

If you searched for a **Claude Code Windows install**, the short answer is one line in PowerShell:

```powershell
irm https://claude.ai/install.ps1 | iex
```

You do not need to run as Administrator. The installer drops `claude.exe` in `%USERPROFILE%\.local\bin`, and the native install updates itself in the background. Everything else — native vs WSL, Git Bash, the error messages when you paste the wrong shell's command, and where to put relay settings — is what this page is about.

## Native Windows or WSL 2? The official comparison

Anthropic's setup page lists three options and one real difference: **sandboxing**.

| Option | Requires | Sandboxing | When to use |
|---|---|---|---|
| Native Windows | Nothing; Git for Windows optional | Not supported | Windows-native projects and tools |
| WSL 2 | WSL 2 enabled | Supported | Linux toolchains or sandboxed command execution |
| WSL 1 | WSL 1 enabled | Not supported | If WSL 2 is unavailable |

System requirements are Windows 10 1809+ or Windows Server 2019+, 4 GB+ RAM, x64 or ARM64, and an Anthropic-supported country. If your code lives on `C:\` and you only use Windows tools, native is the simpler path. If you need Linux toolchains or sandboxed command execution, WSL 2 is the one with the feature.

## Install commands for each shell

| Shell | Command |
|---|---|
| PowerShell | `irm https://claude.ai/install.ps1 \| iex` |
| CMD | `curl -fsSL https://claude.ai/install.cmd -o install.cmd && install.cmd && del install.cmd` |
| WinGet | `winget install Anthropic.ClaudeCode` |
| WSL (run inside the distro) | `curl -fsSL https://claude.ai/install.sh \| bash` |

Two installation details from the docs: the **native installer auto-updates** in the background, while **WinGet, Homebrew and Linux package managers do not** — you run `winget upgrade Anthropic.ClaudeCode` yourself. And there is a Windows **Desktop app** if you would rather skip the terminal.

## The Git Bash trap

Git for Windows is optional on native Windows, but it changes which shell tool Claude Code uses:

- **Without Git for Windows**, Claude Code runs shell commands through the **PowerShell tool**.
- **With Git for Windows**, it uses Git Bash for the **Bash tool** (and the Monitor tool needs Git Bash too).

If Claude cannot find Git Bash, set the path in `settings.json`:

```json
{
  "env": {
    "CLAUDE_CODE_GIT_BASH_PATH": "C:\\Program Files\\Git\\bin\\bash.exe"
  }
}
```

With Git for Windows installed, the PowerShell tool is available **alongside** Bash: on by default for claude.ai and Console accounts, and turned on with `CLAUDE_CODE_USE_POWERSHELL_TOOL=1` in Bedrock, Google Cloud and Microsoft Foundry sessions. Set it to `0` to turn it off.

## WSL: install inside the distro, not from PowerShell

Open your WSL distribution and run the Linux installer from inside it. You install **and launch** `claude` in the WSL terminal — not from PowerShell or CMD. WSL 2 is the only option here with sandboxing support, and WSL setups do not need Git for Windows.

## Verify, then diagnose

After opening a new terminal:

```powershell
claude --version
claude doctor
```

A working install prints a version such as `2.1.211 (Claude Code)`. `claude doctor` prints read-only installation and settings diagnostics without starting a session: install health, settings-file validation errors, and warnings with suggested fixes.

If `claude` is "not recognized", the installer puts the binary at `%USERPROFILE%\.local\bin\claude.exe` and does not edit PATH for you. The installer reports the case as `Setup notes: Native installation exists but C:\Users\you\.local\bin is not in your PATH.` Add the directory to PATH and open a new terminal.

## Four error messages that just mean "wrong shell"

The troubleshooting page maps the common Windows install errors to their cause:

| Error | What it means | Fix |
|---|---|---|
| `'irm' is not recognized` | You are in CMD, not PowerShell | Open PowerShell, or use the CMD installer |
| `The token '&&' is not a valid statement separator` | You are in PowerShell but ran the CMD command | Use the PowerShell installer |
| `A parameter cannot be found that matches parameter name 'fsSL'` | You pasted the macOS/Linux `curl -fsSL … \| bash` line into PowerShell, where `curl` is an alias for `Invoke-WebRequest` | Use the PowerShell installer |
| `'bash' is not recognized as the name of a cmdlet` | You ran the Linux/macOS command on Windows | Use the Windows installer |

Two more Windows-specific gotchas: **`Claude Code does not support 32-bit Windows`** usually means you opened "Windows PowerShell (x86)" from the Start menu — check with `[Environment]::Is64BitOperatingSystem`; and on **Windows PowerShell 5.1**, the installer downloads through the system proxy, so the proxy also has to be set under **Settings > Network & internet > Proxy**, not only in the shell. The other message, `Claude Code on Windows requires either Git for Windows (for bash) or PowerShell`, means neither shell was found on PATH (PowerShell lives in `C:\Windows\System32\WindowsPowerShell\v1.0\`).

## Pointing Windows Claude Code at a relay

Once `claude` runs, the relay setup is the same three variables as on macOS or Linux — only the way you persist them differs.

**PowerShell, current window only:**

```powershell
$env:ANTHROPIC_BASE_URL = "https://api.poixe.com"
$env:ANTHROPIC_AUTH_TOKEN = "sk-your-poixe-token"
claude --model claude-sonnet-5-5
```

**Persist for new terminals (PowerShell):**

```powershell
setx ANTHROPIC_BASE_URL "https://api.poixe.com"
setx ANTHROPIC_AUTH_TOKEN "sk-your-poixe-token"
```

**Or keep them in the user settings file**, `%USERPROFILE%\.claude\settings.json`, using the `env` block:

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.poixe.com",
    "ANTHROPIC_AUTH_TOKEN": "sk-your-poixe-token"
  }
}
```

Pick one place — do not set the same variable in both `setx` and `settings.json`, because a shell variable and a settings key can resolve differently per variable.

Notes that save an hour of debugging:

- The **base URL is `https://api.poixe.com` with no `/v1`**. That is the Anthropic Messages endpoint; Claude Code appends `/v1/messages` itself. The OpenAI-compatible base `https://api.poixe.com/v1` is for OpenAI SDKs, not for `ANTHROPIC_BASE_URL`.
- `ANTHROPIC_AUTH_TOKEN` is sent as `Authorization: Bearer …`. `ANTHROPIC_API_KEY` is sent as `X-Api-Key` and, when set, overrides your subscription — in interactive mode Claude Code asks you to approve the key once. Use one of them, not both.
- On Poixe AI, every listed model is billed at the official price **times 0.8**, top-up starts at **$5**, and `GET https://api.poixe.com/v1/models` returned **186 model IDs** on 2026-12-22. `claude-sonnet-5-5` costs **$1.60/$8.00** per million tokens (input/output) after the discount.
- If you run Claude Code inside **WSL**, the PowerShell variables do nothing there: put `export ANTHROPIC_BASE_URL=…` in `~/.bashrc` inside the distro instead.

![Claude Code troubleshooting page section 'Wrong install command on Windows' with the PowerShell and CMD install errors and fixes](../../../assets/images/blog/claude-code-windows-setup-2.png)

*The official troubleshooting section that maps each Windows install error to the shell it came from.*

## Sources

- [Claude Code docs: Advanced setup (system requirements, Windows install, WSL comparison, Git Bash path)](https://code.claude.com/docs/en/setup)
- [Claude Code docs: Troubleshoot installation and login (Windows error table, 32-bit PowerShell, PowerShell 5.1 proxy)](https://code.claude.com/docs/en/troubleshoot-install)
- [Claude Code docs: Settings (settings.json locations and the `env` block)](https://code.claude.com/docs/en/settings)
- [Claude Code docs: Environment variables (`ANTHROPIC_BASE_URL`, `ANTHROPIC_AUTH_TOKEN`, `ANTHROPIC_API_KEY`)](https://code.claude.com/docs/en/env-vars)
- [Claude Code docs: Network configuration (proxy variables)](https://code.claude.com/docs/en/network-config)
- [Poixe AI model list](https://api.poixe.com/v1/models) and `https://backend.poixe.com/api/tool/price_v2` (queried 2026-12-22), [Poixe pricing](https://poixe.com/pricing)
