---
title: "GitHub Copilot code review now bills the organization by default: what one review costs, the setting name, and the 30% discount that ends December 31 (December 2026)"
pubDatetime: 2026-12-29T23:20:00Z
modDatetime: 2026-12-29T23:20:00Z
description: "If a Copilot Business or Enterprise organization never saved a billing choice, code reviews by licensed members now bill to the organization that owns the repository — effective December 30, 2026. Here is the policy name, the AI credit estimates per review (Lite $0.25, Balanced $1.50, Max $10 average), the attribution rules, and the 30% Adaptive discount that expires December 31."
tags: [github-copilot, billing, ai-credits, code-review, github]
draft: false
ogImage: "../../../assets/images/blog/copilot-code-review-billing-organization-cover.png"
---

![GitHub changelog, November 25, 2026: Copilot code review billing will default to the organization from December 30, 2026](../../../assets/images/blog/copilot-code-review-billing-organization-cover.png)

*GitHub's November 25, 2026 changelog: "those reviews will be billed to your organization starting December 30, 2026."*

If your organization or enterprise runs **Copilot Business or Enterprise** and never explicitly saved a billing choice for code review, the default changed on **December 30, 2026**: reviews requested by members who hold a paid Copilot license are now billed to the organization that owns the repository, instead of using the member's own Copilot entitlement. GitHub announced the switch on November 25; the grace period ended today. If you already selected **Member** or **Organization**, nothing moved.

The bill is not a flat fee. It is GitHub AI Credits, and the number of credits a review burns depends on an effort level most teams never look at.

## Who pays, after the default flip

| Saved billing choice | Who pays from 2026-12-30 |
|---|---|
| Nothing saved | The **organization** that owns the repository (new default) |
| Member | The member's Copilot entitlement (unchanged) |
| Organization | The organization (unchanged) |
| No AI Credits paid usage, billing lock, or no billable customer | Set to **Member** |
| Enterprise manages the policy | The enterprise owner makes the choice, not the org admin |
| Members without a Copilot license | Separate setting, unchanged |

Organization billing requires AI Credits paid usage; a budget is optional. GitHub's own changelog notes the change "can increase your organization's spending."

## Where the setting actually lives

Organization settings → **Copilot** → **Policies** → **"Choose how members with a Copilot license are billed"**. The three options, as the docs describe them:

- **Default** — bills the organization; shown when an administrator has never saved a choice.
- **Member** — uses the member's Copilot entitlement. The docs add a sentence worth reading twice: if the member's quota is exhausted, the code review fails.
- **Organization** — bills the organization that owns the repository.

There is also a **"Default review effort level"** policy for automatic reviews (organizations set it, enterprise can set it, repository admins can override per repo). The default is Balanced.

## What one review costs

GitHub prices everything in AI credits: **1 AI credit = $0.01 USD**. For code review the docs publish an estimate per effort level:

| Review effort | Typical range per review | Approximate average |
|---|---|---|
| Lite | $0.05 – $1 | **$0.25** |
| Balanced (default) | $0.25 – $5 | **$1.50** |
| Max | $1.50 – $25 | **$10** |

![GitHub Docs, "Estimated consumption": Lite $0.05 to $1 average $0.25; Balanced $0.25 to $5 average $1.50; Max $1.50 to $25 average $10](../../../assets/images/blog/copilot-code-review-billing-organization-2.png)

*GitHub Docs, "Estimated consumption" in the agentic code review page, captured 2026-12-30.*

Three things these numbers exclude or hide:

- **GitHub Actions minutes.** The agentic part of a review runs on Actions runners. Private repositories consume Actions minutes; public repositories are free; self-hosted runners don't consume minutes.
- **Size and instructions.** Consumption rises with pull request size and repository custom instructions, so a big PR can leave the range entirely.
- **The model.** Copilot code review picks its model automatically, does not disclose it, and model switching is not supported — it may even use models that aren't enabled on your organization's Models page (that page only controls Copilot Chat). For most Copilot features you can look up a per-token price; here you can't.

