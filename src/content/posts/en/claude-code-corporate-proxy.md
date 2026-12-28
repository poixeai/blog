---
title: "Claude Code behind a corporate proxy: HTTPS_PROXY, NO_PROXY and custom CA certificates"
pubDatetime: 2026-12-28T10:12:00Z
modDatetime: 2026-12-28T10:12:00Z
description: "Claude Code reads the standard HTTPS_PROXY and NO_PROXY variables but refuses SOCKS. Where to set them (shell vs settings.json), how NODE_EXTRA_CA_CERTS and the OS trust store work, and how to confirm the config actually loaded."
tags: [claude-code, networking, setup, enterprise]
draft: false
ogImage: "../../../assets/images/blog/claude-code-corporate-proxy-cover.png"
---

![Claude Code docs, Enterprise network configuration: the Proxy configuration section showing HTTPS_PROXY, HTTP_PROXY and NO_PROXY examples](../../../assets/images/blog/claude-code-corporate-proxy-cover.png)

*Claude Code's docs list the proxy variables it honours. A line underneath the code block says it plainly: SOCKS proxies are not supported. Screenshot of code.claude.com/docs/en/network-config, captured 2026-12-28.*

Every second report about Claude Code behind a firewall starts the same way: the terminal has `HTTPS_PROXY` set, `curl` works, and Claude Code still fails with a connection or certificate error. Most of the time the variable is fine and the placement is wrong — Claude Code reads proxy settings once at startup, prefers the lowercase spelling, and in a few contexts (cloud sessions, background agents, Claude Desktop) ignores settings files altogether.

## The variables Claude Code actually reads

| Variable | What it does |
| --- | --- |
| `HTTPS_PROXY` / `HTTP_PROXY` | Proxy for API and sign-in traffic; write the full URL |
| `NO_PROXY` | Hosts to bypass — space- or comma-separated, `*` for everything |
| `NODE_EXTRA_CA_CERTS` | Path to a PEM file with your root CA |
| `CLAUDE_CODE_CERT_STORE` | `bundled`, `system` or `bundled,system` (default) |
| `CLAUDE_CODE_CLIENT_CERT` / `_KEY` / `_KEY_PASSPHRASE` | mTLS client credentials |
| `CLAUDE_CODE_PROXY_RESOLVES_HOSTS=1` | Let the proxy resolve DNS instead of the client |

Precedence is `https_proxy`, `HTTPS_PROXY`, `http_proxy`, `HTTP_PROXY` — lowercase first. Loopback (`localhost`, `::1`, `127.0.0.0/8`) is never sent through the proxy for WebSocket traffic, so you don't need a `NO_PROXY` entry for local MCP servers. SOCKS is not supported at all; for NTLM or Kerberos proxies the docs point you to an LLM gateway instead. Basic auth goes in the URL (`http://user:pass@proxy:8080`), with a warning not to hardcode passwords in scripts.

A proxy value missing its scheme (`http://`) normally stops launch with an error naming the variable. Since Claude Code v2.1.327 there is one exception: when Claude Desktop, an SDK or cron starts it without a terminal, it may accept a bare `host:port`. Write the full URL anyway.

## Shell export or settings.json?

Shell exports are read once at startup, so a running session never picks up a later change. The alternative is the `env` block in `~/.claude/settings.json` or a managed settings file:

```json
{
  "env": {
    "HTTPS_PROXY": "http://proxy.example.com:8080",
    "HTTP_PROXY": "http://proxy.example.com:8080",
    "NO_PROXY": "localhost,127.0.0.1,::1,.local,api.poixe.com",
    "NODE_EXTRA_CA_CERTS": "/etc/ssl/certs/corp-ca.pem"
  }
}
```

Placement stops being optional once background agents are involved. Those sessions are hosted by a per-user supervisor that outlives your shell and inherits the environment of whichever shell cold-started it — so a proxy exported in one terminal reaches background agents only by luck. The docs' advice is to put the variables in settings.json so every session on every machine gets them.

Three places ignore what you'd expect: Anthropic-hosted cloud sessions ignore proxy variables coming from a settings file `env` block (as well as `NODE_EXTRA_CA_CERTS`, `NODE_TLS_REJECT_UNAUTHORIZED` and the mTLS keys); Claude Desktop reads the OS or PAC proxy by default and needs managed settings or `~/.claude/settings.json` to override it; and when the app itself manages a third-party provider connection, proxy and TLS variables in repository settings are ignored.

## Certificates, TLS inspection and mTLS

