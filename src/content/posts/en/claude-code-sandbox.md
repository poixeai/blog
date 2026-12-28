---
title: "Claude Code sandbox: what Bash sandboxing blocks, how to turn it on, and the errors you'll hit"
pubDatetime: 2026-12-28T11:05:00Z
modDatetime: 2026-12-28T11:05:00Z
description: "Claude Code's Bash sandbox is opt-in, OS-level, and not a security boundary. What it wraps (Bash, PowerShell, Monitor), what it leaves outside (Read/Edit, hooks, MCP), the default write/network rules, setup on Linux with bubblewrap, and the fixes for the errors it prints."
tags: [claude-code, security, sandbox, setup]
draft: false
ogImage: "../../../assets/images/blog/claude-code-sandbox-cover.png"
---

![Claude Code docs: how permissions and sandboxing work together, with the touch comparison table](../../../assets/images/blog/claude-code-sandbox-cover.png)

*The docs' own example: both `touch` commands pass the permission check, and the sandbox blocks the one that writes to your home folder. Screenshot of code.claude.com/docs/en/sandboxing, captured 2026-12-28.*

Search "Claude Code sandbox" and you get the same three questions in a loop: does it exist, how do I turn it on, and why did my build fail with `Read-only file system`. All three are answered in the docs, spread across five pages. Here is the short version.

Bash sandboxing is an operating-system fence around the shell commands Claude runs: Seatbelt on macOS, bubblewrap plus socat on Linux and WSL2. It is **off by default**, and Anthropic says plainly that it **is not a security boundary** — anyone who can choose the commands Claude runs can ask for an unsandboxed retry. It stops accidents, not attackers.

## What the sandbox covers — and what it leaves outside

Sandboxing applies to three tools: **Bash**, **PowerShell** (if you enable it) and **Monitor**. The programs those commands start inherit the same limits, and subagents run in the same sandbox.

Everything else runs with your normal access:

- Built-in Read, Edit and Write tools — your permission rules and permission mode decide, not the sandbox
- WebFetch and WebSearch, computer use, and the git commands Claude Code runs itself (worktrees, for example)
- Command hooks, local MCP servers, plugin LSP servers and monitors, mods, your status line command and the `apiKeyHelper` script
- Sandbox-excluded commands, unsandboxed retries, commands you type after `!`, and anything Claude runs when the sandbox fails to start

That last list is why the docs keep repeating "not a security boundary". If you want isolation, put Claude Code in a container or VM.

## What a sandboxed command can touch by default

| Resource | Default reach |
| --- | --- |
| Writes | Working directories, a temp folder at `$TMPDIR`, plus a few other folders from the settings reference |
| Reads | Most files you can read, including `~/.npmrc` and `~/.kube/config` — a short list of credential paths is hidden |
| Env vars | Claude Code's environment, including secrets you exported such as `GITHUB_TOKEN` |
| Network | Only hosts on your allowed list, which starts empty |

Credentials hidden by default (Claude Code v2.1.341+): `~/.ssh` except `known_hosts`, `allowed_signers` and up to 100 `*.pub` files; `~/.aws`; `~/.config/gcloud`; `~/.azure`; `~/.okta`; `~/.vault-token`; `~/.terraform.d/credentials.tfrc.json` and `~/.terraformrc`; `~/.gnupg`; and Claude Code's own sign-in token files.

Four caveats matter. npm, GitHub CLI, Git-over-HTTPS, Docker and Kubernetes credentials stay readable because everyday commands need them. Environment variables, the macOS Keychain and API keys stored in `~/.claude.json` are not covered. Claude's Read tool ignores all of this — add a deny rule such as `Read(~/.aws/**)` if you want that blocked too. And the hidden list goes away entirely if you disable filesystem isolation, start Claude Code inside one of those folders, or set `CLAUDE_CODE_SUBPROCESS_ENV_SCRUB=1` on Linux and WSL2.

## Turn it on

On Linux and WSL2, install the two helpers the Linux sandbox uses, then restart Claude Code:

```bash
sudo apt-get install bubblewrap socat
```

Windows has no native sandbox; run Claude Code in WSL2. On macOS there is nothing to install.

Then type `/sandbox` and pick a mode on the **Mode** tab. There are three entries: **Sandbox commands, with regular permissions** (the default — your permission rules still decide what runs), **Sandbox commands, with auto-allow**, and **No sandbox**. A project-level choice is saved to `.claude/settings.local.json`. To turn sandboxing on everywhere, put this in `~/.claude/settings.json`:

```json
{
  "sandbox": {
    "enabled": true
  }
}
```

The docs' sanity check is two commands in Manual permission mode: `touch ~/sandbox-probe` and `curl --noproxy '*' https://example.com`. The first should fail with `Read-only file system` on Linux/WSL2 or `Operation not permitted` on macOS, the second with `Could not resolve host`. If the file appears, delete it, then open `/sandbox` — when something is missing the panel only shows a **Dependencies** tab listing what to install. `/status` shows a `Sandbox not running` line with the reason on v2.1.327+.

## Auto-allow is not auto mode

