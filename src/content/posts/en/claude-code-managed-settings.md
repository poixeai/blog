---
title: "Claude Code managed settings: managed-settings.json paths, precedence, and why a policy isn't applying"
pubDatetime: 2026-12-28T12:14:00Z
modDatetime: 2026-12-28T12:14:00Z
description: "Where managed-settings.json lives on macOS, Linux and Windows, the four delivery mechanisms and how they merge, the /status line that proves a policy loaded, and the fail-closed keys that stop Claude Code from starting."
tags: [claude-code, managed-settings, enterprise, setup, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-managed-settings-cover.png"
---

![Claude Code docs, Deploy managed settings: the delivery mechanism comparison table](../../../assets/images/blog/claude-code-managed-settings-cover.png)

*Four ways to get policy onto a machine, and when Claude Code reads each one. Screenshot of code.claude.com/docs/en/managed-settings, captured 2026-12-28.*

If you administer Claude Code for a team, `managed-settings.json` is the one settings file developers cannot override. It uses the same JSON shape as `settings.json`, sits above every other level of the settings stack, and is the only place a few keys take effect at all. The confusion usually starts after the file is deployed: a developer says the policy isn't applying, and the cause is either the path, the source ranking, or an invalid entry that was silently dropped.

## What managed settings override

Settings precedence, highest first:

| Level | Where it lives |
| --- | --- |
| Managed | `managed-settings.json`, MDM policy, server-managed settings |
| Command line | `--model`, flags |
| Project local | `.claude/settings.local.json` |
| Shared project | `.claude/settings.json` |
| User | `~/.claude/settings.json` |

Nothing in a developer's own files or `--settings` overrides a managed key. The exceptions run the other way: for a few security-sensitive keys, Claude Code honours a *stricter* value from a lower level over the managed one.

## Paths per OS

| OS | Location |
| --- | --- |
| macOS | `/Library/Application Support/ClaudeCode/managed-settings.json` |
| Linux and WSL | `/etc/claude-code/managed-settings.json` |
| Windows | `C:\Program Files\ClaudeCode\managed-settings.json` |

The legacy Windows path `C:\ProgramData\ClaudeCode\managed-settings.json` is not read. The same system directory can also hold `managed-settings.d/*.json` and `managed-mcp.json`, and any of them can be a symlink — Claude Code follows it, and only warns in `/status` and `claude doctor` when the target sits outside the system directory.

![Claude Code docs, Deploy a managed settings file: the managed-settings.json example and per-OS paths](../../../assets/images/blog/claude-code-managed-settings-2.png)

*The example file from Anthropic's docs and the three paths it has to be copied to. Screenshot of code.claude.com/docs/en/managed-settings, 2026-12-28.*

A minimal example that blocks secrets from being read and removes bypass mode:

```json
{
  "permissions": {
    "deny": ["Read(./.env)", "Read(./secrets/**)"],
    "disableBypassPermissionsMode": "disable"
  },
  "allowManagedPermissionRulesOnly": true
}
```

`Read` rules alone don't stop scripts or MCP servers from opening those files, which is why the docs pair them with a managed MCP allowlist.

## Four delivery mechanisms

| Mechanism | When Claude Code reads it | Pick it when |
| --- | --- | --- |
| Server-managed settings | Fetched at startup, polled hourly | One place to change policy for a claude.ai org |
| MDM or OS policy (Jamf, Intune, Group Policy) | Read at startup, checked every 30 minutes | You already manage devices |
| File-based `managed-settings.json` | Read at startup, reloaded on file change | Linux hosts, no MDM, images you build |
| Windows `HKCU` registry | Read at startup, checked every 30 minutes | You can't write `HKLM` |

Where they land matters: macOS uses the `com.anthropic.claudecode` managed preferences domain; Windows uses a `REG_SZ` or `REG_EXPAND_SZ` value named `Settings` under `HKLM\SOFTWARE\Policies\ClaudeCode` (or `HKCU` for the fallback). Starter templates for Jamf, Iru, Intune and Group Policy live in Anthropic's `examples/mdm` directory.

When several teams own parts of one policy, split it into `managed-settings.d/`. Claude Code merges `managed-settings.json` first, then every `*.json` in that directory alphabetically, so numeric prefixes control order. Single values: the later file wins. Lists such as `permissions.deny`: the two union with duplicates removed. Nested blocks like `env` or `sandbox`: merged key by key. `extraKnownMarketplaces`, `managedMcpServers` and `modelPicker`: a later entry of the same name replaces the earlier one whole.

## When two managed sources disagree

Sources rank: remote settings first, then MDM/OS policy, then managed settings files, then the user-writable `HKCU` registry. By default `managedSourcesBehavior` is `"first-wins"` — Claude Code uses the highest-ranked source that sets at least one policy key and ignores the rest, without a warning. Set it to `"merge"` (Claude Code v2.1.242+) to apply every admin source: higher-ranked values win, lists union, locks take the strictest value.

## Confirming a policy actually loaded

Run `/status` in the CLI and read the `Setting sources` line. A working deployment shows `Enterprise managed settings` with the source in parentheses:

- `(remote)` — server-managed settings from claude.ai or a gateway
- `(plist)` or `(HKLM)` — MDM or OS policy
- `(file)`, `(drop-ins)`, `(file + drop-ins)` — the file, the drop-in directory, or both
- `(HKCU)` — the Windows fallback
- `(helper)` — a `policyHelper` script supplied the settings

Two more lines explain what went wrong: `Skipped sources` lists sources that reached the machine but lost to a higher-ranked one, and `Partly applied sources` appears when the developer is signed in to an Enterprise Admin Console org. `claude doctor` lists every invalid entry with its source and field.

## Why a policy isn't applying

Invalid entries are dropped one at a time with a warning (interactive startup dialog, stderr summary for `-p` runs, or `claude doctor`). A file that isn't valid JSON, or whose top level isn't an object, is worse: Claude Code **refuses to start** and prints an error naming the source.

Some keys fail closed rather than dropping. If a single-value lock such as `allowManagedPermissionRulesOnly`, `disableAutoMode` or `skipDangerousModePermissionPrompt` holds an unreadable value, it reads as the restrictive value until fixed (Claude Code v2.1.282+). Invalid allowlists fail the same direction: `allowedMcpServers` is enforced as an empty list, `availableModels` leaves only the Default model, and a bad `allowedProviders` refuses *every* provider so Claude Code won't start at all. An unreadable file that the OS denies (root-only, for instance) lets sessions start without those policies and records the failure; any other read error exits at startup.

## Where managed settings stop, and the relay angle

Managed settings bind Claude Code only — a developer calling the API through another tool is outside them. A local administrator can edit the file or registry value itself, which is the reason MDM exists and why profiles get redeployed on a schedule. With `allowManagedPermissionRulesOnly`, developers can still add `WebFetch(domain:...)` allow rules unless you also set `sandbox.network.allowManagedDomainsOnly`.

For teams that route Claude Code through a gateway rather than Anthropic directly, two managed keys decide it. `allowedProviders` (Claude Code v2.1.285+) lists the providers a machine may use, and `"customEndpoint"` is admitted **only** for the exact `ANTHROPIC_BASE_URL` value pinned in a managed `env` block. So a sanctioned relay is expressed as a pin:

```json
{
  "env": { "ANTHROPIC_BASE_URL": "https://api.poixe.com" },
  "allowedProviders": ["customEndpoint"]
}
```

The flip side is the trap: with that list deployed, a developer pointing Claude Code at any other base URL is refused at startup, at login, and on the next API contact — including a personal relay. And an admin who pins a key inside managed `env` is storing a credential in a world-readable file; `apiKeyHelper` exists for that, running a command and sending its output as both the `X-Api-Key` and `Authorization: Bearer` headers. On Poixe, `ANTHROPIC_BASE_URL` is the bare host with no `/v1`; billing is 8 折 (20% off vendor list) with a $5 minimum top-up, and `/v1/models` returned 188 IDs on 2026-12-28. One last gotcha from the same page: telemetry is on by default even behind a custom `ANTHROPIC_BASE_URL`, and `DISABLE_TELEMETRY` delivered through the managed `env` block turns it off without prompting anyone.

## Sources

- Claude Code docs, Deploy managed settings — https://code.claude.com/docs/en/managed-settings
- Claude Code docs, Settings and precedence — https://code.claude.com/docs/en/settings
- Claude Code docs, Settings reference (`allowedProviders`, `env`, `apiKeyHelper`) — https://code.claude.com/docs/en/settings-reference
- Claude Code docs, Server-managed settings — https://code.claude.com/docs/en/server-managed-settings
- MDM templates — https://github.com/anthropics/claude-code/tree/main/examples/mdm
- Poixe AI: https://poixe.com/pricing · docs https://docs.poixe.com · model list `GET https://api.poixe.com/v1/models` (188 IDs, queried 2026-12-28)
