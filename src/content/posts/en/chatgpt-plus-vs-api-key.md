---
title: "ChatGPT Plus vs API key in December 2026: what $20 buys after the shared-usage change"
pubDatetime: 2026-12-27T09:14:00Z
modDatetime: 2026-12-27T09:14:00Z
description: "Plus is $20 a month and since December it shares one allowance with Codex: 5-hour and weekly caps, 17–180 GPT-6.2 Sol messages per five hours, and no API credits. OpenAI's credit rate card prices GPT-6.2 Sol at 50/250 credits per million tokens — exactly API list, which works out to about 4 cents a credit. Side by side with a 20%-off relay: the same Codex task is $0.03 on credits and $0.024 on the API, and $20 of tokens buys 6.25M blended GPT-6.2 Sol tokens."
tags: [chatgpt, openai, pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/gptplus_cover.jpg"
---

![OpenAI community thread: ChatGPT Plus — severe loss of productivity after the December 2026 usage limit changes](../../../assets/images/blog/gptplus_cover.jpg)

*A Plus subscriber's 27 December post on OpenAI's community forum: three research batches on GPT-6.2 Sol with High reasoning used all of the five-hour allowance, with 84% of the weekly allowance untouched.*

Since OpenAI started sharing one usage allowance between ChatGPT and Codex in December, the "Plus or API?" question has a different answer than it did last month. Plus ($20) no longer means "chat plus a bit of Codex"; it means one meter with a five-hour window and a weekly window, both of which must have room, and nothing to measure it in except a percentage in Settings → Usage. Developers who want a token number instead keep asking whether they should just pay per token.

Here is the comparison using only numbers OpenAI publishes, plus what $20 of tokens actually buys at a relay that sells the same models at 20% off official list.

## What December changed

- **One allowance, two products.** On Plus, Pro and Business, ChatGPT and Codex now draw from the same pool. Higher reasoning, advanced models, Voice and image generation all count; **plain text on Instant is unlimited and does not count** ([shared-usage help page](https://help.openai.com/en/articles/20001625-understanding-chatgpt-and-codex-usage-limits)).
- **Plus has two windows.** Plus and Business Standard need usage left in both the five-hour and the weekly period; a five-hour reset does not refill the week. Pro tiers are weekly-only.
- **API keys are separate.** Sessions billed to an API key use API pricing and do not touch the ChatGPT allowance — OpenAI says this twice, on the pricing page and in the credits FAQ.

## Plus's published limits

OpenAI's docs estimate how many local Codex messages fit in one five-hour window on Plus (cloud tasks can use more; the page calls these estimates, not fixed limits):

| Model | Messages per 5 hours (Plus) |
| :--- | ---: |
| GPT-6.3 Astra | 18–150 |
| GPT-6.2 Astra | 6–50 |
| GPT-6.2 Sol | 17–180 |
| GPT-6.1 Sol | 15–160 |
| GPT-6.1 Terra | 35–285 |
| GPT-6 Luna | 350–3,000 |

![ChatGPT and Codex plan cards: Free $0, Go $8, Plus $20, Pro from $100](../../../assets/images/blog/gptplus_2.jpg)

*The plan grid as of 27 December 2026: Free $0, Go $8, Plus $20, Pro from $100. Further down the same page, OpenAI notes that API-key sessions are billed at API prices instead (learn.chatgpt.com/docs/pricing).*

Read the spread, not the midpoint: the same model can burn through a window 10x faster depending on context and reasoning. That is exactly what the complaints on OpenAI's forum describe — one user's 27 December thread says three research batches on GPT-6.2 Sol with High reasoning cleared 100% of the five-hour allowance and 16% of the week ([thread](https://community.openai.com/t/chatgpt-plus-severe-loss-of-productivity-after-the-december-2026-usage-limit-changes/1448916)).

## Credits are priced at API list

When the allowance runs out, Plus and Pro subscribers can buy credits. The [rate card](https://help.openai.com/en/articles/12642688-using-credits-for-flexible-usage-in-chatgpt-personal-plans-OpenAI) (updated 26 December) gives credits per million tokens:

| Model | Input | Cached input | Output |
| :--- | ---: | ---: | ---: |
| GPT-6.2 Sol | 50 | 2.5 | 250 |
| GPT-6.3 Astra | 200 | 10 | 1,000 |
| GPT-6.1 Sol | 50 | 2.5 | 250 |
| GPT-6 Luna | 2.5 | 0.25 | 12.5 |
| GPT-5.6 Luna | 5 | 0.5 | 30 |

Compare that to OpenAI's API list price and the ratio is exactly **25 credits to the dollar**: GPT-6.2 Sol is $2/$10 per million on the API and 50/250 credits on the card; GPT-6.3 Astra is $8/$40 and 200/1,000. OpenAI does not print a dollar price per credit — it says purchase prices "depend on your plan or agreement" — but its own voice rate settles it: desktop Voice is 1.25 credits a minute and $0.05 a minute, which is $0.04 a credit. Several outlets have run the same arithmetic.

So credits are not a discount; they are API list price in another unit, with a 12-month expiry and no refunds. That matters because a relay reselling the same models at 20% off list is **cheaper per token than Plus overage credits**.

## The same task on two bills

OpenAI's own worked example: a Standard-speed GPT-6.2 Sol task with 10,000 uncached input tokens and 1,000 output tokens costs **0.75 credits**.

| | Cost |
| :--- | ---: |
| 0.75 credits at ~$0.04 | $0.03 |
| API at official list ($2 / $10 per M) | $0.03 |
| API at a relay, 20% off list ($1.60 / $8.00 per M) | $0.024 |

Run 1,000 tasks like that in a month: $30 on credits, $24 on the relay. Same tokens, same model, 20% apart — because credits are list price and the relay is not.

Flip it around: $20 of API tokens at that 20% discount buys (3:1 input:output blend):

| Model | Relay in / out per M | Blended $/M | Tokens for $20 |
| :--- | ---: | ---: | ---: |
| `gpt-6.2-sol` | $1.60 / $8.00 | $3.20 | 6.25M |
| `gpt-6.1-sol` | $1.60 / $8.00 | $3.20 | 6.25M |
| `gpt-6.3-astra` | $6.40 / $32.00 | $12.80 | 1.56M |
| `gpt-6-luna` | $0.08 / $0.40 | $0.16 | 125M |
| `claude-sonnet-5-6` | $1.60 / $8.00 | $3.20 | 6.25M |
| `gemini-helium` | $1.20 / $6.00 | $2.40 | 8.33M |

## Where Plus wins, where the key wins

- **Plus wins on flat cost and Instant.** $20 for a month, unlimited Instant text, and an included allowance that has no published token price — if your work fits inside 17–180 GPT-6.2 Sol messages per five hours, the marginal cost is zero. The heaviest reported users are exactly the ones who fall outside that band.
- **An API key wins on caps and metering.** No five-hour wall, no weekly surprise, every call logged with token counts, and 20% under list at a relay. It also wins on everything Plus does not include: batch jobs, scripts, three tools on one key, swapping Sonnet 5.6 or Gemini 4 Neon into the same code path.
- **Mixing is the normal answer.** Keep Plus for chat and Codex while the caps hold; keep an API key for automation and for the weeks when the weekly meter hits zero.

One asymmetry worth knowing: **Plus gets no API credits, Pro does.** Eligible Pro tiers can claim $100 / $200 / $500 of API credit per billing period (Business Standard $20 and Premium $100 per seat, capped at $500 per workspace) — same-email account required, subscription active seven days, and the credit expires at the end of each cycle with no rollover. So Pro 100 is effectively a $100 subscription plus $100 of API spend, which changes the math if you were going to buy that API spend anyway.

## What OpenAI still does not publish

- The token size of the five-hour and weekly allowances. Only message estimates and percentages.
- A dollar price per credit. 4 cents is a derivation, not a rate card line.
- Any guarantee that the estimates hold: the docs say twice that they are not fixed message limits.

Credit purchases expire 12 months after purchase (180 days in Japan after 13 November 2026), are non-refundable except for billing errors or confirmed misuse, and buying credits does not unlock Ultrafast. Those terms are in the same FAQ.

## Sources

- ChatGPT Learn, [Pricing](https://learn.chatgpt.com/docs/pricing) (plan prices, per-five-hour message estimates, token rates, speed multipliers), accessed 2026-12-27.
- OpenAI Help Center, [Understanding ChatGPT and Codex shared usage limits](https://help.openai.com/en/articles/20001625-understanding-chatgpt-and-codex-usage-limits) (five-hour + weekly on Plus, Instant exemption).
- OpenAI Help Center, [ChatGPT rate card for Plus, Pro, and Business](https://help.openai.com/en/articles/12642688-using-credits-for-flexible-usage-in-chatgpt-personal-plans-OpenAI), updated 2026-12-26 (credit rates, 0.75-credit example, Voice at 1.25 credits/min, expiry terms).
- OpenAI Help Center, [API credits benefit for eligible ChatGPT subscriptions](https://help.openai.com/en/articles/20001626-api-credits-benefit-for-eligible-chatgpt-subscriptions) (Pro $100/$200/$500, Business $20/$100 per seat, Plus excluded).
- OpenAI Developer Community threads, 2026-12-26 and 2026-12-27, on Plus usage limits after the December change (user reports, not vendor data).
- Poixe AI: `POST https://backend.poixe.com/api/tool/price_v2`, snapshot 2026-12-27 (list prices and `level_config` 0.8 discount; `gpt-6.2-sol` $2/$0.10/$10 list).