Two similarly named features get mixed up constantly. **Auto-allow** is a *sandbox* mode: it approves most sandboxed Bash commands so you see fewer prompts. **Auto mode** is a *permission* mode where a classifier reviews actions. From v2.1.345 they no longer stack — auto-allow does not approve commands in auto mode, while earlier versions could skip the classifier.

Even with auto-allow on, Claude Code still asks about some sandboxed commands: anything matching a Bash deny rule, anything matching an ask rule such as `Bash(git push *)`, a top-level `rm` on a protected path, commands that set a variable first like `FOO=bar npm test`, and shell commands in plan mode or auto mode.

## The settings worth knowing

| Setting in `~/.claude/settings.json` | Effect |
| --- | --- |
| `sandbox.filesystem.allowWrite` | Extra folders commands may write to (create them first on Linux — folders must exist or writes fail) |
| `sandbox.network.allowedDomains` | Hosts to allow ahead of time, e.g. `example.com` or `*.example.com` |
| `sandbox.network.strictAllowlist` | Refuse unlisted hosts with no prompt |
| `sandbox.credentials` | Deny specific files or env vars, e.g. `{"files":[{"path":"~/.npmrc","mode":"deny"}]}` |
| `sandbox.excludedCommands` | Patterns such as `docker compose *` that run with no limits |
| `sandbox.allowUnsandboxedCommands: false` | Strict sandbox mode: no unsandboxed retries |
| `sandbox.failIfUnavailable` | Refuse to start when sandboxing can't initialize |
| `sandbox.enableWeakerNestedSandbox` | Lets bubblewrap run inside an unprivileged container |

Keep allowed folders off your `$PATH` and away from `~/.bashrc` — a command could write a script there that later runs outside the sandbox. Allow narrow hosts, not `github.com`. And remember that a pattern allowed through `excludedCommands` runs at full user privilege, so Claude can edit a script and then run it unsandboxed.

## Errors you'll hit, and the docs' fix

![Claude Code docs: Find your error table mapping sandbox symptoms to fixes](../../../assets/images/blog/claude-code-sandbox-2.png)

*The troubleshooting page maps every symptom to a one-line fix. Screenshot of code.claude.com/docs/en/sandbox-troubleshooting, captured 2026-12-28.*

| Symptom | Fix |
| --- | --- |
| `Read-only file system`, `Device or resource busy`, `Operation not permitted` on a write | Add the folder to `allowWrite`, and create it first |
| `CONNECT tunnel failed, response 403` or `Connection blocked by network allowlist` | Allow that host in `allowedDomains` |
| `Could not resolve host`, `Network is unreachable` from ssh, dig, a DB client | Datagram-based clients ignore the proxy — run that program unsandboxed |
| `Permission denied (publickey)` from a sandboxed git command | Check SSH access; `~/.ssh` is hidden except `known_hosts` and public keys |
| `gpg: signing failed: No secret key` | Commit outside the sandbox or excluded the command |
| `docker` commands fail | Exclude `docker *` |
| `jest` hangs | watchman is incompatible — run `jest --no-watchman` |
| Ubuntu AppArmor stops bubblewrap (`setting up uid map: Permission denied`) | Add an AppArmor profile for `/usr/bin/bwrap`, or `sysctl -w kernel.apparmor_restrict_unprivileged_userns=0` |
| `Can't mount proc on /newroot/proc` | Enable the weaker nested sandbox |
| `Sandboxing is disabled for the rest of this session` | Sandboxing failed mid-session — restart Claude Code |

## Where a relay fits in

None of this touches your model traffic. Sandboxing runs locally in the client and only limits shell commands it invokes; the API endpoint is a separate setting. Point Claude Code at a relay and the sandbox, permission rules and hooks behave exactly the same:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
```

Poixe AI serves the Anthropic Messages protocol at `https://api.poixe.com` (no `/v1`), lists 188 model IDs on `/v1/models` as of 2026-12-28, bills list prices at 0.8x, and tops up from $5. What it cannot do is isolate your machine for you — that remains a container, a VM, or `sandbox.enableWeakerNestedSandbox` on top of them.

## Sources

- [Claude Code — Bash sandboxing overview](https://code.claude.com/docs/en/sandboxing) — what it covers, the permission/sandbox order, "not a security boundary" warning (checked 2026-12-28)
- [Claude Code — Set up Bash sandboxing](https://code.claude.com/docs/en/sandbox-setup) — bubblewrap and socat, `/sandbox` modes, test commands, `allowWrite`, credential denies, excluded commands, strict mode
- [Claude Code — Bash sandboxing reference](https://code.claude.com/docs/en/sandbox-reference) — default access, hidden credential list, what runs outside, per-mode behaviour
- [Claude Code — Troubleshoot Bash sandboxing](https://code.claude.com/docs/en/sandbox-troubleshooting) — error-to-fix table, AppArmor profile, WSL2 notes
- [Claude Code — Permission modes](https://code.claude.com/docs/en/permission-modes) — auto mode classifier and how it interacts with sandboxing
- [Poixe AI — Base URL](https://docs.poixe.com/cn/api-reference/introduction/base-url) and `/v1/models` (188 IDs, 2026-12-28); pricing scale 0.8x and $5 minimum top-up from the Poixe pricing/docs pages
