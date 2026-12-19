---
title: "Cohere North Code: enterprise coding agents on any approved model, priced per deployment (December 2026)"
pubDatetime: 2026-12-19T18:20:00Z
modDatetime: 2026-12-19T18:20:00Z
description: "Cohere launched North Code on December 17, 2026: coding agents, an optional security review on every pull request and one governance layer over models, tools and spend. Runs on dedicated Cohere infrastructure now, on-prem in 2027, priced per deployment with no public price."
tags: [cohere, coding-agents, enterprise, news]
draft: false
ogImage: "../../../assets/images/blog/cohere-north-code-cover.png"
---

![Cohere North Code announcement artwork: the Cohere mark and "North Code" on a dark background of ASCII code characters](../../../assets/images/blog/cohere-north-code-cover.png)

*Cohere's official artwork for North Code (December 17, 2026).*

Cohere's enterprise pitch has always been the same sentence in different clothes: keep your data, choose your models, keep control. On December 17, 2026 it applied that to software engineering with **North Code**, a coding platform that bundles agents, pull-request security review and a governance layer, and runs on infrastructure reserved for one customer.

The announcement is titled "Introducing North Code: The sovereign AI coding platform, built for enterprise control." The interesting part is not that another vendor shipped a coding agent — it is what Cohere chose to optimise: model choice, per-team budgets, an auditable pass-through for every model call, and a deployment that never touches a shared cloud.

## What North Code actually contains

| Piece | What Cohere says it does |
|---|---|
| Coding agents | Implementation, code review and maintenance; returns tested changes for an engineer to approve and ship |
| Automations | Run on a schedule or on an event such as a failed build or a new Jira bug |
| Security review | Optional check on every pull request, powered by a proprietary cyber-capable model Cohere trained; flags an issue, explains why it matters, proposes a fix |
| Tests | Writes tests to increase coverage; scans a repository for vulnerabilities on request |
| Governance | One layer every model call passes through, with an exportable audit log |
| Admin dashboard | Adoption, usage and cost per person, team and model |

Cohere's own examples for the agents are ordinary enterprise chores: prototype a task from Jira requirements, migrate and test a batch job, explain how an order flows from the API to the database, refactor code to a repository's standards. The security-review feature builds on cubic, the AI code review company Cohere acquired in November 2026.

![Cohere North Code screenshot: an agent works on a Jira ticket, edits files, runs npm test and opens PR #218](../../../assets/images/blog/cohere-north-code-2.png)

*From Cohere's announcement: the agent takes Jira ticket KES-142, edits four files, runs `npm test` and opens pull request #218 (official screenshot).*

## The model layer is the point

North Code is model-agnostic. Administrators approve models from whatever providers the company chooses, and changing a team's default model is a single setting. The supported routes listed in the announcement:

- **Cohere Model Vault** for dedicated private inference, including open-weight models on Cohere's GPUs — Cohere models and NVIDIA's Nemotron agentic coding models among them.
- **Existing cloud agreements** — Amazon Bedrock, Microsoft Azure, Google Vertex AI.
- **Self-hosted endpoints** already running inside the company.

Under the hood the product is built on open source: the announcement names OpenCode and T3 Code, alongside other open-source libraries and Cohere's own open-weight releases.

There is also a model in this story. **North Mini Code** (`north-mini-code-1.0`) is a 30B-total, 3B-active Mixture-of-Experts model trained for agentic coding, Apache 2.0, 256K context and 64K output. Cohere's docs say it is free until rate limits are reached, for both trial and production keys.

## Governance is the sales pitch

For a security team, the product's centre of gravity is the policy layer. Every model call passes through a central governance layer, so the same rules apply on a developer's laptop and in a cloud sandbox, and every call lands in an exportable audit log.

Administrators decide which models, tools, shell commands and MCP servers each group may use, which commands need a human approval and which are blocked outright. Teams and repositories can make the rules stricter, never looser. Budgets can be capped per person and per team. Local agent transcripts stay on the developer's laptop, and Cohere says prompts and code only reach endpoints the organisation has approved.

Deployment follows the same logic: IT installs the client with standard device-management tools, signed installers and version pinning, and single sign-on keeps permissions synced with the corporate directory. GitHub, GitLab and Jira connect by default; CI/CD pipelines, documentation systems and identity providers go through administrator-approved MCP connections.

## What is missing: a price, benchmarks, and on-prem

| Question | Answer at launch |
|---|---|
| Price | "North Code is priced per deployment" — talk to sales. No public number, no self-serve signup |
| Deployment | Dedicated Cohere infrastructure reserved for your organisation today; your own cloud account and on-premises are planned for 2027 |
| Benchmarks | None published at launch; the security model's name and details are promised for January |
| Internal results | Cohere says weekly users nearly tripled during rollout, almost 9 in 10 were still using it four weeks later, and engineers used it more than three times as much as their previously most-used coding tool |

Treat those internal numbers as vendor claims, since there is no independent benchmark to compare them against. BetaKit reports North Code is a separate subscription from Cohere's North workplace product.

## Who this is, and isn't, for

North Code is aimed at enterprises whose constraint is where code is allowed to be processed, and whose security teams need to sign off on agent permissions and spending. If your blocker is "the code can't leave our perimeter this quarter," the dedicated-infrastructure-only launch means even Cohere is asking you to wait until 2027 for on-premises.

For individual developers and small teams, nothing changes this week. North Code has no self-serve tier, and Poixe AI does not carry Cohere models on its `/v1/models` list (186 models checked 2026-12-20), so North Mini Code is not something you can call through a relay today. The practical alternative is the route readers of this blog already use: a CLI coding agent such as Claude Code, Codex CLI or OpenCode, pointed at an OpenAI-compatible gateway with one API key. On Poixe that means list price × 0.8, roughly 106 free models, and a $5 minimum top-up — the opposite end of the market from "priced per deployment."

If enterprise governance is what you are actually after, North Code is now the product to put next to Anthropic's Claude Code enterprise controls and GitHub's Copilot policies. If you just want to write code with an agent and pay per token, the self-serve route remains open.

## Sources

- [Cohere — Introducing North Code: The sovereign AI coding platform, built for enterprise control](https://cohere.com/blog/introducing-north-code) (December 17, 2026; features, model routes, governance, internal usage figures, OpenCode and T3 Code)
- [Cohere — North Code product page](https://cohere.com/north-code) (deployment, FAQ: pricing per deployment, GitHub/GitLab/Jira, model support; checked 2026-12-20)
- [Cohere docs — North Mini Code](https://docs.cohere.com/docs/north-mini-code-1.0) (30B/3B MoE, Apache 2.0, 256K context, 64K output, free until rate limits; checked 2026-12-20)
- [Cohere — Cohere Expands Sovereign AI Platform with AISLE and cubic](https://cohere.com/blog/cohere-expands-its-sovereign-ai-platform-with-aisle-and-cubic) and [cubic joins Cohere](https://www.cubic.dev/blog/cubic-joins-cohere) (November 13, 2026 acquisition)
- [BetaKit — Cohere buys AI code review startup Cubic as acquisition spree continues](https://betakit.com/cohere-buys-ai-code-review-startup-cubic-as-acquisition-spree-continues) (November 13, 2026)
- [Poixe AI models](https://api.poixe.com/v1/models) and [Poixe pricing](https://poixe.com/pricing) (186 models, ~106 free, ×0.8, $5 minimum, no Cohere models; checked 2026-12-20)
