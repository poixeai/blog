---
title: "Claude Code devcontainer setup: the Dev Container Feature, login, and auth that survives rebuilds"
pubDatetime: 2026-12-28T12:12:00Z
modDatetime: 2026-12-28T12:12:00Z
description: "Run Claude Code inside a Docker dev container: the official devcontainer feature, signing in without a browser, keeping ~/.claude across rebuilds with CLAUDE_CONFIG_DIR, pinning the CLI version, and the OAuth localhost error you will hit."
tags: [claude-code, devcontainer, docker, setup, enterprise]
draft: false
ogImage: "../../../assets/images/blog/claude-code-devcontainer-cover.png"
---

![Claude Code docs, Development containers: the devcontainer.json snippet with the Claude Code feature](../../../assets/images/blog/claude-code-devcontainer-cover.png)

*Claude Code's docs ship a Dev Container Feature instead of a base image. Screenshot of code.claude.com/docs/en/devcontainer, captured 2026-12-28.*

A dev container moves your toolchain into a container that your editor talks to, so `claude` runs inside the same image as your compiler, package manager and test runner. Claude Code supports it through a Dev Container Feature, not a special image — which is why the setup is three lines of JSON and the real work is signing in, keeping credentials across rebuilds, and deciding how much of the container you want to lock down.

## Add Claude Code with the Dev Container Feature

Save this as `.devcontainer/devcontainer.json`, or paste the `features` block into an existing one:

```json
{
  "image": "mcr.microsoft.com/devcontainers/base:ubuntu",
  "features": {
    "ghcr.io/anthropics/devcontainer-features/claude-code:1.0": {}
  }
}
```

Two details worth knowing before you rebuild:

- The `:1.0` tag pins the feature's **install script**, not the Claude Code release. The feature installs the latest CLI, and the CLI auto-updates itself inside the container by default.
- If the base image has no Node.js, the feature installs it. When that fails, the build stops with `Failed to install Node.js and npm`; add `"ghcr.io/devcontainers/features/node:1": {}` above the Claude Code feature and rebuild.

It works with anything that implements the Dev Containers spec — VS Code, GitHub Codespaces, JetBrains IDEs. VS Code and Codespaces also get the Claude Code extension; other editors ignore that part.

## Sign in inside the container

Open a terminal in the rebuilt container and run `claude`. On an Anthropic account you get a browser sign-in. If no browser opens, or the browser signs you in and then reports a `localhost` connection error, paste the login URL printed above the paste prompt into your browser, sign in there, and paste the code back. WSL2, SSH and container logins are covered in Anthropic's troubleshooting page.

On Bedrock, Google Cloud's Agent Platform or Microsoft Foundry, Claude Code reads your cloud credentials instead. Pass them as environment variables through `containerEnv`, a Codespaces secret, or workload identity — not by mounting `~/.ssh` or cloud credential files into the container.

### Using a relay inside the container

Pointing the container at an aggregator is the same three variables, set once in `containerEnv` so every session in the container sees them:

```json
"containerEnv": {
  "ANTHROPIC_BASE_URL": "https://api.poixe.com",
  "ANTHROPIC_API_KEY": "<your key>",
  "ANTHROPIC_MODEL": "claude-sonnet-5-6"
}
```

The base URL is the bare host with no `/v1` — Claude Code appends `/v1/messages` itself. Poixe bills listed models at 8 折 (20% off vendor list) from a prepaid balance with a $5 minimum top-up; `/v1/models` returned 188 IDs on 2026-12-28. Two container-specific notes: if you also run the docs' egress firewall, add `api.poixe.com` to its allowlist or every request dies at the proxy; and the main endpoint sits behind Cloudflare's hard 120-second timeout, so long agent turns are better sent to the bare-metal endpoints (`api-eu-central-1-dc8.poixe.com`, `api-eu-central-1-dc15.poixe.com`).

## Persist auth and settings across rebuilds

