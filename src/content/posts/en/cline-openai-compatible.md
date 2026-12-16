---
title: "Cline with any OpenAI-compatible API: base URL, model IDs and cost setup (2026)"
pubDatetime: 2026-12-16T20:00:00Z
modDatetime: 2026-12-16T20:00:00Z
description: "Cline's OpenAI Compatible provider takes three fields: Base URL, API key, Model ID. How to point it at a relay, which model IDs to type, how to fill Cline's price fields and what the four error messages mean."
tags: [cline, coding-agents, api-gateway, setup]
draft: false
ogImage: "../../../assets/images/blog/cline-openai-compatible-cover.png"
---

![Cline documentation page for the OpenAI Compatible provider](../../../assets/images/blog/cline-openai-compatible-cover.png)

*Cline docs, OpenAI Compatible (captured 2026-12-17). The same page shows a notice that Cline is joining Replit, with Cline credits and ClinePass running until January 15, 2027.*

Cline is one of the few coding agents that will happily talk to **any** OpenAI-compatible endpoint — you do not need the vendor to be on a supported-provider list. Everything sits behind one API provider option called **OpenAI Compatible**, and it asks for three things: Base URL, API key, Model ID. This is how to wire it to a relay like Poixe AI, and how to make the numbers Cline shows you match the bill.

## Where the settings live

Open the Cline panel, click the ⚙️ icon, and set **API Provider** to `OpenAI Compatible`. Then:

- **Base URL** — the relay's OpenAI-compatible root. For Poixe AI: `https://api.poixe.com/v1` (the `/v1` matters here, unlike Claude Code's `ANTHROPIC_BASE_URL`, which takes no `/v1`).
- **API Key** — a token from `poixe.com/token`, pasted unchanged. No `Bearer` prefix, no quotes.
- **Model** — type or pick the exact model ID, e.g. `gpt-5.3-codex`, `claude-sonnet-5-5`, `gemini-3.7-flash`.

Leave "Use Azure Identity Authentication" unchecked — that path is for Azure managed identities, not for a key-based relay.

![Poixe docs Base URL page showing the primary endpoint](../../../assets/images/blog/cline-openai-compatible-2.png)

*Poixe docs, Base URL: the primary endpoint is `https://api.poixe.com/`; OpenAI-compatible clients append `/v1`.*

## Why a relay works here

Cline's OpenAI Compatible provider speaks OpenAI **Chat Completions**, and Poixe AI accepts that protocol directly. Its protocol docs are explicit that there is no translation layer: a Chat Completions request is served through the provider's own Chat Completions implementation, not converted from another format. That matters for an agent, because tool-call payloads and `finish_reason` survive intact. The same key also speaks Responses, Anthropic Messages and Gemini Content, so switching provider later is a dropdown, not a new account.

As of 2026-12-17 the platform listed **186 models**, of which **106** were free to call, and every paid model is billed at **8.0 折** — 80% of the official USD list price — on a prepaid balance from **$5**.

## Which Model ID to type

Copy the IDs from `GET https://api.poixe.com/v1/models` rather than guessing. A few common ones with their billed prices per 1M tokens (input / output, snapshot 2026-12-17):

| Model ID | Billed per 1M in / out | Good for |
|---|---|---|
| gpt-5.3-codex | $1.40 / $11.20 | hard refactors, multi-file edits |
| claude-sonnet-5-5 | $1.60 / $8.00 | long context, careful edits |
| gemini-3.7-flash | $0.60 / $3.00 | cheap plan / act loops |
| gpt-5.1-codex-mini | $0.20 / $1.60 | search-heavy, small patches |
| gpt-5-nano | $0.04 / $0.32 | summarising files, cheap tasks |

Naming is not uniform: Claude IDs use hyphens (`claude-sonnet-5-5`), Qwen coder models use the full Hugging Face name, and some IDs carry dates. If Cline answers "Model Not Found", the ID is almost always the cause.

## Fill in Cline's Model Configuration

Cline's docs list four advanced fields under Model Configuration, and they are worth 30 seconds because Cline uses them to estimate cost and to size requests:

- **Max Output Tokens** and **Context Window** — set from the model's spec so Cline does not ask for more than the endpoint allows.
- **Image Support** / **Computer Use** — tick only for models that actually accept images or drive a browser; a wrong tick produces confusing failures rather than a clear error.
- **Input Price / Output Price (per million tokens)** — Cline's cost display multiplies your own numbers. Enter the **discounted** prices above (8.0 折), not the vendor's list price, otherwise Cline will overstate spend by 20%.

The one thing Cline cannot know is which upstream vendor served a request. Poixe picks through a `default` route unless you request `provider/model` explicitly, and a few models exist at more than one standard price. For billing-grade accounting, use the relay's own log (3-day retention, per-request token and cost fields) instead of the client estimate.

## Verify, then read the four error messages

Click **Verify** in Cline's settings. Cline's troubleshooting section names four outcomes, and they map cleanly onto a relay:

| Cline says | What it usually means on a relay |
|---|---|
| Invalid API Key | Key truncated on paste, token disabled, or two auth headers sent at once (relay returns 400) |
| Model Not Found | Typo in the Model ID, or the ID is not in `/v1/models` |
| Connection Errors | Base URL missing `/v1`, or a network path that blocks the endpoint |
| Unexpected Results | Model answered but not the one you expected — check the processed model in the log |

One extra case is worth memorising: a long agent turn that fails with an HTML page instead of JSON is the relay's 120-second CDN timeout, not a broken configuration. Retrying blindly can bill you twice; the relay's recovery API exists for exactly that.

## A cheap first run

Put a quota on the token you give Cline (token settings support a USD cap, an expiry, a rate limit and a model allow-list), start with a read-only task such as "explain this folder", and open the log afterwards. If prompt, completion and cache tokens look sane and the cost column shows the 8.0 折 figure, you are set up — and if you later want to swap Cline for another agent, the same three fields work there too.

## Sources

- Cline docs — OpenAI Compatible provider (settings, model configuration, troubleshooting): https://docs.cline.bot/provider-config/openai-compatible
- Poixe docs — Base URL: https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe docs — Protocol compatibility (no protocol conversion): https://docs.poixe.com/en/api-reference/introduction/protocols
- Poixe docs — Create a token (quota, expiry, restrictions): https://docs.poixe.com/en/docs/dashboard/create-tokens
- Poixe docs — Model pricing and 8.0 折 discount: https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe AI pricing: https://poixe.com/pricing
- Poixe AI free models: https://poixe.com/products/free
- Model list: https://api.poixe.com/v1/models (186 models, checked 2026-12-17)
