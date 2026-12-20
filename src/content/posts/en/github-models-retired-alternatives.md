---
title: "GitHub Models is retired: old code now gets a plain \"OK\", and 4 ways to replace the free API (2026)"
pubDatetime: 2026-12-20T05:20:00Z
modDatetime: 2026-12-20T05:20:00Z
description: "GitHub Models shut down on July 30, 2026. What breaks in existing code, what models.github.ai returns today (tested), and four replacement paths compared."
tags: [github-models, api-shutdown, migration, openai-compatible, free-tier]
draft: false
ogImage: "../../../assets/images/blog/github-models-retired-alternatives-cover.png"
---

![GitHub Docs page: GitHub Models has been retired as of July 30, 2026](../../../assets/images/blog/github-models-retired-alternatives-cover.png)

*GitHub Docs, GitHub Models landing page (captured 2026-12-20): the whole product page is now a three-paragraph retirement notice.*

If a script you wrote last year still points at `https://models.github.ai/inference`, it has been failing quietly for almost five months. GitHub fully retired GitHub Models on July 30, 2026, and the endpoint no longer serves a single model. The official docs page is now a three-paragraph notice that sends you to Microsoft Foundry or GitHub Copilot.

This is what changed, what an old request actually receives today, and the four paths that still give you an API key.

## What GitHub retired, and when

The dates are all in GitHub's own changelogs:

- **June 2026** — GitHub Models closed to new customers.
- **July 1, 2026** — GitHub announced the full retirement date: July 30, 2026, for everyone, including existing customers with active usage.
- **July 16 and 23, 2026** — scheduled brownouts so you could catch the breakage early.
- **July 30, 2026** — fully retired. Playground, model catalog, inference API and bring-your-own-key (BYOK) all went offline.

The docs state it plainly: "As of July 30, 2026, GitHub Models has been fully retired. The playground, model catalog, inference API, and bring your own key (BYOK) are no longer available to any customer." GitHub also added a line that trips people up: GitHub Models was a separate service from GitHub Copilot and is unrelated to Copilot.

![GitHub Changelog, July 30, 2026: GitHub Models is now retired](../../../assets/images/blog/github-models-retired-alternatives-2.png)

*GitHub Changelog, "GitHub Models is now retired" (captured 2026-12-20): BYOK is gone too, so you cannot even point the old flow at another provider.*

## What an old client gets today (tested 2026-12-20)

Here is the kind of code that used to work:

```python
from openai import OpenAI

client = OpenAI(
    base_url="https://models.github.ai/inference",
    api_key=os.environ["GITHUB_TOKEN"],   # ghp_...
)

client.chat.completions.create(
    model="openai/gpt-4o",                 # publisher/model
    messages=[{"role": "user", "content": "hi"}],
)
```

I tested the endpoint on 2026-12-20. `GET https://models.github.ai/catalog/models` and `POST https://models.github.ai/inference/chat/completions` (with a Bearer token) both answer **HTTP 200 with a four-byte plain-text body: `OK`**. No JSON, no model list, no 401.

That is worse than a 404. The OpenAI SDK passes the auth check, then throws at JSON decoding, so uptime checks see a green 200 while your logs look like a parsing bug.

## Three fields to change

Any OpenAI-compatible replacement means changing exactly three things:

| | GitHub Models (dead) | Poixe AI (OpenAI-compatible) |
|---|---|---|
| Base URL | `https://models.github.ai/inference` | `https://api.poixe.com/v1` |
| API key | GitHub PAT (`ghp_...`) | Poixe key (`sk-...`) |
| Model ID | `publisher/model`, e.g. `openai/gpt-4o` | flat hyphenated ID, e.g. `gpt-6.3-astra` |

```python
client = OpenAI(
    base_url="https://api.poixe.com/v1",
    api_key=os.environ["POIXE_API_KEY"],
)

client.chat.completions.create(
    model="claude-sonnet-5-5",
    messages=[{"role": "user", "content": "hi"}],
)
```

