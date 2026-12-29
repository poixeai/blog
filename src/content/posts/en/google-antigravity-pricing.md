---
title: "Google Antigravity pricing: free weekly quota, AI Pro $19.99, Ultra from $99.99, team seats and AI credits (2027)"
pubDatetime: 2026-12-29T22:10:00Z
modDatetime: 2026-12-29T22:10:00Z
description: "Antigravity has no subscription of its own. The $0 tier gets a weekly quota and two Gemini models, Google AI Pro ($19.99) refreshes every 5 hours and adds Gemini 4 Neon, Carbon and Orchestrator, Ultra starts at $99.99. Seat prices, AI credits, the quota Google does not publish, and what $19.99 buys at 20% off list."
tags: [antigravity, google, pricing, gemini]
draft: false
ogImage: "../../../assets/images/blog/google-antigravity-pricing-cover.png"
---

![Google Antigravity pricing page, individual plans: $0, Google AI Pro $19.99, Google AI Ultra from $99.99](../../../assets/images/blog/google-antigravity-pricing-cover.png)

*antigravity.google/pricing, individual tab, captured 30 December 2026 (CST). The page was showing USD for the United States; local prices and taxes vary by region.*

"Antigravity pricing" is a slightly misleading phrase: Google does not sell an Antigravity subscription. The agent app, CLI (`agy`), IDE extensions and mobile client are free to install, and their rate limits follow whatever Google AI plan the signed-in personal account has. So the real question is which Google AI plan you already pay for — or whether a per-token key is cheaper for how you work.

Here is the whole price list as it stood on **30 December 2026**, checked against the official pricing page, the Plans docs and Google's own Antigravity posts.

## The plans in one table

| Plan | Price (USD) | Quota refresh | Models |
|---|---|---|---|
| Individual (free) | $0 | Weekly rate limit | Gemini Helium, Gemini Hydrogen |
| Google AI Pro | $19.99/month | Every 5 hours, up to a higher weekly limit | Gemini Neon, Carbon, Helium, Hydrogen, Orchestrator, Claude Sonnet 5.5 / Opus 5.5 (thinking) |
| Google AI Ultra | From $99.99/month | Every 5 hours, highest 5-hour and weekly limits | Everything in Pro plus full access to third-party partner models |
| Gemini Team Standard | From $20/seat/month, billed annually ($25 monthly) | Per-user limits, up to 200 seats | Frontier Gemini and Orchestrator; Claude models off by default, pay-as-you-go credits |
| Gemini Team Premium | From $100/seat/month, billed annually ($125 monthly) | 5x more usage than Team Standard | Same as Standard |
| Pay as you go | $0 seat fee, prepaid credits | No seat licence; requires a Workspace account, added by an admin | Gemini and Orchestrator; Claude via prepaid credits |
| Gemini Enterprise | From $30/seat/month billed annually, or $0 seat fee consumption-only | Pooled quota and spend caps | Gemini and Orchestrator; Claude billed by tokens after admin opt-in |

Two notes that trip people up. First, a personal **Google AI Plus** subscription sits in the same row as Free in Google's docs: same weekly limit, same two models, no credit overages. Second, the free tier is not just chat: it includes the desktop app, mobile, CLI, IDE extensions, Python SDK, parallel background agents, subagents, browser use, Remote Control, Remote Agents and scheduled tasks, with unlimited Tab completions in the standalone IDE.

## What Pro and Ultra actually add

Pro is where the frontier Gemini models unlock: Gemini 4 Neon and Gemini 4 Carbon, plus **Orchestrator**, the mode that hands planning to Carbon and routine work to Hydrogen inside one task. It also adds `/boost`, multi-agent teamwork, cloud scheduled automations, and optional AI credit overages after the baseline quota runs out. Google's footnote is strict about one thing: **Claude Sonnet 5.5 and Opus 5.5 (thinking) are available on non-trial Pro subscriptions only**, while standard and promotional Pro trials get a lower entitlement and a subset of Gemini models.

Ultra, from $99.99 a month, is the same list with the highest 5-hour and weekly limits and consumer access to third-party partner models. Free trials bundled with eligible premium devices get paid Pro entitlements instead of the trial limits.

## The multi-agent features are quota multipliers

On 16 December Google Cloud announced that `/swarm` and Orchestrator are live for Google Cloud customers in Antigravity, alongside Gemini 4 Neon. Both change how fast quota disappears:

- **Orchestrator** reached near-Carbon success rates with about **24% less quota** and **19% faster** completion on average, according to Google's own benchmarks. In Gemini Enterprise it stays locked to Gemini 4 Carbon (High) and Gemini 4 Hydrogen (High).
- **`/swarm`** splits a task across parallel workers in isolated Git worktrees. Antigravity's docs warn that parallel and long-running runs consume quota faster, and that a swarm member which hits a limit pauses rather than auto-resuming. Admins can turn `/swarm` off across the app and CLI with `/teamwork`.

![Antigravity docs table of plans, quota refresh and included models](../../../assets/images/blog/google-antigravity-pricing-2.png)

*antigravity.google/docs/plans, captured 30 December 2026 (CST). "Weekly", "every 5 hours" and "highest" are the only quota numbers Google publishes.*

