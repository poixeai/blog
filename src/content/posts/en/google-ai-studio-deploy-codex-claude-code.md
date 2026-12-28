---
title: "Google AI Studio deploy from Codex and Claude Code: free hosting, Starter Tier limits and what works today (December 2026)"
pubDatetime: 2026-12-28T08:15:00Z
modDatetime: 2026-12-28T08:15:00Z
description: "Logan Kilpatrick said Codex, Claude Code, OpenCode and Antigravity will soon deploy apps to Google AI Studio for free. No docs or date yet. What the Starter Tier gives you today: 10 apps on Cloud Run, .ai.studio URLs, no billing account, who is excluded, and who pays for the Gemini calls."
tags: [google-ai-studio, deploy, cloud-run, coding-agents, vibecoding]
draft: false
ogImage: "../../../assets/images/blog/google-ai-studio-deploy-codex-claude-code-cover.png"
---

![Google AI Studio blog hero: publish up to 10 apps](../../../assets/images/blog/google-ai-studio-deploy-codex-claude-code-cover.png)

*Google's December 15, 2026 blog art for publishing up to 10 apps at no cost in AI Studio. Image: developers.googleblog.com.*

On **December 27, 2026**, Logan Kilpatrick — a member of technical staff on Gemini and AI Studio — posted on X:

> "You will soon be able to deploy to @GoogleAIStudio from the (coding) agent of your choice (Antigravity, Codex, Claude Code, Open Code, etc) completely for free!! Stay tuned, in early access testing now, but can't wait for this to land : )"

That is a preview, not a launch page. It names OpenAI's Codex and Anthropic's Claude Code alongside Google's own Antigravity, says "completely for free", and says "early access testing now". It gives no date, no setup steps, no quotas, and as of December 28 there is nothing about it in AI Studio's release notes or publishing docs. So here is what actually works today, and what the free part will and won't cover.

## What "deploy to Google AI Studio" means right now

![Google AI Studio docs: publish options and Starter Tier limitations](../../../assets/images/blog/google-ai-studio-deploy-codex-claude-code-2.png)

*The AI Studio publishing guide: Starter Tier lets eligible accounts publish up to 10 full-stack apps without a Cloud project or billing account. Screenshot: aistudio.google.com/docs/aistudio-deploying, 2026-12-28.*

Today, publishing only happens from **Build mode** inside AI Studio:

1. Open your app in Build mode and click **Publish** in the top-right corner.
2. Click **Get started** (if shown), confirm the project, click **Continue**.
3. Choose the free URL — optionally type your own `something.ai.studio` subdomain — then **Continue with free URL** and **Publish your app**.

AI Studio then runs the app as a Cloud Run service with a public HTTPS address. On **December 15** Google raised the free limit from 2 apps to **10**, and added Firestore editing and an Analytics tab in the same update.

## What the free tier actually allows

| Starter Tier item | What Google documents |
|---|---|
| Published apps | Up to **10** across the Starter Tier project |
| Billing account | **Not required** |
| URL | Free `*.ai.studio` subdomain (unique, first come first served) |
| Compute | One region, **1 instance max** per service, scales to zero |
| Custom domain | Paid Cloud project only |
| Storage / secrets | No Firebase Storage, no Secret Manager |
| Auth | Google Sign-In, email + password, anonymous only |
| IAM | Can't edit roles, create service accounts or enable extra Cloud APIs |
| Deleting | Can't delete the Starter Tier project until you upgrade |

Who does **not** qualify: anyone signing in with a Google Workspace account (paid, free, Education, Nonprofits), anyone with an active **or previous** paid Google Cloud billing account, and accounts without enough activity history. Google says its support team cannot override this check — your only fallback is attaching billing and publishing from a paid project.

## Who pays when someone opens your app

This is the question Kilpatrick's post doesn't answer. Publishing is free; the Gemini calls are not necessarily.

- When you publish to Cloud Run, AI Studio puts your `GEMINI_API_KEY` in the app's server-side environment, and **the live app uses your key for every visitor's requests**.
- Sharing or publishing pulls API calls from your usage limits. Free-tier models stay free within rate limits; if the app calls paid models, the cost lands on your account.
- Running Claude Code or Codex to write the app is billed by Anthropic or OpenAI as usual — nothing about the hosting changes that.

So "completely for free" should be read as *free hosting*, not free inference.

## Can Codex or Claude Code deploy there today?

Not through AI Studio. Two workarounds exist on December 28:

- **Cloud Run MCP server.** Google publishes an MCP server that lets agents deploy to Cloud Run, but it targets your own Google Cloud project, which needs a Cloud Billing account.
- **Download the ZIP** and host it elsewhere — you then set `GEMINI_API_KEY` in that host's environment.

If you use Antigravity, its Remote Agents already publish to the same Starter Tier (we covered the 10-app limit and the `.cloud.run` URL in [the Antigravity Apps guide](/blog/posts/en/antigravity-deploy-apps-cloud-run/)).

Four gotchas worth knowing before you plan around free hosting:

1. **Workspace accounts are locked out.** A work or school account can't use the Starter Tier at all.
2. **A past billing account disqualifies you.** Not just an active one.
3. **At 10 apps you're stuck** until you unpublish one or upgrade.
4. **Console deletions orphan the URL.** Delete the app from AI Studio; deleting only the Cloud Run service in the console leaves the `.ai.studio` mapping behind.

And if you attach billing later, a Firestore-backed app keeps its daily shared quota until you open the Firebase console and click **Upgrade database**.

## If you only need the model

Hosting is one thing; the model behind it is another. [Poixe AI](https://poixe.com/pricing) exposes an OpenAI-compatible endpoint at `https://api.poixe.com/v1` (Anthropic Messages at `https://api.poixe.com`, no `/v1`). On December 28, 2026 it listed **188 model IDs** at **0.8× official list price**, with a **$5** minimum top-up — Gemini, Claude, GPT and open-weight models on one key, which is a reasonable way to prototype an app locally before deciding how to publish it.

## Sources

- [Logan Kilpatrick on X, December 27, 2026](https://x.com/OfficialLoganK/status/2137237622418530322) (quoted in [DigiAlps](https://digialps.com/deploy-google-ai-studio-coding-agents) and [GEroundtable](https://geroundtable.com/google-ai-studio-free-deploy-rival-coding-agents))
- [Google AI Studio Docs — Publish your app](https://aistudio.google.com/docs/aistudio-deploying) (checked 2026-12-28)
- [Google AI Studio Docs — Build apps](https://ai.google.dev/gemini-api/docs/aistudio-build-mode) (API key handling, checked 2026-12-28)
- [Google Developers Blog — Google AI Studio: Publish more, see your data, track usage](https://developers.googleblog.com/publish-more-apps-google-ai-studio) (December 15, 2026)
- [Google AI Studio release notes](https://aistudio.google.com/docs/changelog) (checked 2026-12-28, no mention of agent deploys)
- [Poixe AI pricing](https://poixe.com/pricing) and `https://api.poixe.com/v1/models` (188 IDs, checked 2026-12-28)