Extras: **Secret Protection AI Scan**, when enabled, adds 2 to 10 AI credits per scan ($0.02–$0.10), rounded up per file at 2 credits per MiB. **Adaptive** effort lets Copilot choose Lite, Balanced or Max within your configured maximum — and it is the subject of the next paragraph.

## The 30% discount ends December 31

Through **December 31, 2026**, automatic Copilot code reviews that run with **Adaptive** effort receive a **30% discount**. From January 1 they bill at the numbers above. So the sequence this week is: the payer flipped to the organization on December 30, and the only discount on automatic reviews expires the next day.

For scale: 20 pull requests per developer per month at the Balanced average of $1.50 is **$30 per developer per month**. A 20-developer org is around **$600 a month** before Actions minutes, before any Max review at $10 average, and before secret scans.

## What that is in tokens, if you ran it yourself

Because the review model isn't disclosed, the fair comparison is token-equivalent. At Poixe AI's 8 折 price for `claude-opus-5-6` — **$3.20 / $16** per million tokens, cache $0.16 (checked 2026-12-30, `price_v2`):

| One review (average) | Equivalent Opus 5.6 input tokens | Equivalent Opus 5.6 output tokens |
|---|---|---|
| Lite, $0.25 | 78,125 | 15,625 |
| Balanced, $1.50 | 468,750 | 93,750 |
| Max, $10 | 3,125,000 | 625,000 |

On `claude-sonnet-5-6` ($1.60 / $8), the $1.50 Balanced average would be 937,500 input or 187,500 output tokens. If you want a known model, your own key and a per-review price you can predict, the alternative is running the review yourself — the four vendors and the token math are in [AI code review pricing in 2026](https://poixeai.github.io/blog/posts/en/ai-code-review-pricing-2026/).

## The 5-minute check

1. Open organization **Settings → Copilot → Policies** and find "Choose how members with a Copilot license are billed." No saved choice means you are on organization billing as of December 30.
2. Pick **Member** if you want reviews to stop when a member's quota runs out; pick **Organization** if you want continuity, including automatic reviews on every push.
3. Check **Default review effort level** — Balanced averages $1.50; Lite averages $0.25 and Max $10.
4. If the organization pays, set a **budget**: when an organization budget, cost center budget or enterprise spending limit runs out, code reviews are blocked along with other AI-credit features.
5. Find the spend: billing usage report filtered by `workflow_path` = `dynamic/agents/copilot-pull-request-reviewer`, and Actions metrics filtered by the `copilot-pull-request-reviewer` workflow.
6. Know the attribution: automatic reviews bill the PR author, manually requested reviews bill the requester, PRs authored by the Copilot cloud agent bill the human co-author first and the organization only if that fails, and other bots' PRs bill the organization directly.
7. If you also enabled code review for members **without** a Copilot license: that setting didn't change, they have no monthly allowance, and their credits land on the organization as additional usage rather than any individual's budget.

## Sources

- [Copilot code review billing will default to the organization — GitHub Changelog, November 25, 2026](https://github.blog/changelog/2026-11-25-copilot-code-review-billing-will-default-to-the-organization/)
- [Models and pricing for GitHub Copilot — GitHub Docs](https://docs.github.com/en/copilot/reference/copilot-billing/models-and-pricing) (1 AI credit = $0.01; code review is an exception with an undisclosed model)
- [Agentic code review — GitHub Docs](https://docs.github.com/en/copilot/concepts/agent-capabilities/agent-powered-workflows-and-operations/code-review) (estimated consumption, 30% Adaptive discount through December 31, 2026, attribution, budgets, Secret Protection scan)
- [Configuring code review by GitHub Copilot — GitHub Docs](https://docs.github.com/en/copilot/how-tos/copilot-on-github/set-up-copilot/configure-code-review) (policy names and option descriptions)
- [GitHub Copilot code review will start consuming GitHub Actions minutes on June 1, 2026 — GitHub Changelog](https://blog.github.com/changelog/2026-04-27-github-copilot-code-review-will-start-consuming-github-actions-minutes-on-june-1-2026/)
- [Poixe AI pricing (`price_v2`) and `/v1/models`, queried 2026-12-30](https://poixe.com/pricing)
