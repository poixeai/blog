---
title: "Antigravity Apps: deploy a live app from Remote Agents — 10 free Cloud Run apps, a .cloud.run URL and Google Sign-In (December 2026)"
pubDatetime: 2026-12-27T04:26:00Z
modDatetime: 2026-12-27T04:26:00Z
description: "Antigravity can now publish web apps straight from a Remote Agents session: up to 10 no-cost Cloud Run apps on the Google Cloud Starter Tier, a .cloud.run subdomain, Firestore and Google Sign-In, no credit card. Who is eligible, how to start, and seven gotchas from the official docs."
tags: [antigravity, google, cloud-run, deploy, vibecoding]
draft: false
ogImage: "../../../assets/images/blog/antigravity-deploy-apps-cloud-run-cover.png"
---

![Google Antigravity docs page "Deploy and host apps", with the lead paragraph about up to 10 no-cost live apps](../../../assets/images/blog/antigravity-deploy-apps-cloud-run-cover.png)

*Google Antigravity's "Deploy and host apps" documentation: Antigravity Apps publishes web apps, sites and APIs directly from Remote Agents, up to 10 no-cost live apps. Screenshot: antigravity.google/docs/apps, 2026-12-27.*

On **December 26, 2026**, Varun Mohan — the engineer behind Antigravity at Google DeepMind — posted on X that "**all Antigravity users can now deploy their apps straight from their remote agents hosted on Google Cloud**", and promised small presents for the best apps shared in the thread. Two days earlier, the Antigravity blog had already walked through shipping a holiday virtual fireplace to a live `.cloud.run` URL, and the docs now have a dedicated **"Deploy and host apps"** page.

In plain terms: the coding agent no longer stops at a preview inside the chat window. It can hand you a public HTTPS link to a working app with a database and sign-in, without you opening the Google Cloud console once.

## What actually gets created

Ask Antigravity in a Remote Agents conversation to "build and deploy" something, and it provisions the stack by itself:

- **Hosting** on Google Cloud Run, plus a `<name>.cloud.run` HTTPS address
- **A database** — Cloud Firestore with scoped security rules (signed-in, user-scoped access by default; public reads if you ask), or PostgreSQL via Firebase SQL Connect (Cloud SQL)
- **Google Sign-In** through Firebase Auth, wired to your Cloud Run URL

Everything is driven from chat. Where the Apps sidecar is available (Antigravity App in a Remote conversation, and antigravity.google.com), you manage services, rename the `.cloud.run` URL, check quotas or jump to the console from the right side panel. On mobile and CLI you just talk to the agent.

## "All users" vs. what the docs say

There is a small catch worth knowing before you try it. The announcement says *all* Antigravity users, but the docs page and the December 24 blog post both say Antigravity Apps is for **personal Google accounts on Google AI Pro or Google AI Ultra** — not Free, not AI Plus, and not work or school accounts. Google had just opened *Remote Agents* itself to every personal plan (app v2.43.0, December 22), so the two statements are easy to mix up: you can start a remote session on a free plan, but deploying to the no-cost Starter Tier still checks for Pro or Ultra. If your account isn't eligible, the fallback is connecting your own billed Google Cloud project.

