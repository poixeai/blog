---
title: "Codex CLI update: how to upgrade, check your version, and fix a stuck install (December 2026)"
pubDatetime: 2026-12-27T11:15:00Z
modDatetime: 2026-12-27T11:15:00Z
description: "Codex CLI update in practice: the three official upgrade paths, the built-in codex update command, how to read codex --version, and what to do when the number does not change. Checked on 2026-12-27 with codex-cli 0.180.0."
tags: [codex-cli, codex, cli, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-update-cover.png"
---

![Codex CLI docs: Get started with Codex CLI, Step 1 Install Codex](../../../assets/images/blog/codex-cli-update-cover.png)

*OpenAI's Codex CLI docs, captured 2026-12-27. The macOS/Linux tab shows the same command under "Install Codex" and "Update Codex".*

Codex CLI ships fast. On 27 December 2026 the stable release is still **0.180.0** (tag `rust-v0.180.0`, published 23 December at 01:47 UTC), while the alpha channel is already at `0.181.0-alpha.29`, published the same morning. That is why "codex cli update" really means two questions: which channel am I on, and which update path matches how I installed it.

## Check the version first

```bash
codex --version
# codex-cli 0.180.0

npm view @openai/codex dist-tags
# latest: 0.180.0
# alpha: 0.181.0-alpha.29
```

Both commands were run on 2026-12-27. What each number means:

| Where you look | What it shows | Value on 2026-12-27 |
|---|---|---|
| `codex --version` | The binary you are actually running | `codex-cli 0.180.0` |
| GitHub latest release | Newest non-alpha tag | `rust-v0.180.0`, published 2026-12-23T01:47:07Z |
| npm `latest` tag | What `npm install -g @openai/codex` pulls | `0.180.0` |
| npm `alpha` tag | Pre-release channel | `0.181.0-alpha.29` (GitHub tag `rust-v0.181.0-alpha.29`, 2026-12-27T09:53Z) |

If `codex --version` is behind `latest`, nothing is broken — you just have not run the update command for your install method.

## The three official update paths

OpenAI's docs list four install methods and, neatly, the same command is used for install and update in three of them:

| Install method | Update command | Notes |
|---|---|---|
| Standalone installer (macOS/Linux) | `curl -fsSL https://chatgpt.com/codex/install.sh \| sh` | Same line as the install command |
| Standalone installer (Windows) | `powershell -ExecutionPolicy ByPass -c "irm https://chatgpt.com/codex/install.ps1 \| iex"` | Docs say to start from a new PowerShell window |
| npm | `npm install -g @openai/codex` | Re-runs the install; see below |
| Homebrew | `brew upgrade --cask codex` | Codex is a cask, so keep `--cask` (install is `brew install --cask codex`) |

Pick the one you installed with. Mixing them is the most common way to "update" and still see the old version, because the new binary lands in a different directory than the one your shell resolves first.

## The built-in `codex update` command

0.180.0 also has a self-update subcommand, which is the shortest path if you are on a normal release build:

```bash
codex update --help
# Update Codex to the latest version.
# If automatic updates are enabled, this also updates the managed background server.
# Restarting the server may interrupt active or queued work.
```

The CLI reference is blunt about the limits: it will "check for and apply a Codex CLI update when the installed release supports self-update. Debug builds print a message telling you to install a release build instead." So a source build or debug build gets a refusal instead of an upgrade — go back to the installer, npm or Homebrew in that case. The help text also warns that the managed background server is restarted along with the CLI, which can interrupt queued work.

![Codex CLI developer commands reference: the codex update entry](../../../assets/images/blog/codex-cli-update-2.png)

*The `codex update` entry in OpenAI's Codex CLI command reference, captured 2026-12-27.*

## What the update looks like on Linux

Here is the npm route, run on this machine on 2026-12-27:

```bash
npm install -g @openai/codex
# changed 2 packages in 2s
codex --version
# codex-cli 0.180.0
```

Two things to notice. The npm package pulls platform-specific binary packages, so a reinstall reports `changed 2 packages` even when the version does not move. And it does not short-circuit with "already up to date" — it reinstalls, which is fine, just slower than `codex update` when you are already current.

## When the version does not change

If you ran an update and `codex --version` still prints the old number, check these in order:

1. **More than one install.** `which -a codex` lists every copy on `PATH`. An npm global install and the standalone installer write to different directories; whichever comes first wins.
2. **A different Node version manager.** The npm global prefix belongs to one Node install. If you installed under a different Node than the one active in your shell, the update went to a directory that is not on `PATH`.
3. **A stale shell on Windows.** The docs explicitly say to open a new PowerShell window for the installer path.
4. **Run `codex doctor`.** It generates a local diagnostic report covering installation, configuration, authentication, runtime, Git, terminal, app-server and thread inventory health. Useful flags: `--summary` for grouped check rows, `--json` for a machine-readable report, and `--network-only` to run only the config, network environment, provider HTTP and Responses WebSocket checks.

If the version is current and you still feel like nothing changed, read the release notes: 0.180.0 added `--effort` to `codex exec` and `codex review`, plus `--verbosity`, `--reasoning-summary` and live progress for long MCP tasks. Those are detailed in our [0.180.0 release notes](/blog/en/codex-cli-0-180-0/).

## Updating a Codex CLI that points at a relay

An update replaces the CLI binary. It does not touch `~/.codex/config.toml` (or `$CODEX_HOME/config.toml` if you set that variable), so a custom provider block survives the upgrade:

```toml
model_provider = "codex"
model = "gpt-6.3-astra"
model_reasoning_effort = "high"
disable_response_storage = true

[model_providers.codex]
name = "codex"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

`GET https://api.poixe.com/v1/models` listed 188 model IDs on 2026-12-27. Poixe AI bills per token at 20% off list prices (8.0 折), with top-ups from $5 as of our 25 December check. One caveat that costs people an afternoon: on `/v1/responses` a bare model name is checked against an allowlist — 46 of 188 IDs returned 200 in our sweep, 98 returned a 400 about the provider and format, and `deepseek/` style prefixes unlock a few more. If Codex starts returning 400 after an update, that is the first thing to check; the full matrix is in [the Responses allowlist test](/blog/en/responses-api-model-allowlist-test/).

After updating, `codex doctor --network-only --summary` is the quickest way to confirm the new binary can still reach your provider over both HTTP and the Responses WebSocket.

## Sources

- Codex CLI docs, install and update commands: https://learn.chatgpt.com/docs/cli (captured 2026-12-27)
- Codex CLI command reference (`codex update`, `codex doctor`): https://learn.chatgpt.com/docs/developer-commands?surface=cli
- GitHub releases API, `openai/codex`: https://api.github.com/repos/openai/codex/releases/latest and `/releases` (queried 2026-12-27)
- npm registry dist-tags for `@openai/codex`: https://www.npmjs.com/package/@openai/codex (queried 2026-12-27)
- Poixe AI model list `https://api.poixe.com/v1/models`, pricing docs https://docs.poixe.com/cn/docs/models-pricing/pricing.md and https://poixe.com/pricing (queried 2026-12-27)
