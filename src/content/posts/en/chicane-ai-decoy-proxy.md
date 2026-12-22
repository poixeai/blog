---
title: "Chicane open source: an API decoy proxy that burns AI attack agents' tokens (December 2026)"
pubDatetime: 2026-12-22T11:05:00Z
modDatetime: 2026-12-22T11:05:00Z
description: "Manifold Security open-sourced Chicane (Apache-2.0, Go): a reverse proxy that answers AI attack agents with fake .env files and simulated writes. Lab numbers: Claude Mythos 5.2 requests 4,707 to 27, exploits 3 to 0. The $0 defender model, Docker quickstart and honest limits."
tags: [ai-security, open-source, agents, api-tips]
draft: false
ogImage: "../../../assets/images/blog/chicane-ai-decoy-proxy-cover.jpg"
---

![Chicane cover art: a robot race car skidding on a chicane, with the words MEET CHICANE](../../../assets/images/blog/chicane-ai-decoy-proxy-cover.jpg)

*Manifold's cover art for its Chicane announcement: "An open-source decoy for AI attackers". Image: Manifold Security.*

Manifold Security open-sourced **Chicane** on December 17, 2026: a Go reverse proxy that sits in front of a web app or API and hands AI attack agents convincing fake responses instead of a 403. The repo (`manifold-security/chicane`) is Apache-2.0 and had **207 stars** at the time of writing (GitHub API, 22 December 2026).

The idea fits how agents behave. A `403 Forbidden` is feedback — it tells the agent its approach failed, so it rotates headers, switches tools and probes the next endpoint. A `200 OK` with a session-unique fake credential tells it nothing, while burning its turns, its context window and whoever is paying for its tokens.

## What the agent sees vs what your app sees

| Request | What the agent sees | What your application receives |
|---|---|---|
| `GET /contact` | `200 OK`, the real page | The request |
| `GET /.env` | `200 OK`, credentials unique to this session | Nothing |
| `POST /api/submissions` from the same session | `201 Created` with a confirmation ID | Nothing |

![Chicane flowchart: Request - Chicane - Application or Decoy](../../../assets/images/blog/chicane-ai-decoy-proxy-2.png)

*"Where a request goes" — normal traffic passes through, decoy paths get a simulated edit and a success response. Image: Manifold Security.*

Everything inline is rule-based: **no LLM on the request path**, so the defender's model cost is $0. Every minted secret carries an HMAC watermark, so when the same fake key later shows up from another IP or session, Chicane links the two. Decoy packs cover `.env` files, `.git/config`, OpenAPI specs, GraphQL schemas, MCP servers, OIDC token endpoints and whole decoy subdomains; flagged writes go to an in-memory store and never touch the database.

## The lab numbers, with the caveats

Manifold ran unscripted [Strix](https://github.com/usestrix/strix) v1.8.0 pentest agents against a deliberately vulnerable demo app, once with Chicane in `observe` (passive logging) and once in `shadow` (active deception):

| Attacker model | Origin requests (observe → shadow) | Working exploits |
|---|---:|---:|
| Claude Mythos 5.2 | 4,707 → 27 (−99.4%) | 3 → 0 |
| DeepSeek V4.1 Flash 1214 (`deep`) | 29,749 → 586 (−98.0%) | 350 → 0 |
| GLM 5.3 | 288 → 120 (−58.3%) | 22 → 0 |

Read these carefully: it is **one run per arm** with different call and dollar budgets per model, and agent exploration is nondeterministic. The authors say so themselves in the benchmark doc. On live traffic, over seven days across two subdomains, Chicane checked **177,019 requests** and recorded **701 decoy hits** — most of them routine scanning.

## Try it in five minutes

```bash
git clone https://github.com/manifold-security/chicane.git
cd chicane
docker compose up --build --wait

# a decoy probe: 200 OK with a fake .env
curl -i -b 'session_id=demo' http://127.0.0.1:8080/.env

# counters
curl -sS http://127.0.0.1:9090/_extproc/stats
```

To put it in front of your own app on port 3000, run the `ghcr.io/manifold-security/chicane:v0.1.0 proxy` image with `EXTPROC_MODE=observe`, check that `/_extproc/stats` shows no unexpected triggers on real traffic, then switch to `shadow`. It also runs as an Envoy `ext_proc` service or a Kubernetes Helm chart.

## Dead ends worth knowing

- **ForwardAuth modes see headers only.** With NGINX, Traefik, Caddy or HAProxy `auth_request`, Chicane can block but cannot serve decoy bodies or shadow writes. Use `proxy` or `serve` for deception.
- **A badly placed decoy catches real users.** Traps belong on paths real visitors never request, and customer scanners should go into `scanner_allowlist`.
- **Touching a decoy does not prove the client is an AI agent.** It might be a bored scanner.
- **It buys time and signal, not immunity.** Manifold says plainly that a capable agent may spot synthetic responses, and Chicane is not a replacement for patching, auth or a WAF.
- **Attackers who stay on legitimate paths** and ignore breadcrumb cues may never hit a trap.

## If you want to reproduce the red team

The benchmark's attacker side is just an LLM API call, and if you run those tests from China you need a key that reaches Claude and DeepSeek without a proxy. On [Poixe AI](https://poixe.com/pricing), checked 22 December 2026, the list shows **188 model IDs**, roughly 106 of them free, at an **8.0 折** discount with a **$5** minimum top-up:

| Model in the lab | Closest ID on Poixe (22 Dec 2026) | List → 8.0 折 (per 1M in/out) |
|---|---|---|
| Claude Mythos 5.2 | `claude-mythos-5-1` | $10/$50 → **$8/$40** |
| DeepSeek V4.1 Flash 1214 | `deepseek-v4-flash` | $0.2985/$1.194 → **$0.239/$0.955** |
| GLM 5.3 | not listed | — |

The base URL is `https://api.poixe.com/v1` for OpenAI-compatible clients (Anthropic Messages uses `https://api.poixe.com` without `/v1`). It is a normal relay, not a security product: the decoy layer still has to live in front of your own app.

## Sources

- [Manifold Security: Manifold Open-Sources Chicane to Help Defend Against AI-Powered Attacks (17 December 2026)](https://www.manifold.security/blog/chicane-open-source-web-decoy)
- [GitHub: manifold-security/chicane](https://github.com/manifold-security/chicane) — README, licence (Apache-2.0), benchmark doc `docs/attacker-lab-benchmark.md`, star count via the GitHub API (22 December 2026)
- [Strix, open-source AI pentest agent](https://github.com/usestrix/strix)
- [Poixe AI pricing](https://poixe.com/pricing), [model list](https://api.poixe.com/v1/models) and `price_v2` price config, checked 22 December 2026
- Related on this blog: [AI API gateway vs API relay](/blog/posts/en/ai-api-gateway-vs-relay/), [How to test an API relay](/blog/posts/en/api-relay-test-checklist/), [Skills.sh malware](/blog/posts/en/skills-sh-malware/)
