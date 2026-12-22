---
title: "Self-host an LLM API gateway in 2026: one-api vs new-api vs LiteLLM (stars, licences, Docker setup)"
pubDatetime: 2026-12-22T11:10:00Z
modDatetime: 2026-12-22T11:10:00Z
description: "one-api, new-api or LiteLLM: three open-source LLM gateways compared with GitHub data from 22 December 2026 — stars, licences (MIT / AGPL-3.0), last release dates, supported protocols, the Docker commands, the database traps, and when buying a key is cheaper."
tags: [api-gateway, open-source, self-hosted, litellm, comparison]
draft: false
ogImage: "../../../assets/images/blog/self-host-relay-one-api-new-api-litellm-cover.png"
---

![GitHub page for QuantumNous/new-api: 54k stars, AGPL-3.0, latest release v1.0.0-rc.53](../../../assets/images/blog/self-host-relay-one-api-new-api-litellm-cover.png)

*github.com/QuantumNous/new-api on 22 December 2026: 54.0k stars, AGPL-3.0, release v1.0.0-rc.53.*

"You can just self-host an API relay" is common advice. Three projects come up every time — **one-api**, **new-api** and **LiteLLM** — and they are in very different states. All numbers below were pulled from the GitHub API on **22 December 2026**.

## The three projects side by side

| | one-api | new-api | LiteLLM |
|---|---|---|---|
| Repo | songquanpeng/one-api | QuantumNous/new-api | BerriAI/litellm |
| Stars | 37.6k | 54.0k | 65.5k |
| Licence | MIT | AGPL-3.0 | MIT, except `litellm/enterprise/` |
| Last push | 9 Jan 2026 | 22 Dec 2026 | 22 Dec 2026 |
| Latest release | v0.6.10 (2 Feb 2025) | v1.0.0-rc.53 (17 Dec 2026) | v1.114.2 (19 Dec 2026) |
| Shape | Go binary + web console | Go + web console, fork of one-api | Rust core + Python SDK, config-driven |
| Protocols named in README | OpenAI, Claude, Gemini, DeepSeek, Doubao, Qwen and more | Chat Completions, Responses, Anthropic Messages, Gemini, Realtime, images/audio, embeddings/rerank | 100+ providers, OpenAI or native format |

## one-api: the original, and it shows

one-api is the project that popularised the "one key, many models" console in Chinese developer circles. It is MIT-licensed, a single Go binary with a Docker image, and its README lists almost every major vendor. But look at the dates: the repository's last push was **9 January 2026**, its latest release **v0.6.10** shipped in **February 2025**, and the open queue is **1,039 items** (941 issues and 98 pull requests). On the repo page the latest commit simply says "last year".

![GitHub page for songquanpeng/one-api: 37.6k stars, MIT, latest commit shown as "last year"](../../../assets/images/blog/self-host-relay-one-api-new-api-litellm-2.png)

*github.com/songquanpeng/one-api the same day: 37.6k stars, MIT, and a latest commit labelled "last year".*

If you only need OpenAI-style routing and you are comfortable reading Go, one-api still runs. For a new deployment in 2027, the maintenance gap is the risk: new model families and protocol changes land elsewhere first.

## new-api: the maintained fork, with an AGPL catch

new-api says in its README that it is built on one-api, and it has clearly become the default choice for people who want a console: **54.0k stars**, 6,796 commits, a release four days before this article, and a commit nine minutes before the screenshot was taken. Its protocol table is the widest of the three — OpenAI Chat Completions and Responses, Anthropic `/v1/messages`, Gemini `generateContent`, Realtime/WebSocket, images, audio, embeddings and rerank — plus model mapping, channel priorities and weights, retries, quota and cost accounting.

```bash
mkdir -p data
docker run --name new-api -d --restart unless-stopped \
  -p 127.0.0.1:3000:3000 \
  -e TZ=Asia/Shanghai \
  -v "$(pwd)/data:/data" \
  calciumion/new-api:latest
```

That starts a single container with SQLite; open `http://localhost:3000`, finish the setup wizard, add an upstream channel, then point clients at `http://localhost:3000/v1`. The repo's Compose file instead starts new-api with PostgreSQL and Redis (MySQL and ClickHouse log examples included) — change the example passwords and set `SESSION_SECRET` before going live, as the README says.

