---
title: "Mistral's Vibe sandboxes were breached on November 3–4. Users were emailed on Christmas Eve"
pubDatetime: 2026-12-28T07:25:00Z
modDatetime: 2026-12-28T07:25:00Z
description: "Mistral told some Vibe users on 24 December 2026 that an unidentified third party accessed Vibe Code and Vibe Work sandboxes created on 3 and 4 November — 50 days earlier. Source code from GitHub, uploaded files, session histories and any API keys or tokens left in those sandboxes may have been copied, and Mistral says it cannot confirm what was taken. What to rotate, what revoking the GitHub App does and does not do, and how to keep a relay key out of the next sandbox."
tags: [mistral, vibe, security, api-keys, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/mistral-vibe-sandbox-breach-cover.png"
---

![Cyberattaque.org: "Cyberattaque : Mistral AI confirme une intrusion dans Vibe", published 27 December 2026](../../../assets/images/blog/mistral-vibe-sandbox-breach-cover.png)

*Cyberattaque.org, which obtained the customer email, published on 27 December 2026. Headline: "Cyberattack: Mistral AI confirms an intrusion into Vibe."*

If you used **Mistral Vibe Code** or **Vibe Work** in the cloud on **3–4 November 2026**, assume whatever was inside that sandbox is gone. Mistral emailed affected users on **24 December** — in French and English, 50 days after the fact — to say an internal investigation "has just confirmed unauthorised access by an unidentified third party to a limited number of Vibe sandboxes created on 3 and 4 November 2026."

The email was published by Fuites Infos, obtained by Cyberattaque.org on 27 December, and confirmed the same day by AFP via Bloomberg and Libération: Mistral said the incident was **contained within hours**, stolen system credentials were revoked, and all affected sandbox environments were decommissioned. There was no public advisory.

## The timeline

| When | What happened |
|---|---|
| 3–4 November 2026 | A limited number of Vibe Code and Vibe Work cloud sandboxes were created and running |
| Within hours (Mistral's account) | Intrusion contained; stolen system credentials revoked; affected environments taken offline |
| 24 December 2026 | Mistral emails affected users (French and English versions); Mistral cannot say what was in each sandbox |
| 27 December 2026 | Fuites Infos publishes a screenshot of the email; Cyberattaque.org reports it; AFP/Bloomberg and Libération carry Mistral's confirmation |

Fifty to fifty-one days separate the sandboxes from the notice. Mistral says sandboxes created before or after 3–4 November are not implicated, and that anything shared with Vibe **after 4 November** is not affected either. It has not said **when** it discovered the intrusion, how many users or companies were affected, who the attacker was, how much data was involved, or how it got in. The email carries no geographic restriction; local reports came from Spain and from users posting their notices on Reddit.

## What may have been exposed

Mistral's notice lists five categories, "depending on usage and configuration":

- **Source code** from GitHub repositories the sandbox had cloned;
- **Files and documents** uploaded to Vibe;
- The **content and history** of Vibe sessions;
- Any **personal or business information** inside those exchanges;
- **Credentials, API keys, authentication tokens** and other secrets stored in the sandbox.

The email is explicit that the theft has not been established: *"We cannot confirm precisely what data was present in each sandbox, nor what was actually copied."* Those users who were notified are the ones drawing up the inventory.

## Why "it was only a VM" is the wrong reaction

Mistral's own documentation for Vibe Code Web describes what a session sandbox holds. Each session provisions an isolated, single-tenant cloud sandbox with a scoped shell, a network egress policy, and access to the GitHub repositories selected for the project **via the Mistral GitHub App's user access token** — enough to clone, branch, commit, push and open pull requests on your behalf. The docs list what the agent can do: run shell commands, tests and builds inside the sandbox, commit and push changes, open PRs. What it cannot do: reach your local machine, touch repositories you did not authorize, or bypass branch protections. Nothing there stops a third party with shell access from reading a `.env` file that the agent was told to use.

![ActuIA: "Mistral AI warns some Vibe users of an intrusion in early November", by Stephane Nachez, 27 December 2026](../../../assets/images/blog/mistral-vibe-sandbox-breach-2.png)

*ActuIA's English write-up, 27 December 2026: code, files and passwords may have been copied "though the company cannot say which".*

## If you were in one of those sandboxes

1. **Rotate every secret that could have been inside.** Model API keys, cloud keys, database URLs, webhooks, bot tokens. Rotating is cheap; discovering weeks later that a key still works is not.
2. **Revoke the GitHub connection.** Mistral's docs point to `github.com/settings/installations` for repository access and `github.com/settings/applications` for the account authorization. But note the exact wording in the docs: revoking access stops **new** Vibe Code Web sessions from reaching the repositories — branches, commits and pull requests **already pushed remain in GitHub**. So audit too: `git log --since=2026-11-03 --format='%h %an %s'` on the authorized repos, and look at any branch or PR created around early November.
3. **Check for usage you did not expect.** Provider logs, billing lines, new API keys, new sessions. Mistral says the intrusion was contained within hours, but a stolen token does not have to be used in the sandbox.
4. **Search session history for secrets you pasted.** If an API key was typed into a Vibe chat, it was in the session record — which is one of the categories Mistral says may have been copied.

## The bigger pattern

Cyberattaque.org frames this as part of a wave Wiz dubbed "**Black October**": October–November compromises at **Railway** and **Trigger.dev**, and **Fireworks AI**, which also touched **Notion** and **Cursor**. No technical link between those and Mistral's incident has been established. The pattern that does repeat is dull: coding agents get long-lived credentials in ephemeral environments, and ephemeral stops being ephemeral the moment somebody else is inside it.

Mistral told users on 24 December to replace any passwords and keys that may have been in affected workspaces and to watch accounts for unusual activity. France's GDPR clock starts when the controller becomes aware of a breach, which is why the missing discovery date matters more than the incident date.

## So what

If you run agents with real credentials, do the thing the incident makes obvious: **give the sandbox a key that is worth stealing as little as possible.** On Poixe AI, each API token can carry its own expiry date, a USD spending cap, a rate limit and a model allow-list — create one token per sandbox or per client, set an expiry of days rather than months, and delete it when the job is done. Requests are logged per token name, but note that Poixe keeps **3 days** of logs (rolling), so screenshot or export anything you may need for an audit. Poixe lists 188 model IDs at 8.0 折 off list, $5 minimum top-up, one OpenAI-compatible base at `https://api.poixe.com/v1` (Anthropic Messages at `https://api.poixe.com`, no `/v1`).

A breached sandbox with a $5, 3-day token is an inconvenience. A breached sandbox with an unlimited, non-expiring key is an incident.

## Sources

- [Cyberattaque : Mistral AI confirme une intrusion dans Vibe — Cyberattaque.org, 27 December 2026](https://www.cyberattaque.org/cyberattaque-mistral-ai-confirme-une-intrusion-dans-vibe/)
- [Mistral AI warns some Vibe users of an intrusion in early November — ActuIA, 27 December 2026](https://www.actuia.com/en/news/mistral-ai-warns-some-vibe-users-of-an-intrusion-in-early-november/)
- [France's Mistral AI says it was hit by cyberattack in November — Bloomberg, 27 December 2026](https://www.bloomberg.com/news/articles/2026-12-27/france-s-mistral-ai-suffered-cyberattack-in-november-afp-says)
- [Mistral AI confirms security breach in Vibe sandboxes — Gadgets Now, 27 December 2026](https://gadgetsnow.indiatimes.com/tech-news/mistral-ai-confirms-security-breach-in-vibe-sandboxes-tells-users-to-change-keys-and-passwords/articleshow/137097688.cms)
- [Vibe Code Web: GitHub repositories and permissions — Mistral Docs](https://docs.mistral.ai/vibe/code/web/github-repositories-permissions)
- [Vibe Code Web: Sandbox environment — Mistral Docs](https://docs.mistral.ai/vibe/code/web/sandbox-environment)
- [创建令牌（过期时间、授权额度、速率/模型限制）— Poixe AI 文档](https://docs.poixe.com/cn/docs/dashboard/create-tokens) · [查看日志（保留 3 天）](https://docs.poixe.com/cn/docs/dashboard/logs)
- [Poixe AI pricing](https://poixe.com/pricing)
