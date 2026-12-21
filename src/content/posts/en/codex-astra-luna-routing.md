---
title: "Codex users say GPT-6.3 Astra requests come back from GPT-5.6 Luna: 59 open issues, no OpenAI reply (December 2026)"
pubDatetime: 2026-12-21T12:25:00Z
modDatetime: 2026-12-21T12:25:00Z
description: "Since December 12, 2026, paying Codex users have filed dozens of GitHub issues with the same pattern: gpt-6.3-astra selected, 'Selected model is at capacity' errors, and fingerprint tests that point to GPT-5.6 Luna while quota drains at the flagship rate. What the logs show, what OpenAI documents about Luna Reserve, and what is still unproven."
tags: [openai, codex, gpt-6-3-astra, gpt-5-6-luna, model-routing]
draft: false
ogImage: "../../../assets/images/blog/codex-astra-luna-cover.jpg"
---

![Dubias fingerprint result attached to an openai/codex issue: top library candidate gpt-5.6-luna at 99.7%](../../../assets/images/blog/codex-astra-luna-cover.jpg)

*Result from the Dubias fingerprint tool, attached by the reporter of openai/codex#69755 on December 21, 2026. Source: openai/codex issue #69755.*

For about nine days, paying Codex subscribers have been reporting the same sequence: they select `gpt-6.3-astra` in the ChatGPT desktop app or Codex CLI, the session returns "Selected model is at capacity. Please try a different model.", and when an answer does come back, a random-number fingerprint test points to `gpt-5.6-luna` — a much older, much cheaper model — while the usage meter still counts the request as Astra.

A GitHub search on December 21, 2026 returns **59 issues** opened since December 12 with "at capacity" in the title, 27 with `server_overloaded` in the title, and 13 with "luna" in the title. The eleven central threads reviewed for this article are all still open, carry labels such as `bug`, `model-behavior`, `rate-limits` and `connectivity`, and — as of publication — none has a reply from an OpenAI staff account.

## The timeline and the numbers

