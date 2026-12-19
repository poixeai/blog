---
title: "Elyx review: a design tool where every screen is a plain-text .elyx file your coding agent can edit (December 2026)"
pubDatetime: 2026-12-19T20:10:00Z
modDatetime: 2026-12-19T20:10:00Z
description: "Elyx launched out of beta on December 17, 2026: a design editor, a .elyx markup language and a free CLI that Claude Code and Codex can drive. How it works, what it costs (free / €20 Pro), and how to add Poixe AI as a custom provider in Elyx."
tags: [elyx, design-tools, coding-agents, claude-code, poixe]
draft: false
ogImage: "../../../assets/images/blog/elyx-cover.png"
---

![Elyx homepage: Design should live where your product gets made](../../../assets/images/blog/elyx-cover.png)

*Elyx's homepage (screenshot, 2026-12-20). The editor, the .elyx format and the CLI are free; Pro is €20 per seat per month.*

Elyx came out of beta on December 17, 2026 with a blunt thesis: design files should be plain text in your repo, not a cloud silo behind an MCP server with a rate limit. The launch post, signed "The Elyx team," puts it this way: agents squeeze through "a narrow, rate-limited MCP straw" to write a design and another agent sips it back for implementation. Elyx's answer is a markup language for product design — `.elyx` files — an editor to view and edit them on an infinite canvas, and a free CLI that any agent can run.

Version 1.0.1 shipped the launch on December 17; 1.0.2 followed on December 18 with Amazon Bedrock as a provider, share links without Pro, and a Toggle Interface shortcut. The `elyx-design/agents` repository (MIT, 33 stars on December 20) holds the skills and plugins.

## What Elyx actually is

Three pieces:

- **A language.** `.elyx` is human-readable plain text with frames, text, shapes, imports, components, tokens and overrides. It diffs cleanly in Git and lives next to your code — the docs' example imports `./tokens.elyx` and a `PlayButton.tsx` React component.
- **An editor.** A native canvas app for macOS (26+, Apple silicon only), Windows x64 and Linux (AppImage). You can import real React components onto the canvas instead of converting them, and the design shares assets and fonts with the code.
- **A CLI.** `npm install --global @elyx-design/cli` (Node.js 24 or later). It validates, formats, inspects, renders and exports `.elyx` files with no editor running, so CI and remote agents can use it.

The CLI is the interesting part for developers. `elyx diagnostics` returns parser, evaluation, import and lint findings as JSON and exits `1` on failure, so `elyx diagnostics || exit 1` drops into CI. `elyx tree` and `elyx find` return the resolved layer tree and geometry; `elyx render` writes a PNG, optionally with `--scale 2` or `--context appearance=dark`; `elyx css` and `elyx tokens` export code, and `elyx man` ships the language manual for agents.

## Your agent can drive it from outside

Elyx publishes two skills: `elyx` (read, write, validate, render, comment) and `elyx-code` (translation between designs and web code). Installation is one line per agent:

```bash
# Claude Code
claude plugin marketplace add elyx-design/agents
claude plugin install elyx@elyx

# Codex (needs Node.js 22+ on the login shell PATH)
codex plugin marketplace add elyx-design/agents
codex plugin add elyx@elyx

# Any Agent Skills-compatible agent
npx skills add elyx-design/agents --skill '*'
```

Cursor imports the same repository through Customize → From GitHub Repository. One caveat: viewing an `.elyx` file as a canvas inside the agent app is only in the Codex plugin for now; the Claude Code plugin contains the two skills.

## Agents inside the editor run on your own model provider

This is where a relay such as Poixe AI fits. Elyx has no AI subscription in the middle. Its built-in agents (called **jets** on Pro) run on a provider you configure: sign in with Claude, ChatGPT, SuperGrok or X Premium, or add an API key for Anthropic, OpenAI or xAI. Version 1.0.2 added Amazon Bedrock.

For anything else, the docs describe an **Add Custom Provider** button that "works with any server that speaks OpenAI's Chat Completions or Responses API." You give it a name, a Base URL, a Wire API choice, an API key and any headers; **Fetch Models** asks the server what it offers, and **Test** checks connectivity before you save.

In App Settings (⌘, / Ctrl+,) → Agents → Model Providers:

| Field | Value for Poixe AI |
|---|---|
| Name | `Poixe AI` |
| Base URL | `https://api.poixe.com/v1` |
| Wire API | Chat Completions |
| API key | Your Poixe key |
| Headers | None |

Then hit **Fetch Models** — on Poixe the list returns 186 models — pick a Default Model such as `claude-sonnet-5-5`, run **Test**, and save. The per-prompt model chip switches model and thinking level for an agent; use a cheap model for small edits and a stronger one for layout work.

Three details from the docs worth knowing:

