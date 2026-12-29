---
title: "Crystal: an open-source design editor Claude Code can edit over MCP — 40 agents, your own API key, Mac only (December 2026)"
pubDatetime: 2026-12-29T23:15:00Z
modDatetime: 2026-12-29T23:15:00Z
description: "Crystal is a free, AGPL-3.0 design editor for Mac that launched on December 28, 2026: Claude Code, Codex, Gemini CLI and 37 other agents edit real layers over a local MCP server, using your existing subscription or API key. 217 GitHub stars in two days, a .crystal file format that reads like JSX, and what it doesn't do yet."
tags: [design-tools, mcp, claude-code, byok, open-source]
draft: false
ogImage: "../../../assets/images/blog/crystal-open-source-design-editor-cover.png"
---

![Crystal's homepage: "An open source agentic design editor", with the editor window showing a landing page in real layers](../../../assets/images/blog/crystal-open-source-design-editor-cover.png)

*[crystal.design](https://crystal.design) front page, captured 2026-12-30: "An open source agentic design editor."*

**Crystal** launched on December 28, 2026 as an "open source agentic design editor" for macOS. The pitch is one sentence long: your coding agent — the Claude Code, Codex or Gemini CLI you already paid for — edits real frames, text layers and vector paths on the same canvas you're dragging things around on, through a local MCP server, and it is free.

Two days later the [GitHub repo](https://github.com/crystal-inc/crystal) sits at **217 stars and 24 forks** (checked 2026-12-30 07:00 CST; it had 3 stars when the launch was first reported on December 28). Here is what it is, how it actually connects to an agent, and what it doesn't do yet.

## Crystal in one table

| Item | What Crystal ships today |
|---|---|
| Licence | GNU AGPL-3.0 (`crystal-inc/crystal`) |
| Platform | Mac only (`.dmg`, drag to Applications). Windows and Linux have a waitlist |
| Price | Free download, **no AI credits to buy** — agent usage is billed by your agent |
| Agents | 40 integrations in the built-in chat, plus any local agent that speaks MCP |
| Design file | `.crystal`, a plain-text format that "looks like JSX" |
| Import / export | Import Figma `.fig` files and web pages as editable layers; export PNG, JPG, SVG, PDF |

## How the agent edits a design

The built-in chat lists **Claude Code, Codex, Gemini CLI, OpenCode, GitHub Copilot and 35 more** — 40 total, including Cursor, Grok Build, Amp, Factory Droid, Junie, GitLab Duo, Kilo and the China-based ones: Kimi Code, Qwen Code, GLM Agent, MiniMax Code, Codebuddy Code and Mistral Vibe. You sign in with the subscription or API key each CLI already uses; there is no Crystal token markup and no credit balance.

The more interesting half is the local **MCP server**. Any agent on the same Mac that supports local MCP servers gets the same design tools as the built-in chat, so you can stay in a terminal or a code editor and watch the design change on the canvas. In the README's own demo, Claude Code reads, edits and checks a pricing page over MCP while the file stays open in the app.

What makes that work is the file format. Every design is also text in `.crystal`, and it looks like JSX. The agent reads exact layout, spacing and components instead of guessing from a screenshot, and the format keeps variants, vector paths and GPU programs that HTML can't express. Agents can work from a selection or pick up feedback from a comment thread, lay out several versions of a screen side by side, and reuse your components and design tokens for variations.

![The crystal-inc/crystal repository on GitHub: 217 stars, AGPL-3.0 licence, 8,078 commits](../../../assets/images/blog/crystal-open-source-design-editor-2.png)

*The `crystal-inc/crystal` repo on GitHub, captured 2026-12-30: 217 stars, 24 forks, AGPL-3.0, 6 contributors, 8,078 commits. The repo was created on 2026-05-19 and made public in the December 28 launch.*

## What a session costs on your own key

Crystal has no credits, so the bill is your agent's bill. If you run Claude Code or Codex CLI pointed at a relay, that is the only line item — which is the same setup as any other Claude Code project:

- Claude Code with `ANTHROPIC_BASE_URL` pointing at a relay, or Codex CLI with a `config.toml` provider, both work; nothing in Crystal cares where the model comes from. The setup steps are in [Claude Code in China](https://poixeai.github.io/blog/posts/en/claude-code-china-usage/) and [Codex CLI API key setup](https://poixeai.github.io/blog/posts/en/codex-cli-api-key-setup/).
- On Poixe AI (official list price × 0.8, `price_v2` checked 2026-12-30): `claude-opus-5-6` is **$3.20 / $16** per million tokens with cache hits at $0.16, `claude-sonnet-5-6` is **$1.60 / $8**, `claude-haiku-5-5` is **$0.08 / $0.40**. A small design edit is thousands of tokens, not millions, so a day of iterating is cents rather than a subscription.

## What it doesn't do yet

- **Mac only.** macOS build only at launch; Windows and Linux are a waitlist. If your team is on Windows, this is a non-starter in December 2026.
- **It is a UI, not a model.** No agent signed in with a working key means no agent edits. Crystal ships zero credits, which is good for cost and bad if you expected a hosted AI design assistant.
- **The performance number is the company's own.** "Selects and drags 10,005 objects at once" is Crystal's test, not an independent benchmark.
- **Young repo, young policy.** Created 2026-05-19, 0 releases, 25 open issues, 6 contributors, and the maintainers say they design new features themselves — send ideas, not feature PRs.
- **Two name collisions.** An earlier "Crystal" (by stravu, MIT) was a Mac app for running several Codex and Claude Code sessions in parallel; it was deprecated in February 2026 and replaced by Nimbalyst. And the same weekend produced two siblings with the same thesis — Sheet on December 27 and OpenPencil on December 28 — so "Crystal" is a design *file* first and a brand second.

## Who should try it

If you already pay for Claude Code or Codex CLI and you do interface work, Crystal is the cheapest way to see whether "agent edits the design document" beats "agent writes a screenshot prompt". The export path (Figma `.fig` in, PNG/SVG/PDF out) means you can test it on a real screen without moving the team. If your design system lives in Figma's cloud and your team is cross-platform, watch Windows/Linux support instead of switching today.

The bigger shift it belongs to is simple: a design file that an agent can read structurally is worth more than a prettier AI image generator, because the output stays editable by the person who owns the screen.

## Sources

- [crystal-inc/crystal — GitHub](https://github.com/crystal-inc/crystal) (README, 40 agent integrations, MCP, `.crystal` format; 217 stars / 24 forks / AGPL-3.0 / created 2026-05-19 read 2026-12-30)
- [crystal.design](https://crystal.design) (front page, Mac download and waitlist, captured 2026-12-30)
- [Crystal on X, December 28, 2026](https://x.com/crystal_dsgn/status/2137573535669243945) (launch post: 40+ providers, free unlimited MCP)
- [Creative Frontier daily, December 29, 2026](https://thekstate.com/frontier/creative-frontier-daily/creative-frontier-daily-2026-12-29) (launch timing, macOS 13 requirement, AGPL-3.0, Windows/Linux status)
- [Three open-source design editors just gave your coding agent the canvas — dev.to](https://dev.to/buildbyhammad/three-open-source-design-editors-just-gave-your-coding-agent-the-canvas-figma-is-no-longer-the-lhd) (Sheet, OpenPencil and the 3-star starting point)
- [Crystal / Nimbalyst name history — Treq](https://treq.dev/learn/guides/crystal-pricing) (the earlier Crystal by stravu, deprecated February 2026)
- [Poixe AI pricing (`price_v2`) and `/v1/models`, queried 2026-12-30](https://poixe.com/pricing)