| | |
|---|---|
| First detailed report | openai/codex#67455, December 12, 2026 |
| Reporter plans | ChatGPT Pro $200, Pro 100, Pro 500, Plus (users' own descriptions) |
| Error text | "Selected model is at capacity. Please try a different model." / `server_is_overloaded` |
| Retry behavior | 300–380 s server-directed backoff per attempt, `max_retries=5` (one turn can hang 25–30 minutes) |
| Fingerprint match | GPT-5.6 Luna, 97.5%–100% across reports |
| List price gap | gpt-6.3-astra $8 / $40 per 1M tokens vs gpt-5.6-luna $0.20 / $1.20 |

The earliest thread, #67455, comes from a Pro account sitting at 1% weekly usage. The reporter's observation: the first sampling request of a turn succeeds, then the next request — six to nine seconds later, right after a local tool call returns — is rejected as `server_overloaded` with a 300–380 second retry delay. A second issue (#68196) logged 44 rejections in one afternoon with a median wait of 338 seconds.

## What the user-side tests actually show

Two things keep showing up independently across reports. First, fingerprint tools. Dubias (lm.ikale.io, an open-source detector) asks a model to write roughly 300 integers between 1 and 355 "by first instinct" and compares the distribution against a reference bank of known models. In #69755, three valid samples ranked **gpt-5.6-luna at 99.7% combined** while Astra-family candidates scored 0.0%. That reporter also posted their Codex usage history: `gpt-5.6-luna` accounts for 68 of 1,512 messages over seven days (4.5%) and 374 of 3,902 over 30 days (9.6%) — a model they say they never selected. Similar results appear in #69748 (ModelTrace: 99.6% Astra-low, 100% for `gpt-6.2-sol` and `gpt-6.1-sol`, onset around December 14) and #69589 (Pro 500, three samples at 97.5%, 98% and 99%).

Dubias's own documentation is explicit that its output is a closed-set ranking, "not proof of identity". It is consistent evidence, not a serving log.

The second kind of evidence is more mechanical. In #67455 a reporter ran a deterministic test: sending `gpt-6.3-astra` with `reasoning.effort: "disabled"` — the value the client's model cache maps to Persistent mode — to `chatgpt.com/backend-api/codex/responses` returned **HTTP 400** on the affected Pro account ("'disabled' is not supported with the 'gpt-6.3-astra' model"), while the identical request on an unaffected account returned HTTP 200 in the same minute. The same reporter notes that in 24 probes the API's echoed `model` field always matched the requested model, so the echo cannot reveal routing either way, and that minimal direct POSTs succeeded at the same time the client's requests were rejected — pointing at an account-level routing state rather than a globally full model.

A separate thread (#69605) measures `reasoning_output_tokens` dropping to 2.9%–6.4% of output — seven reasoning tokens for a 5,000-token answer — with the UI still showing GPT-6.3 Astra High and the 5-hour quota burning as normal.

![Comparison screenshot from openai/codex#69605: baseline reasoning tokens 1950 (28.7%) versus degraded 99 (0.14%)](../../../assets/images/blog/codex-astra-luna-2.jpg)

*Output comparison posted in openai/codex#69605: baseline (1950 reasoning tokens, 28.7%) versus degraded (99 reasoning tokens, 0.14%). Source: openai/codex issue #69605.*

## What OpenAI itself says: Luna Reserve

There is an official fallback mechanism, and it is documented. OpenAI's Help Center article "Luna Reserve in Codex and ChatGPT" (updated around December 19, 2026) says selected personal Plus and Pro accounts get *additional* usage on GPT-5.6 Luna **after regular usage is exhausted**. It is described as a fallback mode with its own separate allowance, announced by a Luna Reserve notice or a moon indicator in the usage warning, and not available in Business or Enterprise workspaces.

The reports do not match that description: the accounts describe 0–4% weekly usage, no warning banner, and no notice; #69755 explicitly says "I never saw a Luna Reserve notice or indicator, so this does not match the documented Luna Reserve behaviour."

What OpenAI has not done is answer in public. Users report support cases 23503965 and 23664085; the first reporter says the refund request was auto-denied and auto-closed without human review. Whether OpenAI is running a degraded routing group, and why, has not been stated anywhere official.

## If you are on a subscription Codex plan

- Check Settings → Usage → By model for `gpt-5.6-luna` rows you never requested. That is your own account's record and stays in the UI.
- Keep session IDs and timestamps; a fingerprint screenshot alone is not proof, a request-ID table plus one controlled comparison is much stronger.
- If model identity is part of what you are paying for, note the structure difference: on the API, a substituted model is a different line on the bill — `gpt-6.3-astra` lists at $8 / $40 per 1M tokens, `gpt-5.6-luna` at $0.20 / $1.20, a 40x gap on input. On [Poixe AI](https://poixe.com) both IDs are callable from one key at `https://api.poixe.com/v1` (priced at 20% off official list: $6.40 / $32 and $0.16 / $0.96 in the December 20, 2026 snapshot), so a drift shows up in the usage table next to the request that caused it. Subscription plans bundle model access by promise; the API puts the model name on the invoice.

## Sources

- [openai/codex#67455 — Account-specific "Selected model is at capacity" with 300–380s backoff (Pro, 1% usage, 12-model matrix)](https://github.com/openai/codex/issues/67455)
- [openai/codex#69123 — 5x Codex silently downgrades gpt-6.3-astra & gpt-6.2-astra to gpt-5.6-luna while draining quota](https://github.com/openai/codex/issues/69123)
- [openai/codex#69589 — GPT-6.3 Astra appears account-level routed to GPT-5.6 Luna after Persistent mode](https://github.com/openai/codex/issues/69589)
- [openai/codex#69605 — GPT-6.3 Astra High silently drops to 2.9%–6.4% reasoning_output_tokens](https://github.com/openai/codex/issues/69605)
- [openai/codex#69748 — Codex subscription models appear to be silently routed to GPT-5.6 Luna since ~Dec 14](https://github.com/openai/codex/issues/69748)
- [openai/codex#69755 — Pro: GPT-6.3 Astra sessions served by GPT-5.6 Luna (Dubias fingerprint 99.7%)](https://github.com/openai/codex/issues/69755)
- [openai/codex#68196 — Persistent server_is_overloaded / "Selected model is at capacity" on gpt-6.3-astra](https://github.com/openai/codex/issues/68196)
- [OpenAI Help Center — Luna Reserve in Codex and ChatGPT](https://help.openai.com/en/articles/20001499-luna-reserve-in-codex-and-chatgpt)
- [Dubias (lm.ikale.io) — How the fingerprint detector works](https://lm.ikale.io/docs/en/principles) and [open source repo](https://github.com/Ikaleio/dubias)
- [OpenAI Community — Pro 100 cannot use gpt-6.3-astra in Codex (silently routed to gpt-5.6-luna)](https://community.openai.com/t/1440521)
