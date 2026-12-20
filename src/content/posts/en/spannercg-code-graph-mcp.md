---
title: "SpannerCG: Google's open-source code graph MCP for Claude Code and Codex — up to 50% fewer tokens, and an 8–24% more-tokens counter-test (2026)"
pubDatetime: 2026-12-20T12:35:00Z
modDatetime: 2026-12-20T12:35:00Z
description: "Google Cloud open-sourced SpannerCG on December 19, 2026: a code-graph indexer plus MCP server that serves symbols, call paths and blast radius to Claude Code, Codex and Antigravity. Google claims up to 50% fewer tokens and 65% fewer tool calls; a third-party test on Claude Sonnet 5.5 measured 8–24% more tokens. Install commands, what the Spanner setup costs, and what 50% savings means at Poixe's 0.8x prices."
tags: [mcp, code-graph, claude-code, codex, google]
draft: false
ogImage: "../../../assets/images/blog/spannercg-code-graph-mcp-cover.png"
---

![SpannerCG GitHub repository page](../../../assets/images/blog/spannercg-code-graph-mcp-cover.png)

*The SpannerCG repository on GitHub, checked 2026-12-20: 143 stars, MIT license, 31 commits. Screenshot of github.com/cloudspannerecosystem/spannercg.*

Google Cloud published **SpannerCG** (Spanner code graph) on December 19, 2026: an MIT-licensed code-graph indexer plus an MCP server. Instead of letting a coding agent run grep and read whole files over many turns, SpannerCG parses a repository into a graph of symbols, call paths and cross-repo dependencies, stores it in Cloud Spanner, and answers a question like "how does a payment request reach the database?" in one tool call with the relevant source attached. Google's pitch: in internal A/B tests on open-source repositories, agents used **up to 50% fewer tokens** and made **up to 65% fewer tool calls**.

![Google Cloud Blog post announcing SpannerCG](../../../assets/images/blog/spannercg-code-graph-mcp-2.png)

*The Google Cloud Blog post, December 19, 2026. The 50% / 65% numbers are in the first paragraph, next to the caveat that savings varied by codebase, language, reasoning effort and harness.*

## What it is, in one table

| Item | Value |
|---|---|
| License | MIT |
| Package | `@google-cloud/spannercg` 0.1.19, published 2026-12-16 |
| Runtime | Node.js 22.16 or later |
| MCP tool | `spannercg_explore`; `spannercg_list_repos` on a shared instance |
| Languages | 30+ for structural indexing; compiler-verified via `--scip` for TS/JS, Python, Java, Kotlin, C#, Go, Rust, Ruby and C/C++ |
| Provenance | Derived from CodeGraph (MIT) by Colby Mchenry, both copyright notices kept |

The repo `cloudspannerecosystem/spannercg` had 143 stars, 6 forks and 31 commits, with no tagged GitHub releases, when checked on 2026-12-20. The npm package first appeared on December 2. This is early software.

## Two ways to run it

**Shared, on Cloud Spanner.** The platform team provisions an Enterprise edition instance that autoscales between 1 and 3 nodes, runs `spannercg census`, `index --scip` and `sync` from CI, and gives engineers `roles/spanner.databaseReader`. An engineer's whole setup is `spannercg connect`, then any agent in an onboarded repo attaches automatically — including repos never cloned locally. Source files stay on the developer's machine; only structural metadata goes to Spanner. The README also ships a Terraform template for the instance, IAM and an optional scheduled sync.

**Local, without a Spanner instance.** Google points individual developers at Spanner Omni Developer edition, which it says is available for 90 days. A hands-on write-up on December 20 found the CLI also runs a local `node:sqlite` backend with no Spanner, no Docker and no Google account: one repo indexed 2,873 files into 57,957 symbols and 188,112 relationships in 2.7 seconds, with a 145 MB local database. That local half is inherited from CodeGraph.

## Install

```bash
# Claude Code
claude plugin marketplace add cloudspannerecosystem/spannercg
claude plugin install spannercg@spannercg

# Codex
codex plugin marketplace add cloudspannerecosystem/spannercg
codex plugin add spannercg@spannercg

# any other MCP-compatible agent (Cursor, opencode, Gemini CLI, Kiro ...)
npm i -g @google-cloud/spannercg
spannercg connect
```

After installing, ask the agent to **"Set up SpannerCG"** (or run `/spannercg:spannercg-setup` in Claude Code) to check Google Cloud credentials and point it at the team's instance. SpannerCG hot-reloads `~/.config/spannercg/config.json`, so no restart is needed.

## Where the 50% comes from

