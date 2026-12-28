---
title: "Codex CLI requirements.toml: where the admin file lives, what it enforces, and the gateway field it won't pin"
pubDatetime: 2026-12-28T13:12:00Z
modDatetime: 2026-12-28T13:12:00Z
description: "Codex requirements.toml locations on Linux, macOS and Windows, the four-layer precedence order, allowlists for approval policies and sandbox modes, deny_read and command rules, MDM delivery, and why model_provider isn't a managed requirement."
tags: [codex-cli, requirements-toml, enterprise, config, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/codex-requirements-toml-cover.png"
---

![Codex docs, Locations and precedence: the four requirements layers and their paths](../../../assets/images/blog/codex-requirements-toml-cover.png)

*Four requirement layers, lowest priority first. Screenshot of learn.chatgpt.com/docs/enterprise/managed-configuration, captured 2026-12-28.*

Codex splits administrative control in two: **requirements** constrain what a user or task may do, and **defaults** supply a starting value. `requirements.toml` is the requirements side, and unlike `config.toml` it is not something a developer can override. The two questions admins actually ask are where the file has to be written and which keys do anything — and both answers are spread across a managed-configuration guide and a config reference.

## Where the file goes

| Layer (low to high) | Path or channel |
| --- | --- |
| 1. System requirements | `/etc/codex/requirements.toml` on Unix (Linux and macOS); `%ProgramData%\OpenAI\Codex\requirements.toml` on Windows |
| 2. Agent Security bundle | Delivered in the cloud config bundle |
| 3. Legacy `managed_config.toml` fields | Reinterpreted as requirements by the local client |
| 4. macOS MDM | `com.openai.codex:requirements_toml_base64` |

A higher layer overrides ordinary scalar and list values, but tables merge by key, and rules, hooks and filesystem restrictions each have their own composition behaviour — the docs tell you to check the reference per field rather than assume. For backward compatibility, the supported local clients also reinterpret legacy `approval_policy`, `approvals_reviewer` and `sandbox_mode` from managed configuration as requirements; explicit allowlists belong in `requirements.toml`.

The older mechanism still exists: `managed_config.toml` at `/etc/codex/managed_config.toml` on Unix and `~/.codex/managed_config.toml` on Windows. It supplies managed *defaults* with a different startup precedence (managed layers override even CLI `--config key=value`), so a team that migrated half its settings can end up with defaults and requirements disagreeing.

## What `requirements.toml` can enforce

The list of security-sensitive settings an admin can constrain: approval policy, approvals reviewer, the Auto-review policy, sandbox mode, permission profiles, web search mode, managed hooks, which MCP servers a user may enable, and which plugin marketplace sources are allowed. Requirements also pin feature flags through a `[features]` table; omitted keys stay unconstrained.

Resolution is forgiving rather than fatal. When a value from `config.toml`, a profile file or a CLI override conflicts with an enforced rule, the local client falls back to a compatible value and notifies the user. An `mcp_servers` allowlist is stricter: a server is enabled only when both its name and its identity match an approved entry, otherwise the client disables it. An empty `mcp_servers` table disables every MCP server.

```toml
# Block --ask-for-approval never and --sandbox danger-full-access (including --yolo)
allowed_approval_policies = ["untrusted", "on-request"]
allowed_sandbox_modes = ["read-only", "workspace-write"]
```

Two details in that example bite. `untrusted` here preserves the stricter behaviour derived from `trust_level = "untrusted"` — the explicit `approval_policy = "untrusted"` setting is retired and has to be removed from user, project, profile and managed config. And for new deployments the docs point at `allowed_permission_profiles` plus a managed `default_permissions` instead, keeping `allowed_sandbox_modes` for legacy setups.

Web search has its own allowlist: `allowed_web_search_modes = ["cached"]` permits cached search and blocks live search even inside a `danger-full-access` session, while `[]` allows only `"disabled"`.

![Codex docs, Enforce deny-read requirements: the deny_read filesystem block](../../../assets/images/blog/codex-requirements-toml-2.png)

*deny_read takes absolute paths, globs, or `~`-relative paths — not `./`. Screenshot of learn.chatgpt.com/docs/enterprise/managed-configuration, 2026-12-28.*

## Filesystem, command and host rules

`[permissions.filesystem] deny_read` blocks reads of exact paths or globs — absolute, or relative to `$HOME` with `~`; relative paths starting with `./` are rejected. The side effect is bigger than it looks: when deny-read requirements exist, the local runtime refuses full-access permissions and keeps execution in a read-only or workspace sandbox so it can enforce them. On native Windows the rule applies to the direct file tools, not to shell subprocess reads.

`[rules] prefix_rules` adds command rules from the same file. Unlike `.rules`, a requirements rule must state a `decision`, and that decision must be `"prompt"` or `"forbidden"` — never `"allow"`. Rules merge with regular `.rules` files, most restrictive decision wins.

Per-host overrides use `[[remote_sandbox_config]]` with `hostname_patterns`: the first matching entry wins inside one source, matching is case-insensitive with `*` and `?`, and the docs are explicit that a host name is used for policy selection only, not as authenticated device proof.

Top-level switches worth knowing: `allow_local = false` disables local Codex sessions entirely, and `allow_remote_control` / `allow_appshots` turn off device remote control and Appshots.

## Delivery: MDM and cloud bundles

On macOS, MDM profiles in the `com.openai.codex` domain carry two base64-encoded TOML keys — `config_toml_base64` for managed defaults and `requirements_toml_base64` for requirements. Base64 has to be unwrapped, and the refresh only takes effect at the next client launch.

Cloud-managed requirements arrive when a user signs in to ChatGPT with a supported plan. The client first checks for a valid, identity-matched cache entry; on a miss it fetches the bundle with retries and writes a signed cache. If that fetch fails and no valid cache exists, the load returns an error rather than silently starting without the managed layer — a deliberate design choice, and one that can make a flaky network look like a broken client. Future policy changes reach the cache through a background refresh, so an already-running task may keep the old policy; some desktop settings need an app restart.

## The gateway trap

If your team routes Codex CLI through a relay such as Poixe, read the compatibility table before planning a `requirements.toml` rollout. It lists `model_provider` and `model_providers` as **not supported** in managed Local computer access with Work Cloud requirements or configuration, with the note that custom inference gateways and provider connections don't carry over through those fields. In practice the provider block stays in `config.toml` or a profile where the developer can edit it, while the file you can enforce governs approvals, sandboxing, network and MCP. The same page warns that support for a `requirements.toml` field "does not by itself establish API compatibility", and that requirements for Work cloud containers are a separate policy set.

What the managed file still buys you on shared machines is real: no `--yolo`, no full-access sandbox, no shell entry point without a prompt, no `.env` reads. Point Codex at Poixe with the base URL `https://api.poixe.com/v1`, and remember the CLI talks the Responses API, so check the model ID you pick supports it. Poixe bills at 8 折 against vendor list price with a $5 minimum top-up, and `GET https://api.poixe.com/v1/models` returned 188 model IDs on 2026-12-28.

## Sources

- OpenAI docs, Managed configuration — https://learn.chatgpt.com/docs/enterprise/managed-configuration
- OpenAI docs, Configuration reference (`requirements.toml`) — https://learn.chatgpt.com/docs/config-file/config-reference#requirementstoml
- OpenAI docs, Config basics — https://learn.chatgpt.com/docs/config-file/config-basic
- OpenAI docs, Agent approvals and security — https://learn.chatgpt.com/docs/agent-approvals-security
- Poixe AI: https://poixe.com/pricing · docs https://docs.poixe.com · model list `GET https://api.poixe.com/v1/models` (188 IDs, queried 2026-12-28)