Two catches. The licence is **AGPL-3.0**: if you modify it and expose it to other people over a network, the AGPL's source-disclosure obligation applies — worth checking if you plan to run it as a paid service. And the current headline release is still `v1.0.0-rc.53`, a release candidate. The README also carries a blunt warning: operating a public generative AI service or API resale requires the filings, licences, real-name verification, log retention and upstream authorisation that your jurisdiction demands.

## LiteLLM: config-first, database optional — but read the small print

LiteLLM is the odd one out: a Rust core with a Python SDK, 100+ provider adapters, and a proxy you can define with a YAML file. It is MIT-licensed except for the `litellm/enterprise/` directory, which has its own licence.

The documented Docker quickstart pulls `docker-compose.quickstart.yml` and brings up the proxy on port **4000** plus PostgreSQL, writing two secrets to `.env`: `LITELLM_MASTER_KEY` (admin password and management API key) and `LITELLM_SALT_KEY` (encrypts stored provider keys; it cannot be rotated in place — change it and every stored credential must be re-entered).

You can also skip the database:

```bash
docker run -v "$PWD/litellm_config.yaml:/app/config.yaml:ro" \
  -e OPENAI_API_KEY -e LITELLM_MASTER_KEY \
  -p 127.0.0.1:4000:4000 \
  docker.litellm.ai/berriai/litellm:latest --config /app/config.yaml
```

The docs are explicit about what breaks without one: `max_budget` silently keeps serving past the limit, and virtual keys fail with `No connected db.` If you want budgets, per-team keys or the admin UI, run it with Postgres.

## What none of the three solves

- **Upstream keys.** Self-hosting is software, not supply. You still need accounts, payment methods and quota with each vendor — which is the part that actually costs money.
- **Protocol translation losses.** Converting Anthropic Messages into another format is exactly where `tool_calls`, thinking blocks and `cache_control` go missing. If you run Claude Code through a gateway, check that it speaks Messages natively.
- **Operations.** Updates, database backups, TLS, rate limiting and abuse handling become your job. That is why managed relays exist.
- **Zero maintenance does not mean zero bill.** Server, database, monitoring and your own time add up quietly.

## Self-host or buy a key?

| | Self-host (new-api / LiteLLM) | Managed relay (e.g. Poixe AI) |
|---|---|---|
| Software cost | Free (AGPL / MIT) | — |
| Upstream | You buy and maintain keys | Included |
| Your time | Setup, upgrades, backups, TLS | A base URL and a key |
| Price model | Upstream list price + server | 8.0 折 on official list, $5 minimum top-up |
| Catalog (22 Dec 2026) | Whatever you connect | 188 model IDs in `/v1/models`, about 106 free |
| Best for | Teams needing their own quotas, routing and logs | Individual devs and small teams who just want the models |

Poixe AI's endpoints are `https://api.poixe.com/v1` for OpenAI-compatible clients and `https://api.poixe.com` (no `/v1`) for Anthropic Messages. Prices we checked the same day: `claude-sonnet-5-6` $2/$10 list → **$1.60/$8.00**; `claude-opus-5-6` $4/$20 → **$3.20/$16.00**; `deepseek-v4-flash` $0.2985/$1.194 → **$0.239/$0.955** per million input/output tokens. If you only need a Claude Code key, renting beats a week of self-hosting; if you need multi-tenant quotas and audit logs, put new-api or LiteLLM in front.

## Sources

- [GitHub: songquanpeng/one-api](https://github.com/songquanpeng/one-api) — repo metadata, releases and open issues via the GitHub API, 22 December 2026
- [GitHub: QuantumNous/new-api](https://github.com/QuantumNous/new-api) and its [README](https://github.com/QuantumNous/new-api/blob/main/README.en.md) — protocols, quick start, deployment notes, AGPL-3.0
- [GitHub: BerriAI/litellm](https://github.com/BerriAI/litellm) and [LICENSE](https://github.com/BerriAI/litellm/blob/main/LICENSE)
- [LiteLLM docs: Quickstart (Docker)](https://docs.litellm.ai/docs/proxy/docker_quick_start) — compose stack, key roles, "No connected db." behaviour
- [Poixe AI pricing](https://poixe.com/pricing), [model list](https://api.poixe.com/v1/models) and `price_v2`, checked 22 December 2026
- Related on this blog: [LiteLLM config.yaml with Poixe AI](/blog/posts/en/litellm-proxy-openai-compatible-provider/), [AI gateway vs API relay](/blog/posts/en/ai-api-gateway-vs-relay/), [How to test an API relay](/blog/posts/en/api-relay-test-checklist/)