Claude Code trusts its bundled Mozilla CA set plus the operating system store. Reading the OS store depends on `tls.getCACertificates`, which the native installer always has and npm installs only get on Node 22.15 or later — on older Node, only the bundled set and `NODE_EXTRA_CA_CERTS` apply. An enterprise TLS-inspection proxy therefore works with zero configuration if its root is in the OS trust store and the runtime can read it.

If you can't put the root in the OS store, point `NODE_EXTRA_CA_CERTS` at a PEM file. If the file holds a certificate Claude Code can't read, startup logs a warning naming what it skipped. `CLAUDE_CODE_CERT_STORE=bundled` pins trust to the Mozilla set; `=system` restricts it to the OS store (falling back to bundled if the store has nothing usable). When an inspecting proxy mishandles gzip-compressed request bodies, the documented switch is `CLAUDE_CODE_GZIP_REQUEST_BODIES=0`.

Mutual TLS takes three variables — `CLAUDE_CODE_CLIENT_CERT`, `CLAUDE_CODE_CLIENT_KEY` and optionally `CLAUDE_CODE_CLIENT_KEY_PASSPHRASE` — and the files are re-read on connection failures, so rotating a certificate doesn't require a restart. A mid-write rotation where cert and key don't match is ignored, and Claude Code keeps the previous pair.

## Confirm it loaded before blaming the proxy

Run `claude --debug` and read `~/.claude/debug/<session-id>.txt`, not the terminal. Successful loads look like this:

```text
CA certs: Appended extra certificates from NODE_EXTRA_CA_CERTS (/etc/ssl/certs/corp-ca.pem)
mTLS: Loaded client certificate from CLAUDE_CODE_CLIENT_CERT
mTLS: Loaded client key from CLAUDE_CODE_CLIENT_KEY
```

In a session, `/status` shows a **Proxy** row (an unparseable value is marked invalid and ignored), **mTLS client cert** and **mTLS client key** rows when those files loaded, and **Additional CA cert(s)** with the `NODE_EXTRA_CA_CERTS` path — but that last row only echoes the path, it does not prove the file parsed. Check the debug log for that one.

## When the proxy blocks api.anthropic.com

![Claude Code docs, Network access requirements table listing api.anthropic.com, claude.ai, platform.claude.com and other hosts](../../../assets/images/blog/claude-code-corporate-proxy-2.png)

*The allowlist table on the same docs page: `api.anthropic.com` for API requests, WebFetch's domain check, feature flags and telemetry; `claude.ai`, `platform.claude.com` and `sso.claude.com` for sign-in; plus `downloads.claude.ai`, `registry.npmjs.org` and `github.com` for plugins.*

The full allowlist is longer than most people expect: `hcaptcha.com` and `challenges.cloudflare.com` for browser sign-in, `mcp-proxy.anthropic.com` for claude.ai connectors, `api.github.com` for PR review status. Two entries bite specifically when you point Claude Code at a gateway: fast mode's availability check still goes to `api.anthropic.com` through the proxy (never to the gateway), and WebFetch's domain safety preflight also calls `api.anthropic.com` unless you set `skipWebFetchPreflight: true`.

If the corporate proxy won't open `api.anthropic.com` at all, an Anthropic-compatible relay is the practical path:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-6
claude
```

The base URL is the bare host — no `/v1`, since Claude Code appends `/v1/messages` itself. Poixe bills listed models at 8 折 (20% under vendor list) from a prepaid balance with a $5 minimum top-up, and `/v1/models` returned 188 IDs on 2026-12-28. Two practical notes that fit this article: the main endpoint sits behind Cloudflare and has a hard 120-second timeout, so the bare-metal endpoints (`api-eu-central-1-dc8.poixe.com`, `api-eu-central-1-dc15.poixe.com`) are the ones to use for long streams; and behind a custom `ANTHROPIC_BASE_URL` the 180-second first-byte deadline does not run, but the byte-level watchdog (300s), the event-level watchdog (300s) and the 5-minute body idle timeout still do. `API_TIMEOUT_MS` (default 600000) limits the wait for response headers; `CLAUDE_STREAM_IDLE_TIMEOUT_MS` is clamped to at least 5 minutes and caps at 30.

If the Poixe endpoint is reachable directly while the rest of your traffic needs the proxy, add `api.poixe.com` to `NO_PROXY` instead of sending it through the inspecting hop.

## Sources

- Claude Code docs — Enterprise network configuration: https://code.claude.com/docs/en/network-config
- Claude Code docs — Environment variables reference: https://code.claude.com/docs/en/env-vars
- Claude Code docs — Settings: https://code.claude.com/docs/en/settings
- Poixe AI docs — Base URL (main vs direct endpoints, 120s timeout): https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI docs — Protocol compatibility: https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe AI model list (`/v1/models`, 188 IDs) and pricing: https://poixe.com/pricing
