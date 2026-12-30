---
title: "OpenCode 2.7.0 API changes: scripts can call opencode:///api from Code Mode, webfetch is gone, and opencode_api is a new permission (December 2026)"
pubDatetime: 2026-12-30T18:20:00Z
modDatetime: 2026-12-30T18:20:00Z
description: "OpenCode v2.7.0 shipped on December 29, 2026. Code Mode scripts can now call allowlisted OpenCode API routes with fetch(\"opencode:///api/...\"), guarded by a new opencode_api permission instead of shell rules; the standalone webfetch tool is removed and replaced by fetch() inside Code Mode. What breaks for custom agents, the config rules to add, and the four other changes worth knowing."
tags: [opencode, coding-agents, api-gateway, release]
draft: false
ogImage: "../../../assets/images/blog/opencode-2-7-0-api-permission-cover.png"
---

![OpenCode v2.7.0 GitHub release page showing the Code Mode API and opencode_api permission highlights](../../../assets/images/blog/opencode-2-7-0-api-permission-cover.png)

*The `anomalyco/opencode` v2.7.0 release page, captured 2026-12-31: the release was published 2026-12-29T08:51Z and is marked Latest.*

**OpenCode v2.7.0** went out on **December 29, 2026**, and it is mostly a release about the agent's own API surface. Code Mode scripts can now call allowlisted OpenCode API routes with `fetch("opencode:///api/...")`; the permission that guards those calls is a new action called `opencode_api`; and the old standalone `webfetch` tool was removed, with web fetching moved into `fetch()` inside Code Mode.

If you run OpenCode with default permissions, little changes. If you run locked-down custom agents or restrict `shell`, this release is a config migration.

## What changed, in one table

| Area | In 2.7.0 |
|---|---|
| OpenCode API from scripts | `fetch("opencode:///api/...")` inside Code Mode, allowlisted routes only |
| Permission for those calls | `opencode_api` (replaces `shell` rules for the `opencode api` CLI) |
| Built-in `plan` agent | Denies `opencode_api` by default |
| Web fetching | Standalone `webfetch` tool removed; `fetch()` in Code Mode, still gated by `webfetch` |
| `explore` agent | `execute` allowed by default |
| Experimental flags | `subagent_join`, `codemode_shell_timeout`, `opencode_api`, `compaction_jobs`, `litellm_gateways` are always on |
| Custom provider headers | Now override default auth and `content-type` headers |
| `opencode api` CLI | No trailing newline when stdout is not a TTY |

## The `opencode api` command it builds on

`opencode api` is not new — the CLI docs list it as "makes a request to the running server", with four documented forms:

```bash
opencode api GET /api/session
opencode api session.list --param limit=10
opencode api session.create --data '{"title": "New session"}'
opencode api GET /api/session -H "accept: application/json"
```

What 2.7.0 adds is a second way in: a Code Mode script asking the same server for data without spawning the CLI. The release notes say the allowlist that decides which routes are callable lives with the Code Mode implementation, and that approvals are remembered per route pattern, not as one blanket "allow the API" switch.

## The permission change, and the config that breaks

The 2.7.0 notes are precise about the migration:

- `opencode://` requests use **`opencode_api`** (example given: `POST /api/session`) **instead of `shell` rules for `opencode api`**. If you had written a `shell` rule like `opencode api *` to allow the CLI, it no longer covers the Code Mode path.
- Requests that target other directories are checked against **`external_directory`**.
- Saved approvals match the **specific route pattern**.
- The built-in `plan` agent **denies `opencode_api`** by default, so plan mode cannot call the API until you allow it.

