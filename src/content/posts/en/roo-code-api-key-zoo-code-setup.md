---
title: "Roo Code API key setup in 2026: Roo is archived, Zoo Code keeps the same OpenAI Compatible config"
pubDatetime: 2026-12-18T00:05:00Z
modDatetime: 2026-12-18T00:05:00Z
description: "Roo Code shut down on May 15, 2026 and its repo is read-only. Zoo Code (v3.102.0) continues the extension with the same settings. How to move your API key setup, which base URL avoids the 120-second timeout, and what \"API request failed\" usually means."
tags: [roo-code, zoo-code, coding-agents, api-gateway, setup]
draft: false
ogImage: "../../../assets/images/blog/roo-code-api-key-zoo-code-setup-cover.png"
---

![Zoo Code documentation page for the OpenAI Compatible provider](../../../assets/images/blog/roo-code-api-key-zoo-code-setup-cover.png)

*Zoo Code docs, OpenAI Compatible (captured 2026-12-18). Zoo Code is the community fork that continues Roo Code with the same settings structure.*

People still search for "roo code api key" and "roo code api request failed" every day, but the product those queries refer to is gone. On **May 15, 2026** the Roo Code team shut down the VS Code extension, Roo Code Cloud and Roo Code Router, refunded unused cloud balances, and archived the repository — it has been read-only since, with the extension's own docs showing an "Extension Shutdown" notice that points users to **Zoo Code** and **Cline**.

So a Roo Code API key setup in 2026 means one of two things: you are still running the last archived build, or you have moved to **Zoo Code**, the community fork that picked the codebase up. Both read the same settings, so the configuration below works for either.

## What replaced Roo Code

Zoo Code is maintained by former Roo contributors and keeps Roo's modes (Code, Ask, Architect, Debug, Orchestrator), its settings panel and its Apache-2.0 licence. It is active: **v3.102.0** shipped on December 12, 2026, the repository had commits on December 17, and the docs install button shows 133.9k downloads at the time of writing. Cline, the project Roo was originally forked from, is the other route — we covered its OpenAI Compatible setup separately.

![Roo Code docs showing the Extension Shutdown notice](../../../assets/images/blog/roo-code-api-key-zoo-code-setup-2.png)

*Roo Code docs, Welcome page (captured 2026-12-18): "The Roo Code Extension was shut down on May 15th."*

Moving settings takes two steps: in Roo Code, open settings and click **Export**; in Zoo Code, click **Import Settings** and pick that file. Zoo Code merges it into its own configuration, so API profiles, custom modes and model settings carry over.

## Set the API key: Provider → OpenAI Compatible

Open the Zoo Code panel, click the gear icon, and set **API Provider** to `OpenAI Compatible`. Three fields matter:

- **Base URL** — an OpenAI-compatible root, ending in `/v1`. For Poixe AI: `https://api.poixe.com/v1`. The docs are blunt that this is *not* `https://api.openai.com/v1` unless you are actually calling OpenAI.
- **API Key** — a token from `poixe.com/token`, pasted as-is (no `Bearer`, no quotes).
- **Model** — the exact model ID, copied from `GET https://api.poixe.com/v1/models` (185 models on 2026-12-18). Typical coding picks: `gpt-5.3-codex`, `claude-sonnet-5-5`, `gemini-3.7-flash`, `kimi-k3`, `deepseek-v4-flash`, `qwen3-coder-480b-a35b-instruct`.

Then fill **Model Configuration** instead of leaving it empty: Max Output Tokens, Context Window, Image Support, Computer Use, Input Price and Output Price. Zoo Code uses the price fields for its own cost display, so enter the relay's **discounted** rate (Poixe bills paid models at 8 折, i.e. 80% of official USD list), not the vendor list price. A wrong Context Window is also a classic source of failures on long agent tasks.

One hard requirement from the docs: Zoo Code's OpenAI Compatible route uses **native tool calling exclusively**, with no XML fallback. A model without OpenAI-style function calling cannot be used at all, and a provider that only partially implements the tools API will show up as tool-calling errors rather than a clean message.

## Pick the base URL by task length

This is the part most Roo Code tutorials never mention, and it decides whether long agent turns survive. Poixe AI runs several endpoints with the same key and the same protocols:

| Endpoint | Type | Timeout | When to use |
|---|---|---|---|
| `https://api.poixe.com/v1` | Main, behind Cloudflare CDN | Hard 120 s cap | Default, most tasks |
| `https://api-eu-central-1-dc8.poixe.com/v1` / `...dc15.../v1` | Direct (bare metal) | No 120 s cap, ~600 s theoretical | Long toolchains, deep reasoning, long streaming |
| `https://de-fsn-std.api-px.com/v1` / `https://nl-ams-cn.api-px.com/v1` | Backup domains | No 120 s cap | When the main domain is unreachable from your region |

The direct nodes are single points, not a highly available cluster — if dc8 stalls, switch to dc15 yourself. And when a request does hit the 120-second wall, the reply is an **HTML page**, not a JSON error, which agents often report as a generic "API request failed". The request may already have been billed; Poixe's Recoveries API exists to fetch a timed-out response instead of paying for a retry.

## "API request failed": read the second half of the message

Roo Code and Zoo Code append the provider's own message after "API Request Failed", and that suffix is the actual diagnosis. The common ones map like this:

| What you see | What it usually is | Fix |
|---|---|---|
| Invalid API Key | Truncated paste, disabled token, or two auth headers | Re-paste the token, check it is enabled |
| Model Not Found | Typo or retired model ID | Copy the ID from `/v1/models` |
| API request failed + HTML or a 120 s timeout | The main endpoint's CDN cap | Switch Base URL to a direct or backup endpoint |
| API request failed: 403 / invalid response body | Key or model not allowed for that route; provider returned non-JSON | Check the token's model allow-list and the log entry |
| API request failed: 429 / 503 | Rate limit or upstream capacity | Slow down, retry, or pick another model |
| Tool-calling errors, stuck on API Request | Model lacks native tool calling, or partial tools support | Choose a function-calling model |

For anything that looks like a billing or routing mismatch, open the relay's request log — it keeps the processed model, token counts and cost per request — rather than trusting the client's estimate.

## Is it worth setting up at all?

If you already have a working Roo Code install and config, the cheapest move is exporting settings into Zoo Code and changing nothing else; the provider block still points at the same base URL and key. If you are starting fresh, the same three fields work in Zoo Code, Cline and most other OpenAI-compatible agents, and one Poixe key covers GPT, Claude, Gemini, Kimi and DeepSeek models at 8 折, with the free models listed on the free-models page.

## Sources

- Roo Code docs — Sunsetting Roo Code (Extension, Cloud, Router), May 15, 2026: https://docs.roocode.com/sunset
- Roo Code repository (archived May 15, 2026, read-only): https://github.com/RooCodeInc/Roo-Code
- Zoo Code docs — Using OpenAI Compatible Providers With Zoo Code: https://docs.zoocode.dev/providers/openai-compatible
- Zoo Code docs — Roo to Zoo migration (Export → Import Settings): https://docs.zoocode.dev/roo-to-zoo-migration
- Zoo Code repository and latest release v3.102.0 (2026-12-12): https://github.com/Zoo-Code-Org/Zoo-Code/releases
- Poixe docs — Base URL (main 120 s cap, direct and backup endpoints): https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe docs — Model pricing and the 8 折 platform discount: https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe AI pricing: https://poixe.com/pricing · Free models: https://poixe.com/products/free
- Model list: https://api.poixe.com/v1/models (185 models, checked 2026-12-18)
