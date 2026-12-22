---
title: "Claude Opus 5.6 in GitHub Copilot: which plans get it, why admins must enable it, and what it costs (December 2026)"
pubDatetime: 2026-12-22T20:05:00Z
modDatetime: 2026-12-22T20:05:00Z
description: "GitHub Copilot added Claude Opus 5.6 and Claude Sonnet 5.6 on 21 December 2026: Opus 5.6 is limited to Pro+, Max, Business and Enterprise, it is off by default for Business/Enterprise admins, and both are billed at Anthropic list price under usage-based billing. Plan table, the retention rule, Copilot's per-token prices, and the 8.0 折 alternative on Poixe AI."
tags: [github-copilot, claude-opus-5-6, claude-sonnet-5-6, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-opus-5-6-github-copilot-cover.png"
---

![GitHub's changelog header for Claude Opus 5.6 and Claude Sonnet 5.6 in GitHub Copilot](../../../assets/images/blog/claude-opus-5-6-github-copilot-cover.png)

*GitHub's announcement graphic, 21 December 2026: the Copilot model picker with Claude Opus 5.6 selected.*

**Claude Opus 5.6 and Claude Sonnet 5.6 are now generally available in GitHub Copilot** — and unlike most model add-ons, the two are not available to the same people. GitHub's changelog entry on 21 December lists Opus 5.6 for the top plans only, switched off by default inside Business and Enterprise organisations, and billed at Anthropic's list price rather than a flat seat fee. Here is the plan-by-plan picture, what an admin has to click, and the arithmetic if you would rather pay per token somewhere else.

## Which Copilot plans can pick Opus 5.6 and Sonnet 5.6

| Model | Copilot Pro | Copilot Pro+ | Copilot Max | Copilot Business | Copilot Enterprise |
|---|---|---|---|---|---|
| Claude Opus 5.6 | — | ✓ | ✓ | ✓ | ✓ |
| Claude Sonnet 5.6 | ✓ | ✓ | ✓ | ✓ | ✓ |

The docs are explicit that individual Free and Student plans only get models through auto model selection, so the free tier does not expose either 5.6 model in the picker. GitHub says rollout is gradual, and the models appear in the model picker of VS Code, Visual Studio, Copilot CLI, the Copilot cloud agent, the GitHub Copilot app, github.com, GitHub Mobile, JetBrains IDEs, Xcode and Eclipse.

![GitHub changelog page for Claude Opus 5.6 and Sonnet 5.6 in Copilot, captured 23 December 2026](../../../assets/images/blog/claude-opus-5-6-github-copilot-2.png)

*GitHub's changelog page, captured 23 December 2026: both models are GA, Opus 5.6 requires data retention by default.*

## Business and Enterprise: Opus 5.6 is off by default

This is the part that surprises org admins. For Copilot Business and Enterprise, **Claude Opus 5.6 is disabled by default unless your enterprise is approved for zero data retention (ZDR)**. To turn it on, an administrator has to review the data-retention notice and enable the Claude Opus 5.6 policy in Copilot settings. The reason GitHub gives: when Opus 5.6 runs without ZDR, Anthropic retains prompts and outputs to operate its safety classifiers. GitHub says that data is not used to train Anthropic's models.

Eligibility for ZDR cannot be self-served. GitHub Support cannot determine it or switch it on; organisations have to request ZDR through their GitHub account team, and even after approval an admin still has to enable the Opus 5.6 policy. Claude Sonnet 5.6 is not special-cased: it follows normal default model enablement and appears unless an admin disables the global default or that model specifically.

## What Copilot charges for them

GitHub's announcement says both models are billed at **provider list pricing under usage-based billing**, and points to its Models and pricing page. That page defines 1 AI credit = $0.01 USD and lists per-token prices straight from Anthropic's price sheet:

| Model | Input /1M | Cached input /1M | Cache write /1M | Output /1M |
|---|---|---|---|---|
| Claude Opus 5.6 | $4.00 | $0.20 | $5.00 | $20.00 |
| Claude Sonnet 5.6 | $2.00 | $0.10 | $2.50 | $10.00 |

Nothing is marked up on the token side — but nothing is discounted either. Copilot's own note about the legacy request-based multipliers says users on legacy annual plans will not receive access to new models, so the old "1 premium request = 1x" arithmetic does not apply to the 5.6 models.

## If you pay per token anyway, the 20% discount lives elsewhere

GitHub's copy of these two models costs exactly Anthropic list price. A relay that charges list price minus its platform discount charges less for identical model IDs: on [Poixe AI](https://poixe.com/pricing), the price endpoint lists `claude-opus-5-6` at $4/$20 with a `0.8` multiplier and `claude-sonnet-5-6` at $2/$10 with the same multiplier.

| Model | Copilot / Anthropic list | Poixe AI at 8.0 折 | Saving |
|---|---|---|---|
| Claude Opus 5.6 (in / out) | $4.00 / $20.00 | **$3.20 / $16.00** | 20% |
| Claude Sonnet 5.6 (in / out) | $2.00 / $10.00 | **$1.60 / $8.00** | 20% |
| Claude Opus 5.6 cache read | $0.20 | **$0.16** | 20% |
| Claude Sonnet 5.6 cache read | $0.10 | **$0.08** | 20% |

Per million tokens, checked on 22 December 2026; the Poixe model list returned 188 unique IDs that day, with both `claude-opus-5-6` and `claude-sonnet-5-6` present. Claude Code points at the Anthropic-compatible endpoint with no `/v1`:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-opus-5-6
```

Poixe also takes OpenAI-format requests at `https://api.poixe.com/v1/chat/completions`, has a $5 minimum top-up, and publishes its own Claude Code setup steps. One caveat stays true on every path: the 30-day data-retention requirement is Anthropic's, attached to the model rather than the client, so a relay cannot waive it for a zero-retention organisation.

## The honest trade-off

If your team already lives in Copilot and works on Pro+ or above, the 5.6 models are simply there — pick one in the model picker, and check the token meter if you use Opus for long agentic runs, since Opus 5.6 is 2x the input and output price of Sonnet 5.6 and it self-checks more, which means more tokens. If you are paying for tokens regardless, the same IDs at 8.0 折 plus one key across 188 models is arithmetic worth doing. What you cannot compare is admin convenience: enabling Opus 5.6 for a Business org is a policy decision, not a billing one.

## Sources

- GitHub Changelog, Claude Opus 5.6 and Claude Sonnet 5.6 in GitHub Copilot (21 December 2026): https://blog.github.com/changelog/2026-12-21-claude-opus-5-6-and-claude-sonnet-5-6-in-github-copilot/
- GitHub Docs, Supported AI models in GitHub Copilot: https://docs.github.com/en/copilot/reference/ai-models/supported-models
- GitHub Docs, Models and pricing for GitHub Copilot: https://docs.github.com/en/copilot/reference/copilot-billing/models-and-pricing
- GitHub Docs, Model multipliers for annual plans (legacy): https://docs.github.com/en/copilot/reference/copilot-billing/request-based-billing-legacy/model-multipliers-for-annual-plans
- Anthropic, Claude Opus 5.6 and Claude Sonnet 5.6 launch post: https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6
- Poixe AI model list, 188 IDs checked 22 December 2026: https://api.poixe.com/v1/models
- Poixe AI pricing: https://poixe.com/pricing
- Poixe docs, Claude Code setup: https://docs.poixe.com/cn/use-cases/code/claude-code