By default the container's home directory is thrown away on rebuild, so everyone signs in again after every dependency change. Claude Code keeps its token, user settings and session history in `~/.claude`, and keeps account details, personal MCP servers and per-project trust in a separate file, `~/.claude.json`.

Mount a named volume at `~/.claude` **and** set `CLAUDE_CONFIG_DIR` to the same path, so `.claude.json` lands inside the volume too:

```json
"mounts": [
  "source=claude-code-config,target=/home/node/.claude,type=volume"
],
"containerEnv": {
  "CLAUDE_CONFIG_DIR": "/home/node/.claude"
}
```

![Claude Code docs, Persist authentication and settings across rebuilds: volume mount and CLAUDE_CONFIG_DIR](../../../assets/images/blog/claude-code-devcontainer-2.png)

*The volume alone is not enough: without `CLAUDE_CONFIG_DIR`, `~/.claude.json` stays in the home directory and first-launch setup repeats. Screenshot of code.claude.com/docs/en/devcontainer, 2026-12-28.*

If the first-launch setup keeps coming back after each rebuild, that missing `CLAUDE_CONFIG_DIR` is usually why. To isolate state per repository instead of sharing one volume, use `source=claude-code-config-${devcontainerId}` — which is what Anthropic's own reference container does. In GitHub Codespaces, `~/.claude` survives a stop/start but is cleared on rebuild; store `ANTHROPIC_API_KEY` or a `CLAUDE_CODE_OAUTH_TOKEN` from `claude setup-token` as a Codespaces secret so it arrives as an environment variable.

## Pin the CLI version and push policy

The feature always installs the latest release, which is not what a locked-down team wants. To pin, skip the feature and install from your Dockerfile with `npm install -g @anthropic-ai/claude-code@X.Y.Z`, then set `DISABLE_AUTOUPDATER=1` in `containerEnv`. Add `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1` there to stop telemetry and error reporting — note that this also kills feature-flag fetching, so Remote Control stops working inside that container.

Because the image is identical on every machine, it is a convenient place to apply organization policy: copy `managed-settings.json` to `/etc/claude-code/managed-settings.json` in the Dockerfile, where Claude Code applies it at the highest precedence in its settings hierarchy. Remember that a Dockerfile in the repository can be edited by anyone with write access; for policy you want out of reach, deliver it through server-managed settings instead.

## Network egress and unattended runs

The reference container (`anthropics/claude-code/.devcontainer`) combines the CLI, a Zsh shell, persistent volumes and an `init-firewall.sh` that limits outbound traffic to the domains Claude Code needs. Running a firewall inside a container needs extra capabilities, so the reference adds `NET_ADMIN` and `NET_RAW` through `runArgs`. None of that is required by Claude Code; skip it if your network already enforces egress.

Once the container runs as a non-root user and confines command execution, you can pass `--dangerously-skip-permissions` for unattended work — the CLI refuses this flag when launched as root, so confirm `remoteUser` is not root. Skipping prompts means Claude can still rewrite any file in the bind-mounted workspace (which appears directly on your host) and reach whatever the network policy allows. Pair the flag with egress restrictions, or set `permissions.disableBypassPermissionsMode` to `"disable"` in managed settings so nobody can use it at all. Anthropic's own warning is blunt: with `--dangerously-skip-permissions`, a dev container does not stop a malicious repository from exfiltrating everything inside it, including the credentials in `~/.claude`.

## Sources

- Claude Code docs, Development containers — https://code.claude.com/docs/en/devcontainer
- Claude Code docs, Troubleshoot installation (OAuth login in WSL2, SSH, containers) — https://code.claude.com/docs/en/troubleshoot-install
- Claude Code docs, Settings and precedence — https://code.claude.com/docs/en/settings
- Claude Code docs, Deploy managed settings — https://code.claude.com/docs/en/managed-settings
- Anthropic reference dev container — https://github.com/anthropics/claude-code/tree/main/.devcontainer
- Poixe AI: https://poixe.com/pricing · docs https://docs.poixe.com · model list `GET https://api.poixe.com/v1/models` (188 IDs, queried 2026-12-28)
