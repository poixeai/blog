---
title: "Codex CLI MCP servers: config.toml examples, codex mcp add, and fixes (2026)"
pubDatetime: 2026-12-19T09:08:00Z
modDatetime: 2026-12-19T09:08:00Z
description: "Connect MCP servers to Codex CLI: codex mcp add, mcp_servers blocks in config.toml for stdio and HTTP servers, env_vars, OAuth login, timeouts, and the fields that stop a server from starting."
tags: [codex, mcp, coding-agents, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-mcp-cover.png"
---

![Codex CLI MCP documentation page (captured 2026-12-19)](../../../assets/images/blog/codex-cli-mcp-cover.png)

*OpenAI's Codex MCP documentation page, captured 2026-12-19, showing the request path from ChatGPT/Codex through an MCP server to an external system.*

Codex CLI is OpenAI's open-source terminal coding agent. Out of the box it reads your repo and runs commands; with MCP (Model Context Protocol) servers it can also query docs, Figma files, Sentry issues, browsers and anything else someone wrapped as an MCP server. The ChatGPT desktop app, Codex CLI and the IDE extension share one MCP configuration, so you set it up once in `config.toml`.

This guide covers the two ways to add a server, the config fields worth knowing, and how to pair MCP with a custom model provider such as Poixe AI.

## What you need

| Item | Value |
|---|---|
| Codex CLI | `npm install -g @openai/codex` |
| Global config | `~/.codex/config.toml` |
| Project config | `.codex/config.toml` (trusted projects only) |
| Protocol support | OpenAI Responses; Poixe takes it at `https://api.poixe.com/v1` |
| Poixe terms (2026-12-19) | 186 models on `/v1/models`, ~106 free, official price × 0.8, $5 min top-up |

## Two ways to add an MCP server

![How an MCP request works: Codex asks an MCP server, which queries the external system](../../../assets/images/blog/codex-cli-mcp-2.webp)

*OpenAI's diagram of an MCP request: the agent calls the MCP server, the server talks to the outside system and returns the result.*

### 1. From the CLI

```bash
codex mcp add context7 -- npx -y @upstash/context7-mcp
codex mcp list
codex mcp --help
```

Context7 is a free MCP server that serves up-to-date library documentation — a handy first test because it needs no account. Pass secrets with `--env KEY=VALUE`. Inside the Codex TUI, `/mcp` lists your active servers.

For OAuth servers, run `codex mcp login <server-name>`. On a machine without a local browser, add `--no-browser`, open the printed URL, and paste the full redirect URL back into the terminal even if the callback page fails to load.

### 2. From config.toml

Each server gets an `[mcp_servers.<name>]` table. A stdio server is a command Codex launches:

```toml filename="~/.codex/config.toml"
[mcp_servers.context7]
command = "npx"
args = ["-y", "@upstash/context7-mcp"]
env_vars = ["LOCAL_TOKEN"]

[mcp_servers.context7.env]
MY_ENV_VAR = "MY_ENV_VALUE"
```

A Streamable HTTP server is a URL:

```toml filename="~/.codex/config.toml"
[mcp_servers.figma]
url = "https://mcp.figma.com/mcp"
bearer_token_env_var = "FIGMA_OAUTH_TOKEN"
http_headers = { "X-Figma-Region" = "us-east-1" }
```

## Fields that matter

| Field | Applies to | Notes |
|---|---|---|
| `command` | stdio | Required. The command that starts the server |
| `args` | stdio | Arguments passed to the command |
| `env` | stdio | Inline environment variables for the server |
| `env_vars` | stdio | Names of variables from Codex's own environment to forward |
| `cwd` | stdio | Working directory the server starts in |
| `url` | HTTP | Required. Server address |
| `auth` | HTTP | `oauth` (default) or `chatgpt` for trusted first-party servers |
| `bearer_token_env_var` | HTTP | Env var name whose value is sent as a bearer token |
| `http_headers` / `env_http_headers` | HTTP | Static headers, or headers filled from env vars |
| `startup_timeout_sec` | both | Default `10` |
| `tool_timeout_sec` | both | Default `60` |
| `enabled` | both | `false` disables a server without deleting it |
| `required` | both | Fail startup if this enabled server is not ready |
| `enabled_tools` / `disabled_tools` | both | Allow list, then deny list applied after it |
| `default_tools_approval_mode` | both | `auto`, `prompt`, `writes` or `approve` |
| `tools.<tool>.output_token_limit` | both | Per-tool output token budget |

## Running MCP with a custom provider

MCP configuration lives in the same `config.toml` as the model provider, so a Poixe setup looks like this:

```toml filename="~/.codex/config.toml"
model_provider = "poixe"
model = "gpt-5.2-codex"
model_reasoning_effort = "high"

[model_providers.poixe]
name = "poixe"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"

[mcp_servers.context7]
command = "npx"
args = ["-y", "@upstash/context7-mcp"]
```

The key stays in your shell (`export K_CODEX="..."`), not in the file. The MCP servers talk to their own endpoints directly; only the model traffic goes through the gateway.

## Troubleshooting

- **Server cannot see my token.** A stdio server only receives variables you list in `env` or `env_vars`. Codex does not forward your whole environment.
- **Server not ready at startup.** Raise `startup_timeout_sec` (default 10 s) for slow tools like `npx` downloading on first run. Set `required = true` only when you want Codex to fail fast instead of starting without the server.
- **Optional servers slow every thread.** `mcp_optional_startup_grace_ms` defaults to `1000`; optional stdio servers can be started lazily on first tool call (`features.mcp_lazy_stdio_startup`). Set the grace to `0` to wait up to each server's own timeout instead.
- **Tool call hangs.** `tool_timeout_sec` defaults to 60 seconds. Slow browsers and long-running searches need more, or a per-tool limit via `tools.<tool>.approval_mode` / output limits.
- **OAuth callback mismatch.** Register the exact callback URL that `codex mcp add` prints. With a pre-registered client, pass `--oauth-client-id` (and `--oauth-client-secret` via env var); Codex stores the callback in `[mcp_servers.<name>.oauth]`. Set `mcp_oauth_callback_url` or `mcp_oauth_callback_port` for fixed or proxied port rules.
- **Project-scoped servers ignored.** `.codex/config.toml` is only loaded for projects you have marked trusted.
- **Too many tools in context.** Use `disabled_tools` after `enabled_tools`, or lower `output_token_limit` for noisy tools like browser drivers.

## Sources

- OpenAI Codex docs: Model Context Protocol — https://developers.openai.com/codex/mcp
- OpenAI Codex docs: Configuration Reference — https://developers.openai.com/codex/config-reference
- OpenAI Codex docs: Config basics — https://developers.openai.com/codex/config-basic
- Context7 MCP server — https://github.com/upstash/context7
- Poixe AI model list and pricing — https://api.poixe.com/v1/models and https://poixe.com/pricing (queried 2026-12-19)
