---
title: "Antigravity Remote Agents are now open to free and AI Plus users: how to use them, weekly quota, and what still needs Pro (December 2026)"
pubDatetime: 2026-12-21T17:10:00Z
modDatetime: 2026-12-21T17:10:00Z
description: "Google opened Antigravity Remote Agents to Free, Google AI Plus and Pro trial accounts around December 20, 2026. How to start a cloud session from web, app or agy --remote-agent, what the weekly free quota covers (Gemini Helium and Hydrogen), the Turbo default permission, and what still requires a paid plan."
tags: [antigravity, google, remote-agents, cloud-agents, free-tier]
draft: false
ogImage: "../../../assets/images/blog/antigravity-remote-agents-free-cover.png"
---

![Antigravity App runtime switcher showing This Computer, Remote and SSH Host options](../../../assets/images/blog/antigravity-remote-agents-free-cover.png)

*The Antigravity App runtime switcher: pick "Remote" to run the session in Google's cloud instead of on your machine. Screenshot: antigravity.google docs, 2026-12-21.*

Google opened **Antigravity Remote Agents** to far more accounts around **December 20, 2026**. The cloud-hosted coding agent was previously limited to Google AI Pro and Ultra subscribers; it now also runs for **Free, Google AI Plus and Pro trial** users. The docs already say you can start a remote session with "a personal Google Account (any plan)" — the plan gating is gone from the entry point, not from every feature inside it.

If the search that brought you here was "how to use Antigravity remote agents" or "are remote agents free", read on: the setup is simple, the quota rules are not, and two defaults will surprise you.

## What changed

| Plan | Remote Agents before | Remote Agents now | Quota refresh |
|---|---|---|---|
| Google AI Pro / Ultra | Yes | Yes | Every 5 hours until the weekly limit |
| Google AI Plus | No | Yes | Weekly |
| Free | No | Yes | Weekly |
| Pro trial (free/promotional) | No | Yes | Lower quota, limited models, capacity-dependent |

Google AI Pro lists at **$19.99/month**, Ultra from **$99.99/month**, and the individual Free tier is **$0**. Remote Agents is an execution mode, not a separate product: the agent, skills and plugins are the same ones you get locally.

The timing is not accidental. Google's asynchronous coding agent **Jules** has been read-only since **November 11, 2026** and winds down on **December 31, 2026**. Its migration guide points people to Antigravity, and Remote Agents is the closest replacement — a GitHub-backed task that runs without your laptop staying open.

## How to start a remote session

- **Web (no install):** sign in at `antigravity.google.com`, then either send a prompt for a quick conversation or create a project and attach repositories/files.
- **Antigravity App:** switch the runtime selector in the message box from **This Computer** to **Remote**. This needs app **2.28.3+** on personal accounts (2.40.0+ on work accounts).
- **CLI:** run `agy --remote-agent`. The CLI requires a Google Account sign-in — a `GEMINI_API_KEY` is not accepted in remote sessions yet.

![Create Project dialog with the Remote tab selected and an Add Resource button](../../../assets/images/blog/antigravity-remote-agents-free-2.png)

*Remote projects attach Resources instead of mounting a local folder. Screenshot: antigravity.google docs, 2026-12-21.*

A remote project takes **Resources** rather than a local folder: GitHub repositories over OAuth, Google Drive files, and uploads (8 MiB per file, 50 files and 100 MiB per project, 2 GiB across the account). Each new conversation starts in a fresh environment, so commit an `install` command to `.agents/environment.json` or save a project setup script; `/env-setup` lets the agent write either one for you. Use **Network secrets** for API keys — they are injected on outbound requests to the hosts you allow and never exposed inside the sandbox.

Inside the cloud environment you get a terminal, Git review and push, previews, a dedicated browser agent, and **`/swarm`** to split a task across parallel agents. `AGENTS.md`, `GEMINI.md` and `.agents/skills` in the attached repo load automatically.