- Keys stay encrypted on your computer, and agents only use credentials set in the app — never API keys from your environment.
- Web search uses your provider's own search tool; for a custom provider it only works if you turned on Web search for it.
- Image Generation is separate: GPT Image needs an OpenAI API key (ChatGPT sign-in isn't enough) or Grok Imagine from xAI. A custom provider doesn't power image generation.

![Elyx docs, Set up a model provider: the Model Providers table and the Add Custom Provider paragraph](../../../assets/images/blog/elyx-2.png)

*Elyx's official Agents docs (screenshot, 2026-12-20). The Add Custom Provider paragraph sits right under the provider table.*

## Pricing and limits

| Plan | Price | What you get |
|---|---|---|
| Free | €0 | Editor for macOS / Windows / Linux, CLI, plugins for Claude Code and Codex, React components on canvas |
| Pro | €20 per seat / month | Multiple Jets at once, comments, Git worktrees; share links (free for signed-in users since 1.0.2) |

Without Pro, one agent runs at a time and others queue. With Pro, jets work concurrently and can hand parts of a job to sub jets. The launch post says the editor, format and CLI are "free and open to every agent"; prices are per seat per month in euros, billed through Stripe.

The platform requirements are strict: macOS 26 or later on Apple silicon (Intel Macs aren't supported), Windows x64, and Linux as an AppImage (docs list x64; the download page also offers an ARM64 build). Agent shell commands run in a sandbox on macOS and on Bubblewrap on Linux; on Windows agents show "No shell" until you switch to YOLO. Agents read `AGENTS.md` (or `CLAUDE.md`) before every request, so project conventions carry over from Claude Code and Codex.

## What Poixe tokens cost inside Elyx

Poixe AI serves OpenAI Chat Completions, Responses and Anthropic Messages formats. Checked on 2026-12-20: 186 models on `/v1/models`, roughly 106 free, list price × 0.8, $5 minimum top-up.

| Model ID | Poixe per 1M tokens (in / out) | 100K in + 10K out |
|---|---|---|
| `claude-haiku-5-5` | $0.08 / $0.40 | $0.012 |
| `deepseek-v4-flash` | $0.24 / $0.96 | $0.034 |
| `gemini-3.8-flash` | $0.60 / $3.00 | $0.090 |
| `claude-sonnet-5-5` | $1.60 / $8.00 | $0.240 |
| `claude-opus-5-5` | $3.20 / $16.00 | $0.480 |
| `gpt-6.3-astra` | $6.40 / $32.00 | $0.960 |

Elyx is young — a day-old 1.0 line, a small plugin repo, and a macOS build that only supports Apple silicon. But the bet is coherent: if your design files are text in the same repo as your code, the same agents you already pay for can design and build against them without a separate handoff step.

## Sources

- [Elyx — launch post "Design should live where your product gets made"](https://elyx.design/updates/launch) (The Elyx team, 17 December 2026; three bets, MCP critique, free CLI and jets)
- [Elyx — Changelog](https://elyx.design/changelog) (1.0.1 on 2026-12-17, 1.0.2 on 2026-12-18: Bedrock, share links without Pro, Quick Model)
- [Elyx — Agents](https://elyx.design/docs/ai/agents) (model providers, Add Custom Provider with Base URL / Wire API / Fetch Models / Test, permissions, shell sandbox; updated 2026-12-16)
- [Elyx — Setting Up Elyx](https://elyx.design/docs/get-started/setting-up-elyx) and [What is Elyx?](https://elyx.design/docs/get-started/what-is-elyx) (requirements, install, CLI and skills; updated 2026-12-16)
- [Elyx — Elyx CLI](https://elyx.design/docs/ai/elyx-cli) and [Elyx Skills & Plugin](https://elyx.design/docs/ai/elyx-skills-plugin) (commands, Node 24 requirement, Claude Code / Codex / Cursor install; updated 2026-12-17/18)
- [Elyx — homepage and pricing](https://elyx.design/) (Free €0, Pro €20 per seat per month; checked 2026-12-20)
- [elyx-design/agents on GitHub](https://github.com/elyx-design/agents) and the [GitHub API](https://api.github.com/orgs/elyx-design/repos) (MIT, 33 stars; checked 2026-12-20)
- [Poixe AI models](https://api.poixe.com/v1/models) and [Poixe pricing](https://poixe.com/pricing) (186 models, ~106 free, ×0.8, $5 minimum; checked 2026-12-20)
- Related on this blog: [goose custom provider setup](/blog/posts/en/goose-custom-provider/), [Claude Code with one API key](/blog/posts/en/using-one-api-key-for-claude-code-and-codex-cli/), [Poixe Base URL guide](/blog/posts/en/poixe-base-url-guide/)
