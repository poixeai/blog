---
title: "Claude API key: how to get one in 2026, the $5 minimum and the env vars Claude Code reads"
pubDatetime: 2026-12-18T07:20:00Z
modDatetime: 2026-12-18T07:20:00Z
description: "Create a Claude API key in the Claude Console step by step: the three key types, expiry rules, the $5 prepaid minimum, why there is no free tier, plan credits that do not work in Claude Code, and the relay route when you have no overseas card."
tags: [claude, api-keys, claude-code, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-api-key-how-to-get-cover.png"
---

![Claude Platform docs page: Get your Claude API key](../../../assets/images/blog/claude-api-key-how-to-get-cover.png)

*Claude Platform's official "Get your Claude API key" page — the three-step Console flow. Screenshot 2026-12-18.*

A Claude API key comes from the Claude Console at `platform.claude.com`, not from the claude.ai chat app, and a Claude Pro subscription does not include one. Creating the key takes about a minute; the parts that actually stop people are the prepaid credit minimum, the key type and scope you pick, and the environment variable Claude Code reads. Here is the whole path, checked against Anthropic's docs on December 18, 2026.

## What a Claude API key is, and what it is not

Anthropic splits keys in two: a **Developer API key** calls Claude, and an [Admin API key](https://platform.claude.com/docs/en/manage-claude/admin-api-keys) manages an organization (it cannot call models). This guide is about the first one.

The Console is a separate product from the Claude apps. Keys live there, usage is billed to the Console organization, and a Max or Team plan only reaches the API through monthly credits you claim — the chat subscription itself never becomes an API balance.

## Create a Claude API key, step by step

1. Sign in at [platform.claude.com](https://platform.claude.com/) (or create an account).
2. Open the API keys page: `platform.claude.com/keys/api-keys`.
3. Click **Create key**. If the dialog first offers other ways to connect, click **Somewhere else**.
4. Name the key and pick its settings — **Expires**, **Linked account**, **Scope**.
5. Copy the key. The Console shows the full value only once; if you lose it, delete it and create another.

If **Create key** is missing or greyed out, either your role does not allow it or an organization admin switched key creation off on the Security page (`Allow creating new API keys`, plus a separate switch for the default workspace).

Who can create what:

| Key type | Who can create it |
|---|---|
| Personal key, one workspace | Workspace Developer / Limited Developer / Workspace Admin in that workspace |
| Personal key, organization scope | Organization developers and admins |
| Service account key | Organization admins only |

## The three key types (and which one to pick)

| Type | Acts as | Use it for | Stops working when |
|---|---|---|---|
| Personal | You, with your roles | A tool only you run | You leave or are removed from the organization |
| Service account | A service account | Shared or unattended workloads | The service account is archived |
| Workspace (legacy) | Nobody | Old integrations only — do not use for new ones | The workspace is archived |

A personal or service account key is scoped to **one workspace** or to the **organization**. An organization-scoped key works across workspaces, but then every request has to name the workspace in the `anthropic-workspace-id` header — one more thing to get wrong.

## Expiry: 3 hours to never

You choose the expiration at creation and cannot change it later: presets of **3 hours, 1 day, 7 days or 30 days**, a custom date, or **Never** for keys you keep in a secrets manager. If the organization sets a maximum expiration policy, the Console caps presets at that maximum and hides **Never**. Anthropic emails the creator before expiry if the key lasts at least 3 days.

After expiry, requests return **401 `authentication_error`**. An expired key can only be deleted, not re-enabled, so plan for a new key rather than trying to revive the old one.

## Before the key answers: prepaid credits

Claude API usage is prepaid. Anthropic's pricing FAQ is direct: there is **no free tier or self-serve trial, and new accounts do not include free credits**. On the Billing page (`platform.claude.com/settings/billing`) you buy credits, and the **minimum purchase is $5**. Auto-reload can top the balance back up when it falls below a threshold you set.

Four rules worth reading before you load a card:

- Purchased credits **expire one year** from purchase and are **non-refundable**.
- Only successful API calls are billed — but a request that was on track to succeed is still charged if your client disconnects or times out.
- If the balance hits zero, the API refuses calls until you add credits.
- A payment problem shows up as **402 `billing_error`**.

Subscriptions with credits: Max includes **$100/month**, Ultra **$200/month**, Team **$20 per Standard seat** and **$100 per Premium seat**, pooled into one balance capped at **$500/month**. Free, Pro and Enterprise are not eligible, new subscribers can claim after 7 days, and the monthly credits are spent before purchased ones — but they **cannot be used in Claude Code or the Claude apps**. For Claude Code you are back to the Billing page.

## Using the key: the env var and the headers

```bash
export ANTHROPIC_API_KEY="sk-ant-..."
```

The SDKs and the CLI read `ANTHROPIC_API_KEY` automatically. A raw HTTP request sends it as `Authorization: Bearer ...`, or the legacy `x-api-key` header — **send only one**, not both. To point a client at a different host, set `ANTHROPIC_BASE_URL` or pass `--base-url`. The CLI also reads `ANTHROPIC_AUTH_TOKEN` for short-lived admin tokens, and an `ANTHROPIC_API_KEY` or `ANTHROPIC_AUTH_TOKEN` in your environment overrides any profile; `ant auth status` prints which credential won. For a one-off run, `--api-key-stdin` takes the key on stdin.

## When it returns 401

- **401 `authentication_error`** — malformed, revoked or expired key. Check the key came from the org/workspace you are billing, and that it has not passed its expiry.
- **Empty response or "credit balance" complaint** — the key is fine, the organization has no credits left.
- **402 `billing_error`** — payment details.
- **Create key disabled** — admin setting on the Security page.

Also check that a stale `ANTHROPIC_AUTH_TOKEN` or a CLI profile is not shadowing the key you just exported.

## If you are ordering from China: the relay route

Anthropic's Console takes cards, Apple Pay and Google Pay, and has no free tier — which is where an Anthropic-compatible relay comes in. Poixe AI speaks the Messages protocol on the same key as 185 models across OpenAI, Anthropic and Gemini endpoints.

![Poixe docs: create a token page](../../../assets/images/blog/claude-api-key-how-to-get-2.png)

*Poixe's "create a token" doc: name, expiry, USD budget, optional rate limit and model allowlist. Screenshot 2026-12-18.*

- Create a token at `poixe.com/token`: name, expiry, USD budget and quantity, with optional rate limit and model restrictions per token.
- Claude Code: `ANTHROPIC_BASE_URL=https://api.poixe.com`, `ANTHROPIC_API_KEY=<your token>`. Raw HTTP: `POST https://api.poixe.com/v1/messages` with `anthropic-version` and `X-Api-Key`.
- OpenAI-compatible endpoints sit under `https://api.poixe.com/v1`; top-ups run through Stripe and start at **$5** (cards, Alipay, WeChat and ACH — whatever the payment page shows that day).

Snapshot of Claude prices on Poixe (USD per 1M tokens, input / output, list → 8.0 折):

| Model | List | Poixe 8.0 折 |
|---|---|---|
| `claude-haiku-5-5` | $0.10 / $0.50 | **$0.08 / $0.40** |
| `claude-sonnet-5-5` | $2 / $10 | **$1.60 / $8** |
| `claude-opus-5-5` | $4 / $20 | **$3.20 / $16** |
| `claude-fable-5-2` | $8 / $40 | **$6.40 / $32** |

## TL;DR

- Key: sign in at `platform.claude.com` → `keys/api-keys` → Create key → copy it once.
- No free tier; prepaid credits, **$5 minimum**, expire after one year, non-refundable.
- Max/Ultra/Team credits exist but **do not work in Claude Code**.
- Env var `ANTHROPIC_API_KEY`; `ANTHROPIC_BASE_URL` changes host; send either `Authorization` or `x-api-key`, never both.
- Expired keys are not revivable: 401 `authentication_error` until you create a new one.

## Sources

- Claude Platform docs, Get your Claude API key: https://platform.claude.com/docs/en/get-api-key
- Claude Platform docs, Developer API keys (types, expiry, roles, workspace header): https://platform.claude.com/docs/en/manage-claude/api-keys
- Claude Platform docs, Pricing FAQ (no free tier, $5 minimum): https://platform.claude.com/docs/en/about-claude/pricing
- Claude Platform docs, API credits for Max, Ultra and Team plans: https://platform.claude.com/docs/en/about-claude/api-credits-for-subscribers
- Claude Platform docs, Errors (401, 402): https://platform.claude.com/docs/en/api/errors
- Claude Platform docs, CLI authentication (env vars, profiles, precedence): https://platform.claude.com/docs/en/cli-sdks-libraries/cli/authentication
- Anthropic Help Center, How do I pay for my Claude API usage? (prepaid credits, auto-reload, expiry, refunds): https://support.claude.com/en/articles/8977456-how-do-i-pay-for-my-claude-api-usage
- Poixe AI docs, create a token: https://docs.poixe.com/cn/docs/dashboard/create-tokens
- Poixe AI docs, billing and top-up: https://docs.poixe.com/cn/docs/dashboard/top-up
- Poixe AI docs, Claude Code setup: https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe AI pricing feed (Claude tab, snapshot 2026-12-18): https://poixe.com/pricing and https://backend.poixe.com/api/tool/price_v2
- Poixe AI model list: https://api.poixe.com/v1/models
