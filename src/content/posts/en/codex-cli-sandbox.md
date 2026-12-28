---
title: "Codex CLI sandbox: sandbox_mode, approval_policy, and the bubblewrap errors on Ubuntu"
pubDatetime: 2026-12-28T11:09:00Z
modDatetime: 2026-12-28T11:09:00Z
description: "Codex CLI sandboxes commands by default: read-only, workspace-write or danger-full-access, enforced by Seatbelt on macOS, bwrap+seccomp on Linux, MXC on Windows. The config.toml keys, CLI flags, protected paths, Ubuntu 24.04 AppArmor fix and the `codex sandbox` test commands."
tags: [codex, security, sandbox, setup]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-sandbox-cover.png"
---

![Codex docs: Configure defaults section listing read-only, workspace-write and danger-full-access sandbox modes](../../../assets/images/blog/codex-cli-sandbox-cover.png)

*Codex's sandbox modes and approval policies, from learn.chatgpt.com/docs/sandboxing. Screenshot captured 2026-12-28.*

Claude Code's sandbox is opt-in; Codex CLI's is the default. On launch Codex detects whether the folder is a git repository and recommends **Auto** — `workspace-write` plus `on-request` approvals — for version-controlled folders, and `read-only` for everything else. That default is the whole design: the agent works inside a boundary without asking, and the approval flow only wakes up when it needs to step outside.

Here is what the sandbox actually enforces, how to configure it, and the one error that bites Linux users hardest.

## The three modes and two approval policies

| Mode | What the agent can do on its own |
| --- | --- |
| `read-only` | Inspect files; no edits, no commands without approval |
| `workspace-write` | Read, edit inside the workspace, run routine local commands — the low-friction default |
| `danger-full-access` | No filesystem or network boundary at all |

Approval policies: `on-request` means Codex asks when it needs to go beyond the sandbox; `never` means it doesn't stop to ask, but the sandbox still applies. `untrusted` is no longer a selectable value — configs that still use it need the migration note in the docs. "Full access" is the combination `sandbox_mode = "danger-full-access"` with `approval_policy = "never"`; the boring, lower-risk preset is `workspace-write` + `on-request`.

There is also `approvals_reviewer`, either `user` or `auto_review`, which routes eligible approval requests to a reviewer agent instead of to you. The reviewer looks for data exfiltration, credential probing, persistent security weakening and destructive actions; it denies critical-risk requests, and if it can't complete or interpret a review the action simply doesn't run. On GPT-6 Astra, Codex also runs asynchronous safety monitoring that can pause a task — in the CLI the task just ends, with no findings screen to resume from.

## What gets sandboxed, and what stays read-only inside the sandbox

The boundary applies to spawned commands rather than only to built-in file operations. Run `git`, a package manager or a test runner and those child processes inherit the same limits.

The workspace is the current directory plus temp directories like `/tmp`; `/status` prints the directories in scope. Even inside a writable root, a few paths stay read-only, recursively:

- `<writable_root>/.git` — including the resolved gitdir path when `.git` is a `gitdir:` pointer file
- `<writable_root>/.agents`
- `<writable_root>/.codex`
- `<writable_root>/.aws`

Those four cover the classic footgun where an agent rewrites its own instructions or credentials. They also mean a sandboxed `git commit` can fail if a rule writes into `.git` — worth knowing before you blame git.

## Which OS mechanism runs underneath

| Platform | Enforcement |
| --- | --- |
| macOS | Seatbelt via `sandbox-exec` with a profile matching the chosen `--sandbox` mode |
| Linux | `bwrap` plus `seccomp` |
| Windows | MXC (recommended) with `elevated` / `unelevated` legacy fallbacks |
| WSL2 | The Linux implementation; WSL1 was dropped in Codex 0.115 once `bwrap` replaced the old sandbox |
| IDE extension on Windows | Set `"chatgpt.runCodexInWindowsSubsystemForLinux": true` to keep the agent inside WSL2 |

On Windows, MXC needs Windows 11 24H2 (build 26100.9278) or 25H2 (26200.9278) or later. You can opt in with `[features] prefer_mxc = true` in `config.toml` and keep a permitted legacy mode in `windows.sandbox` as fallback; admins can block MXC entirely with `[windows] allow_mxc = false` in `requirements.toml`.

## Linux and WSL2: install bubblewrap first

```bash
sudo apt install bubblewrap     # Ubuntu / Debian
sudo dnf install bubblewrap     # Fedora
```

Codex uses the first `bwrap` executable on `PATH`. With none installed it falls back to a bundled helper, which needs unprivileged user namespace creation — installing the distro package is the reliable path. Either way Codex prints a startup warning when `bwrap` is missing or can't create the namespace.

Ubuntu 24.04 is where this goes wrong. Even with `bubblewrap` installed, Codex can still warn about user namespaces because AppArmor restricts them. Load the shipped profile:

```bash
sudo apt update
sudo apt install apparmor-profiles apparmor-utils
sudo install -m 0644 /usr/share/apparmor/extra-profiles/bwrap-userns-restrict /etc/apparmor.d/bwrap-userns-restrict
sudo apparmor_parser -r /etc/apparmor.d/bwrap-userns-restrict
```

Ubuntu 25.04 ships `bwrap-userns-restrict` in the `apparmor` package at `/etc/apparmor.d/bwrap-userns-restrict`, so it should just work. If the profile doesn't help, the documented last resort is `sudo sysctl -w kernel.apparmor_restrict_unprivileged_userns=0` — which weakens the restriction for every program until reboot.

