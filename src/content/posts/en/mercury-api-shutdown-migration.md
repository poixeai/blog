---
title: "Mercury API shutdown: December 28 is the last day — export checklist and where to move (2026)"
pubDatetime: 2026-12-27T21:05:00Z
modDatetime: 2026-12-27T21:05:00Z
description: "Inception's Mercury API stays up through December 28, 2026; after that api.inceptionlabs.ai stops answering and the dashboard, logs and invoices are gone. What to export today, what the model lineup cost, and the OpenAI-compatible swap to Poixe with real prices."
tags: [api-news, api-migration, openai-compatible, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/mercury-api-shutdown-migration-cover.png"
---

![Inception's Mercury API wind-down notice](../../../assets/images/blog/mercury-api-shutdown-migration-cover.png)

*Inception's wind-down page, captured 2026-12-28: "After December 28, 2026, API requests stop being served, and you lose access to the platform and to any data submitted to it."*

Inception Labs is closing the Mercury API. The notice is blunt: the service and the Inception Platform dashboard "remain fully available through December 28, 2026"; after that, API requests stop being served and you lose access to the platform **and to any data submitted to it**. No grace period, no read-only phase, no bulk-export button, and no reason given. If anything you own calls `api.inceptionlabs.ai`, December 28 is the day to deal with it.

## What disappears after December 28

| Item | What happens | Do this today |
| :--- | :--- | :--- |
| `api.inceptionlabs.ai` | Requests stop being served | Swap base URL before the deadline |
| Dashboard + request logs | Access ends | Download logs you still need |
| Billing history, invoices | Access ends | Export them for accounting |
| Data submitted to the platform | No longer accessible | Keep your own copies of prompts and outputs |

The page doesn't specify a timezone. Don't plan around "late on the 28th".

## What you are actually losing

From Inception's own Models page, pulled on 2026-12-28:

| Model | Input / 1M | Output / 1M | Context | Notes |
| :--- | ---: | ---: | :--- | :--- |
| Mercury 3 | ~~$0.20~~ $0.10 | ~~$0.70~~ $0.35 | 1M | 131,072 max output, reasoning effort instant/low/medium/high |
| Mercury Voice | $0.20 | $0.75 | 128K | voice agents, 50,000 max output |
| Mercury Decide | $0.02 | $0 | — | `/v1/decisions` endpoint only |
| Mercury 2.5 | $0.20 | $0.75 | 260K | 65,536 max output |
| Mercury 2 | $0.25 | $0.75 | 128K | 50,000 max output |
| Mercury Edit 2 | $0.25 | $0.75 | 32K | FIM / next-edit, not chat |

Mercury 3's $0.10/$0.35 is a 50% launch discount that is still displayed on a service with an expiry date. New accounts also got 100 million free tokens; that credit dies with the API. Mercury 3 takes text only, accepts no `seed`, clamps temperature outside 0.5–1.0 (and says so in a `warning` field), and there is no `/v1/embeddings` and no fine-tuning.

## Migration in four steps

1. **Find every caller.** `grep -rn "api.inceptionlabs.ai" .` plus `INCEPTION_API_KEY` in env files and CI secrets. Mercury was OpenAI-compatible (`https://api.inceptionlabs.ai/v1`), so plenty of code looks like ordinary OpenAI SDK code with a custom base URL — searching only for "inception" misses those.
2. **Export first.** Logs and invoices, before the dashboard closes.
3. **Swap base URL and model ID.** For an OpenAI SDK client that is a two-line change; there is no official successor endpoint.
4. **Re-run your evals.** Parameters that will break on other vendors: `reasoning_effort: instant` is Mercury-only, temperature below 0.5 is normally accepted elsewhere, and structured-output schema support varies.

![Inception's model and pricing table](../../../assets/images/blog/mercury-api-shutdown-migration-2.png)

*The Models page, 2026-12-28 — including the 50% discount banners for a lineup that goes offline.*

## Where to move, with real prices

Poixe is OpenAI-compatible at `https://api.poixe.com/v1`, charges 80% of list (the "8折" pricing tier), starts at $5, and exposed 188 model IDs on 2026-12-28. These are the coding-friendly options closest to Mercury 3's price band, with the 8折 price worked out:

| Poixe model ID | List in / out | At 8折 (20% off) |
| :--- | ---: | ---: |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 |
| `deepseek-v4-flash` | $0.2985 / $1.194 | $0.239 / $0.955 (cache $0.00597 → $0.0048) |
| `gemini-3.8-flash` | $0.75 / $3.75 | $0.60 / $3.00 |
| `qwen3-coder-480b-a35b-instruct` | $0.82 / $3.28 | $0.656 / $2.624 |
| `gpt-6.1-terra` | $1.00 / $5.00 | $0.80 / $4.00 |

Honest comparison: nothing on the list matches Mercury 3's $0.10/$0.35. `claude-haiku-5-5` at $0.08/$0.40 is the closest on input and 14% more on output; `deepseek-v4-flash` at $0.239/$0.955 costs roughly 2.4x input and 2.7x output. If the old bill was $30 a month, that is the size of the change. If you were on Mercury voice or Edit 2 for IDE autocomplete, there is no FIM/edit endpoint in the relay — those features need a different product.

Two Poixe-specific caveats worth knowing before you flip the switch. Its Anthropic-style endpoint (`POST /v1/messages`) only answers Claude models: in a 188-ID sweep on 2026-12-27, 143 IDs were rejected with "not allowed for provider default under relay format anthropic_messages". If you reached Mercury through the Claude Code + LiteLLM bridge that Inception documented, either move to a Claude model on `/v1/messages` or move the client to `/v1/chat/completions`. Also, `gemini-3.8-flash` list prices double on January 1, 2027, so don't budget off its current 8折 number for long.

## What's behind the shutdown

Inception's notice says only that it "made the decision to wind down the Mercury API". The report next to it: The Information said Nvidia is in advanced talks to acquire Inception for more than $500 million, with all three co-founders (Stefano Ermon, Aditya Grover, Volodymyr Kuleshov) joining Nvidia full-time. Neither company has confirmed the deal. Meanwhile Zed pulled its Inception provider from the codebase on December 23, according to a report by Azeem Hassni, so older Zed builds lose their Mercury-based edit prediction the moment the API goes dark. Our own check of OpenRouter's model list on 2026-12-28 found no Inception or Mercury entries at all.

## Sources

- Inception, Mercury API wind-down (official notice): https://docs.inceptionlabs.ai/support/wind-down
- Inception, Models and pricing: https://docs.inceptionlabs.ai/get-started/models
- Inception, FAQ (free tokens, seed, temperature, embeddings): https://docs.inceptionlabs.ai/resources/faq
- VKTR, "Nvidia Moves to Buy Diffusion Model Startup Inception for $500M+" (citing The Information): https://www.vktr.com/ai-market/nvidia-in-advanced-talks-to-buy-diffusion-llm-startup-inception-for-over-500m/
- Azeem Hassni, "Inception Labs shuts down its Mercury API tomorrow" (2026-12-27): https://azeemhassni.com/blog/wire-inception-mercury-api-shutdown
- Poixe: https://poixe.com/pricing · https://docs.poixe.com · `GET https://api.poixe.com/v1/models` and `price_v2` (2026-12-28)
- OpenRouter model list (no Inception entries, 2026-12-28): https://openrouter.ai/api/v1/models
