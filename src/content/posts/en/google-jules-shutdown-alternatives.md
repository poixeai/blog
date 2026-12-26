---
title: "Google Jules shuts down December 31: export your data now, and the alternatives that still do async coding (2026)"
pubDatetime: 2026-12-26T05:12:00Z
modDatetime: 2026-12-26T05:12:00Z
description: "Google's Jules winds down on December 31, 2026 and has been read-only since November 11. What you can still export (memories, env vars, scheduled tasks, session patches), why there is no automatic importer, how the files map into Antigravity Remote Agents, which plans get cloud automations, and the alternatives if you don't want another Google-only agent."
tags: [jules, google, antigravity, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/google-jules-shutdown-alternatives-cover.png"
---

![Google Jules changelog page titled Jules Turndown, dated October 29, 2026, stating Jules will wind down on December 31, 2026 and go read-only after November 11](../../../assets/images/blog/google-jules-shutdown-alternatives-cover.png)

*The Jules turndown notice in Google's own changelog: sessions closed on November 11, the product dies on December 31, 2026. Screenshot: jules.google/docs/changelog.*

Google's Jules was the first asynchronous coding agent a lot of people actually used: you dropped a ticket in a web app, it worked in a cloud VM, and it mailed back a pull request. On **October 29, 2026** Google published the [turndown notice](https://jules.google/docs/changelog/2026-10-29/): **Jules winds down on December 31, 2026**, it has been read-only since **November 11**, and the learnings are being folded into Google Antigravity.

That leaves five days. Your commits, branches, pull requests and any `AGENTS.md` files are safe on GitHub. What dies with Jules is everything Jules-only.

## What actually disappears on December 31

According to the changelog, the export covers:

- account settings and environment variables
- scheduled tasks
- connected repositories, plus each repository's setup script, test command and memories
- every session: prompt, plan, full activity log and code patches

Repository memories and setup scripts are the ones people forget. They are the reason a Jules session knew how to build your monorepo, and there is nowhere else they exist.

## Export it in three commands

The official route is a CLI plus a prompt you paste into a coding agent:

```bash
npm install -g @google/jules
jules login
```

Then, from your home directory, open a CLI agent (Google points at [Antigravity CLI](https://antigravity.google/product/antigravity-cli)) and paste the export prompt from the changelog. The agent runs the export and tells you what it saved. Everything lands in `~/jules-export`.

Two warnings from [Google's own migration page](https://antigravity.google/docs/migration/jules/):

- `env-variables.json` is **plaintext**. Keep the folder out of your repos, and delete that file after you move secrets.
- If you use Jules with GitHub, your GitHub account has to be connected first, or the export skips repository data entirely.

If you are reading this after December 31, skip it — there is nothing left to export, and the migration page says to start directly in Remote Agents.

## There is no automatic Jules importer

Antigravity's `/migrate-agent-settings` skill moves settings from Claude Code, Codex, Cursor and Gemini CLI. **Not from Jules.** You export by hand, then rebuild by hand — or let an Antigravity agent draft the files for you from the export folder (keep `env-variables.json` out of that folder first, so plaintext secrets stay off the agent's context).

## Where each exported file goes

| Exported file (`jules-export/`) | Antigravity destination | Gotcha |
|---|---|---|
| `sources.json` | Project Settings → Resources → GitHub | Reconnect with GitHub OAuth; all private repos in one Remote Agents project must share the same owner |
| `repos/<repo>/setup.sh` | `.agents/environment.json` or Project Settings → Setup script | Replace `/home/jules` paths with `/home/antigravity` |
| `memories.md`, `test-command.txt` | `AGENTS.md` / `GEMINI.md`, Rules | Antigravity stores conventions in files you version-control, not hidden memories |
| `scheduled-tasks.json` | Cloud `/automation` on antigravity.google.com, or local `/automation` | Cloud automations start **Paused** and need a paid plan |
| `sessions/<id>/patch-*.diff` | Local Git checkout (`git apply`) | Old sessions do not import as resumable chats |

![Google Antigravity documentation page "Migrate from Jules" with a table comparing Remote Agents, Antigravity App, Antigravity CLI, IDE extensions and the Gemini API agent](../../../assets/images/blog/google-jules-shutdown-alternatives-2.png)

*Google's migration page maps each Jules surface to an Antigravity one. Screenshot: antigravity.google/docs/migration/jules.*

## What replaces it, and what it costs

Jules' closest replacement is [Remote Agents](https://antigravity.google/docs/remote-agents) — same idea, an isolated Google-managed cloud environment that keeps working with your laptop closed.

| Account | Remote Agents | Cloud automations |
|---|---|---|
| Personal Google account: Free, AI Plus, Pro, Ultra | Yes | Pro / Ultra only |
| Gemini Team, Workspace pay-as-you-go | Yes, admin must enable "Hosted remote agents" | Eligible plans |
| Gemini Enterprise | No | No |

Personal plans on [Antigravity pricing](https://antigravity.google/pricing): Free $0, Google AI Pro $19.99/month, Google AI Ultra from $99.99/month. Work accounts have two extra traps: GitHub repositories and OAuth Marketplace plugins are **personal-only** on Remote Agents, and an admin has to switch hosted remote agents on in the Gemini Admin Console.

## The catch: you are trading one Google-only agent for another

If your Jules use case was "run tickets in the background and get PRs", Antigravity Remote Agents is the honest answer. If it was "one agent that runs my code with the model I pay for", the last two years suggest not betting on any single vendor's agent surviving its next reorg.

The alternatives that take an API key instead of a subscription:

- **[Claude Code](https://code.claude.com/docs/en/claude-code-on-the-web)** — the same async pattern via its web/CLI surfaces; points at a relay with three env vars.
- **[Codex CLI](https://developers.openai.com/codex/cloud)** — OpenAI's terminal and cloud agent, `wire_api = "responses"`.
- **[OpenCode](https://opencode.ai/docs/)** — open-source, MIT, one config file, brings your own key.

All three can run on the same key. On Poixe AI you set `ANTHROPIC_BASE_URL=https://api.poixe.com` (no `/v1`) for Claude Code, or `base_url = "https://api.poixe.com/v1"` for Codex and OpenCode. The `/v1/models` endpoint returned **188 model IDs on December 26, 2026**, and prices sit at the platform's **8.0 折 (20% off)** rate: `claude-sonnet-5-6` is $2/$10 per million tokens officially and $1.60/$8.00 on Poixe, `gpt-6.3-astra` is $8/$40 officially and $6.40/$32.00 on Poixe. Top-ups start at $5.

## Cleanup checklist

Once the export is verified and the repos run in Antigravity:

1. Uninstall the `google-labs-jules` GitHub App from your personal and org installations.
2. Delete `jules-export/env-variables.json` and rotate anything you do not want in a local backup.
3. Remove `JULES_API_KEY` from CI secrets; revoke third-party keys created for Jules.
4. Uninstall `@google/jules`, `@google/jules-sdk`, `@google/jules-mcp`, and strip `gemini-cli-extensions/jules` from your MCP config so the migration skill does not carry dead entries over.

Five days is enough to run the export and read the output. It is not enough to rebuild your memories from memory — do the export tonight even if you migrate later.

## Sources

- [Jules changelog: Jules Turndown](https://jules.google/docs/changelog/2026-10-29/) — published October 29, 2026; export instructions and scope
- [Google Antigravity docs: Migrate from Jules](https://antigravity.google/docs/migration/jules/) — file mapping, no automated importer, cleanup steps
- [Google Antigravity docs: Remote Agents](https://antigravity.google/docs/remote-agents/) — plan availability, work-account requirements, cloud automations
- [Google Antigravity pricing](https://antigravity.google/pricing/) — Free, AI Pro $19.99/month, AI Ultra from $99.99/month
- [Poixe AI models endpoint](https://api.poixe.com/v1/models) — 188 IDs queried December 26, 2026
- [Poixe AI pricing](https://poixe.com/pricing), [Claude Code setup](https://docs.poixe.com/cn/use-cases/code/claude-code.md), [Codex CLI setup](https://docs.poixe.com/cn/use-cases/code/codex.md)
