---
title: "Claude Code SSH sessions in Claude Desktop: setup, the remote machine checklist, and the 6 connection errors people hit"
pubDatetime: 2026-12-28T18:12:00Z
modDatetime: 2026-12-28T18:12:00Z
description: "Run Claude Code on a dev box or cloud VM from Claude Desktop over SSH: remote requirements (SFTP, 1 GB, no noexec), Add SSH connection steps, host key checking, what Desktop copies and doesn't, leaving a task running overnight, and the troubleshooting table for Connection failed, refused login, ProxyJump on Windows and proxy/CA errors."
tags: [claude-code, claude-desktop, ssh, setup, troubleshooting]
draft: false
ogImage: "../../../assets/images/blog/claude-code-desktop-ssh-cover.png"
---

![Claude Code docs: SSH sessions in Claude Desktop, with the remote machine requirements table](../../../assets/images/blog/claude-code-desktop-ssh-cover.png)

*The docs page for SSH sessions in Claude Desktop, captured 2026-12-29 — the requirements table is the part that decides whether "Connection failed" happens at all.*

Claude Desktop's Code tab can run Claude Code on a different machine entirely: you keep the app on your laptop, the session, tools and git all run on a dev box or cloud VM, and the task keeps going when you close the lid. It is documented as "SSH sessions in Claude Desktop", and unlike the WSL setup it works with any remote that `ssh` reaches.

## What the remote machine needs

| Component | Requirement |
| --- | --- |
| Platform | Linux, macOS or Windows, x86_64 or arm64, meeting the usual system requirements |
| SSH server | **SFTP enabled** — plain shell access is not enough |
| Home directory | About **1 GB free**, on a file system that is not mounted `noexec` |
| Shell | Whatever shell your account uses must actually execute commands sent over SSH |
| Network | The network access Claude Code needs; on Linux, proxies and CA certificates have to be set for SSH sessions (see the proxy section below) |

On first connect Desktop copies Claude Code and a helper program into `~/.claude/remote/` on the remote machine. A `ForceCommand` wrapper or command filter that rejects those commands is a common cause of setup failures.

## Connecting

1. **Code** tab → open the environment selector (tooltip reads **Runs on** or **Environment**) → **Add SSH connection**. If you don't see it, open the folder menu (first control under the prompt box) → **Environments**, or **Other machines** first.
2. **SSH host** accepts a `~/.ssh/config` name (`devbox`), a `user@hostname`, or an `ssh` command that only sets port, user or key file — `ssh -p 2222 -i ~/.ssh/id_ed25519 dev@build.example.com`. Anything else (`-J`, for example) belongs in a `Host` entry.
3. **Test connection**. Expect up to three dialogs: `Connect to SSH host?`, a first-time host-key confirmation, and a login prompt if your key needs a passphrase or OTP.
4. Save the connection, pick the remote folder, answer the workspace trust prompt, send your task.

### Check the host key before you trust it

Desktop and `ssh` both name the machine; get that machine's own fingerprint from someone who manages it, or on the box itself:

```bash
ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
```

Swap `ed25519` for `ecdsa` or `rsa` if that is what you were shown. If fingerprints differ — or you cannot check — do not connect.

### What Desktop does to your SSH setup

Desktop shells out to the `ssh` program on your computer (except in some Windows cases), so `Host` entries, keys, `ssh-agent`, certificates, Kerberos and jump hosts all apply. Two differences: Desktop turns **agent, port and X11 forwarding off**, and it **skips `RemoteCommand`** — which is why a `RemoteCommand` container login doesn't work and why port forwarding has to be done manually:

```bash
ssh -N -L 3000:localhost:3000 devbox
```

## What comes along and what you install yourself

Copied per session: most user-scope plugins, most plugins and skills from your Claude account, plus the arguments and `MCP_` environment variables of MCP servers listed in `claude_desktop_config.json` (the server commands themselves still have to exist on the remote). Connectors from your Claude account work while Desktop is connected.

Not copied — set up on the remote machine instead:

- `~/.claude/skills/`
- hooks and settings from `~/.claude/settings.json`, plus the hook scripts (paths too)
- MCP servers in `~/.claude.json` or a project's `.mcp.json`
- git credentials: agent forwarding is off, so `git push` needs its own credential on the box
- a Claude Code sign-in for anything on the remote that runs `claude` (only the SSH session itself is signed in by Desktop)

Plugin hooks often don't run at all: Desktop can drop a plugin's hooks when copying, for example when either machine is Windows. The warning reads `<plugin> runs without its hooks on <host>`; installing the plugin on the remote machine from the same marketplace fixes it, and the terminal there needs Claude Code on `PATH` first.

## Leaving a task running

Close the laptop and the task continues on the remote machine. It stops if the machine restarts, or if the box kills your processes when SSH ends — on Linux that is systemd-logind's `KillUserProcesses=yes`; with Microsoft's OpenSSH Server 9.5 on Windows, tasks survive disconnect.

The subtler failure is the sign-in on the remote expiring:

- **Six hours or less of work**: send your last message before you leave, then wait two minutes after Claude starts replying so Desktop can renew the sign-in.
- **Longer**: keep Desktop running and connected, computer awake with the lid open, and use a login that needs no password, passphrase or code for both the machine and any jump host.
- Desktop never shows how much sign-in time is left. For unmissable tasks, use a cloud session instead.

