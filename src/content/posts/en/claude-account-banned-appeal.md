---
title: "Claude account banned: why it happens, how to appeal, and what still works (2026)"
pubDatetime: 2026-12-17T00:10:00Z
modDatetime: 2026-12-17T00:10:00Z
description: "Anthropic's help center lists three ban reasons and one appeal form, gated behind a claude.ai login. What to check first, how the appeal works, what the Usage Policy forbids you from doing next, and the API-key route that needs no claude.ai account."
tags: [claude, account, troubleshooting, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-account-banned-appeal-cover.png"
---

![Claude Help Center: Safeguards warnings and appeals](../../../assets/images/blog/claude-account-banned-appeal-cover.png)

*Claude Help Center's "Safeguards warnings and appeals" article, captured 2026-12-17. The ban reasons, the appeal button and the login requirement are all on this one page.*

Search interest in getting a Claude account back spikes every time Anthropic changes a policy or ships a new safeguard. The useful part: Anthropic's Help Center actually spells out why accounts get banned, where the appeal form lives, and what you still get access to afterwards. Below is that page, plus what the current Usage Policy says you must not do next — because the most common "fix" is itself a violation.

## The three reasons Anthropic itself lists

The Help Center article **Safeguards warnings and appeals** (dated October 31, 2026) says: "As part of our safety process, we may ban an account for a variety of reasons," and then names three:

- **Repeated violations of our Usage Policy**
- **Account creation from an unsupported location**
- **Terms of Service violations**

That list is deliberately short, and Anthropic does not publish the exact triggers behind an automatic review. If your ban notice gives no reason, these three categories are where to start.

Anthropic separately warns users whose prompts appear to break the Usage Policy, and warns before it bans. For **API customers**, the article says those warnings are "linked to ongoing thresholds of violative behavior across their entire API account" — so API bans are about accumulation, not one flagged prompt. If you think a warning was a mistake, the article asks you to email with your account details.

## Banned, or just out of quota?

| What you see | What it usually means | What to do |
|---|---|---|
| "You've reached your usage limit" | A quota, not a ban | Wait for the reset |
| Login lands on a restricted screen with an appeal form | Account suspended or terminated | Use the appeal form — it's on that screen |
| Your account is fine, but an organization you belong to is paused | Org on hold after unusual activity | Restricted screen lists each org; click "Request a review" |

The distinction matters because the restricted-account screen is the only door to the appeal: the article says plainly, "You must be logged in to access the appeal form."

## How the appeal works

1. Go to **claude.ai** and log in with the banned account.
2. On the restricted screen, fill in the appeal form. The article says Anthropic's Safeguards team "can further investigate why your account was disabled."
3. While you're there: banned Free, Pro, Max and Ultra accounts can still log in to export data or delete the account, without contacting support. Deep exports "may be restricted depending upon the Usage Policy violation associated with your account."
4. Expect a wait. The page currently carries a note that response times are longer than normal because of a recent launch and higher email volume.

The single most important detail: if you cannot log in at all, this route does not open, because Anthropic gates the form behind the login. The article offers no alternate channel for that case.

## What not to do next

The Usage Policy (the version effective November 12, 2026) makes several understandable reactions into fresh violations:

- **Don't open another account.** The policy prohibits circumventing a ban "through the use of a different account, such as the creation of a new account, use of an existing account, or providing access to a person or entity that was previously banned."
- **Don't lend your account to someone who was banned.** Same sentence, same clause.
- **Don't run more accounts to dodge detection**, or to get around product guardrails.
- **Don't resell, proxy or "share" Claude.** The policy bars providing access "through unauthorized means, including services that route requests through consumer subscriptions or misrepresent the product or client being used." That covers the "cheap Max account" and subscription-sharing setups.
- **Don't feed Claude's output into model training** without Anthropic's authorization.

If you are appealing, any of the above makes the appeal harder to win. If you are not banned, they are the things most likely to get you there.

## If what you actually need is an API endpoint

A consumer account on claude.ai and an API key are two different credentials with two different billing relationships. Tools like Claude Code read a base URL and a key — they never ask for a claude.ai login:

```bash
export ANTHROPIC_BASE_URL="https://api.poixe.com"   # no /v1
export ANTHROPIC_AUTH_TOKEN="your-poixe-key"
```

Poixe AI is a pay-per-token API platform, so there is no consumer account involved: you top up a balance and call models. As checked on 2026-12-17, it lists 186 models, including the Claude family (`claude-sonnet-5-5`, `claude-opus-5-5`, `claude-fable-5-2`, `claude-haiku-5-5`), every request is billed at the official rate minus a flat 20% platform discount (**8.0 折**), and the minimum top-up is **$5**. About 106 of the 186 models can be called on free daily quotas, though the Claude models are paid.

Two honest caveats. First, this route does not recover a banned account — it is simply a separate credential, so it keeps working for the work itself. Second, API usage has its own safeguards: the warnings described above accumulate across the API account, so the Usage Policy applies there too.

## Sources

- Claude Help Center — Safeguards warnings and appeals: https://support.claude.com/en/articles/8241253-safeguards-warnings-and-appeals (checked 2026-12-17)
- Anthropic — Usage Policy: https://www.anthropic.com/legal/aup (checked 2026-12-17)
- Poixe docs — Claude Code setup: https://docs.poixe.com/en/use-cases/code/claude-code
- Poixe docs — Base URL: https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe docs — Pricing and discounts: https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe AI pricing: https://poixe.com/pricing
- Poixe AI free models: https://poixe.com/products/free
- Model list: https://api.poixe.com/v1/models (186 models, checked 2026-12-17)
