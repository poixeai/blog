---
title: "Codex CLI 0.179.0: proxy, WSL and sandbox fixes worth the update (December 2026)"
pubDatetime: 2026-12-18T12:05:00Z
modDatetime: 2026-12-18T12:05:00Z
description: "openai/codex shipped 0.179.0 on 2026-12-17. Mostly TUI polish — but the release also fixes WSL clipboard images, Windows proxy DNS, MCP behind shared HTTP proxies, connection reuse and sandbox approvals."
tags: [codex-cli, news, release]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-0-179-0-cover.png"
---

![Codex CLI 0.179.0 GitHub release page](../../../assets/images/blog/codex-cli-0-179-0-cover.png)

*The 0.179.0 release page, published 2026-12-17T22:51:58Z. Source: github.com/openai/codex/releases/tag/rust-v0.179.0, captured 2026-12-18.*

Codex CLI 0.179.0 (tag `rust-v0.179.0`) landed on December 17, 2026 at 22:51 UTC. On its face it's a TUI-heavy release — a conversation-only shortcut, Vim motions, Cloud task pins — but a handful of fixes underneath matter if you run Codex on Windows or WSL, or against a third-party API relay. 0.180.0 alpha builds appeared in the repository the next morning; 0.179.0 is still the latest stable tag.

## Fixes for WSL, Windows and Linux

- **Clipboard images on WSL.** Pasting screenshots that exist only as PNG on the Windows clipboard now works (#67665). Previously those pastes silently did nothing.
- **Proxy DNS on Windows.** TCP connections made by the network proxy now use the Windows DNS resolver (#67976) — the fix for proxies that resolved but couldn't connect on Windows.
- **Scrolling.** The mouse wheel keeps working when TUI mouse capture is disabled (#67596).
- **Linux ARM64.** A statically linked ripgrep binary is bundled so file search works on Alpine and other musl systems (#68001).
- **Startup.** Linux startup no longer blocks on the reduced-motion lookup, several redundant Git operations were removed, and thread Git snapshots are reused (#67550, #67583, #67700).

## What changes for relay and proxy users

- **Connection reuse.** Codex reuses one Responses HTTP connection pool within a turn (#68026), drains chunked SSE bodies after completion so the connection can be reused (#68027), and reuses direct HTTP connections on macOS when trust settings match (#68028). Fewer TLS handshakes per agent turn is a real latency cut against any gateway.
- **MCP through a shared proxy.** MCP servers behind one HTTP proxy are now distinguished by upstream URL rather than proxy address (#67991), so two MCP servers no longer look like the same target.
- **MCP OAuth callbacks.** Loopback IPs (`127.0.0.1`) and explicit ports are now honored in MCP OAuth callbacks (#68346) — relevant when your local callback server doesn't listen on `localhost`'s default resolution.
- **Custom model slugs.** Configured Vertex AI catalogs now keep custom model slugs instead of rewriting them (#68303).
- **Deprecation warning.** The TUI warns once per launch about `-c` overrides (#68347). If you pass config with repeated `-c` flags on the command line, move those keys into `config.toml`.

## TUI and Cloud changes you'll notice

- Press `Ctrl+X` then `o` for a **conversation-only** view: both sidebars hide and your draft is kept (#68006).
- Vim-style motions work in transcript select mode, and `Enter` opens links there (#67780, #67667).
- Commands inside grouped transcript entries can be expanded one by one (#68270).
- `/mcp login` autocompletes MCP server names (#67641).
- Cloud tasks can be pinned in the agents overview, with device-local pins when shared sections are unavailable (#68016, #68029).
- Reconnecting to a Cloud thread no longer leaves duplicate or incomplete replies (#67796, #68277).

## Sandbox and approval tightening

- Retrying a command **outside the sandbox** now requires a fresh approval instead of reusing the earlier one (#67933).
- Read-only sandbox restrictions are preserved when a directory is reached through a symlink alias (#68036).
- MCP tools come back on later turns after a transient HTTP startup failure (#67948).
- Tool search stays available when a model catalog lookup misses (#68087), and the `$openai-docs` skill picked up GPT-6.3 Astra migration guidance, including reasoning effort and Fast mode (#67984).

## Updating and running it on a relay

Update through your usual channel (npm or Homebrew) or grab the 0.179.0 binary from the release page. If you point Codex CLI at a relay, the OpenAI-compatible base URL includes `/v1` (`https://api.poixe.com/v1`), and Poixe's free Codex CLI bucket on 2026-12-18 lists `gpt-5.4` and `gpt-5.4-mini` at 20 req/min, 1,000 req/day, 200k tokens/min and 10M tokens/day — the same quota for free and topped-up accounts. Paid models on the same key are billed at 8.0 折 of official list price with a $5 minimum top-up.

## TL;DR

- Codex CLI 0.179.0 shipped 2026-12-17T22:51:58Z; 0.180 alphas followed on 12-18.
- Must-haves for Windows/WSL users: PNG clipboard paste fix, Windows DNS resolver for proxy TCP, scroll fix.
- Relay-relevant: per-turn HTTP connection reuse, SSE body draining, MCP proxy URL disambiguation, loopback + port in MCP OAuth callbacks.
- Security: unsandboxed retries need new approval; symlinks keep read-only sandbox rules.
- `-c` overrides now print a deprecation warning once per launch.

## Sources

- GitHub release 0.179.0 (published 2026-12-17T22:51:58Z): https://github.com/openai/codex/releases/tag/rust-v0.179.0
- Full changelog 0.178.0 → 0.179.0: https://github.com/openai/codex/compare/rust-v0.178.0...rust-v0.179.0
- GitHub releases feed (0.180.0 alpha builds on 2026-12-18): https://api.github.com/repos/openai/codex/releases
- Poixe AI CLI2API free quotas for the Codex bucket (checked 2026-12-18): https://backend.poixe.com/api/tool/cli2api_free_model_summaries
- Poixe AI docs, Codex CLI setup: https://docs.poixe.com/en/use-cases/code/codex
- Poixe AI pricing (8.0 折, $5 minimum top-up): https://poixe.com/pricing
