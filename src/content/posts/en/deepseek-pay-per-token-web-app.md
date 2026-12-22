---
title: "DeepSeek will charge web and app users per token, not per month: what the API price list works out to (December 2026)"
pubDatetime: 2026-12-22T04:30:00Z
modDatetime: 2026-12-22T04:30:00Z
description: "LatePost reports DeepSeek is about to add pay-per-token billing to its web app and mobile app, with prices tied to its existing API rates. Here is the official API price table, a monthly bill estimate for light, medium and heavy users, and how the numbers sit next to monthly subscriptions from Doubao and Kimi."
tags: [deepseek, api-pricing, ai-pricing, china-ai]
draft: false
ogImage: "../../../assets/images/blog/deepseek-pay-per-token-web-app-cover.png"
---

![DeepSeek API docs: models and pricing table](../../../assets/images/blog/deepseek-pay-per-token-web-app-cover.png)

*DeepSeek API docs, "Models & Pricing" page. Screenshot captured 22 December 2026.*

## What LatePost reported

On the evening of 21 December, LatePost (晚点LatePost) reported that DeepSeek is about to add a paid option to its web and app products — the first time the company has charged ordinary users, after years of charging only API developers.

The design is not a monthly plan. According to the report:

- The web and app stay free by default.
- After the free quota runs out, users can turn on paid usage themselves and switch back and forth between free and paid modes.
- Prices follow DeepSeek's existing API price list.
- Paid users will get additional benefits later.

Sina Tech and Jiemian both republished the story on 21–22 December, quoting LatePost. As of 22 December, DeepSeek has not published an official announcement on timing, the size of the free quota, or final prices.

## The groundwork DeepSeek already laid

The report fits two changes users could see earlier:

- **16 November:** the web and app tightened free usage. Single inputs were capped at roughly 40,000 Chinese characters, conversations idle for more than 7 days could no longer be continued, and some users who hit the daily cap saw a "server busy, usage limit reached" message.
- **27 November:** each conversation turn started showing how many tokens it consumed and what that cost at API prices. The bill next to it still said "free".

## The API price list it refers to

This is DeepSeek's official price table, read from its API docs on 22 December 2026. Prices are in yuan per 1 million tokens.

| deepseek-flash (V4.1-Flash-1214) | Off-peak | Peak |
| --- | --- | --- |
| Input, cache miss | ¥1 | ¥2 |
| Input, cache hit | ¥0.02 | ¥0.04 |
| Output | ¥4 | ¥8 |

| deepseek-v4-pro | Off-peak | Peak |
| --- | --- | --- |
| Input, cache miss | ¥4.5 | ¥9 |
| Input, cache hit | ¥0.15 | ¥0.30 |
| Output | ¥13.5 | ¥27 |

Peak hours are 9:00–12:00 and 14:00–18:00 Beijing time, Monday to Friday, excluding Chinese public holidays. Everything else — evenings, weekends, holidays — is off-peak, at half the peak price. In USD, the flash model is listed at $0.30 input / $1.20 output per million at peak and the pro model at $1.32 / $3.96.

One detail matters for the consumer product: DeepSeek's 14 December update says the web app, mobile app and API were all switched to V4.1-Flash-1214 at the same time. So the model people chat with on the web is the flash model, and if the report is right, its prices are the flash rates above.

![DeepSeek V4.1 Flash update page](../../../assets/images/blog/deepseek-pay-per-token-web-app-2.png)

*DeepSeek API docs, V4.1-Flash-1214 release note dated 14 December 2026. Screenshot captured 22 December 2026.*

## What a month would actually cost

The hard part of "prices follow the API" is that a chat turn is not one question. Most of the input is conversation history replayed with every message. The estimates below assume the input column covers all of that, no cache hits, 30 days, and peak pricing throughout.

| Usage | Turns/day | Input/turn | Output/turn | flash, peak | flash, off-peak | v4-pro, peak | v4-pro, off-peak |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Light | 5 | 2,000 | 500 | ¥1.2 | ¥0.6 | ¥4.7 | ¥2.4 |
| Medium | 20 | 4,000 | 600 | ¥7.7 | ¥3.8 | ¥31 | ¥16 |
| Heavy | 60 | 10,000 | 2,000 | ¥65 | ¥32 | ¥259 | ¥130 |

Caching changes the heavy rows a lot. DeepSeek bills repeated input prefixes at the cache-hit rate, which is 50× cheaper than a cache miss on the flash model. If 80% of that heavy row's input hits cache, flash drops from ¥65 to ¥37 a month at peak, or ¥18 off-peak.

## How that compares with monthly plans

For context, LatePost's piece lists the alternatives: Doubao (豆包) has three tiers at ¥68, ¥200 and ¥500 a month since June, and Kimi has five tiers from ¥49 to ¥1,399. i黑马 put the going range for Chinese AI assistants at ¥19 to ¥1,399 a month.

Put the two tables together and the shape of the bet is clear:

| Profile on deepseek-flash | Pay-per-token, peak | Monthly plan |
| --- | --- | --- |
| Light, ¥1.2/month | Well under any plan | ¥19–¥68 entry tiers |
| Medium, ¥7.7–¥31/month | Around the cheapest tier | ¥49–¥68 |
| Heavy, ¥65–¥259/month | Between Doubao's first and second tier | ¥68–¥500 |

## What is still unknown

Almost everything hinges on one number the report does not give: the free quota.

If it covers what a normal person uses in a day, most users never flip the paid switch, and pay-per-token becomes a valve for the heavy tail only — a user who runs a long document through it once a month might spend a few yuan, far less than a subscription. If the quota is tight, far more people end up paying, and the bill lands wherever their usage lands.

Two smaller unknowns: whether the consumer product will reproduce the API's peak/off-peak split and cache-hit discount, and what the "other benefits" are. A per-turn meter already exists in the app, so the billing machinery is mostly there.

## If you would rather buy API credit directly

For anyone already scripting against a model, pay-per-token is not news — it is how the API always worked. That path still has advantages a chat box cannot match: you pick the model per request, and on DeepSeek's own API you can schedule batch work into off-peak hours for half price.

If you need more than DeepSeek in one place, Poixe AI is an OpenAI-compatible aggregator with 186 models listed on 22 December 2026, an 8.0 折 (20% off) rate and top-ups from $5. Its current prices for these two models, after the discount: deepseek-flash at $0.24 input / $0.96 output / $0.0048 cache-hit per million tokens, and deepseek-v4-pro at $1.07 / $3.22 / $0.036. The base URL is `https://api.poixe.com/v1/chat/completions` and the model IDs are `deepseek-flash` and `deepseek-v4-pro`.

## Sources

- [LatePost: DeepSeek 将首次向普通用户收费，但不是包月 (晚点LatePost, 21 December 2026)](https://mp.weixin.qq.com/s/NGSsqwZoQQSNb6f21ZVYuQ)
- [Sina Tech: 普通用户使用DeepSeek也要花钱了？或按量计费 (22 December 2026)](https://finance.sina.com.cn/tech/roll/2026-12-22/doc-inkeypiy2616691.shtml)
- [DeepSeek API docs: Models & Pricing (checked 22 December 2026)](https://api-docs.deepseek.com/quick_start/pricing)
- [DeepSeek API docs: DeepSeek V4.1 Flash update, V4.1-Flash-1214 (14 December 2026)](https://api-docs.deepseek.com/news/news261214/)
- [Poixe AI pricing data and /v1/models list (checked 22 December 2026)](https://poixe.com/pricing)
