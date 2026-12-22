---
title: "OpenCode API key location in v2: keys moved from auth.json to SQLite — how to find, switch, rotate and export them (2026)"
pubDatetime: 2026-12-22T18:20:00Z
modDatetime: 2026-12-22T18:20:00Z
description: "OpenCode v2 no longer writes provider keys to ~/.local/share/opencode/auth.json. Credentials live in the server's SQLite database: find it with opencode debug paths db, list and switch accounts with opencode auth list/switch/logout, export with opencode auth export. Old auth.json files are imported once. Plus the config for pointing a custom Poixe AI provider at api.poixe.com/v1."
tags: [opencode, api-key, coding-agents, api-gateway, security]
draft: false
ogImage: "../../../assets/images/blog/opencode-api-key-storage-v2-cover.png"
---

![OpenCode CLI providers docs: /connect, opencode auth login, the four credential methods](../../../assets/images/blog/opencode-api-key-storage-v2-cover.png)

*Screenshot: opencode.ai/docs/cli/providers, captured 22 December 2026 (UTC). v2 connects providers through `/connect` in the TUI or `opencode auth login` on the CLI.*

If you followed an OpenCode guide from earlier this year, it told you to open `~/.local/share/opencode/auth.json` and edit the key by hand. In **OpenCode v2** that file is read once and no longer written: saved API keys and OAuth tokens now live in the server's **SQLite database**. The v2 docs say it plainly under *Storage* — legacy `auth.json` is imported during the database migration, new and updated credentials go to SQLite.

That change matters for three everyday jobs: finding out which key is actually active, rotating a key, and moving credentials to another machine.

## Where the key actually lives now

```bash
opencode debug paths db
```

The usual release path is `~/.local/share/opencode/opencode.db`. `XDG_DATA_HOME`, the release channel and `OPENCODE_DB` can move it. The docs are explicit that the database is not a configuration surface: do not edit it to manage credentials, use `/connect` or the `auth` commands.

![OpenCode docs, Storage section: saved API keys live in the server's SQLite database; legacy auth.json is only imported during migration](../../../assets/images/blog/opencode-api-key-storage-v2-2.png)

*Screenshot: the Storage section of the OpenCode v2 CLI providers docs (22 December 2026).*

## The four ways OpenCode gets a key

| Method | What it does |
|---|---|
| API key | Prompts for a secret and saves it as a provider account |
| OAuth | Browser URL, device code or authorization-code prompt; refreshes tokens where supported |
| Command | Runs a provider-supplied auth command and saves its stdout as the key |
| Environment | Reads a supported variable from the server process without saving anything |

## Add, list, switch, delete

```bash
opencode auth login                          # interactive provider picker
opencode auth login anthropic --method key   # skip the picker, ask for an API key
opencode auth list                           # every saved account, newest first
opencode auth switch anthropic work          # make "work" the active account
opencode auth logout anthropic work          # delete an account
```

Each successful login creates a saved **account**, and the newest one becomes active. `auth switch` and `auth logout` open pickers when you leave the argument out, but without an interactive terminal you must pass both the integration and the account's label or credential ID. In the TUI, `/connect` does the same add / activate / rename / delete. `opencode auth list --format json` is the one to pipe into scripts.

## Environment variables behave differently in v2

There is no longer a single process that inherits your shell exports by accident. For a one-off private server you pass the variable at start:

```bash
ANTHROPIC_API_KEY=sk-ant-... opencode --standalone
```

For the shared background server you set it in the service's managed environment — note the docs' warning that this stops a running service, and the next OpenCode command restarts it with the new value:

```bash
opencode service set env ANTHROPIC_API_KEY sk-ant-...
opencode auth list
```

Environment connections show up in `auth list` with type `environment`. They are **not accounts**: `auth logout` cannot remove one, you have to unset the variable (`opencode service unset env ANTHROPIC_API_KEY`). And when both exist for the same integration, a saved account takes precedence over the environment variable.

## Moving credentials to another machine

```bash
opencode auth export anthropic > credentials.json
opencode auth import credentials.json
```

The exported file contains secrets in plain text; the docs flag it, and so should your shell history.

## Rotating after a leak

Because the old `auth.json` was a plain file, "rotate a key" used to mean editing JSON. Now it means: `opencode auth login <integration> --method key` to add the new key as a new account, confirm with `opencode auth list` that it is the active one, then `opencode auth logout <integration> <old-label>` to remove the old account. Keys that a provider was **charged** for are the thing to watch: in October 2026 OpenCode disclosed a breach of a legacy Console system in which provider API keys saved by 1.4% of Console users (OpenAI, Anthropic, Google and others) were exposed, and some users reported usage they had not made. If you ever pasted a provider key into an OpenCode Console workspace, rotate it at the provider, not just in OpenCode.

## Pointing OpenCode v2 at Poixe AI

v2 replaced the v1 `provider` block with a top-level `providers` object. Put this in your project's `opencode.jsonc`, or in the global `~/.config/opencode/opencode.json`:

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "model": "poixe/deepseek-flash",
  "providers": {
    "poixe": {
      "name": "Poixe AI",
      "env": ["POIXE_API_KEY"],
      "package": "@opencode/ai/providers/openai-compatible",
      "settings": { "baseURL": "https://api.poixe.com/v1" },
      "models": {
        "deepseek-flash": { "name": "DeepSeek V4.1 Flash" },
        "claude-opus-5-6": { "name": "Claude Opus 5.6" },
        "claude-sonnet-5-6": { "name": "Claude Sonnet 5.6" },
        "gpt-6.3-astra": { "name": "GPT-6.3 Astra" }
      }
    }
  }
}
```

Then supply the key as an environment connection so it never lands in the config file:

```bash
opencode service set env POIXE_API_KEY <your-poixe-key>
opencode auth list
```

Three notes. First, `models` keys are the IDs OpenCode shows; if a gateway uses a different ID, set `modelID` to the upstream name. Second, a custom provider can skip the model list entirely with `"discovery": { "format": "openai" }`, which reads `/models` next to the base URL — Poixe publishes 188 IDs there, so it is the shorter route. Third, Poixe also speaks Anthropic Messages at `https://api.poixe.com` (no `/v1`); the docs list `@opencode/ai/providers/anthropic-compatible` as the runtime for that shape.

Prices on Poixe are the official list price at 8.0 折, $5 minimum top-up, 120-second request timeout, and the install for v2 is `curl -fsSL https://opencode.ai/v2/install | bash`.

## Sources

- OpenCode v2 docs, CLI providers (TUI, CLI, Methods, Environment, Accounts, Storage; read 23 Dec 2026): https://opencode.ai/docs/cli/providers/
- OpenCode v2 docs, Providers (custom provider, packages, discovery, modelID): https://opencode.ai/docs/providers/
- OpenCode v2 docs, Config (global and project config paths): https://opencode.ai/docs/config/
- OpenCode v2 docs, CLI commands (`auth` subcommands, export/import): https://opencode.ai/docs/cli/commands/
- The Hacker News, OpenCode Console breach (Oct 2026): https://thehackernews.com/2026/10/opencode-console-breach-may-have.html
- Poixe AI model list and pricing (snapshot 23 Dec 2026): https://api.poixe.com/v1/models · https://poixe.com/pricing · https://docs.poixe.com
