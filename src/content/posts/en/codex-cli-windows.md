---
title: "Codex CLI on Windows in 2026: native PowerShell install, the MXC sandbox, WSL 2 and the relay config that works"
pubDatetime: 2026-12-21T22:15:00Z
modDatetime: 2026-12-21T22:15:00Z
description: "Codex CLI runs natively on Windows now. Install from PowerShell, pick mxc / elevated / unelevated sandbox, know when WSL 2 is still better, and point config.toml at a relay with the /v1 base URL."
tags: [codex-cli, windows, api-gateway, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-windows-cover.png"
---

![Codex on Windows: OpenAI's Windows sandbox documentation page](../../../assets/images/blog/codex-cli-windows-cover.png)

*OpenAI's "Windows sandbox" docs page, captured 2026-12-22. Codex can run natively in PowerShell with a Windows sandbox instead of WSL or a VM. Source: learn.chatgpt.com/docs/windows/windows-sandbox.*

Codex CLI on Windows used to mean one thing: install WSL 2 first. That changed with the current docs. Codex can now run natively in PowerShell with its own Windows sandbox, and WSL is described as the option you pick when you need Linux tooling. The documentation moved too — `developers.openai.com/codex/...` now 308-redirects to `learn.chatgpt.com/docs/...`, so older bookmarks land on the new pages.

Here is the Windows path as of December 2026: install, sandbox mode, when WSL 2 is still better, and the relay config that avoids the usual `/v1` mistake.

## Three ways to install Codex CLI on Windows

| Method | Command | Needs |
|---|---|---|
| Standalone installer (PowerShell) | `powershell -ExecutionPolicy ByPass -c "irm https://chatgpt.com/codex/install.ps1 \| iex"` | Nothing extra |
| npm | `npm install -g @openai/codex` | Node.js on PATH |
| WSL 2 | `wsl --install`, then inside WSL: `curl -fsSL https://chatgpt.com/codex/install.sh \| sh` | WSL 2, a Linux distro |

Start the PowerShell installer from a fresh PowerShell window; running the same command updates Codex later. The latest stable release is **0.179.0** (tag `rust-v0.179.0`, published 2026-12-17T22:51:58Z), and that release specifically fixed Windows proxy DNS resolution and WSL clipboard images.

WSL 1 is no longer supported: starting with Codex **0.115** the Linux sandbox moved to `bubblewrap`, which needs WSL 2. If your repo lives under `/mnt/c/...`, the WSL docs suggest moving it to `~/code/...` — I/O is slower across the Windows mount, and symlinks and permissions get weird.

## The Windows sandbox: mxc, elevated, unelevated

Instead of wrapping commands in WSL, Codex enforces filesystem and network permissions in Windows itself. Three implementations exist, and you'll see them in logs and errors:

![The three Codex Windows sandbox implementations in the official docs](../../../assets/images/blog/codex-cli-windows-2.png)

*The three Windows sandbox implementations, from learn.chatgpt.com/docs/windows/windows-sandbox (captured 2026-12-22).*

- **`mxc`** — recommended. Uses Microsoft Execution Containers for native process isolation, with no administrator-approved setup, no extra Windows accounts and no local firewall rules. Microsoft ships MXC in Windows 11 24H2 (build 26100.9278) and 25H2 (build 26200.9278); it's rolling out, so check your build before assuming it's there.
- **`elevated`** — the preferred legacy fallback when MXC isn't available. It needs a one-time admin-approved setup (local users, firewall rules, policy changes) but commands inside the sandbox still run without admin rights.
- **`unelevated`** — last-resort fallback: a restricted token with ACL boundaries, weaker network isolation, and no deny-read paths.

The desktop app prefers MXC automatically on supported devices. For standalone CLI use you can force the same behavior in `%USERPROFILE%\.codex\config.toml`:

```toml
[features]
prefer_mxc = true
```

Or pin a legacy mode if MXC is blocked:

```toml
[windows]
sandbox = "elevated"   # or "unelevated"
```

To test MXC for one command without saving anything (Codex 0.162.0+):

```powershell
codex -c windows.sandbox=mxc sandbox --include-managed-config --permission-profile :workspace -- cmd.exe /d /c echo MXC_OK
```

You should see `MXC_OK` and exit code `0`.

## Native sandbox or WSL 2?

| Situation | Pick |
|---|---|
| Windows 11, standard repo on `C:\` or `D:\`, PowerShell workflow | Native + `mxc` |
| Need Linux tools, Docker-in-repo, or an existing WSL 2 dev setup | WSL 2 |
| Windows 10, heavily policy-managed laptop, legacy setup blocked | `elevated`, then `unelevated` if IT allows |
| Repo on a Windows mount but you run WSL | Move it to `~/code` first |

The docs' version matrix is blunt: Windows 11 is "recommended", a fully updated Windows 10 is "best effort" (1809 or newer, because Codex depends on modern console support such as ConPTY), and older Windows 10 builds are "not recommended".

## Pointing Codex CLI at a relay from Windows

This part is identical across operating systems except for the paths. Put the provider in `%USERPROFILE%\.codex\config.toml` (for example `C:\Users\you\.codex\config.toml`):

```toml
model_provider = "codex"
model = "gpt-5.2-codex"
model_reasoning_effort = "high"
disable_response_storage = true

[model_providers.codex]
name = "codex"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

Then set the key in PowerShell and never paste it into the file:

```powershell
$env:K_CODEX = "your-key"          # current session
setx K_CODEX "your-key"            # persists for new windows
```

Three details that break first runs on Windows too: the Relay base URL **includes `/v1`** (Claude Code's `ANTHROPIC_BASE_URL` does not), `wire_api = "responses"` is required, and `env_key` is the name of an environment variable, not the key. On Poixe, the same token also carries the free Codex bucket — `gpt-5.4` and `gpt-5.4-mini` at 20 req/min, 1,000 req/day, 200K tokens/min and 10M tokens/day, identical for free and topped-up accounts — alongside 186 listed models billed at 8.0 折 of official list price with a $5 minimum top-up (2026-12-22 check).

## Windows-specific errors people actually hit

- **`1385` in sandboxed commands.** Windows is denying the logon type the sandbox user needs. Codex created its users, but policy blocks them from launching commands. Ask IT about logon rights, or use `unelevated` while you wait.
- **"legacy sandbox setup failed".** Usually a declined UAC prompt, or a machine that blocks local user creation, firewall changes or the sandbox users' logon rights. Retry and approve; if it's a managed laptop, it's an IT question.
- **"Codex switched me to the unelevated sandbox".** Expected fallback when `elevated` setup isn't available — weaker network isolation, no deny-read paths.
- **IDE extension unresponsive.** Install the C++ workload or runtime the native dependencies need: `winget install --id Microsoft.VisualStudio.2022.BuildTools -e`, then restart VS Code fully.
- **Need diagnostics.** Collect `CODEX_HOME/.sandbox/sandbox.log` (and do not send anything from `CODEX_HOME/.sandbox-secrets/`).

## TL;DR

- Native PowerShell install is the default in the December 2026 docs; npm and WSL 2 remain supported.
- Sandbox order of preference: `mxc` → `elevated` → `unelevated`. MXC needs Windows 11 24H2/25H2 build 26100.9278 / 26200.9278 or newer.
- WSL 1 is out since Codex 0.115; keep repos in `~/code`, not `/mnt/c`.
- Relay config: base URL ends in `/v1`, `wire_api = "responses"`, key in an env var set with `$env:`/`setx`.
- Latest stable is 0.179.0 (2026-12-17), which fixed Windows proxy DNS.

## Sources

- Codex CLI install methods (macOS/Linux, Windows PowerShell, npm, Homebrew): https://learn.chatgpt.com/docs/codex/cli
- Windows sandbox — mxc / elevated / unelevated, MXC build numbers, version matrix, error 1385, log paths: https://learn.chatgpt.com/docs/windows/windows-sandbox
- WSL — WSL1 dropped at 0.115, `wsl --install`, install script, performance advice: https://learn.chatgpt.com/docs/windows/wsl
- Authentication and alternative model providers (`env_key`): https://learn.chatgpt.com/docs/auth
- Config file location (`~/.codex/config.toml`): https://learn.chatgpt.com/docs/config-file/config-basic
- Codex latest release 0.179.0, published 2026-12-17T22:51:58Z: https://api.github.com/repos/openai/codex/releases/latest
- Poixe AI model list (186 models, checked 2026-12-22): https://api.poixe.com/v1/models
- Poixe AI Codex free quota endpoint (checked 2026-12-22): https://backend.poixe.com/api/tool/cli2api_free_model_summaries
- Poixe AI pricing (8.0 折, $5 minimum top-up): https://poixe.com/pricing
- Poixe AI Codex setup docs: https://docs.poixe.com/en/use-cases/code/codex
