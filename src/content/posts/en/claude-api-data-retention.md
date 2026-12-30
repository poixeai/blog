---
title: "Claude API data retention: Opus 5.6's 30-day rule, the 400 error, and who still gets ZDR (December 2026)"
pubDatetime: 2026-12-30T04:20:00Z
modDatetime: 2026-12-30T04:20:00Z
description: "Claude API data retention changed for Claude Opus 5.6: Anthropic designated it a Covered Model on 21 December 2026, so prompts and outputs are kept for 30 days unless your org qualifies for zero data retention. The full Covered Model list, the exact 400 error, how to enable 30-day retention per workspace, Claude Code rules, and what none of this does for you behind a relay."
tags: [claude, api-security, data-retention, anthropic, zero-data-retention]
draft: false
ogImage: "../../../assets/images/blog/claude-api-data-retention-cover.png"
---

![Claude Platform docs listing the Covered Models that require 30-day data retention](../../../assets/images/blog/claude-api-data-retention-cover.png)

*Claude Platform docs, captured 2026-12-30: the Covered Model list (Fable 5.x, Mythos 5.x, Opus 5.6) and the two ways to use them under zero data retention.*

If you are searching for **Claude API data retention** after upgrading to Opus 5.6, the short version: on **21 December 2026** Anthropic designated Claude Opus 5.6 a **Covered Model**, which means prompts and completions sent to `claude-opus-5-6` are retained for **at least 30 days** by default, and a zero data retention (ZDR) arrangement that covered Opus 5.5 does **not** automatically cover it. Requests from a non-qualifying ZDR organization fail with a **400 `invalid_request_error`** instead of falling back to retention.

