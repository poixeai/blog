---
title: "Poixe AI Base URLs explained: main, direct and backup endpoints (and the 120-second timeout)"
pubDatetime: 2026-12-16T14:06:09Z
modDatetime: 2026-12-16T14:06:09Z
description: "Which Poixe AI base URL to use when: Cloudflare CDN main endpoint with a 120s cap, bare-metal direct endpoints with ~600s, and backup domains for blocked networks. One token works on all of them."
tags: [api-gateway, api-tips, troubleshooting]
draft: false
---

Poixe AI exposes **three classes of model endpoints** — main, direct (secondary), and backup — plus a separate system endpoint for account management. They all accept the same API token and speak the same protocols; what differs is CDN usage, timeout caps, high availability, and network routing.

Here is the breakdown, taken from the official Base URL docs (checked 2026-12-16).

## The endpoints

| Class | Base URL | CDN? | Timeout | HA / notes |
|---|---|---|---|---|
| Main (recommended) | `https://api.poixe.com/` | Cloudflare CDN | **120 s hard cap** (from Cloudflare) | High availability, built for production |
| Direct (secondary) | `https://api-eu-central-1-dc8.poixe.com` / `https://api-eu-central-1-dc15.poixe.com` | No (bare metal) | No 120 s cap; theoretical ~600 s | Single points; switch between dc8/dc15 yourself |
| Backup | `https://de-fsn-std.api-px.com` (DE, high throughput) / `https://nl-ams-cn.api-px.com` (NL, line-optimized) | No | No 120 s cap | Use when the main domain is blocked by your carrier; single node each |
| System (account) | `https://sys.poixe.com` | — | — | For account APIs such as balance queries, with a **system token**; not for model calls |

## How to choose

| Situation | Use |
|---|---|
| Default, production | Main |
| Long streaming, deep reasoning, slow toolchains, requests over 120 s | Direct (implement dc8/dc15 failover) |
| Main domain unreachable from your region | Backup (`api-px.com`) |
| High concurrency, batch jobs | Backup DE |
| Better line quality, lower throughput | Backup NL |

The official advice is straightforward: start with the main endpoint; if you hit a 120-second timeout or need longer requests, move to the direct endpoints and add client-side failover; if the main domain is unstable on your network, use the backup endpoints. Live node status is published at [status.poixe.com](https://status.poixe.com/).

## Add `/v1` or not?

The base URL choice is independent of the protocol — domains apply to all of them. What changes with the protocol is the path and auth header:

- **OpenAI-compatible / Responses clients** (OpenAI SDK, Codex CLI, OpenCode): `https://api.poixe.com/v1`.
- **Anthropic Messages clients** (Claude Code): `https://api.poixe.com` — **without** `/v1`.
- Same token everywhere. If you use a direct or backup domain, swap the host and keep the rest of the path/auth logic unchanged.

## Common mistakes

1. **Long agent sessions dying at exactly 120 s on the main endpoint.** That is the Cloudflare cap, not a model error. Switch the base URL to a direct node.
2. **Treating the direct endpoints as HA.** They are single nodes; if dc8 drops, your client should retry on dc15 (and vice versa).
3. **Calling model endpoints with `sys.poixe.com`** or account APIs with `api.poixe.com`. They use different tokens and serve different purposes.
4. **Using the backup domain as first choice everywhere.** It exists for regions where the main domain is blocked; otherwise the CDN main endpoint is the recommended default.

## Sources

- Base URL docs (main / secondary / backup / system endpoints): https://docs.poixe.com/cn/api-reference/introduction/base-url
- Service status: https://status.poixe.com/
- Claude Code setup: https://docs.poixe.com/cn/use-cases/code/claude-code
- Codex CLI setup: https://docs.poixe.com/cn/use-cases/code/codex
