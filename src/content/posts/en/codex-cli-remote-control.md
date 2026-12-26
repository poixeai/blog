---
title: "Codex CLI remote control: /rc, pairing codes and --remote, explained from OpenAI's docs (December 2026)"
pubDatetime: 2026-12-26T03:20:00Z
modDatetime: 2026-12-26T03:20:00Z
description: "Codex CLI 0.180.0 has three remote routes: codex remote-control pairs a phone through the ChatGPT app, codex app-server --listen plus codex --remote connects another terminal, SSH resumes a shared daemon. Commands, pairing JSON fields, pitfalls, and how it behaves with a third-party gateway."
tags: [codex-cli, coding-agents, remote-control, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-remote-control-cover.png"
---

![OpenAI's Codex CLI developer reference showing the codex remote-control entry](../../../assets/images/blog/codex-cli-remote-control-cover.png)

*OpenAI's Codex CLI developer reference, captured 26 December 2026: the `codex remote-control` entry, marked Experimental. Source: developers.openai.com.*

Codex CLI's changelog entry for 0.180.0 is dated 23 December 2026, and one of its quieter features is the one people keep searching for: controlling a session that is not on the machine in front of you. OpenAI supports three routes, all still labelled **Experimental** in the CLI reference, and they differ in what actually talks to OpenAI.

| Route | Command | Controlled from |
|---|---|---|
| ChatGPT app pairing | `codex remote-control` then `codex remote-control pair` | ChatGPT mobile or desktop app |
| Remote terminal | `codex app-server --listen ws://IP:PORT` + `codex --remote ws://host:port` | Another machine with Codex CLI |
| SSH + shared daemon | `ssh` then `codex resume`, or `codex agents --remote` | Any SSH client |

## 1. The phone route: codex remote-control

The reference describes the bare command as "ensure the local app-server daemon is running with remote-control support enabled", and the command overview puts it more plainly: run or manage remote control for the local app-server, or create a short-lived pairing code.

What each piece does, straight from the docs:

| Command | Behaviour |
|---|---|
| `codex remote-control` | Starts remote control through the managed background server when eligible; falls back to the foreground |
| `codex remote-control --no-daemon` | Forces the foreground. Only valid on the bare command, not with `start`, `stop` or `pair` |
| `codex remote-control start` / `stop` | Starts or stops the local app-server daemon with remote control enabled |
| `codex remote-control pair` | Once the daemon is running, creates and prints a short-lived manual pairing code |
| `codex remote-control pair --json` | Machine-readable: `pairingCode`, `manualPairingCode`, `environmentId`, `expiresAt` |
| `/rc` or `/remote` in the TUI | Opens the Remote control menu: enable or disable, and "Add device" shows the pairing code |

The `/rc` slash command landed in the Codex changelog on 9 December 2026 (PR #62121), so it is only in recent builds. Add `--json` to any `remote-control` command if you are wiring it into a script.

Pairing itself happens in the ChatGPT desktop app on the host machine. Per OpenAI's remote connections guide: open **Settings → Connections → Control this Mac or PC**, choose **Set up** or **Add**, approve remote access, then scan the QR code with your phone. The phone opens ChatGPT, you confirm the **same ChatGPT account and workspace**, and pass MFA, SSO or passkey if the workspace asks. The host then appears under **Codex** on iOS (older builds label it **Remote**).

Two details from that page that are easy to miss:

- Connections already used since **8 June 2026** stay paired. If a connection has not been used since then, update both apps and pair again.
- The docs carry a dedicated anchor titled **"Remote Control is off after you sign back in"** — signing back in can leave remote control disabled, so re-check the Connections panel before assuming the network is broken.

## 2. The remote terminal route: app-server and --remote

This one has nothing to do with ChatGPT accounts. Start a WebSocket listener with `codex app-server --listen ws://127.0.0.1:4500` and connect the TUI from anywhere with `codex --remote ws://host:port` (or `wss://`). Local Unix sockets work too: `--remote unix://` for the default socket, `--remote unix://PATH` for an explicit one.

Two flags worth knowing:

- `--remote-auth-token-env` when the server requires a bearer token for WebSocket authentication. Use it if the listener is reachable beyond localhost.
- `codex agents --remote` opens the command center on a shared server so you can browse chats and switch between agents; `--cd` sets the directory for new remote tasks.

Watch the interaction with the global `--no-daemon` flag: the reference says it **cannot be combined with `--remote` or `codex agents`**, and `codex agents` does not support `--no-daemon` at all.

## 3. SSH, the boring fallback

If you only need to check on a long run, SSH plus the shared background server is the least experimental path: `codex remote-control start` leaves the daemon up, then an SSH session can attach with `codex resume` (a stable command in the reference) and pick up the previous conversation by ID. tmux still works and depends on none of this.

## Where a third-party gateway fits

Remote control lives in the CLI daemon, not in the model provider, so nothing here asks which `base_url` you use. Point Codex CLI at Poixe AI in `~/.codex/config.toml` as usual:

```toml
model_provider = "codex"
model = "gpt-5.2-codex"
model_reasoning_effort = "high"

[model_providers.codex]
name = "codex"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

With that config, the `--remote` route moves only your prompts and the model calls to whichever provider you configured; the session state stays on your machines. The ChatGPT-app pairing route is different: OpenAI documents it around matching ChatGPT accounts, workspaces and MFA, so a host and phone that only hold an API key — a Poixe key with no ChatGPT sign-in — have no step in that flow. For API-key-only setups, use `--remote` or SSH. Billing is unchanged either way: Poixe charges the official list price × 0.8 for most models (188 model IDs listed on 26 December 2026), and a remote session is still just tokens.

## Security notes

A paired device can send prompts and approve commands on the host, so treat it like a logged-in terminal. Two habits cover most of the risk: run `codex remote-control stop` when you are done with a pairing, and never expose `codex app-server --listen` on a public interface without `--remote-auth-token-env` — bind `127.0.0.1` and tunnel over SSH or a private network such as Tailscale.

## Sources

- [Codex CLI reference (developer commands, `codex remote-control`, `--remote`)](https://developers.openai.com/codex/cli/reference)
- [Codex remote connections (ChatGPT app pairing, Settings → Connections)](https://developers.openai.com/codex/remote-connections)
- [ChatGPT & Codex changelog (December 2026, `/rc` in PR #62121)](https://developers.openai.com/codex/changelog)
- [Poixe AI docs (Codex CLI setup)](https://docs.poixe.com/)
- [Poixe AI models and pricing](https://poixe.com/pricing)
