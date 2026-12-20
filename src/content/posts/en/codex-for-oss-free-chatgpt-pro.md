---
title: "Codex for OSS: open-source maintainers can get 6 months of ChatGPT Pro and up to $25,000 in API credits (2026)"
pubDatetime: 2026-12-20T06:30:00Z
modDatetime: 2026-12-20T06:30:00Z
description: "OpenAI's Codex for Open Source program gives core maintainers six months of ChatGPT Pro with Codex, conditional Codex Security access and separate API credit grants up to $25,000. What qualifies, the exact form fields, the terms, and what it does not cover."
tags: [codex, open-source, chatgpt-pro, free-tier, openai]
draft: false
ogImage: "../../../assets/images/blog/codex-for-oss-free-chatgpt-pro-cover.png"
---

![Codex for Open Source banner from OpenAI](../../../assets/images/blog/codex-for-oss-free-chatgpt-pro-cover.png)

*OpenAI's Codex for Open Source banner (from the program's official application page, captured 2026-12-20).*

OpenAI runs a program most developers have never heard of: **Codex for Open Source**. If you are a core maintainer of a public repository, you can apply for six months of ChatGPT Pro with Codex, conditional access to Codex Security, and API credits for maintainer automation — reviewed on a rolling basis, with no published deadline. The program was renewed in September 2026, when OpenAI doubled its grant pool from 5,000 to 10,000 and moved to $100 Pro plans, and it is still taking applications in December.

Here is what the program actually includes, who gets picked, how to apply, and what it does not cover — checked against the official pages on 2026-12-20.

## What you actually get

From the official Codex for Open Source page:

| Benefit | Detail | Automatic? |
|---|---|---|
| ChatGPT Pro with Codex | 6 months for day-to-day coding, triage, review and maintainer workflows | Yes, for selected maintainers |
| Codex Security | Deeper security coverage for repositories that need it | Conditional, reviewed case by case |
| API credits | Through the Codex Open Source Fund, for PR review, maintainer automation, release workflows | Separate review, project-level |

Two things are worth underlining. First, API credits and Codex Security are **optional add-on benefits**: they do not come bundled with the Pro seat, and OpenAI's terms say it may approve them separately, with extra eligibility checks. Second, the API credits do not flow from the Pro subscription — they come from the **Codex Open Source Fund**, a $1 million pool that OpenAI has run for over a year, with grants of **up to $25,000 in API credits per project** and its own application form.

## Who should apply

OpenAI's own wording: "If you're a core maintainer or run a widely used public project, apply. If your project doesn't fit the criteria but it plays an important role in the ecosystem, apply anyway and explain why."

- **No star cutoff is published.** The review looks at signals: repository usage, ecosystem importance, evidence of active maintenance (PR review, issue triage, release management) and your role or permissions on the repo.
- **Primary or core maintainer** — the form asks you to pick one.
- **You can nominate someone else.** OpenAI says developers can apply for their own project or nominate another maintainer.
- **Rolling review.** Selected applicants are notified by email; there is no batch date to wait for.

## How to apply

The form is at [openai.com/form/codex-for-oss/](https://openai.com/form/codex-for-oss/). It asks for:

1. First and last name
2. Email — must be the one linked to your ChatGPT account
3. Public profile URL (for example your GitHub profile; make sure it is public)
4. Public repository URL (repository visibility must be public)
5. Your role: primary maintainer or core maintainer

Submitting means accepting the Codex for Open Source Program Terms. Read them before you rush: benefits are personal, non-transferable and have no cash value; they may not be sold, shared or claimed with multiple accounts; OpenAI may ask for proof of identity or repository control during verification; and Codex Security access is limited to repositories you own, maintain or are authorised to administer.

Projects that need API credits for Codex-powered PR review or release automation can apply to the [Codex Open Source Fund](https://openai.com/form/codex-open-source-fund/) separately — that is the route to the grants of up to $25,000.

![Official Codex for Open Source page on OpenAI Developers: what the program includes and who should apply](../../../assets/images/blog/codex-for-oss-free-chatgpt-pro-2.png)

*Official Codex for Open Source page (captured 2026-12-20): the three benefits and the "who should apply" guidance.*

## What it does not cover

- **Not a free API key.** The six months are a ChatGPT Pro subscription with Codex. Running the Codex CLI with your own API key is billed to your API account.
- **ChatGPT Pro's bundled API credits are a different benefit.** Eligible Pro and Business subscriptions can claim $100–$500 per month in API credits, but OpenAI's documentation says those credits do not cover Codex usage through API keys and do not raise your signed-in Codex limits.
- **Tool choice is yours.** OpenAI explicitly says developers should use the tools they prefer — it names Codex, OpenCode, Cline, pi and OpenClaw — and the program supports that work. You are not locked into one CLI.

## If you don't qualify (or the wait is too long)

The same tools work with any OpenAI-compatible endpoint. On [Poixe AI](/blog/posts/en/openrouter-vs-poixe-ai-2026/) you get 186 model IDs behind one key and one base URL (`https://api.poixe.com/v1`), billed at official list price × 0.8 with a $5 minimum top-up, including Claude, Gemini, GPT and DeepSeek models side by side, plus roughly 106 free IDs for testing automation before you spend. For a maintainer bot that reviews PRs, a cheap default model with a frontier fallback usually costs less per month than a single Pro seat.

## Sources

- [Codex for Open Source — OpenAI Developers](https://developers.openai.com/community/codex-for-oss): benefits, tool list, who should apply (checked 2026-12-20)
- [Codex for Open Source application form](https://openai.com/form/codex-for-oss/): fields, rolling review, nomination, who can apply (checked 2026-12-20)
- [Codex Open Source Fund](https://openai.com/form/codex-open-source-fund/): $1 million fund, grants up to $25,000 in API credits (checked 2026-12-20)
- [Codex for Open Source Program Terms](https://developers.openai.com/codex/codex-for-oss-terms): personal, non-transferable benefits; verification; Codex Security scope (checked 2026-12-20)
- [API credits for ChatGPT subscribers — OpenAI Developers](https://developers.openai.com/api/docs/guides/chatgpt-api-credits): Pro/Business credit amounts and the exclusion for Codex via API keys (checked 2026-12-20)
- [Charlie Marsh on X, 2026-09-15](https://x.com/charliermarsh/status/2099965140233847246): program renewed with $100 Pro plans, grants doubled from 5,000 to 10,000
- [Poixe AI docs — Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url) · [models](https://api.poixe.com/v1/models) (186 IDs, checked 2026-12-20) · [pricing](https://poixe.com/pricing) (×0.8, $5 minimum) · [free models](https://poixe.com/products/free) (~106)
