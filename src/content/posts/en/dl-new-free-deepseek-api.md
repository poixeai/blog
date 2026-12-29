---
title: "Free DeepSeek V4.1 Flash API: dl.new gives 10M tokens a week with no card, if you accept its 95.5% caching assumption"
pubDatetime: 2026-12-29T08:13:00Z
modDatetime: 2026-12-29T08:13:00Z
description: "dl.new's free plan, read on December 29, 2026: $0, GitHub login, no card, 10M DeepSeek V4.1 Flash tokens a week that reset Monday 00:00 UTC and pause instead of billing overage. The catch is the quota math — cached input counts as 2% of a token, and the 10M figure assumes a 95.5% cache hit rate. Plans, limits, caching math and what the same tokens cost on Poixe."
tags: [deepseek, free-models, api-pricing, coding-agents, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/dl-new-free-deepseek-api-cover.png"
---

![dl.new pricing page: free plan 10M DeepSeek tokens a week, no card, then Lite, Starter, Plus and Max](../../../assets/images/blog/dl-new-free-deepseek-api-cover.png)

*dl.new's pricing page on December 29, 2026: the free card promises 10M DeepSeek V4.1 Flash 1214 tokens a week with a GitHub login and no card. Image: dl.new.*

If you searched for **free DeepSeek API** and landed on dl.new, the headline is real: the free plan is $0, needs no card, and gives **10M DeepSeek V4.1 Flash 1214 tokens a week** on a standard route, resetting Monday 00:00 UTC. When the allowance is gone, requests pause until the reset — the page says it never charges overage. The part worth reading twice is how that 10M is counted.

## What the free plan actually gives you

| Item | Free plan |
|---|---|
| Price | $0, no card |
| Sign-up | GitHub login |
| Model | DeepSeek V4.1 Flash 1214 only |
| Allowance | 10M tokens per week (95.5% caching applied) |
| Reset | Monday 00:00 UTC |
| At the limit | Requests pause until reset; no overage billing |
| Speed | Standard route (paid plans get a faster route, Ultra Fast up to 1,200 tok/s) |

Two limits are worth knowing before you plan around it: the free tier is a **single model**, and it sits on the slowest of dl.new's three routes. A third-party review published the same day says free requests are routed to providers measured at 60 tok/s or more versus 200 tok/s or more on paid routes, and that the account limit is one free account per person.

## The 95.5% caching catch

dl.new meters cached input at **2% of a token**, while fresh input and output count in full. The quoted 10M assumes a typical coding-agent session: 95.5% cached input, 3.8% fresh input and 0.7% output. If your sessions cache less than that, the same allowance covers fewer tokens; the site's own calculator advertises "up to 7.0x the tokens" depending on cache share.

Run that arithmetic the other way and the 10M budget is about **156M raw tokens** at the typical mix (0.955 × 0.02 + 0.038 + 0.007 = 0.0641 per raw token). Whether you see 10M or 156M depends on whether you count what you sent or what the meter charged; dl.new's own calculator lets you slide the cache share to see both.

There is also a reality check on size: a third-party write-up cites dl.new's own usage data from November 30 to December 22, where median use was about 3M tokens a week, roughly 100 to 130 agent requests. The free tier is sized for a light week, not for all-day agent sessions.

## Paid plans, and the holiday doubling

Base allowances, before promotions:

| Plan | Price | Weekly budget | Kimi (separate) | Card |
|---|---|---|---|---|
| Free | $0 | 10M DeepSeek | — | No |
| Lite | $3/mo | 25M DeepSeek | — | Yes |
| Starter | $3.50 first month, then $7/mo | 62M DeepSeek / 100M Hy4 / 20M GLM | — | Yes |
| Plus | $10 first month, then $20/mo | 300M DeepSeek / 450M Hy4 / 90M GLM | 1.5M | Yes |
| Max | $30 first month, then $60/mo | 1B DeepSeek / 1.5B Hy4 / 300M GLM | 4M | Yes |
| Ultra Fast Plus | $60/mo | ~120M DeepSeek | — | Yes |
| Ultra Fast Max | $129/mo | ~260M DeepSeek | — | Yes |
| Ultra Fast Pro | $500/mo | ~1B DeepSeek | — | Yes |

One thing that looks like a pricing change but is not: the cards currently read 50M / 124M / 600M / 2B DeepSeek and 3M / 8M Kimi, exactly double. A banner at the top explains it — **2x weekly limits on every paid plan until January 1**, already applied, nothing to claim. The numbers revert after that. Budgets are interchangeable inside a plan at fixed ratios: DeepSeek 1x, Hy4 0.667x, GLM 3.33x, all with the same 95.5% caching assumption.

![dl.new plan comparison table: price, weekly budget, Kimi, card needed for Free through Max](../../../assets/images/blog/dl-new-free-deepseek-api-2.png)

*The plan comparison table on December 29, 2026, showing the doubled holiday allowances (50M / 124M / 600M / 2B DeepSeek; 3M / 8M Kimi). Image: dl.new.*

## Connecting it to an agent

The selling point is setup. One command wires up the agent you already run: `dl claude`, `dl opencode`, `dl codex`, `dl pi`, `dl t3`. For anything else — Grok Build, Cline, Zed or any OpenAI SDK — you mint a key with `dl api-key <name>` or from dl.new/keys and paste it in. Free accounts also get an API key for OpenAI-compatible and Anthropic-compatible endpoints, drawn from the same weekly allowance, according to the same third-party review. The models themselves (DeepSeek, Kimi, Hy4, GLM) are bought from independent inference providers, per dl.new's trust page.

## What the same tokens cost on Poixe

Poixe's `deepseek-v4-flash` is listed at $0.2985 input / $0.00597 cached / $1.194 output per million tokens, and the 8 折 price applies: **$0.2388 input, $0.004776 cached, $0.9552 output**. At the same 95.5% / 3.8% / 0.7% mix that works out to about **$0.0203 per million raw tokens**, so the 156M raw tokens behind dl.new's 10M budget would cost roughly **$3.17** on Poixe — without fixing you to one model.

That is the honest comparison: the free plan is not giving away $3 a week so much as buying you zero setup. Poixe on 2026-12-29 lists 188 model IDs, its free page counts 57%+ of them as free (roughly 106), sells at 8 折 list price with a $5 minimum top-up, and speaks three protocols — Chat Completions and Responses at `https://api.poixe.com/v1`, Anthropic Messages at `https://api.poixe.com` (no `/v1`). If you want one key across Claude Code, Codex and everything else, that is the trade; if you only need DeepSeek for a light week of coding and never want to enter a card, dl.new's free tier is a fair deal.

## The catches

- **No end date.** The free plan page publishes no expiry, so the allowance can change without notice.
- **Single model, slowest route.** Free is DeepSeek V4.1 Flash 1214 on the standard route only; no Kimi, no GLM, no Hy4.
- **Cache-dependent quota.** Low cache hit rates shrink the usable tokens fast; measure one week before trusting the number.
- **Pause, not throttle.** You do not get degraded speed when the budget runs out; requests stop until Monday 00:00 UTC.
- **New and unverified.** This review is from dl.new's own pages plus a same-day third-party write-up; nobody has published independent throughput or billing tests yet.

## Sources

- dl.new pricing page (free plan, plans, 95.5% caching explanation, holiday 2x banner): https://dl.new/pricing (retrieved 2026-12-29)
- dl.new caching calculator and bill pages: https://dl.new/caching , https://dl.new/bill
- TAU-HOME, "10M free tokens a week, no card: dl.new and its caching caveat", December 29, 2026: https://tau-home.com/en/post/dl-new-free-deepseek-10m-tokens-week-no-card
- Poixe prices and model list: `https://backend.poixe.com/api/tool/price_v2` and `https://api.poixe.com/v1/models` (188 IDs, 2026-12-29)
- Poixe pricing and top-up: https://poixe.com/pricing