## Network is off by default

In `workspace-write`, network access stays disabled until you enable it:

```toml
[sandbox_workspace_write]
network_access = true
```

Turning it on opens the network for every command. To constrain that traffic to a domain policy, enable the `network_proxy` feature — adding domain rules alone does not turn the proxy on. Commands you want to run outside the sandbox are expressed as rules (`allow`, `prompt`, `forbid` per command prefix), which is usually a better fit than widening `writable_roots`.

## config.toml, flags and profiles

![Codex docs: Common sandbox and approval combinations table with CLI flags and a config.toml example](../../../assets/images/blog/codex-cli-sandbox-2.png)

*The docs' preset table: Auto, read-only, read-only for CI, auto-review and the `--yolo` row. Screenshot of learn.chatgpt.com/docs/agent-approvals-security, captured 2026-12-28.*

```toml
# ~/.codex/config.toml
approval_policy = "on-request"
sandbox_mode    = "read-only"
allow_login_shell = false        # optional hardening for shell tools

# Optional: granular approval policy
# approval_policy = { granular = {
#   sandbox_approval = true,
#   rules = true,
#   mcp_elicitations = true,
#   request_permissions = false,
#   skill_approval = false
# } }
```

The same settings from the command line:

```bash
codex                                          # accept the detected default
codex --sandbox workspace-write --ask-for-approval on-request
codex -a never --sandbox read-only             # read-only, no prompts (CI)
codex exec --sandbox workspace-write           # non-interactive runs
```

`--dangerously-bypass-approvals-and-sandbox` (alias `--yolo`) removes both layers and is the reason you should keep a `read-only` profile around. Presets can live in `~/.codex/<name>.config.toml` and be selected with `codex --profile <name>`. Inside an interactive session, `/permissions` opens the permissions picker; the same mode preset also exists as `--sandbox workspace-write --ask-for-approval on-request -c approvals_reviewer=auto_review`.

## Test the sandbox without an agent

The docs describe a `codex sandbox <platform>` command (`macos`, `linux`, `windows`, with `--log-denials` and `--permissions-profile`), also reachable as `codex debug`, and Python/landlock aliases. On **Codex CLI 0.180.0** the syntax is different, and you find out the hard way: `codex sandbox linux pwd` panics with `Failed to execvp linux: No such file or directory`. In this version the command takes the program directly — `codex sandbox [OPTIONS] [COMMAND]...` — and `codex debug` only lists `models`, `app-server` and `prompt-input`.

Run against 0.180.0 on Ubuntu 26.04 (2026-12-28), the local sandbox behaves exactly as documented:

| Command | Output |
| --- | --- |
| `codex sandbox pwd` | Prints the working directory |
| `codex sandbox touch ~/codex-sandbox-probe` | `Read-only file system`; no file created, even with the distro `bwrap` at `/usr/bin/bwrap` |
| `codex sandbox ls /root` | `ls: cannot open directory '/root': Permission denied` |
| `codex sandbox curl https://example.com` | `Could not resolve host: example.com` (network off by default) |

That is a useful sanity check before filing a bug: writes outside the workspace, other users' directories and the network are all denied, and the process never starts.

## Containers change the answer

Run Codex in Docker and `bwrap` may fail outright because the container blocks the namespaces, setuid `bwrap` or `seccomp` calls it needs. The docs' guidance is not to fight it: let the container be the isolation boundary and run `codex --sandbox danger-full-access` inside it. The same applies to Dev Containers, but note the warning that a malicious project can exfiltrate anything inside the container — including Codex credentials — so use that pattern only on repositories you trust.

## A relay doesn't change any of this

The sandbox is enforced locally, on the machine running the CLI. Which endpoint the model calls go to is a completely separate setting, so pointing Codex at a relay leaves `sandbox_mode`, `approval_policy` and the protected-path list untouched:

```toml
# ~/.codex/config.toml
model = "gpt-6.2-sol"
model_provider = "poixe"

[model_providers.poixe]
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

Poixe AI exposes the OpenAI Responses protocol at `https://api.poixe.com/v1` (with the `/v1`), listed 188 model IDs on `/v1/models` on 2026-12-28, bills list prices at 0.8x and tops up from $5. The sandbox still stops a rogue `rm -rf ~`; it just has nothing to say about where the tokens are billed.

## Sources

- [Codex — Sandbox](https://learn.chatgpt.com/docs/sandboxing) — modes, approval policies, `approvals_reviewer`, bubblewrap setup and the Ubuntu AppArmor steps (checked 2026-12-28)
- [Codex — Agent approvals & security](https://learn.chatgpt.com/docs/agent-approvals-security) — protections in writable roots, `network_access`, flags table, `codex sandbox` commands, OS-level enforcement, Dev Containers
- [Codex — Windows sandbox](https://learn.chatgpt.com/docs/windows/windows-sandbox) — MXC, `elevated` / `unelevated`, `prefer_mxc`, build numbers
- [Codex — Auto-review](https://learn.chatgpt.com/docs/sandboxing/auto-review) — reviewer policy and failure behaviour
- [Codex — Configuration reference](https://learn.chatgpt.com/docs/config-file/config-reference) — `sandbox_mode`, `approval_policy`, `allowed_sandbox_modes`, `sandbox_workspace_write.*`
- [Poixe AI — Codex CLI setup](https://docs.poixe.com/cn/use-cases/code/codex-cli) and `/v1/models` (188 IDs, 2026-12-28); 0.8x pricing and $5 minimum top-up from Poixe pricing/docs