## What the free quota actually is

Google does not publish a number of tokens or prompts for Free or AI Plus — the plans page describes "a meaningful quota, refreshed weekly" plus a weekly rate limit, and says limits scale with how much work the agent does per prompt. Free and AI Plus users can use **Gemini Helium and Gemini Hydrogen**; frontier models like Gemini Neon, Gemini Carbon and paid third-party models stay behind Pro/Ultra. Pro trial accounts get a lower ceiling than paid Pro and fewer models, subject to capacity.

## What still requires a paid plan

- **Scheduled automations.** Recurring cloud tasks need Google AI Pro, Ultra, an eligible Gemini Team plan or Workspace pay-as-you-go. On Free or AI Plus you can still view, pause and delete existing ones.
- **Overage credits, higher limits and third-party models.** Pro/Ultra can switch on AI credits for burst usage; Free and AI Plus cannot.
- **Work accounts.** "Hosted remote agents" is **off by default** for Google Workspace and must be enabled by an admin in the Gemini Admin Console.

## Four gotchas before you hand over a repo

1. **Remote permissions default to "Always proceed (Turbo)."** That preset runs commands without asking for approval. The docs are explicit about it because remote defaults are separate from your local permissions; switch to **Request Review** before pointing it at a repo you care about. The **Auto** preset is not available on remote sessions yet.
2. **Your own Gemini API key does not cover cloud conversations.** A personal key added in Settings → Models → API Keys applies to local conversations and commit messages; remote and other cloud features keep drawing on your plan quota. Custom Gemini-compatible endpoints are a CLI-only option, per the plans page.
3. **The CLI loses a few conveniences in `--remote-agent` mode.** `--print`, `/diff`, `/fork`, `/rewind`, `/btw`, live voice and locally installed MCP servers/plugins/skills are unavailable. Repository rules, repo skills and uploaded personal skills do work.
4. **Free means weekly, not unlimited.** Burn the weekly allowance on Monday and you are usually waiting, not topping up. The docs say limits can change with capacity.

## When the weekly quota runs out

Antigravity's free tier is a good place to test a cloud agent, but the quota runs out on real work weeks. The same models are available on metered APIs: **Gemini Helium** is on [Poixe AI](https://poixe.com/pricing) as `gemini-helium` at **$1.20 / $6.00 per million input/output tokens** (20% off Google's $1.50 / $7.50 list), and one key reaches 186 models with a $5 minimum top-up. Calls go to the OpenAI-compatible endpoint `https://api.poixe.com/v1/chat/completions` or the Gemini-native `https://api.poixe.com/v1beta/models/gemini-helium:generateContent` with an `x-goog-api-key` header. That is a different path from Antigravity's plan quota — useful for scripts and agents you run yourself, not a plug-in to the free agent quota.

**Bottom line:** Remote Agents is now a legitimate free way to run Google's coding agent in the cloud, provided you switch off Turbo, keep one repo per project, and treat the weekly quota as a trial budget. Automations, frontier models and higher ceilings still belong to paid plans.

## Sources

- Antigravity Docs, "Remote Agents": https://antigravity.google/docs/remote-agents/
- Antigravity Docs, "Plans" (baseline quota, BYOK limits): https://antigravity.google/docs/plans
- Antigravity Pricing: https://antigravity.google/pricing/
- Antigravity Docs, "Migrate from Jules" (Jules read-only 2026-11-11, ends 2026-12-31): https://antigravity.google/docs/migration/jules/
- Digital Trends, "Google makes cloud-based vibe coding free" (2026-12-21): https://www.digitaltrends.com/computing/google-antigravity-free-remote-agents/
- Emergent, "Google Antigravity Remote Agents Now Open to Free Tier" (citing 9to5Google): https://emergent.sh/news/google-antigravity-remote-agents-open-free-tier
- Poixe AI, Gemini Helium API (model ID and 20% off price, 2026-12-19): https://poixe.com/pricing