![Varun Mohan's X post from December 26, 2026: all Antigravity users can deploy their apps straight from remote agents hosted on Google Cloud](../../../assets/images/blog/antigravity-deploy-apps-cloud-run-2.jpg)

*The December 26 announcement from Varun Mohan (@_mohansolo). Screenshot: X, 2026-12-27.*

| | No-cost Starter Tier | Standard billed Cloud project |
|---|---|---|
| Live apps (Cloud Run services) | Up to **10** per Starter Tier project, shared with supported Google tools such as Google AI Studio | Standard Cloud Run quotas |
| Credit card | **Not required** | Required |
| URLs | HTTPS + custom `.cloud.run` subdomain | Same, plus third-party domains |
| Scaling | One region, scale to zero, **1 max instance** per service, no startup CPU boost, prebuilt upload only (`--no-build`) | Multi-region, full autoscaling, custom CPU/memory, server-side container builds |
| Backends | Cloud Firestore, Firebase Auth, Firebase SQL Connect (PostgreSQL) | All Google Cloud APIs |

You can upgrade a Starter Tier project in place from chat (or the **Upgrade** button in the sidecar) without redeploying.

## How to start

1. Open a **Remote Agents** conversation: in the Antigravity App flip the runtime selector from **This Computer** to **Remote**, run `agy --remote-agent` in the CLI, or use antigravity.google.com / Antigravity Mobile.
2. Ask the agent to build and deploy — or grab one of the official example prompts (ceramics studio booking portal, quote builder, feedback board, group trip planner, an orbital slingshot browser game).
3. When it asks to connect Google Cloud, sign in with the **same personal Google Account** you use for Antigravity. In the CLI that's `/plugin` → sign in to **Google Cloud: Antigravity Apps**.
4. Accept the terms, confirm the project, open the returned HTTPS URL.

Deploy only works from Remote Agents — **not** from local sessions. If you already built the app on your machine, push it to a GitHub repo (or upload the files as a Resource) first, then deploy from a remote conversation.

## Seven gotchas from the docs

1. **`.cloud.run` names are picky.** 6–63 lowercase letters, digits or hyphens; must start and end with a letter or digit; must be globally unique; reserved words (`admin`, `api`, `auth`, `cloud`, `gcp`, `google`, `www`) and full subdomains like `staging`, `production`, `preview` are rejected. Changes take about 8–10 seconds to propagate.
2. **Changing the domain doesn't update sign-in.** If you map or rename the `.cloud.run` address in the sidecar, Firebase Auth is not told. Ask the agent to authorize the new domain and give it up to a minute.
3. **Starter Tier uploads prebuilt files.** It runs with `--no-build`, so make sure your `.gcloudignore` doesn't exclude `node_modules/` or your build folder, or the deployed app won't start.
4. **Ports and runtimes.** Your code has to listen on `0.0.0.0:${PORT:-8080}`. Supported runtimes: Node.js `nodejs24` / `nodejs22`, Python `python314` / `python313`, Go `go126` (or `osonly24` for precompiled binaries).
5. **Linking billing doesn't lift the Firestore quota.** The Cloud Firestore daily cap stays until you upgrade the database in the Firebase console.
6. **Deleting a service in the console leaves the domain behind.** The `.cloud.run` mapping has to be removed separately — easiest is asking the agent to delete both.
7. **Work and school accounts are out.** Starter Tier needs a personal account, and hosted remote agents are off by default for Workspace until an admin enables them.

Two smaller notes: once an app outgrows the Starter Tier you can upgrade in place, but third-party custom domains, custom CPU/memory and multi-region only come with a billed project; and take-downs are also a chat request ("delete the service and its domain").

## If you only need the model

Antigravity ties Remote Agents and app deployment to a Google plan's quota — a personal API key in Settings → Models → API Keys covers local conversations, not remote ones. If what you actually want is to call the models behind these tools and bill per token, [Poixe AI](https://poixe.com/pricing) exposes an OpenAI-compatible endpoint at `https://api.poixe.com/v1` (Anthropic Messages at `https://api.poixe.com`, no `/v1`). On December 26, 2026 it listed **188 model IDs** at **0.8× official list price**, with a **$5** minimum top-up — Gemini, Claude, GPT and open-weight models behind one key.

## Sources

- [Google Antigravity Docs — Deploy and host apps](https://antigravity.google/docs/apps/) (checked 2026-12-27)
- [Antigravity Blog — Build a holiday virtual fireplace with Antigravity Apps](https://antigravity.google/blog/holiday-virtual-fireplace-with-antigravity-apps/) (December 24, 2026)
- [Antigravity Changelog](https://antigravity.google/changelog) (v2.43.0, December 22, 2026: Remote Agents on all personal plans)
- [Varun Mohan on X, December 26, 2026](https://x.com/_mohansolo/status/2136898716070227969)
- [Poixe AI pricing](https://poixe.com/pricing) and `https://api.poixe.com/v1/models` (checked 2026-12-26)
