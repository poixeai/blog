---
title: "Claude Code MCP servers in 2026: claude mcp add, the three scopes, .mcp.json, and the errors that stop a server from connecting"
pubDatetime: 2026-12-22T02:10:00Z
modDatetime: 2026-12-22T02:10:00Z
description: "How to add MCP servers to Claude Code: claude mcp add for HTTP, SSE, stdio and WebSocket servers, local vs project vs user scopes, a safe .mcp.json with variable expansion, and fixes for Failed to connect, Pending approval, 401 from headers, and the 400 defer_loading error behind a relay."
tags: [claude-code, mcp, setup, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-mcp-cover.png"
---

![Claude Code documentation page: Connect Claude Code to tools via MCP](../../../assets/images/blog/claude-code-mcp-cover.png)

*Anthropic's MCP reference for Claude Code (code.claude.com/docs/en/mcp), captured 22 December 2026.*

If you are looking for **Claude Code MCP** setup, the short version is two commands and one check:

```bash
# remote server over HTTP
claude mcp add --transport http notion https://mcp.notion.com/mcp

# local server on stdio (everything after -- goes to the server command)
claude mcp add --env AIRTABLE_API_KEY=*** --transport stdio airtable -- npx -y airtable-mcp-server
```

Then run `/mcp` inside Claude Code (or `claude mcp list` in a shell) and look for `✔ Connected`. If the row shows `✘ Failed to connect`, the failure detail — usually an HTTP status — is printed in `claude mcp get <name>`. The reference below is the state of Anthropic's docs as of **22 December 2026** (Claude Code v2.1.354 shipped on 21 December).

## The four ways to add a server

| Transport | How to add it | Notes |
|---|---|---|
| Remote HTTP | `claude mcp add --transport http <name> <url>` | Recommended for remote servers; supports OAuth and `--header` |
| Remote SSE | `claude mcp add --transport sse <name> <url>` | Deprecated. With `--transport http`, Claude Code falls back to SSE automatically on v2.1.265+ |
| Local stdio | `claude mcp add <name> -- npx -y <package>` | Put the whole command after `--`, otherwise Claude Code parses the server's flags itself |
| WebSocket | `claude mcp add-json <name> '{"type":"ws","url":"wss://..."}'` | `.mcp.json` or `add-json` only — `--transport` does not accept `ws` |

Setup instructions copied from another client (Claude Desktop, Cursor) map onto these: a URL becomes `--transport http`, an `npx`/`uvx` command becomes a stdio entry, and an `mcpServers` JSON block goes into `claude mcp add-json <name> '<object without the mcpServers wrapper>'`.

## Local, project and user scope

![The three MCP installation scopes table in Claude Code docs](../../../assets/images/blog/claude-code-mcp-2.png)

*The scope table from the same documentation page.*

| Scope | Loads in | Shared with team | Stored in |
|---|---|---|---|
| Local (default) | Current project only | No | `~/.claude.json`, under the project path |
| Project | Current project only | Yes, via git | `.mcp.json` in the project root |
| User | All your projects | No | `~/.claude.json` |

Precedence is **local → project → user → plugin servers → claude.ai connectors**; the whole entry from the winning source is used, fields are not merged. One trap: MCP "local scope" lives in `~/.claude.json`, not in `.claude/settings.local.json` — different files, different purposes.

Project-scoped servers are the team-sharing path, which is why Claude Code asks for approval before loading `.mcp.json` from a repository. In an untrusted folder, `enabledMcpjsonServers` committed to the repo is ignored and the server sits at `⏸ Pending approval`; run `claude` in the folder, accept the workspace-trust dialog and approve. Headless runs (`claude -p`, Agent SDK) cannot show that prompt and load project servers without asking — use `--strict-mcp-config` with `--mcp-config` if you want only explicit servers.

## A .mcp.json that does not leak keys

```json
{
  "mcpServers": {
    "api-server": {
      "type": "http",
      "url": "${API_BASE_URL:-https://api.example.com}/mcp",
      "headers": { "Authorization": "Bearer ${API_KEY}" }
    }
  }
}
```

`${VAR}` and `${VAR:-default}` expand in `command`, `args`, `env`, `url` and `headers`. Two rules that bite people:

- **Credential variable names are blocked on remote servers.** In a remote `url` or `headers`, Claude Code reads its own credentials as empty — including `ANTHROPIC_API_KEY`, `ANTHROPIC_AUTH_TOKEN`, `AWS_BEARER_TOKEN_BEDROCK`, `HTTPS_PROXY` and `NPM_TOKEN` — so `Bearer ${ANTHROPIC_AUTH_TOKEN}` arrives as `Bearer ` and the server answers 401. Copy the value into a variable with your own name (e.g. `MCP_TOKEN`) and reference that. `ANTHROPIC_BASE_URL` still expands normally.
- **Empty string counts as set.** Setting `API_BASE_URL=""` makes the URL `/mcp` instead of falling back to the default; unset the variable if you want the fallback.

## Managing servers

| Command | What it does |
|---|---|
| `claude mcp list` / `claude mcp get <name>` | Health status for every server; `get` shows an `Issue:` line with the server's error |
| `claude mcp remove <name>` | Removes the server and the stored OAuth tokens (it does not revoke them upstream) |
| `claude mcp reset-project-choices` | Clears your approvals and rejections of `.mcp.json` servers |
| `claude mcp login <name>` / `logout` | Runs OAuth from the shell; `--no-browser` for SSH |
| `claude mcp add-from-claude-desktop` | Imports Claude Desktop servers (macOS and WSL only) |
| `claude mcp serve` | Exposes Claude Code itself as a stdio MCP server |

A server can also be switched off per project from the `/mcp` panel without deleting its config.

## Why a server shows "Failed to connect"

| Message | Cause and fix |
|---|---|
| `has a "url" but no "type"` | A JSON entry with `url` and no `type` is read as stdio and skipped. Add `"type": "http"` (or `sse` / `ws`) |
| `Pending approval` | Approve the `.mcp.json` server in a trusted workspace, or install it at user scope |
| 401 after you set `Authorization` | The header value is empty (blocked variable name) or has a pasted trailing newline — Claude Code warns `Leading or trailing whitespace in: headers.Authorization` and does not trim it |
| `already exists in local config` | Same name at the same scope. Remove it first with `--scope local` |
| `was not saved to ~/.claude.json` | Another Claude Code process holds the lock; retry with `CLAUDE_CODE_CONFIG_LOCK_WAIT_MS=60000` |
| `API Error: 400 ... defer_loading: Extra inputs are not permitted` | Your gateway dropped the `anthropic-beta` header or rejected beta fields; see below |

Tool names longer than 128 characters are skipped by the API; `/mcp` shows how many tools were left out.

## Tool search and relays: the error relay users hit

Tool search keeps MCP context small by deferring tool definitions until Claude needs them — only tool names and server instructions load at session start. It is on by default, including when `ANTHROPIC_BASE_URL` points at a gateway (before v2.1.304 it was off behind a gateway unless you set `ENABLE_TOOL_SEARCH`). Behind a gateway, requests carry `defer_loading` fields and `tool_reference` blocks with an `anthropic-beta` header, so the gateway has to forward the header. From v2.1.305, Claude Code retries the request without tool search after a `400` or `422`, and MCP tools load upfront instead.

Knobs worth knowing:

| Setting | Effect |
|---|---|
| `ENABLE_TOOL_SEARCH=false` | Load all MCP tools upfront |
| `ENABLE_TOOL_SEARCH=auto` / `auto:5` | Defer only once tool definitions exceed 10% (or N%) of the context window |
| `"alwaysLoad": true` on a server | Exempt that server from deferral |
| `MAX_MCP_OUTPUT_TOKENS` | Default cap is 25,000 tokens (warning at 10,000); a text result over 50,000 characters is written to a file and replaced by its path. HTTP/SSE responses over 16 MiB fail |
| `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1` | Fallback that stops Claude Code sending beta fields |

## What one key looks like behind a relay

MCP servers run in your terminal or at their own URL — the relay only carries the model traffic, so adding five servers costs no extra gateway fee. On Poixe AI, `ANTHROPIC_BASE_URL` is `https://api.poixe.com` (no `/v1` on the Anthropic entry point) and the same key covers the OpenAI-compatible `https://api.poixe.com/v1` endpoint.

Prices per 1M tokens, official list vs Poixe (×0.8, checked 22 December 2026):

| Model | Official in / out | Poixe in / out |
|---|---|---|
| claude-sonnet-5-5 | $2 / $10 | $1.60 / $8.00 |
| claude-opus-5-5 | $4 / $20 | $3.20 / $16.00 |
| claude-haiku-5-5 | $0.10 / $0.50 | $0.08 / $0.40 |
| gpt-6.2-sol | $2 / $10 | $1.60 / $8.00 |
| gpt-6.3-astra | $8 / $40 | $6.40 / $32.00 |

The model list on 22 December showed 186 IDs; `claude-opus-5-6` and `claude-sonnet-5-6` were not among them yet, so pin `claude-opus-5-5` or `claude-sonnet-5-5` in settings until they appear. Top-ups start at $5.

## Sources

- [Claude Code docs: Connect Claude Code to tools via MCP](https://code.claude.com/docs/en/mcp)
- [Claude Code docs: MCP quickstart](https://code.claude.com/docs/en/mcp-quickstart)
- [Claude Code docs: Errors — Extra inputs are not permitted](https://code.claude.com/docs/en/errors#extra-inputs-are-not-permitted)
- [Claude Code releases (v2.1.354, 21 December 2026)](https://github.com/anthropics/claude-code/releases)
- [Model Context Protocol](https://modelcontextprotocol.io/introduction)
- [Poixe AI models endpoint](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing) (queried 22 December 2026)
