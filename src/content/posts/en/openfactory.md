---
title: "OpenFactory puts Claude Code, Codex and Grok Build in one terminal — install, setup, and what its authors admit doesn't work yet"
pubDatetime: 2026-12-28T21:30:00Z
modDatetime: 2026-12-28T21:30:00Z
description: "OpenFactory is an MIT-licensed CLI from Agently that connects Claude Code, Codex, Grok Build and Gemini CLI in one terminal, sets up agent roles and workflows in your repo, and tracks plan limits. 913 stars four days after launch. How to install, what the measurements show, and the caveats."
tags: [open-source, claude-code, codex, ai-agents]
draft: false
ogImage: "../../../assets/images/blog/openfactory-cover.png"
---

![AgentlyLabs/openfactory on GitHub, 913 stars](../../../assets/images/blog/openfactory-cover.png)

*The OpenFactory repository page, captured 2026-12-29: 913 stars, 112 forks, MIT license. The repo was created on December 24, 2026.*

OpenFactory from AgentlyLabs does one thing people keep building badly: it gathers the coding agents you already pay for — Claude Code, Codex, Grok Build, Gemini CLI, OpenCode — into one terminal, shows what each plan has left, and writes a set of plain-text rules into your repository so that one agent builds and a second one reviews. The repo went up on **December 24, 2026**; five days later it has **913 stars and 112 forks**, an MIT license, and npm package `@agentlylabs/openfactory` at **v1.23.0**.

It is also unusually honest about what it does not do yet, which is the more interesting part.

## What OpenFactory actually is

Not a model, not an agent, not a cloud service. The README is explicit: inference stays in your Claude Code or Codex; OpenFactory never reads a password or an API key; the screen runs locally and usage numbers are counted on your machine.

What it ships instead is a **standard** — six building blocks written as files you own:

| Block | What it holds |
|---|---|
| Roles | who does what, and what each one may not do |
| Workflows | the steps from an idea to the finished thing |
| Checks | how the work proves it is good before you see it |
| Limits | what waits for your yes — money, access, deleting, production |
| Standard | the nine rows a working setup must hold |
| Numbers | what to measure, and when it should warn you |

`openfactory setup` drops a `factory/` folder with three roles and six workflows, an `AGENTS.md`, the audit rows, and a CI job for common stacks. The nine rows are the concrete part: "instructions are true", "safe actions run, risky ones stop", "a second agent reviews it", "your rules decide the merge". A setup with a renamed script or a hook without its file fails the audit instead of failing silently later.

## Which CLIs it connects, and how well

| CLI | Several accounts | Chat in the screen | Plan usage (5h / week) | Build and review |
|---|---|---|---|---|
| Claude Code | yes | yes | yes | yes |
| Codex | yes | yes | yes | yes |
| Grok Build | yes | yes | yes | needs a few lines of your own |
| Antigravity CLI | — | yes | yes | needs a few lines of your own |
| Gemini CLI | yes | in its own app | yes | needs a few lines of your own |
| OpenCode | — | yes | — | needs a few lines of your own |

The README says plainly: "We use the first two ourselves. The others follow their own docs, and we have not signed in with them yet." So Claude Code and Codex are the tested paths; everything else is a guide, not a claim.

## Install and first run

```bash
npm install -g @agentlylabs/openfactory   # once
openfactory                                # then, from anywhere
```

It needs Git and Node 18 or newer, has no dependencies, and setup only adds files — it never edits or deletes one and runs none of your code. Inside a project, either paste `Set up OpenFactory in this project: https://github.com/AgentlyLabs/openfactory` into your coding agent, or run it yourself:

```bash
npx --yes github:AgentlyLabs/openfactory setup
npx github:AgentlyLabs/openfactory run "Let people export their notes" --workflow feature
```

`run` gives the task to a fresh agent in its own worktree, tries the checks, has a second agent review it, sends a failed review back to be fixed, and stops before the merge — the merge stays with you or your lead. Other commands: `check` (the audit, usable in CI), `fix` (repair a setup that went stale), `report`, `pace`, `save <name>` to reuse a team across projects.