The v2 permissions format is an ordered array where **the last matching rule wins**, and V2 renamed the V1 fields (`permission` → `permissions`, `bash` → `shell`, `task` → `subagent`). The shape from the docs:

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "permissions": [
    { "action": "shell", "resource": "*", "effect": "ask" },
    { "action": "opencode_api", "resource": "*", "effect": "ask" }
  ]
}
```

One caveat: as of 2026-12-31 the permissions documentation page still lists the built-in actions without `opencode_api` — the action name comes from the 2.7.0 release notes. Check `opencode api --help` or the release page before assuming a particular resource pattern matches; patterns are documented as whole-value wildcards (`*` and `?`).

![OpenCode permissions docs: v2 permissions array with action, resource and effect fields](../../../assets/images/blog/opencode-2-7-0-api-permission-2.png)

*The OpenCode permissions page, captured 2026-12-31: v2 uses `permissions` with ordered `action` / `resource` / `effect` rules, and warns that V1's `permission`, `bash` and `task` names no longer apply.*

## `webfetch` is gone — what that means for custom agents

This is the part most likely to bite. Before 2.7.0, `webfetch` was a standalone tool. Now fetching a URL happens through `fetch()` inside Code Mode, still gated by the `webfetch` permission. The upgrade note spells out the second-order effect: built-in `explore` now allows `execute` by default, but **custom agents that deny `execute` need to allow it to fetch URLs directly**.

So two checks after upgrading a custom agent: does it allow `execute` (needed for Code Mode at all), and does it allow `webfetch` for the URLs you expect it to reach.

## The flags you can stop setting

Five experimental flags graduated and are now unconditional: `subagent_join`, `codemode_shell_timeout`, `opencode_api`, `compaction_jobs`, `litellm_gateways`. Leftover `experimental.<flag>` entries in your config are ignored, and the release note warns that `false` opt-outs no longer apply. If you had disabled compaction jobs or the LiteLLM gateway integration by setting them to `false`, the behaviour comes back on upgrade — silence, not an error.

Two smaller things in the same release that are relevant if you use a relay: **custom provider and model `headers` now override default auth and `content-type` headers** (useful when a gateway wants its own header instead of `Authorization`), and OpenCode can now connect **multiple named LiteLLM gateways with separate sign-in and model catalogs**.

## How to upgrade

```bash
opencode --version          # confirm what you run today
opencode upgrade            # latest
opencode upgrade 2.7.0      # pin
```

`opencode upgrade` accepts a version and a package manager (`--method bun` is one documented example). The repo, `anomalyco/opencode`, showed **237,937 stars** on 2026-12-31, and 2.7.0 is the latest non-preview tag — the other recent tags are `cli-rs` previews.

## The catches

- **Plan mode loses the API path.** The built-in `plan` agent denies `opencode_api` by default; approving a call in plan mode now needs an explicit rule.
- **Shell rules no longer cover `opencode api`.** A read-only shell policy does not stop a script from calling the same routes through `opencode://`; add an `opencode_api` rule where you restrict `shell`.
- **Experimental opt-outs are ignored.** Anything you turned off with `experimental.*: false` is on again after the upgrade.
- **Preview line is separate.** `cli-rs` tags (preview.8, preview.9, preview.10) are not part of the 2.7.0 release and its notes do not cover them.
- **Project IDs changed.** Repos with mixed-case remotes on major hosts or userless SCP remotes now share one project ID; OpenCode moves sessions, automations, saved permissions and artifacts automatically, but a second machine that never upgrades will show a different project.

## Sources

- GitHub release, OpenCode v2.7.0 (published 2026-12-29T08:51:22Z, checked 2026-12-31): https://github.com/anomalyco/opencode/releases/tag/v2.7.0
- GitHub API, `anomalyco/opencode` repository metadata (237,937 stars, 2026-12-31): https://api.github.com/repos/anomalyco/opencode
- OpenCode docs, Permissions (v2 rules, actions, precedence; checked 2026-12-31): https://opencode.ai/docs/permissions/
- OpenCode docs, CLI commands (`opencode api`, `opencode upgrade`, `opencode service`; checked 2026-12-31): https://opencode.ai/docs/cli/commands/
- OpenCode docs, CLI overview (shared background server, `--standalone`, `--server`): https://opencode.ai/docs/cli/
- Poixe AI `/v1/models` (188 IDs, 2026-12-31) for the custom-provider route: https://api.poixe.com/v1/models
