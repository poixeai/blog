---
title: "ChatGPT for Financial Services adds GPT-6.3 Astra: 50.9% vs 46.8% on 56 of OpenAI's own banking tasks (December 22, 2026)"
pubDatetime: 2026-12-23T05:20:00Z
modDatetime: 2026-12-23T05:20:00Z
description: "OpenAI updated ChatGPT for Financial Services on 22 December 2026: GPT-6.3 Astra, a rebuilt financial search index, Company Screeners, LSEG I/B/E/S consensus estimates and Grata private-company data. OpenAI's own 56-task investment banking eval puts Astra at 50.9% vs 46.8% for Claude Fable 5.2 at about 70% lower cost per task. Sales-only, no public price — and API users can call gpt-6.3-astra at $8/$40, or $6.40/$32 on Poixe."
tags: [openai, gpt-6-3-astra, finance, news]
draft: false
ogImage: "../../../assets/images/blog/chatgpt-financial-services-gpt-6-3-astra-cover.png"
---

![OpenAI announcement card: The new ChatGPT for Financial Services gets smarter with GPT-6.3 Astra](../../../assets/images/blog/chatgpt-financial-services-gpt-6-3-astra-cover.png)

*OpenAI's announcement card for the 22 December 2026 ChatGPT for Financial Services update.*

OpenAI pushed an update to **ChatGPT for Financial Services** on 22 December 2026, and the headline is a model swap: the product now runs on **GPT-6.3 Astra**, the flagship OpenAI released on 11 December. Alongside it came three less flashy changes that may matter more to analysts — a rebuilt financial search index, a tool called **Company Screeners**, and two new data sources.

## What changed

- **GPT-6.3 Astra** replaces GPT-6 Astra inside the product, described as stronger financial reasoning and judgment — "connecting information across financial documents to understand what's driving a company's performance."
- **A new financial search index**, built on the same infrastructure as ChatGPT's web search. OpenAI's framing is that models now "spend more time processing and summarizing financial documents before users search them," so a detail buried in a footnote is easier to retrieve.
- **Company Screeners**, which filter companies by investment criteria and show what's driving performance.
- **Two new data sources:** consensus estimates from **LSEG** (I/B/E/S) and private-company data from **Grata Intelligence**, on top of the existing named providers. An expanded **Datasite** integration lets authorized deal teams open diligence documents inside ChatGPT over MCP.
- **Deployment controls:** eligible firms can pick where content is stored and, in supported regions, where inference runs.

## The one number OpenAI put on the front page

OpenAI evaluated GPT-6.3 Astra on **56 internal investment banking tasks**. Each model was given all the information needed to complete the assignment, which OpenAI says isolates reasoning and judgment rather than retrieval. The result: **50.9% for GPT-6.3 Astra against 46.8% for Claude Fable 5.2, "at approximately 70% lower cost per task."**

Read that carefully before you repeat it. The tasks are OpenAI's own, written and graded internally; there is no third-party rerun, no per-task breakdown, and no token counts published behind the "70% lower cost per task" figure. It is a 4.1-point gap on an average over 56 tasks, billed as a cost story as much as a quality story — useful signal, not an independent benchmark.

There is also a timing detail worth keeping: the comparison model is **Claude Fable 5.2**, which sits at $8 input / $40 output per million tokens — the same list price as GPT-6.3 Astra. One day earlier, on 21 December, Anthropic shipped Claude Opus 5.6 ($4/$20) and Sonnet 5.6 ($2/$10). OpenAI's eval does not measure against either of the new models, and it was published the day after they launched.

## Who can buy it, and what it costs

ChatGPT for Financial Services is sold to institutions — banks, asset managers, investment firms. Existing ChatGPT Enterprise customers request access through their account team; everyone else goes through sales. **There is no self-serve signup and no public price list**, so anyone quoting a seat price is guessing. The financial search index, the screeners and the LSEG/Grata feeds are product features: your own API key does not unlock them.

That is the main difference for developers. If you just want the model, `gpt-6.3-astra` has been callable via the API since 11 December at unchanged prices — **$8 per million input, $0.40 cached input, $40 output**. The December 22 update is about the packaged workspace on top.

## What gpt-6.3-astra and Claude Fable 5.2 cost per token

Checked 23 December 2026 against `GET https://api.poixe.com/v1/models` (188 models returned; both IDs present) and Poixe's price list. Poixe bills at official list price × 0.8 with a $5 minimum top-up.

| Model | Official input / output | Poixe (×0.8) input / output | Cached input |
|---|---|---|---|
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32 | $0.40 → $0.32 |
| `claude-fable-5-2` | $8 / $40 | $6.40 / $32 | $0.20 → $0.16 |

Both models go through the OpenAI-compatible endpoint at `https://api.poixe.com/v1`, and the Anthropic path for `claude-fable-5-2` is `https://api.poixe.com` without `/v1` (Anthropic Messages protocol); Claude models are also reachable on Poixe's OpenAI-compatible route if your client needs one URL for both. At these rates the "70% lower cost per task" claim would have to come from Astra using fewer tokens per task, not from a cheaper token — the list prices are identical, and Fable 5.2's cache is actually half the price of Astra's.

## The takeaway

If you work in finance at a firm with an OpenAI account team, the December 22 update is the reason to ask for access: the search index and the licensed data are the moat, not the model. If you are an individual developer or a small team, nothing here changes your bill — `gpt-6.3-astra` was already available on the API, and the evaluation number to remember is "50.9% vs 46.8%, OpenAI's own 56 tasks," not "beats Claude." For an independent read, wait for third-party finance-agent leaderboards to score the new model against Opus 5.6 and Sonnet 5.6.

## Sources

- OpenAI, [The new ChatGPT for Financial Services gets smarter with GPT-6.3 Astra](https://openai.com/index/chatgpt-financial-services-updates/) (published 2026-12-22)
- OpenAI, [Introducing GPT-6.3 Astra](https://openai.com/index/introducing-gpt-6-3-astra/) (API pricing $8 / $0.40 / $40; published 2026-12-11)
- Poixe AI, `GET https://api.poixe.com/v1/models` and `GET https://backend.poixe.com/api/tool/price_v2` (checked 2026-12-23), [Pricing](https://poixe.com/pricing)
- Related on this blog: [GPT-6.3 Astra API pricing](/blog/posts/en/gpt-6-3-astra-api/), [Claude Opus 5.6 API pricing](/blog/posts/en/claude-opus-5-6-api-pricing/)
