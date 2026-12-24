---
title: "Claude Code settings.json: the 4 files, the 5-level precedence, and why your setting doesn't apply (December 2026)"
pubDatetime: 2026-12-24T15:10:00Z
modDatetime: 2026-12-24T15:10:00Z
description: "Claude Code reads settings from four JSON files and picks a winner by precedence: managed, --settings, project local, shared project, user. How the env block overrides a shell export, why a committed key waits for trust, and how to fix Settings Error and silently ignored keys."
tags: [claude-code, configuration, troubleshooting, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-settings-json-cover.png"
---

![Claude Code docs: the four settings files and who each one affects](../../../assets/images/blog/claude-code-settings-json-cover.png)

*Screenshot: code.claude.com/docs/en/settings, captured 2026-12-24. Four files, four scopes.*

Most "my Claude Code setting doesn't apply" reports come down to one of two things: the key was written to a file that can't set it, or a higher-precedence source already sets the same key. Claude Code documents both clearly, but the rules are spread across the settings page, the settings reference and the environment-variables page. Here is the short version, taken from the official docs on 2026-12-24.

## The four files (plus managed settings)

| Scope | File | Applies to |
|---|---|---|
| User | `~/.claude/settings.json` | You, every project on this machine |
| Shared project | `.claude/settings.json` | Everyone in the folder; commit it to git for teammates |
| Project local | `.claude/settings.local.json` | You, this project only; Claude Code keeps it out of git |
| Managed | `managed-settings.json`, MDM, console | Everyone your org deploys it to |

Installing Claude Code creates none of them. The user file appears the first time you save a `/config` option; the local file appears the first time you answer "Yes, and don't ask again" on a permission prompt. On Windows `~/.claude` means `%USERPROFILE%\.claude`, and `CLAUDE_CONFIG_DIR` moves the whole directory.

`~/.claude.json` is a fifth file Claude Code writes for itself (account details, MCP servers, per-project trust state, global config keys). Don't hand-edit it to change preferences.

## Precedence: highest wins, lists merge

Highest first: **managed → `--settings` (command line) → project local → shared project → user**. Nothing you write in your own files or pass with `--settings` overrides a managed key. A handful of security keys are special-cased the other way: for example a `true` for `disableClaudeAiConnectors` or `permissions.blockReadsOutsideWorkingDirectories` from any scope is honored even if managed settings set `false`.

List keys such as `permissions.allow` merge across files instead of replacing each other. Two exceptions: `fallbackModel` takes the whole value from the highest file that defines it, and `modelPicker` ignores project and local files entirely (requires v2.1.242+).

![Claude Code docs: settings precedence stack, five levels](../../../assets/images/blog/claude-code-settings-json-2.png)

*Screenshot: the precedence stack on the same docs page. Managed settings sit above the `--settings` flag, which sits above every file.*

## Environment variables are not a level

The `env` block inside a settings file is an ordinary key and follows the stack above. But a variable and its paired key are resolved per pair:

- `ANTHROPIC_MODEL` exported in your shell beats the `model` key from **any** file.
- `ANTHROPIC_DEFAULT_MODEL` applies only when no file sets `model`.
- A value in `env` overwrites the same variable exported in your shell in most sessions, because Claude Code writes `env` entries into the process environment. Desktop-app and self-hosted-runner launches are the exception.
- To cancel a shell export you can't remove, set it to `""` in `env`; Claude Code treats an empty value as unset for provider selection.
- Values are copied verbatim. `~` and `$HOME` are not expanded, so write absolute paths.
- Project and local settings only apply `env` after the workspace is trusted (in `-p` runs, immediately). They also cannot set some variables at all — `CLAUDE_CONFIG_DIR`, the `OTEL_*` exporter and content variables, and the `CLAUDE_CODE_OAUTH_*` sign-in variables among them; Claude Code drops them and logs a warning visible with `claude --debug`.
- The docs are explicit that credentials belong in `apiKeyHelper` (or `awsAuthRefresh`-style helpers), not in plaintext `env`, because `env` values reach every subprocess.

## Six reasons a setting doesn't apply

1. **A higher level sets the same key.** Check `/status` → `Setting sources`, then look at the project and local files before blaming your user file.
2. **The file can't set that value.** `permissions.defaultMode` values `auto` and `bypassPermissions` don't take effect from project or local settings (since v2.1.257; before that `bypassPermissions` worked from any file). Set them in user or managed settings, or pass `--permission-mode`.
3. **The committed key waits for trust.** `permissions.allow`, `permissions.additionalDirectories`, `extraKnownMarketplaces` and most `env` values in `.claude/settings.json` apply only after each teammate trusts the folder. `deny` and `ask` rules apply immediately.
4. **Local vs tracked.** An untracked `.claude/settings.local.json` gets its allow rules without the trust step. If the file is committed, the trust step applies to it too.
5. **The JSON is broken.** Settings files are strict JSON: a `//` comment or trailing comma is a syntax error. Interactive sessions show a **Settings Error** dialog; individual bad entries show a **Settings Warning** and the rest of the file still applies. A `-p` run shows no dialog — it prints what it skipped to stderr and continues.
6. **The key is read once at startup.** `model` and `effortLevel` don't pick up mid-session edits; use `/model` and `/effort`. Most other keys, including `permissions`, `hooks` and `apiKeyHelper`, reload live.

To see what Claude Code dropped, run `claude doctor`. Note also that `/model` saves your pick as the default for new sessions, while pressing `s` in the model picker switches for the current session only.

## Pointing settings.json at a relay

Poixe AI exposes an Anthropic-compatible endpoint at `https://api.poixe.com` with **no `/v1` suffix** for Anthropic-protocol clients; `/v1/models` listed 188 model IDs on 2026-12-24 and prices run at 20% off list (the example in Poixe's own pricing docs). A working user file:

```json
{
  "$schema": "https://json.schemastore.org/claude-code-settings.json",
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.poixe.com",
    "ANTHROPIC_MODEL": "claude-sonnet-5-5"
  },
  "permissions": {
    "allow": ["Bash(npm run lint)"],
    "deny": ["Read(./.env)"]
  }
}
```

Keep the API key out of a committed `.claude/settings.json` — put `ANTHROPIC_AUTH_TOKEN` or `ANTHROPIC_API_KEY` in your own user file, or generate it with `apiKeyHelper` so it never sits in JSON. If credentials are the problem rather than the file, the 401/403 behaviour is covered in [Claude Code 403 and "Please run /login"](https://poixeai.github.io/blog/posts/en/claude-code-403-please-run-login/) and [apiKeyHelper](https://poixeai.github.io/blog/posts/en/claude-code-apikeyhelper/).

One last scope trap: cloud sessions don't read your `~/.claude/settings.json` or `.claude/settings.local.json` at all, and a multi-repo cloud session reads only `enabledPlugins` and `extraKnownMarketplaces` from each repository's shared file.

## Sources

- Claude Code docs, Settings files and precedence: https://code.claude.com/docs/en/settings.md (accessed 2026-12-24)
- Claude Code docs, Environment variables: https://code.claude.com/docs/en/env-vars.md (accessed 2026-12-24)
- Claude Code docs, All settings (`env` key): https://code.claude.com/docs/en/settings-reference.md (accessed 2026-12-24)
- Poixe AI docs, 模型价格 (pricing, 8 折 example): https://docs.poixe.com/cn/docs/models-pricing/pricing.md (accessed 2026-12-24)
- Poixe AI `GET https://api.poixe.com/v1/models` → 188 IDs (2026-12-24)
