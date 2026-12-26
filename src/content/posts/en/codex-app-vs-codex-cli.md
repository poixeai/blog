---
title: "Codex app vs Codex CLI: same config.toml, same API key — which one should you run (December 2026)"
pubDatetime: 2026-12-26T09:20:00Z
modDatetime: 2026-12-26T09:20:00Z
description: "Codex ships as a terminal CLI and as Codex inside the ChatGPT desktop app. Both read ~/.codex/config.toml, both accept a ChatGPT login or an API key, and both can point at an API relay — the real differences are worktrees, scheduling, headless use and the cloud features an API key cannot reach."
tags: [codex, cli, coding-agents, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/codex-app-vs-codex-cli-cover.png"
---

![OpenAI's ChatGPT desktop app, which is where the Codex app lives](../../../assets/images/blog/codex-app-vs-codex-cli-cover.png)

*OpenAI's documentation calls it the ChatGPT desktop app; Codex inside it is what people mean by "Codex app". Image: OpenAI.*

Codex is no longer one program. There is `codex` in your terminal, a Codex panel in your IDE, and Codex inside the ChatGPT desktop app. OpenAI's own documentation treats them as three surfaces of one agent: same models, same `~/.codex` folder, same `AGENTS.md`, and — this is the part most comparisons get wrong — the same two ways to sign in.

So the question is not which one is "the real Codex". It is which surface fits how you work, and what changes when you pay per token with an API key instead of a ChatGPT plan.

## Codex app vs Codex CLI at a glance

| | Codex CLI | Codex app (in the ChatGPT desktop app) |
|---|---|---|
| Interface | terminal UI, plus `codex exec` for scripts and CI | visual workspace: projects, chats, file previews, built-in browser |
| Install | `npm install -g @openai/codex`, Homebrew or a release binary | the ChatGPT desktop app (macOS, Windows, Linux) |
| Parallel work | `--worktree`, `codex fork` | worktrees and built-in Git tools |
| Scheduling | your own cron plus `codex exec` | scheduled tasks in the app |
| Headless server / SSH | yes | no |
| Sign-in | ChatGPT login or API key | ChatGPT login or API key |
| Billing with a key | API rates, per token | API rates, per token |

Both surfaces read `~/.codex/config.toml` and share `AGENTS.md` and MCP server settings. The app is the nicer place to watch three tasks run at once; the CLI is the one you can put in a script, a container or a box you only reach over SSH.

## Can both use an API key?

Yes — and the docs spell out the paths separately.

On the CLI:

```bash
printenv OPENAI_API_KEY | codex login --with-api-key
codex login status
```

In the desktop app, on the signed-out screen, choose **Sign in another way**, paste the key, and continue. The IDE extension has a "Use API Key" button in the same place.

What you get with a key is per-token billing at API rates instead of your ChatGPT plan's allowance. What you lose is in OpenAI's own feature matrix: with the API-key column, **Codex cloud is unavailable**, as are GitHub pull-request reviews, the Slack integration, multi-step tasks in ChatGPT on the web and the browser in ChatGPT Web.

Everything local still works on a key, per the same table: Codex CLI, the ChatGPT desktop app for local chats, `/review`, auto-review for approval requests, scheduled tasks, worktrees, local environments and repeatable actions, and the SDK/`codex exec` path.

![OpenAI's plan cards: the API Key plan lists CLI, SDK or IDE extension, no cloud features, and API pricing](../../../assets/images/blog/codex-app-vs-codex-cli-2.png)

*The API Key card in OpenAI's pricing docs: local Codex, no cloud-based features, billed at API pricing. Image: OpenAI.*

## Pointing both at a relay

Because the desktop app, the CLI and the IDE extension all support custom model providers, one file covers them all:

```toml
model_provider = "codex"
model = "gpt-5.2-codex"
model_reasoning_effort = "high"
disable_response_storage = true

[model_providers.codex]
name = "codex"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

```bash
echo 'export K_CODEX="your-poixe-key"' >> ~/.bashrc
source ~/.bashrc
```

Three details matter. `base_url` ends in `/v1` for this OpenAI-compatible path. `wire_api = "responses"` is required — Codex speaks the Responses protocol, not Chat Completions. And `env_key` is the *name* of an environment variable, not the key itself.

Model IDs come from the gateway, not from a blog post: `curl -s https://api.poixe.com/v1/models` returned 188 models on 26 December 2026, six of them Codex variants (`gpt-5.3-codex`, `gpt-5.2-codex`, `gpt-5.1-codex`, `gpt-5.1-codex-mini`, `gpt-5.1-codex-max`, `gpt-5-codex`). Most chat models on the platform are billed at 0.8× the vendor's list price; a few channels differ, so check [poixe.com/pricing](https://poixe.com/pricing) before budgeting. Top-ups happen on the billing page.

## The catches

- **Cloud features need a ChatGPT login.** If your workflow depends on Codex cloud, GitHub PR reviews or Slack, an API key alone will not cover it. Run two logins: plan for cloud, key for local.
- **Login caches differ.** The docs say the CLI and the IDE extension share one cached login; the desktop app caches its own credentials in `~/.codex/auth.json` (or the OS keychain). Treat that file like a password.
- **Scheduled tasks run where the app runs.** With a key, the app's scheduled tasks execute locally — a sleeping laptop is a missed run. On servers, use cron with `codex exec`.
- **The app is not installed with npm.** It arrives and updates as part of the ChatGPT desktop app, so a headless Linux box only ever gets the CLI.
- **Model names are not aliases.** A relay exposes concrete IDs such as `gpt-5.2-codex`; an alias from a tutorial can return a model-not-found error.

## Which one to pick

- Scripts, CI, SSH or servers: **Codex CLI**.
- Several parallel tasks with diffs to review in one window: **the app**.
- Both, with one relay key: install both, keep one `config.toml`, and switch surfaces per task.

## Sources

- [OpenAI docs: Authentication](https://learn.chatgpt.com/docs/auth) — sign-in methods per surface, login caching, alternative model providers
- [OpenAI docs: Pricing and feature availability](https://learn.chatgpt.com/docs/pricing) — API Key plan card and the plan-by-feature matrix
- [OpenAI docs: ChatGPT desktop app](https://learn.chatgpt.com/docs/app)
- [OpenAI Codex CLI](https://developers.openai.com/codex/cli) and the [openai/codex](https://github.com/openai/codex) repository
- [Poixe docs: Codex CLI](https://docs.poixe.com/en/use-cases/code/codex) — config.toml, environment variables, model picks
- `https://api.poixe.com/v1/models` — queried 26 December 2026: 188 model IDs, 6 containing "codex"
- [poixe.com/pricing](https://poixe.com/pricing)