## AI credits, and the number Google does not publish

Paid Pro and Ultra accounts can buy AI credits for use above the baseline quota; credits are shared across personal Google surfaces and consumed at standard Gemini Enterprise consumption pricing. Overages are off until you enable them: **Settings > Usage > Model Credits > Enable AI credit overages** in the app, or `/config` in the CLI. The CLI setting lives in `~/.gemini/antigravity-cli/settings.json` as `{"useG1Credits": true}`, and `/credits` and `/usage` show the balance — the status line prints `AI Credits: <N>` and switches to a warning below 1,000.

What Google does **not** publish is how many tokens a "weekly" or "5-hour" quota contains. The docs only say limits are "primarily determined by available capacity and exist to prevent abuse", correlate with the amount of work per prompt, and are "subject to modification". Any blog quoting exact token allowances for the free or Pro plan is guessing.

## Cheaper paths: API key, pay-as-you-go, or a relay

If your work is sporadic, buying tokens beats buying a seat. Two official routes:

- **Bring your own Gemini API key** (personal accounts): add it in the app at **Settings > Models > API Keys**, or in the CLI set `modelProvider` to `gemini` in `~/.gemini/antigravity-cli/settings.json` and export `GEMINI_API_KEY`. The CLI also accepts `GOOGLE_GEMINI_BASE_URL` for a Gemini-compatible endpoint — **CLI only**, and personal keys do not work on Workspace or Enterprise accounts. Setup details are in the [Antigravity CLI API key guide](https://poixeai.github.io/blog/posts/en/antigravity-cli-api-key/).
- **Google Cloud pay-as-you-go**: $0 seat fee, token billing through `aiplatform.googleapis.com`, aimed at teams that need Cloud terms and admin controls.

For comparison, here is what the same Gemini models cost per million tokens on Poixe AI, where prices are the official list price at an 8.0 折 rate (80% of list, 20% off), on a $5 minimum top-up. Snapshot: `api.poixe.com/v1/models` (188 IDs) and the price table, 30 December 2026.

| Model | Google list (in / out) | Poixe at 8.0 折 (in / out) | What $19.99 buys (input / output) |
|---|---:|---:|---:|
| Gemini 4 Neon | $3.00 / $15.00 | $2.40 / $12.00 | 8.33M / 1.67M tokens |
| Gemini Helium | $1.50 / $7.50 | $1.20 / $6.00 | 16.66M / 3.33M tokens |
| Gemini 4 Carbon | $4.00 / $20.00 | $3.20 / $16.00 | 6.25M / 1.25M tokens |
| Claude Sonnet 5.5 | $2.00 / $10.00 | $1.60 / $8.00 | 12.49M / 2.50M tokens |

Cache reads are cheaper still (Gemini 4 Neon $0.12, Helium $0.06 per million at 8 折), which matters because Antigravity-style agents resend long context on every turn.

## How it compares with a Claude Code seat

Anthropic's list is simpler: Claude Pro is $17/month with the annual plan ($200 up front) or $20 billed monthly, and includes Claude Code; Max is $100 a month, and the former Max 20x is now Ultra at $200. Antigravity's $19.99 Google AI Pro is the closest equivalent, with the difference that the bundled coding agent is Gemini's, and the Claude models exposed inside Antigravity are 5.5-generation (Sonnet 5.5 and Opus 5.5 thinking), not the 5.6 models Anthropic ships on its own plans.

## Fine print worth reading twice

- **Trials are not the paid tier.** Standard and promotional Pro trials get lower quotas and fewer models; Neon, Carbon, Orchestrator and Claude models are paid-plan entitlements.
- **Billing cadence changes the team price by 25%.** Team Standard is $20 per seat billed annually and $25 billed monthly; Team Premium is $100 versus $125.
- **Claude inside Antigravity is pay-as-you-go for teams.** On Team plans third-party models are off by default and need prepaid credits enabled by an admin in the Gemini Admin Console; they are not available during trials.
- **Antigravity is not sold separately.** If your Google AI Pro lapses, the Antigravity app and CLI fall back to the free weekly tier.
- **Ultra is "from" $99.99.** There is a higher 20x tier above it, so check the Google One upgrade screen before budgeting.

## Sources

- Google Antigravity pricing: https://antigravity.google/pricing
- Antigravity docs, Plans and AI credits: https://antigravity.google/docs/plans/
- Antigravity docs, Authenticate (API key mode, `GOOGLE_GEMINI_BASE_URL`): https://antigravity.google/docs/install/?tab=cli
- Google Cloud blog, Run Swarm and Orchestrator in Antigravity as a team (16 December 2026): https://cloud.google.com/blog/topics/developers-practitioners/run-swarm-and-orchestrator-in-antigravity-as-a-team
- Google Antigravity blog, Gemini 4 Carbon and /swarm: https://antigravity.google/blog/gemini-4-carbon-in-google-antigravity
- Claude plan prices: https://www.claude.com/pricing/pro · https://claude.com/changelog/ultra-plan
- Poixe AI models and pricing (188 IDs, 8.0 折, checked 2026-12-30): https://api.poixe.com/v1/models · https://poixe.com/pricing
