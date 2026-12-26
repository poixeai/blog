---
title: "Codex reset tracker: when Codex limits reset and how to check your own countdown (December 2026)"
pubDatetime: 2026-12-26T08:20:00Z
modDatetime: 2026-12-26T08:20:00Z
description: "Codex resets are not on a schedule. Here is what a reset actually does, the difference between global and banked resets, how to redeem one, the five public resets logged in December 2026, and which tracker pages show a landed reset instead of a rumor."
tags: [codex, codex-cli, openai, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/codex-reset-tracker-cover.png"
---

![Codex Reset Tracker overview page on 26 December 2026](../../../assets/images/blog/codex-reset-tracker-cover.png)

*codexreset.dev, screenshot 26 December 2026 16:00 CST: "Today's reset unconfirmed", 5 global resets in the last 30 days, average interval 7.2 days.*

"Codex reset" means two different things, and mixing them up is why people keep waiting for a refresh that never arrives. Your own allowance resets on a fixed window; on top of that, OpenAI occasionally hands out extra resets to everyone or saves one to your account. Only the second kind is what the tracker sites count — and in December 2026 there were a lot of them.

## What a Codex reset actually does

OpenAI's Help Center lists two free kinds, and neither raises your plan limits or adds credits:

| | Global reset | Banked reset |
|---|---|---|
| How you get it | Applied to the accounts and limits OpenAI selects | Saved to your account until you use it or it expires |
| What you do | Nothing | Redeem it manually |
| Where it shows up | Allowance goes back to full | "1 reset available" / "Full reset" in Settings → Usage |
| Is it my plan refresh? | No | No |

Three details people miss. A reset can move your next refresh time, so check **Settings → Usage** afterwards rather than assuming a new clock starts at midnight. A reset covers specific limits, not every limit — the usage card lists which. And OpenAI publishes no schedule: its Help Center calls free resets "discretionary promotional benefits, with no guaranteed availability or schedule" (quoted by PlanYield, read 24 December 2026).

## The December 2026 run

PlanYield's public log has 21 reset entries since 7 October — 13 global, 5 banked, 3 with no type stated. Fourteen of them came from a 28-day program that ran 7 October to 2 November. December added five more:

| Date (UTC) | What happened | Status on 26 Dec |
|---|---|---|
| 1–2 Dec | Global reset announced 1 Dec, landed 2 Dec | Landed |
| 2–3 Dec | Global reset announced 2 Dec, landed 3 Dec | Landed |
| 12 Dec | Reset announced and landed same day | Landed |
| 19 Dec | Reset announced 19 Dec, landed 20 Dec | Landed |
| 25 Dec | Tibo (@thsottiaux) posted at 19:39 UTC that a reset lands before 1pm PST; at 22:49 UTC: "Mostly propagated. Second reset landing tomorrow by 4pm PST." | Landed |
| 26 Dec | Second reset promised by 16:00 PST (00:00 UTC on 27 Dec) | Announced, not confirmed at 16:00 CST |

The trackers do not agree on 26 December because they measure different events: codexreset.dev shows "Today's reset unconfirmed" and counts 5 global resets in 30 days; LimitDigest shows "Announced, not yet confirmed" with the 4pm PST deadline; ailimit.date said "No new public reset detected today" at 05:55 UTC. All three are right — one is waiting for a confirmation post, the others count announcements.

![LimitDigest Codex reset page, 26 December 2026](../../../assets/images/blog/codex-reset-tracker-2.png)

*LimitDigest, 26 December 2026: "Announced, not yet confirmed" with the 4pm PST deadline and every logged reset since 24 November.*

## How to check your own reset time

Do not use a tracker for this. Trackers only know about public announcements; your personal window lives in your account.

- **Codex app / web:** Settings → Usage (on the web it is called Usage settings; the mobile app has no redeem option).
- **Codex CLI:** `/status` prints the 5-hour and weekly windows with their reset times. `/usage` opens the same view and, if you have a banked reset, shows **Redeem reset**.
- **The percentage is not a message count.** OpenAI says the percentage left "doesn't translate to a fixed number of images, reports, messages, or minutes of Voice".

Since December, Plus, Pro and Business allowances are shared across ChatGPT and Codex, which changes what "out of Codex" means:

| Plan or seat | Included windows |
|---|---|
| Plus | 5-hour and weekly |
| Pro 100 / 200 / 500 | Weekly only |
| Business Standard | 5-hour and weekly |
| Business Premium | Weekly only |

Text chats on Instant are unlimited and do not draw on the allowance, even with web search, file uploads or Python. Higher reasoning models, Voice, image generation and Codex activity do. On Plus and Business Standard you need usage left in **both** the 5-hour and weekly windows — the 5-hour refresh does not refill the weekly one.

## Redeeming a banked reset

Banked resets have rules that surprise people:

- Redeem in the desktop app under Settings → Usage & billing, on the web under Usage settings, or in Codex CLI via `/usage` → **Redeem reset**.
- Purchases of instant resets are currently **paused**, per the Help Center.
- From Usage settings you can only spend a banked reset when at least one covered allowance has **less than 80% remaining**. In the last 48 hours before it expires, any covered allowance below 100% qualifies.
- If you let the assistant redeem for you ("Allow your assistant to use resets"), your main 5-hour or weekly allowance must be at **10% or less remaining**.

## Which tracker pages are worth opening

- **codexreset.dev** — countdown since the last announcement, a `/status` pasted locally to calculate your own reset time, and a public API.
- **planyield.dev/limits/codex/resets** — a dated, CC BY 4.0 log that marks each entry as announced, added, or landed, with the X post attached.
- **limitdigest.com/resets/codex** — "When does Codex reset?", plan-by-plan window table, and extra resets in the last 30 days.
- **ailimit.date/codex-reset** — status page that checks hourly.

Read the status word before you act: "announced" means somebody said a reset is coming, "landed" means a later post confirmed it reached accounts.

## If you would rather not wait for a reset

Subscription limits live on OpenAI's schedule. A pay-per-token API does not have a weekly window at all — you spend a balance. Codex CLI can point at any OpenAI-compatible base URL, including `https://api.poixe.com/v1` (setup: [Codex CLI on Poixe](/blog/posts/en/codex-cli-poixe-ai-setup/)). On 26 December 2026 the Poixe model list returned 188 IDs, billing runs at 0.8× the official list price, and top-ups start at $5. There is no reset countdown, only a balance — which is cheaper for heavy weeks and worse for light ones; our [cost comparison](/blog/posts/en/claude-code-vs-codex-cli-cost/) does the arithmetic.

## Sources

- OpenAI Help Center — How resets work in Codex: https://help.openai.com/en/articles/20001498-how-resets-work-in-codex (retrieved 26 Dec 2026)
- OpenAI Help Center — Understanding ChatGPT and Codex shared usage limits: https://help.openai.com/en/articles/20001625-understanding-chatgpt-and-codex-shared-usage-limits (retrieved 26 Dec 2026)
- PlanYield — Codex usage limit resets (21 entries, updated 26 Dec 2026): https://planyield.dev/limits/codex/resets/
- Codex Reset Tracker: https://codexreset.dev/ (screenshot 26 Dec 2026 16:00 CST)
- LimitDigest — When does Codex reset?: https://limitdigest.com/resets/codex (screenshot 26 Dec 2026)
- AI Limit — Codex Reset: https://ailimit.date/codex-reset (checked 26 Dec 2026, 05:55 UTC)
- Poixe docs — Codex CLI setup and base URL: https://docs.poixe.com/en