Google's argument is that on large multi-file codebases, agents spend **40% to 60%** of their conversation turns and token budget just finding code, and that every file an agent loads is re-sent on later turns. SpannerCG replaces that scanning with one graph query. But the 50% and 65% figures come from Google's **internal A/B tests on open-source repositories**, and the blog says savings varied with codebase structure, language, model reasoning effort and agent harness output limits. Treat it as a best case, not a benchmark.

## The counter-test: 8% to 24% more tokens

A developer's write-up on December 20 ran five questions across two repositories with Claude Sonnet 5.5, with and without the graph. The median run **with** the graph used **8% to 24% more tokens**, although it made fewer tool calls on call-chain questions. The author's verdict: skip it if you work alone; the shared version only pays off when many people ask about large repos. That post also puts a price on the shared path — a Spanner Enterprise instance at roughly **$898 a month for one node** (the author's estimate, not Google's) — and notes that one `explore` answer is capped at 13,000 to 24,000 characters depending on repo size, so an agent may still need several calls.

Read the two numbers together, because they describe opposite setups: Google measured large multi-file repos with a graph maintained in CI; one developer on two smaller repos with a local index got the opposite result. The variable is whether your agent currently spends most of its turns searching rather than editing.

## What 50% is worth on an API bill

| Model id | List in / out (1M) | Poixe in / out (1M) | Cache in (1M) |
|---|---|---|---|
| `claude-sonnet-5-5` | $2 / $10 | $1.60 / $8.00 | $0.16 |
| `gemini-helium` | $1.5 / $7.5 | $1.20 / $6.00 | $0.06 |
| `claude-opus-5-5` | $4 / $20 | $3.20 / $16.00 | $0.16 |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 | $0.32 |

On 2026-12-20 Poixe's `/v1/models` listed 186 model ids, the platform discount is 8.0折 (× 0.8), and top-ups start at $5. Halving a Sonnet 5.5 session's input tokens turns $1.60 per million into $0.80. But most re-read files in a coding session are cache hits, and the cache price is already a tenth of the input price — $0.16 on Poixe — so the real ceiling is well under 50% of the total bill. SpannerCG has to beat the context compaction your harness already does.

Poixe is an OpenAI-compatible gateway: one key across those 186 model ids, and Claude Code, Codex or another agent just needs its base URL pointed at `https://api.poixe.com/v1`. Tools like SpannerCG sit on the agent side and don't care which gateway does the billing. Docs are at [docs.poixe.com](https://docs.poixe.com/en/).

## When it's worth trying

- A team already on Spanner with many repos, where a platform team can keep the graph fresh in CI.
- An agent burning turns on grep, find and full-file reads in a large monorepo — and a way to measure that share before rolling it out.
- Not worth it for a single repo and a single developer, unless you first count how many of your agent's turns are spent searching.

## Sources

- [Cut AI coding agent token costs with code graphs on Spanner](https://cloud.google.com/blog/products/databases/cut-ai-coding-agent-token-costs-with-code-graphs-on-spanner) — Google Cloud Blog, Charlie Qian and Piyush Mathur, December 19, 2026
- [cloudspannerecosystem/spannercg](https://github.com/cloudspannerecosystem/spannercg) — README, [using-spannercg.md](https://github.com/cloudspannerecosystem/spannercg/blob/main/using-spannercg.md), `terraform/README.md`; GitHub API check on 2026-12-20: 143 stars, 6 forks, 31 commits, MIT, created 2026-11-30
- [@google-cloud/spannercg on npm](https://www.npmjs.com/package/@google-cloud/spannercg) — latest 0.1.19, published 2026-12-16
- [Accelerate AI coding agents with Spanner Code Graphs](https://codelabs.developers.google.com/spannercg-code-graphs-ai-agents) — Google Codelabs
- [SpannerCG promises up to 50% fewer tokens. My agent used more](https://tadadakcode.com/posts/google-spannercg-coding-agent-tokens) — TadadakCode, December 20, 2026 (third-party hands-on test and the $898/month estimate)
- [Poixe Docs — Model Pricing](https://docs.poixe.com/en/docs/models-pricing/pricing) — three-step billing and 8.0折 discount
- Poixe live checks on 2026-12-20: `GET https://api.poixe.com/v1/models` → 186 ids; price API rows `claude/default/claude-sonnet-5-5` 2 / 0.2 / 10, `gemini/default/gemini-helium` 1.5 / 0.075 / 7.5, `claude/default/claude-opus-5-5` 4 / 0.2 / 20, `chatgpt/default/gpt-6.3-astra` 8 / 0.4 / 40, all with discount 0.8
