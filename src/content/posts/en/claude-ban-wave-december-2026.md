---
title: "Claude's December ban wave: 11.4M accounts banned in H1, only ~10.6% of appeals overturned (2026)"
pubDatetime: 2026-12-17T07:05:00Z
modDatetime: 2026-12-17T07:05:00Z
description: "Anthropic admits some legitimate accounts were caught in its December enforcement wave. Here are the official ban and appeal numbers for Jan–Jun 2026, the Ultra user who was unbanned after a viral post, and what to actually do if your account is banned."
tags: [claude, account, api-gateway, security]
draft: false
ogImage: "../../../assets/images/blog/claude-ban-wave-december-2026-cover.png"
---

![Anthropic Transparency Hub — System Trust and Reporting (Jan–Jun 2026): 11.4 million banned accounts, 398k appeals, 42k appeal overturns, captured 2026-12-17](../../../assets/images/blog/claude-ban-wave-december-2026-cover.png)

*Anthropic's Transparency Hub, "System Trust and Reporting" section, captured on December 17, 2026. The figures cover January–June 2026: 11.4 million banned accounts, 398k appeals, 42k appeal overturns.*

Paid Claude accounts were not spared in this month's enforcement wave. On December 16, Claude Code team member Lydia Hallie posted an explanation on X: bans went up because Anthropic is doing more to stop abuse — account farms reselling access, large-scale model distillation, cyberattacks, accounts used from unsupported countries, and accounts created to get around a previous ban. She also acknowledged that some legitimate accounts were caught in the sweep, and told affected users to appeal by logging into the banned account at `claude.ai/restricted` instead of creating a new one.

That last point is the one to remember: opening a fresh account after a ban is itself on the target list.

## What Anthropic's own numbers say

Anthropic publishes enforcement totals twice a year in its Transparency Hub. The latest page (last updated July 23, 2026) reports January–June 2026:

| Metric (Jan–Jun 2026) | Official figure | Share, computed from the rounded figures |
| --- | --- | --- |
| Banned accounts | 11.4 million | — |
| Appeals filed | 398,000 | ~3.5% of bans |
| Appeals overturned | 42,000 | ~10.6% of appeals; ~0.37% of all bans |

Two caveats matter. First, these are first-half numbers published in July — they are not a count of this December wave, and Anthropic has not disclosed how many legitimate accounts were hit this month. Second, the transparency page does not break bans down by reason, product, or country, so the 11.4 million includes spam and farm accounts; it is not a risk estimate for one ordinary subscriber.

The page does say banned users can still log in at `claude.ai` to export their data or delete their account, and that the appeal form is only reachable while logged in to the banned account.

## The Ultra account that got unbanned after a viral post

According to posts on X, a longtime Ultra subscriber, `leo` (@synthwavedd), was banned on December 15 while running what he described as routine tests on Fable. His post drew thousands of likes and hundreds of replies from users reporting the same thing. He later said the notice he received stated the decision was final and that support would not handle further appeals.

After the post spread, an Anthropic employee replied in the comments that the account had been unbanned and apologized, according to screenshots and threads circulating on X. Treat that as an employee comment relayed by X users, not official policy — but the contrast with the "final decision" email is hard to miss, and it is why another widely shared post summed it up as "final decision for regular users, instant unban for people with reach."

Users on X also asked whether Lydia Hallie's public comments signal lighter enforcement ahead. The replies were mostly skeptical; Anthropic has not announced any change to the policy.

## If your account gets banned

1. **Do not open a new account to get around it.** Ban evasion is explicitly one of the things this wave targets.
2. **Log in with the banned account at `claude.ai/restricted`** and use the appeal form there. On the same screen you can export your data or delete the account; that is available to Free, Pro, Max and Ultra users and does not require contacting support first.
3. **If your own account is fine but an organization you belong to is paused**, log in: the restricted screen lists each organization on hold, and has a "Request a review" button.
4. **If you think a warning (not a ban) was a mistake**, the Help Center asks you to email `usersafety@anthropic.com` with your account details.
5. **Don't rely on going viral.** The quick reversal above came from thousands of likes; for everyone else the path is the appeal form. The Help Center also notes that response times are currently longer than normal.

One more thing: the Supported Regions Policy (effective November 12, 2026) is unchanged, and bypassing region or ban restrictions is not a workable option to recommend.

![Claude Help Center — Safeguards warnings and appeals, showing the appeal section and login requirement, captured 2026-12-17](../../../assets/images/blog/claude-ban-wave-december-2026-2.png)

*Claude Help Center's "Safeguards warnings and appeals" article, captured 2026-12-17: the appeal button is on the restricted screen and requires logging in with the banned account.*

## If you need API access, separate it from the subscription

If losing a claude.ai account would break your coding workflow, the practical fix is to move the API side of that workflow off the subscription account. Claude Code, Codex CLI and most editors accept a custom base URL and API key, so the subscription ban and your API usage stay in separate buckets.

For example, Poixe AI ([poixe.com](https://poixe.com)) exposes Anthropic Messages, OpenAI Chat Completions and OpenAI Responses on one API key, with 186 models at 20% off official USD list, a $5 minimum top-up and about 106 models with daily free quotas. The base URL is `https://api.poixe.com/v1` for OpenAI-compatible clients and `https://api.poixe.com` (no `/v1`) for Anthropic clients; docs are at [docs.poixe.com](https://docs.poixe.com) and the live model list is [api.poixe.com/v1/models](https://api.poixe.com/v1/models). That does not undo a ban — but it keeps a production workflow from depending on one personal account.

## Sources

- Lydia Hallie's December 16, 2026 statement and coverage: [TokenPost](https://www.tokenpost.com/news/regulation/76994) · [BeInCrypto](https://beincrypto.com/anthropic-claude-account-bans/) · [Digg](https://digg.com/tech/5jtuf7j5)
- Anthropic Transparency Hub — System Trust and Reporting (updated 2026-07-23): https://anthropic.com/transparency/system-trust-reporting
- Claude Help Center — Safeguards warnings and appeals (dated 2026-10-31): https://support.claude.com/en/articles/8241253-safeguards-warnings-and-appeals
- X posts: @KahuangJ (2026-12-17) https://x.com/KahuangJ/status/2133414551110488568 · @NFT_Chen (2026-12-17) https://x.com/NFT_Chen/status/2133356213178159320 · @synthwavedd (2026-12-16) https://x.com/synthwavedd/status/2133234949780394325 · @aura_uniiiii (2026-12-17) https://x.com/aura_uniiiii/status/2133403295544975539
- Poixe AI pricing and models: https://poixe.com/pricing · https://api.poixe.com/v1/models (checked 2026-12-17)