Before you disconnect, also: update Desktop (it can't always reconnect to a task that was running during an update), skip worktrees, save one machine's hostname rather than a cluster login node, and keep Desktop connected if the task starts workflows or calls connectors.

## The errors, and what they actually mean

![Claude Code docs: Error cards in a session table](../../../assets/images/blog/claude-code-desktop-ssh-2.png)

*The four in-session error cards and their fixes, captured 2026-12-29.*

- **`Host did not respond` / `Connection refused` / `SSH handshake failed`** — the connection never opened. Reproduce with `ssh -v -i ~/.ssh/id_ed25519 -p 2222 devbox` in a terminal (PowerShell on Windows — Desktop doesn't use the ssh in Git Bash or WSL). If `ssh` connects too, look at the "works in terminal" list below.
- **`SSH key not accepted` / `Check your username and SSH key`** — the host field doesn't match what you type after `ssh`; put the `user@hostname` or config name in **SSH host** and the `-i` key file in **SSH key (optional)**.
- **Timeouts, jump hosts** — Desktop's default ssh timeout is 30 seconds. Set `ConnectTimeout` in `~/.ssh/config`, above any `Host *` entry: over 90 seconds if you go through a jump host or `ProxyCommand`, more than the box's response time otherwise. Then restart Desktop. An MFA approval on the remote side still gets at most 75 seconds.
- **`Host key changed` / `verification failed`** — a rebuilt machine or something intercepting the connection. Compare fingerprints; to drop a stale key, `ssh-keygen -R "<name>" -f <file>` using the file from `ssh -v -S none` output.
- **`Incompatible SSH server` / `Claude may stop connecting`** — old key exchange, DSA key or cipher. Add `ecdh-sha2-nistp521` to `KexAlgorithms` in `sshd_config`, or generate an ECDSA key (`ssh-keygen -t ecdsa -b 384`) and stop signing in with the DSA one.
- **`Remote setup failed` with `[CLI_UNRESPONSIVE]` or `[LINE_NOT_RUN]`** — login worked, copying or starting Claude Code did not. Wait a minute for the first; the second means a command filter, wrapper or session recorder is swallowing Desktop's commands.

And the four in-session cards in the screenshot: `Session was interrupted` (send `continue` or Try again), `<host> doesn't have this conversation` (restore `~/.claude/projects/`), `Lost connection to Claude Code on <host>` (check the remote before hitting Continue here anyway, and don't run `claude --resume` there while its process may live), and `Couldn't access this folder` on a macOS remote — macOS blocks SSH logins from `~/Desktop`, `~/Documents` and `~/Downloads` until you move the project or an admin turns on **Allow full disk access for remote users**.

## When terminal ssh works but Desktop doesn't

The documented cases: `ProxyJump`, Kerberos and SSH certificates on Windows (Desktop fell back to its built-in client — reinstall from the Desktop page and get OpenSSH 9.4+); a `ProxyCommand` that depends on shell variables or AWS credentials not exported to Desktop's environment (export them in `~/.zshrc`, or give the program's full path, or pass `--profile` to `aws`); a `RemoteCommand` that enters a container (use `ProxyCommand ssh host docker exec -i box /usr/sbin/sshd -i` instead); port forwarding (do it yourself); and `No route to host` from a macOS remote reaching its local network (macOS 15.5+ local network privacy).

## API, proxy and CA errors on a relay

Two error cards are specific to the network path: `The connection from <host> to the API failed` and `Claude Code on <host> couldn't verify the API connection's certificate`. An SSH session doesn't load `/etc/profile`, `~/.profile`, `~/.bash_profile`, `~/.zprofile` or `~/.zshrc`, so proxy and CA variables set there never arrive. Put them in `~/.claude/settings.json` on the remote machine:

```json
{
  "env": {
    "HTTPS_PROXY": "http://proxy.example.com:8080",
    "NODE_EXTRA_CA_CERTS": "/etc/ssl/certs/example-ca.pem"
  }
}
```

This is also where a relay belongs. If the remote box should talk to Poixe rather than an Anthropic account, keep the same settings file and add `ANTHROPIC_BASE_URL=https://api.poixe.com` (Anthropic protocol, no `/v1`) and `ANTHROPIC_AUTH_TOKEN`. If it still fails, check `ssh devbox env` for a variable set elsewhere — a value in `~/.zshenv`, `/etc/environment` or `~/.bashrc` can take precedence over `settings.json` — then stop Desktop's helper process on the remote so new sessions pick up the change. Note that organizations running Desktop on a third-party provider have a separate SSH guide.

Logs are under **Help > Troubleshooting → Show Logs** (`ssh.log` inside the zip); read them before sending, they can contain hostnames from your environment.

## Sources

- Claude Code docs: SSH sessions in Claude Desktop — https://code.claude.com/docs/en/desktop-ssh
- Claude Code docs: Troubleshoot SSH sessions in Claude Desktop — https://code.claude.com/docs/en/desktop-ssh-troubleshooting
- Claude Code docs: Manage SSH sessions for your organization — https://code.claude.com/docs/en/desktop-ssh-admin
- Claude Code docs: Network configuration — https://code.claude.com/docs/en/network-config
- Poixe AI: https://poixe.com/pricing · docs https://docs.poixe.com · `GET https://api.poixe.com/v1/models` (188 IDs, queried 2026-12-29)