The Information [reported on 29 December](https://www.theinformation.com/articles/anthropics-new-data-policy-opus-model-sparks-backlash) that the policy has drawn complaints from business customers, because software companies that promised their own customers no storage now have a model upgrade that breaks that promise. Here is what the primary documents actually say.

## Which models keep data for 30 days

The [Covered Models support article](https://support.claude.com/en/articles/15425695-covered-models) lists seven models. The policy behind it took effect **9 June 2026**; each model is added on its designation date.

| Model | Designated | Status |
|---|---|---|
| **Claude Opus 5.6** | 21 Dec 2026 | Generally available |
| Claude Mythos 5.2 | 9 Nov 2026 | Limited availability |
| Claude Fable 5.2 | 9 Nov 2026 | Generally available |
| Claude Mythos 5.1 | 31 Aug 2026 | Limited availability |
| Claude Fable 5.1 | 31 Aug 2026 | Generally available |
| Claude Mythos 5 | 9 Jun 2026 | Limited availability |
| Claude Fable 5 | 9 Jun 2026 | Generally available |

Everything else — Opus 5.5, Sonnet 5.6, Sonnet 5.5 and older — stays under your existing agreement and retention settings. Opus 5.6 is the first Opus model on the list, which is why it landed harder than the Fable and Mythos launches.

## What the 30 days actually means

From the [Covered Models policy](https://support.claude.com/en/articles/15425996-data-retention-practices-for-covered-models):

- **30-day minimum retention.** Prompts and completions are kept, then deleted automatically after 30 days — unless automated trust and safety systems flag the content or the law requires keeping it.
- **Flagged sessions can stay up to 2 years.** Anthropic's [API retention docs](https://platform.claude.com/docs/en/manage-claude/api-and-data-retention) say this applies even with ZDR or HIPAA arrangements in place.
- **No training without explicit permission.** Anthropic repeats that commercial data is not used to train models unless the customer expressly agrees.
- **Automated review by default.** Human review happens only through a controlled access path (for example, after a safety flag), by a small set of approved reviewers, with each access logged.
- **Retention follows the model, not the product.** It applies on the Claude API, Claude Platform on AWS, Claude apps, Amazon Bedrock, Google Cloud Agent Platform and Microsoft Foundry.

## The 400 error you will see

On the Claude API, a request to a Covered Model from an org or workspace whose retention setting does not satisfy the rule returns:

```json
{
  "type": "error",
  "error": {
    "type": "invalid_request_error",
    "message": "In order to access this model, your organization or workspace must have data retention enabled."
  }
}
```

Claude Mythos models return a **404 `not_found_error`** instead — and a 404 can also mean you simply don't have access, so confirm with your account team before you go turning retention on. On Amazon Bedrock and Google Cloud the request errors until you enable data retention in Bedrock or data sharing in Google Cloud, in each region you use.

## Who is not affected

- **Consumer plans.** Claude Free, Pro, Max and Ultra are unchanged, including Claude Code used under those subscriptions.
- **Standard API organizations.** If your Claude API org keeps data on standard terms, you already meet the 30-day requirement. Nothing to configure.
- **ZDR orgs staying on older models.** Legacy ZDR still works for Opus 5.5 and earlier.

## How to keep ZDR with Opus 5.6

There are only two routes, and both require Anthropic to say yes first.

**1. Legacy ZDR eligibility.** Anthropic says eligible enterprises can keep using Legacy ZDR on Opus 5.6 for their own internal use and for products whose users cannot prompt Claude, once eligibility is confirmed and any required terms are accepted. Where you ask depends on your setup:

| Your situation | What to do |
|---|---|
| You have an account team | Ask them to confirm eligibility; for promptable offerings you must accept the Platform Zero Data Retention terms first |
| You resell Claude to your own customers | Account team confirms eligibility; non-promptable offerings don't need the extra terms |
| No account team | Apply in the Verification Portal — not every applicant is approved |

**2. Enterprise Frontier Safeguards (EFS) ZDR.** In public beta: the customer stores the 30 days of retained data in cloud storage it controls, and Anthropic's automated systems monitor it for abuse. EFS is not HIPAA-eligible, so don't put PHI in an EFS workspace.

## If you just need Opus 5.6 and can live with 30 days

An org with a Legacy ZDR arrangement turns retention on **per workspace**, at `platform.claude.com/data-controls/retention`: pick the workspace, select **Standard data retention** (called **Anthropic managed** in some EFS-approved orgs), accept the terms, then reload to verify.

Two traps from the docs themselves:

- The setting covers **every model called from that workspace**, not just Covered Models. If you flip it on in your main workspace, your Opus 5.5 and Sonnet calls there are retained too. Create a dedicated workspace for Opus 5.6 instead.
- Requests from users who never picked a workspace land in the **default workspace**. If retention is on there, those are retained as well — and if the console says the default workspace's retention is managed at organization level, use a different workspace.

![Steps to enable 30-day retention for a workspace in the Claude Console](../../../assets/images/blog/claude-api-data-retention-2.png)

*The console path and steps, from the "Enable 30-day retention for a workspace" section of the API data retention docs, captured 2026-12-30.*

## Claude Code, briefly

Claude Code is ZDR-eligible under two separate offerings. With **pay-as-you-go API keys** from a commercial org, it is covered when that org has Legacy ZDR for the Claude API — and an existing agreement still has to be checked against Opus 5.6, which is now the default model on most plans. On **Claude Enterprise**, Claude Code has its own ZDR offering, enabled separately by Anthropic, not configurable from admin settings; and where the org can't use a Covered Model, it shows as disabled in `/model` and the server rejects it anyway. One detail that survives: with metrics logging on, productivity data such as usage stats is exempted from ZDR and may be retained.

## Calling Claude through a relay changes nothing in your favor

This is where most readers of this blog sit. If you call Claude through an API relay like [Poixe AI](https://poixe.com/pricing), the request that reaches Anthropic is made from the relay operator's Anthropic organization — not yours. Your own ZDR agreement, if any, does not attach to it, and you have no workspace on the Console where you could flip the 30-day setting for yourself. Whatever retention applies is whatever the operator's org is configured for.

For context, Poixe lists `claude-opus-5-6` at 8.0 折 — **$3.20 input / $16.00 output per million tokens**, $0.16 cache read, from $5 top-up, Anthropic-compatible endpoint at `https://api.poixe.com` (no `/v1`). Cost-wise that's the cheapest way to try the model. But if a customer contract says "no storage", a relay cannot sign that for you: use the direct API with confirmed ZDR, or EFS, or stay on Opus 5.5.

## A note on how the policy was worded

Anthropic's changelog post on 21 December was first titled "Claude Opus 5.6 requires data retention by default" and was updated on 22 December: the current headline is [Claude Opus 5.6 and data retention](https://claude.com/changelog/claude-opus-5-6-data-retention) and opens with who is *not* affected. A [CASRAI comparison](https://casrai.org/news/claude-opus-5-6-zero-data-retention-30-days-health-records-2026) of archived copies documents the edit. The technical docs are stiffer than the blog post: they still say not every organization with a Legacy ZDR arrangement is eligible to use Opus 5.6 under it.

## What to do this week

- Audit any Claude call path that assumes ZDR, and grep for `claude-opus-5-6` in configs and gateway defaults.
- If you run on standard API terms: nothing to do, you already meet the rule.
- If you have Legacy ZDR and need Opus 5.6: ask your account team (or apply via the Verification Portal), and meanwhile pin Opus 5.5.
- If you are on a relay: treat retention as the operator's policy, not yours.

## Sources

- Anthropic, [API and data retention](https://platform.claude.com/docs/en/manage-claude/api-and-data-retention) (read 2026-12-30)
- Anthropic Support, [Covered Models](https://support.claude.com/en/articles/15425695-covered-models) and [Data retention practices for Covered Models](https://support.claude.com/en/articles/15425996-data-retention-practices-for-covered-models)
- Anthropic, [Claude Opus 5.6 and data retention](https://claude.com/changelog/claude-opus-5-6-data-retention) (21 Dec 2026, updated 22 Dec)
- Claude Code docs, [Zero data retention](https://code.claude.com/docs/en/zero-data-retention)
- The Information, [Anthropic's New Data Policy for Opus Model Sparks Backlash](https://www.theinformation.com/articles/anthropics-new-data-policy-opus-model-sparks-backlash) (29 Dec 2026, paywalled; summarized by TMCnet)
- CASRAI, [Zero data retention no longer automatic on Claude Opus 5.6](https://casrai.org/news/claude-opus-5-6-zero-data-retention-30-days-health-records-2026) (third-party archive comparison)
- Poixe AI, [pricing](https://poixe.com/pricing), `price_v2` and `/v1/models` (188 model IDs, checked 2026-12-30)