Two details that cause most of the support tickets. The `/v1` is part of the base URL — the SDK appends `/chat/completions`, so dropping `/v1` gives you a 404. And Poixe IDs are flat: `claude-sonnet-5-5`, not `anthropic/claude-sonnet-5.5`. Pull the live list from `GET https://api.poixe.com/v1/models` (186 IDs on 2026-12-20). If you run Claude Code or another Anthropic Messages client, its base URL is `https://api.poixe.com` with no `/v1`, because that SDK builds `/v1/messages` itself.

## Four ways to replace the free API

| Option | What you get | Catch |
|---|---|---|
| Microsoft Foundry | The official successor; Microsoft's migration doc says both services use the same inference API, so you usually only change endpoint and credentials | Billed to an Azure subscription, needs one, not free |
| GitHub Copilot | Models inside GitHub and Copilot workflows | Separate service, not a drop-in for `models.github.ai` scripts |
| OpenRouter | Multi-vendor marketplace on one key | Card top-ups carry a 5.5% fee, and free IDs are rate-limited |
| Poixe AI | 1 key, 186 models, about 106 with free daily quota, official list × 0.8, $5 minimum top-up | Paid above the free pool, and it is a relay, not a first-party lab |

There is no free, official drop-in replacement. GitHub's own notice points to two paid or subscription products, and the free prototyping tier that made GitHub Models popular is simply gone.

## What it costs on the replacement

Poixe AI bills official list price × 0.8. Snapshot from the pricing backend on 2026-12-20, per 1M tokens:

| Model ID | Input | Output | 100K in + 10K out |
|---|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 | $0.012 |
| deepseek-v4-flash | $0.24 | $0.96 | $0.034 |
| gemini-3.8-flash | $0.60 | $3.00 | $0.090 |
| gemini-helium | $1.20 | $6.00 | $0.180 |
| claude-sonnet-5-5 | $1.60 | $8.00 | $0.240 |
| claude-opus-5-5 | $3.20 | $16.00 | $0.480 |
| gpt-6.3-astra | $6.40 | $32.00 | $0.960 |

About 106 of the 186 models are free to call, which covers the prototyping use case GitHub Models was retired for. GitHub Models itself was never unlimited — it was a rate-limited free tier — so a free pool of 106 IDs does roughly the same job.

## FAQ

- **Was GitHub Models the same as GitHub Copilot?** No. GitHub's notice says the two were separate services; Copilot still works and is unaffected.
- **Do old GitHub tokens work anywhere else?** No. BYOK was retired with the rest, so there is no GitHub-authenticated route to third-party models left.
- **Will it come back?** Nothing in the changelog suggests it. The page, catalog and API are marked retired, and the domain answers `OK` to everything.

## Sources

- [GitHub Changelog — GitHub Models is now retired (July 30, 2026)](https://github.blog/changelog/2026-07-30-github-models-is-now-retired)
- [GitHub Changelog — GitHub Models is being fully retired on July 30, 2026 (July 1, 2026)](https://github.blog/changelog/2026-07-01-github-models-is-being-fully-retired-on-july-30-2026)
- [GitHub Docs — GitHub Models (retirement notice)](https://docs.github.com/en/github-models) and [Microsoft Learn — Migrate from GitHub Models to Microsoft Foundry Models](https://learn.microsoft.com/en-us/azure/ai-foundry/foundry-models/how-to/quickstart-github-models) (checked 2026-12-20)
- [Poixe docs — Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url) and [protocol compatibility](https://docs.poixe.com/en/api-reference/introduction/protocols) (checked 2026-12-20)
- [Poixe AI models](https://api.poixe.com/v1/models) (186 IDs) · [pricing](https://poixe.com/pricing) (×0.8, $5 minimum) · [free models](https://poixe.com/products/free) (~106) (checked 2026-12-20)
- Related on this blog: [Poixe base URL guide](/blog/posts/en/poixe-base-url-guide/), [OpenAI SDK base_url](/blog/posts/en/openai-sdk-base-url-relay/), [106 of 186 models are free](/blog/posts/en/106-of-186-models-are-free-what-poixe-free-tier-covers/)