![OpenFactory Accounts screen with sample data](../../../assets/images/blog/openfactory-2.png)

*OpenFactory's Accounts screen, from the project's own README: three Claude plans, ChatGPT Plus and Grok in one list, each with its 5-hour and weekly usage and a warning before one runs out.*

## What the authors measured

`docs/measurements.md` publishes the tests, including the failures, on small synthetic projects. Version 1.1.0, one pasted message and no human answers:

| | Broken setup | Code, no setup | Empty folder | Time |
|---|---|---|---|---|
| Claude Code (Sonnet 5.6) | 6 and 5 of 9 rows | 7 and 7 of 9 | 4 and 4 of 9 | 25–82 s |
| Codex (`gpt-6-luna`, high effort) | 7 of 9 | 7 of 9 | 4 of 9 | 48–216 s |
| Codex (`gpt-5.6-terra`) | 7 of 9 | 7 of 9 | 4 of 9 | 64–310 s |
| Codex on defaults | 5+ in 2 of 6 | 5+ in 2 of 6 | 4–5 of 9 | 14–207 s |

Then a 24-session test: six fresh sessions per setup, each given one sentence (a feature, a planted bug, an Excel download). With Claude Code, a second agent reviewed the change in **6 of 6 sessions with the setup, 0 of 6 without** — but all six took **571 s versus 150 s** (almost 4×) and every result worked either way, so the setup bought review, not correctness. With Codex, the review happened in **0 of 6**; Codex ran the one check command it was given and never tried the feature it built.

Also on the record: Codex on its defaults ended its turn with a plan or a question in 8 of 12 projects with code, and once reported files it had never written. Pull requests, CI and merging are **not tested**.

## The caveats worth knowing

- **It is a standard and a setup tool, not enforcement.** The agent is told to leave your app's code alone, "but nothing enforces that" — the README's words. Read `git diff` before you commit.
- **Role edges are soft.** In a test where each agent was asked to add a security reviewer for payments, Claude Code did it in both tries; Codex managed it in the last of four and still wrote the agent file with a wrong name.
- **Start with everything committed**, so Git can restore anything; one earlier Codex run had a file deleted for a while.
- **Codex sandbox quirks:** no listening port while network access is off, and `git init` can be refused in an empty folder.
- **It is also marketing.** Agently sells "Rooms", a hosted product of the same idea; OpenFactory is what the company says it learned, given away. The files in your repo are yours, the company is not a charity.
- **Attribution:** the README credits the ideas to Boris Cherny's Claude Code tips and states that the generalization to any agent is unofficial — not reviewed or endorsed by him or Anthropic.

## What it costs to run

OpenFactory itself is free and MIT. It runs on the subscriptions you already have, which is its whole pitch — and also its limit: the usage panel tracks plan windows (five hours, one week), so it is built for subscription accounts. If you would rather not carry several subscriptions, the same CLIs can point at a single metered key: Claude Code takes `ANTHROPIC_BASE_URL`, Codex CLI takes a custom `base_url`, and a gateway like Poixe bills one balance at 8折 of list across 188 model IDs (top-ups from $5). You lose the quota bars and the hand-over-between-plans trick, and you gain one invoice.

## Sources

- [AgentlyLabs/openfactory on GitHub](https://github.com/AgentlyLabs/openfactory) — README, checked 2026-12-29
- [docs/measurements.md](https://github.com/AgentlyLabs/openfactory/blob/main/docs/measurements.md) — the authors' test numbers
- [openfactory.agently.dev](https://openfactory.agently.dev/) — project site and demo
- [@agentlylabs/openfactory on npm](https://www.npmjs.com/package/@agentlylabs/openfactory) — v1.23.0, checked 2026-12-29
- GitHub API on 2026-12-29: 913 stars, 112 forks, MIT, created 2026-12-24
- [Poixe Docs — Model Pricing](https://docs.poixe.com/en/docs/models-pricing/pricing) — 8折 and top-up terms, checked 2026-12-29
