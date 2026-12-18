---
title: "Claude Code 2.1.352: /code-review --stack, one-parameter MCP rules and a January 5 proxy path change"
pubDatetime: 2026-12-18T10:06:00Z
modDatetime: 2026-12-18T10:06:00Z
description: "Claude Code v2.1.352 shipped on December 17, 2026: /code-review --stack reviews a whole branch stack, MCP permission rules can now match a single parameter, /fast reaches Google Cloud models, and proxy rules need to cover /v1/messages before January 5, 2027."
tags: [claude-code, release-notes, mcp, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-2-1-352-cover.png"
---

![GitHub release page for Claude Code v2.1.352](../../../assets/images/blog/claude-code-2-1-352-cover.png)

*The v2.1.352 release on GitHub, published 2026-12-17 18:35 UTC. Source: github.com/anthropics/claude-code/releases.*

Anthropic published **Claude Code v2.1.352** on December 17, 2026 (18:35 UTC on the GitHub release), the fourth patch in two days after v2.1.349, v2.1.350 and v2.1.351. Most of the diff is bug fixes, but four items change day-to-day workflows — and one has a deadline attached: January 5, 2027.

## /code-review --stack reviews the whole stack

If you work in stacked branches — Graphite, git-town, or just your own pile of branches — `/code-review` used to take one range at a time. The new flag reviews the current branch plus every branch stacked on top of it in a single run, and groups the findings by branch:

```bash
/code-review --stack
/code-review --stack --comment
```

With `--comment`, each branch's findings go to that branch's own pull request instead of one combined comment. The `/code-review` docs describe the command as available on any plan, running inside your session and counting toward plan usage or API billing; `/review` is an alias.

![Claude Code docs page "Review locally with /code-review"](../../../assets/images/blog/claude-code-2-1-352-2.png)

*The /code-review docs page: the command runs in your session and counts toward plan usage or API billing. Source: code.claude.com, December 18, 2026.*

## MCP permission rules can match one parameter

Settings files could previously allow or deny an entire MCP tool, or a whole server with `mcp__<server>__*`. 2.1.352 adds deny and ask rules on a single parameter:

```json
{
  "permissions": {
    "ask": ["mcp__github__create_pull_request(repo:acme*)"]
  }
}
```

So "never let Claude open a PR outside the `acme` repos without asking" is now one line per repository pattern, instead of gating the whole `create_pull_request` tool.

One documentation wrinkle: the permissions page checked on December 18 still says settings files skip any `mcp__` rule that contains parentheses, and that per-parameter deny rules belong on `--disallowedTools`. The release note is newer than the doc. After upgrading, confirm the rule parsed by running `claude doctor` or by watching the invalid-settings dialog at session start.

## The January 5 proxy path change

This is the item to check against your network setup. From the release notes:

> Changed Pro, Max and Ultra sessions with custom certificate or TLS settings: some model requests now use paths under `/v1/messages/`. Proxy rules should match the `/v1/messages` prefix.
>
> Changed soon (January 5, 2027 or later): all paid subscriptions behind a proxy or custom CA will send some requests to paths under `/v1/messages/`.

If Claude Code sits behind a corporate proxy, a TLS-inspecting gateway, or an allowlist that matches exact URL paths, rules need to cover the whole `/v1/messages` prefix before that date. The API-key route is a different lane: pointing Claude Code at a relay is already a `/v1/messages` conversation. For Poixe AI the base URL is `https://api.poixe.com` (no `/v1` suffix on the Anthropic endpoint), and any middleware in front of it should pass the `/v1/messages` prefix unmodified.

## Smaller additions in 2.1.352

- `pluginRedirects` managed setting lets an organisation move users from a plugin to a vetted copy in its own marketplace, keeping the enabled state and non-secret options.
- `/diff` splits into tabs per repository when a session has several — for example one added with `/add-dir` — and works for sessions started in a folder that holds several repositories.
- `/fast` mode reaches Claude Models on Google Cloud (Anthropic-managed) for Opus 5.5 and the newest Fable, except in Claude Desktop; it falls back to standard speed if refused.
- `sandbox.network.allowLocalPorts` lets sandboxed macOS commands connect to specific localhost ports.
- `OTEL_LOG_TOOL_NAMES` logs MCP, skill and plugin names (without tool inputs) in OpenTelemetry events.
- The `/claude-api` skill now uses the Anthropic Rust SDK in Rust projects instead of suggesting cURL.
- A startup warning when `CLAUDE_CONFIG_DIR` starts with `~`, which is not expanded.

## Regressions fixed

Several fixes point back at the previous patches, so upgrading past them is worth it: 2.1.349 regressions where Claude in Chrome replaced a page you were filling in after `/compact` and where git commands re-asked for trust below a home-folder repository; a 2.1.348 `builtin: not found` message when `CLAUDE_CODE_SHELL` is a wrapper script; and a 2.1.333 prompt on simple `X=1; ls` commands. Also fixed: npm updates that left Claude Code unable to start after an interrupted download, `claude -p` results holding only the last part of the answer, and long sessions whose transcripts grew by gigabytes and resumed slowly.

## Sources

- Claude Code v2.1.352 release (published 2026-12-17 18:35 UTC): https://github.com/anthropics/claude-code/releases/tag/v2.1.352
- Claude Code CHANGELOG (2.1.352 entry, including the `/v1/messages` proxy note): https://github.com/anthropics/claude-code/blob/main/CHANGELOG.md
- Review locally with /code-review: https://code.claude.com/docs/en/code-review-local
- Permissions (MCP rules, parameter matching): https://code.claude.com/docs/en/permissions
- Poixe AI base URLs (Anthropic endpoint without `/v1`): https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI Claude Code setup: https://docs.poixe.com/cn/use-cases/code/claude-code
