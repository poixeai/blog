---
title: "Dify 1.21.1 Claude Code plugin: build Dify apps from Claude Code or Codex with difyctl (install, sign-in, MCP OAuth)"
pubDatetime: 2026-12-25T18:10:00Z
modDatetime: 2026-12-25T18:10:00Z
description: "Dify 1.21.1 ships a beta plugin that installs difyctl, signs in to your workspace and builds, tests and publishes Workflow or Chatflow apps from Claude Code or Codex. Here are the install commands, the sign-in flow, per-agent MCP OAuth scoping, and the breaking changes self-hosted users hit on upgrade."
tags: [dify, claude-code, codex, mcp, openapi, self-hosted]
draft: false
ogImage: "../../../assets/images/blog/dify-1-21-1-agent-plugin-cover.png"
---

![Dify 1.21.1 GitHub release page](../../../assets/images/blog/dify-1-21-1-agent-plugin-cover.png)

*[Dify 1.21.1](https://github.com/langgenius/dify/releases/tag/1.21.1) on GitHub, published December 25, 2026: the release headline is building and testing apps from Claude Code or Codex.*

Dify 1.21.1 landed on December 25, 2026 (04:20 UTC). It is not a model-feature release — it is an integration release, and the part worth your time is a beta plugin that lets Claude Code or Codex install `difyctl`, sign in to your workspace, and build / test / publish a Workflow or Chatflow app without opening the console. The same release adds per-agent permissions for MCP clients and a canvas editing mode called Point and Talk.

## What the plugin gives you

The plugin lives in the Dify repo at `connectors/agent-plugin` and drives [`difyctl`](https://github.com/langgenius/dify/tree/main/cli), Dify's official CLI, over the server's official API. Five slash commands:

![The agent-plugin README in the Dify 1.21.1 tree](../../../assets/images/blog/dify-1-21-1-agent-plugin-2.png)

*The plugin's README: `/dify:setup`, `/dify:new-app <description>`, `/dify:connect-app`, `/dify:doctor` and `/dify:logout`.*

| Command | What it does |
|---|---|
| `/dify:setup` | Installs the tested `difyctl`, checks your server, opens a browser approval to sign in, picks a workspace |
| `/dify:new-app <description>` | Drafts a spec, asks for what's missing, builds the app, runs draft tests, asks before publishing, then hands you the web link |
| `/dify:connect-app` | Exposes a published Dify app to Claude Code as a tool through the app's built-in MCP server |
| `/dify:doctor` | One report: difyctl, server, sign-in, workspace, models, what to fix |
| `/dify:logout` | Signs out, including the `difyctl` in your terminal (they share one sign-in) |

Writing files for each app (`spec.md`, `plan.md`, `app.yml`) go to a `difyctl/<app-slug>/` folder in your current directory, so the agent's plan sits in your repo rather than only in a chat window.

## Install

Inside Claude Code:

```text
/plugin marketplace add langgenius/dify --sparse .claude-plugin
/plugin install dify@dify-plugins
/reload-plugins
```

Or from a shell: `claude plugin marketplace add langgenius/dify --sparse .claude-plugin`, then `claude plugin install dify@dify-plugins`. Keep `--sparse` — without it the whole Dify repository is cloned.

Codex:

```bash
codex plugin marketplace add langgenius/dify --sparse .agents/plugins
codex plugin add dify@dify-plugins
codex plugin list
```

Claude Code does not update third-party marketplaces on its own; `claude plugin marketplace update dify-plugins` then `claude plugin update dify@dify-plugins`, or turn on auto-update for `dify-plugins` in `/plugin`. Codex checks for new versions by itself. The plugin version tracks the release whose `difyctl` it installs — `1.21.1+1` is a post-release fix.

Requirements, straight from the README: Claude Code or Codex running **on your own computer** (a cloud session runs in a remote sandbox and cannot see your difyctl, sign-in or Dify instance), Python 3.8+, and a Dify with the official API — Dify Cloud, self-hosted 1.20 or later, or 1.19 with `OPENAPI_ENABLED=true`. The binary lands in `~/.local/bin` (`%LOCALAPPDATA%\difyctl\bin` on Windows).

## Sign-in, CI, and where the token lives

You approve a device code in the browser once. Tokens stay in the OS keychain managed by `difyctl`; on a Linux box without a DBus session, keychain storage wouldn't survive logout, so difyctl falls back to `tokens.yml` in its config folder (`~/.config/difyctl/`). For CI or a headless machine, skip login entirely:

```bash
export DIFY_SERVER=https://dify.example.com
export DIFY_TOKEN=<personal access token from the Dify Account page>
```

If you use `DIFY_CONFIG_DIR`, pass it on every call. A standalone `difyctl login` needs `--server` — there is no default server.

## MCP OAuth: choosing what each agent can do

Before 1.21.1, connecting an MCP client to `/openapi/v1/mcp` was all-or-nothing. Dify MCP servers now share an OAuth sign-in flow under **Account → Agent access via MCP**, where you review signed-in agents, disconnect one, and grant read-only or read-write access to the current workspace or all workspaces you belong to. Your own permissions still apply, and secret-exposing operations such as DSL export require read-write.

Self-hosted knobs added with it: `OAUTH_REFRESH_TOKEN_IDLE_DAYS` (default 30, range 1–365), `OAUTH_DYNAMIC_CLIENT_REGISTRATION_ENABLED` (off also blocks previously registered dynamic clients), `OAUTH_CLIENT_REGISTRATION_RATE_LIMIT_PER_IP_PER_HOUR` / `..._PER_HOUR` (20 / 400), `DEVICE_FLOW_RATE_LIMIT_PER_IP_PER_HOUR` (60), `OAUTH_CLIENT_METADATA_ALLOWED_HOSTS`, and token cleanup settings. MCP sign-in depends on `OPENAPI_ENABLED`, `ENABLE_OAUTH_BEARER` and `OPENAPI_MCP_ENABLED` (all on by default); behind a reverse proxy you must route `/openapi/` plus the `/.well-known/oauth-protected-resource` and `/.well-known/oauth-authorization-server` prefixes to the API. The bundled nginx already does.

## Breaking changes self-hosted users will hit

- **Web is now a Vite SPA** (React Router v8 + Hono). Custom Web deployments must replace Next.js / vinext launch scripts with `pnpm -C web run build` and `pnpm -C web run start`, keep `NEXT_PUBLIC_*` (including `NEXT_PUBLIC_BASE_PATH`), and resolve `${VAR}` references in `.env*` yourself — the production server reads them literally.
- **Upgrade resume workers first and roll them back last.** Graphon 0.10.0 writes v4 checkpoints when a run pauses; workers on 1.21.0 cannot read v4, so drain old consumers before an upgraded component saves a pause.
- **KnowledgeFS Compose profiles are gone** from Community Edition (`knowledge-fs`, `knowledge-fs-celery`, `knowledge-fs-unstructured`). Standard Knowledge Bases and Unstructured stay.
- **Published-run OpenAPI streams** no longer include node, loop and iteration inputs/outputs or token usage, nor annotation replies; `stop_task` returns 404 for a missing or foreign reply; `invite_url` can be null.
- Six Alembic revisions (head `b7e4c9a21f58` → `f4073687493a`), plugin daemon `0.6.17-local`, and `transformers>=5.25.0` for CVE-2026-145808 / CVE-2026-80047. A `hiredis` 3.5.0 bump fixes a Redis RESP3 memory leak in long-running Celery workers.

The other headline feature is **Point and Talk**: pick the sparkles icon in a Workflow or Chatflow, click a node or empty canvas, type or hold to speak, and the draft is rewritten in place with Undo. Self-hosted installs can hide it with `WORKFLOW_POINT_AND_TALK_ENABLED=false`.

## Where a relay fits

`/dify:new-app` builds against "real models from the workspace", so the workspace's model provider has to exist before you let an agent build anything. For a relay like Poixe AI, that means Dify's **OpenAI-API-compatible** plugin: `https://api.poixe.com/v1` for LLMs (the bare host for embedding, rerank, STT and TTS, because Dify appends the version itself), the exact hyphenated model ID from `/v1/models` (188 IDs as of December 25, 2026), 8 折 (20% off) on list prices and a $5 minimum top-up. Two things from our earlier [Dify setup guide](/blog/posts/en/dify-openai-compatible/) still apply: set the model context size (the default 4096 truncates long prompts) and keep requests under the 120-second CDN timeout on the main endpoint. Set the **Default Models** (system reasoning, embedding) too — an empty default breaks the matching node.

## Sources

- Dify 1.21.1 release notes — https://github.com/langgenius/dify/releases/tag/1.21.1 (published 2026-12-25T04:20:58Z)
- Agent plugin README (Dify for Claude Code and Codex) — https://github.com/langgenius/dify/blob/1.21.1/connectors/agent-plugin/README.md
- difyctl CLI README — https://github.com/langgenius/dify/blob/1.21.1/cli/README.md
- Dify release 1.21.0 (upgrade path) — https://github.com/langgenius/dify/releases/tag/1.21.0
- Poixe AI model list — https://api.poixe.com/v1/models
- Poixe AI Docs, Base URL — https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe AI pricing — https://poixe.com/pricing
