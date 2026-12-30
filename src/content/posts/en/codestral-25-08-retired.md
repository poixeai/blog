---
title: "Codestral 25.08 retires today: what codestral-latest returns tomorrow, and the FIM replacements that actually work (December 31, 2026)"
pubDatetime: 2026-12-30T20:20:00Z
modDatetime: 2026-12-30T20:20:00Z
description: "Mistral retires Codestral 25.08 (codestral-2508, codestral-latest) on December 31, 2026 with no alternative listed. What the lifecycle policy says will happen to your autocomplete and FIM calls, what Mistral told Zed, what Continue's local Ollama path looks like, and the chat-completion replacements and their prices on Poixe AI."
tags: [mistral, codestral, api-deprecation, code-completion, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/codestral-25-08-retired-cover.png"
---

![Mistral's Deprecated & retired models table, captured 31 December 2026: Codestral 25.08, codestral-2508 and codestral-latest, deprecated 30 November, retirement 31 December, Alternative "-"](../../../assets/images/blog/codestral-25-08-retired-cover.png)

*Mistral's own "Deprecated & retired models" table, captured 31 December 2026: Codestral is the row where the Alternative column is a dash. Source: docs.mistral.ai/models.*

**Codestral 25.08** retires today, **December 31, 2026**. Both API identifiers go with it: `codestral-2508` and the alias `codestral-latest`. Mistral deprecated it on November 30 and, unlike every earlier Codestral generation, lists **no successor** in its models table. If your editor's tab autocomplete, a Continue config, or any script calling Mistral's fill-in-the-middle endpoint still points at those IDs, tomorrow is the day it stops being someone else's problem.

Here is what Mistral's documentation actually says will happen, who is already confirmed to break, and what to point at instead — including which of those alternatives exist on a relay like Poixe AI and which do not.

## What happens on January 1

Mistral's model lifecycle policy spells out retirement: a retired model is "no longer served as itself. Requests go to its replacement model or are rejected." The deprecation-policy paragraph is more specific: once retired, requests to its identifiers either fail with a **`400` `invalid_model`** error or go to the replacement listed as the **Alternative** in the Deprecated & retired models table — and if your tier does not include the replacement, you get a `403`.

Codestral's Alternative cell is `-`. So plan for the first case, the 400. Compare the rows around it: Codestral 25.01 pointed to Codestral 25.08; Codestral 24.05 pointed to Codestral; Devstral 2 pointed to Mistral Medium 3.5. This is the first Codestral row with nothing to migrate to.

One honest caveat: the table publishes dates, not an execution minute. Treat 31 December as the boundary, test your own endpoint after it, and do not be surprised if a request fails before or after midnight in your timezone.

## What you are losing

From Mistral's model card for Codestral v25.08 (read 31 December 2026):

| Field | Value |
| :--- | :--- |
| API model IDs | `codestral-2508`, `codestral-latest` (alias `codestral-25-08`) |
| Released / deprecated / retired | 2025-07-30 / 2026-11-30 / **2026-12-31** |
| License | Premier (no weights published) |
| Context window | 128K tokens |
| Features | Fill-in-the-middle (FIM), Chat Completions, Prefix, Structured Outputs, Function Calling, Predicted Outputs, Batching |

The Premier license matters: `codestral-2508`'s weights were never released, so no third-party host or self-hosted server can keep answering that model ID after Mistral switches it off. There is no "run the same weights elsewhere" escape.

## Who has already said they break

Mistral's notice email, quoted in Zed's GitHub issue **#67663** (opened 30 November 2026, labelled `severity:S1`, `reach:many users`, closed), is blunt about the future of code completion:

> Codestral 25.08 (`codestral-2508`, `codestral-latest`) → We are no longer supporting `codestral-2508`. Please move to the Mistral Vibe VS Code Extension, Vibe CLI, or the Vibe Desktop app for the best experience with coding agents. **We have no plans to continue supporting code completion**, and recommend moving to coding agents.

The same email says Codestral Edit (`codestral-2602`) already retired on November 30, 2026 with no direct replacement. So the vendor's own migration path is Vibe — its agent product — not a smaller completion model. Zed's issue is about exactly that: its Codestral edit prediction provider has no Mistral-hosted completion model to call after today.

![GitHub issue zed-industries/zed#67663 quoting Mistral's retirement email, captured 31 December 2026](../../../assets/images/blog/codestral-25-08-retired-2.png)

*The Mistral email quoted in zed-industries/zed#67663: "We have no plans to continue supporting code completion, and recommend moving to coding agents." Captured 31 December 2026.*

Continue's autocomplete documentation still carries a section titled "How to Set Up Autocomplete in Continue with Codestral (Recommended)" — a config pointing `apiBase` at `https://api.mistral.ai/v1` with the model `codestral-latest`. If you copied that config, you are in the blast radius. The same page also documents the local route: `ollama run qwen2.5-coder:1.5b` and a model entry like `ollama/qwen2.5-coder-7b` for tab completion.

Start with a grep, not a guess:

```bash
grep -rnE 'codestral-(latest|2508|25-08)|codestral\.mistral\.ai|/fim/completions|\.fim\.(complete|stream)' . \
  --exclude-dir=node_modules --exclude-dir=.git
```

## If you only used Codestral for chat: replacements on Poixe AI

Mistral's current lineup is not on Poixe AI — `api.poixe.com/v1/models` listed **188** IDs on 31 December 2026 and none of them is a Mistral model (no `codestral`, `devstral`, `ministral` or `mistral-*`). So Codestral was never something you could switch to a relay in-place.

What you can do is move the coding-chat workload to a model that is in the catalog. Prices below come from Poixe's public price table (`backend.poixe.com/api/tool/price_v2`, read 31 December 2026): list price, then the 8.0折 price you are actually billed.

| Model ID on Poixe | List (in / out per 1M) | 8.0折 (in / out per 1M) |
| :--- | ---: | ---: |
| `deepseek-v4-flash` | $0.2985 / $1.194 | **$0.2388 / $0.9552** |
| `claude-haiku-5-5` | $0.10 / $0.50 | **$0.08 / $0.40** |
| `gpt-6-luna` | $0.10 / $0.50 | **$0.08 / $0.40** |
| `qwen3-coder-480b-a35b-instruct` | $0.82 / $3.28 | **$0.656 / $2.624** |
| `kimi-k2.7-code` | $0.96 / $3.97 | **$0.768 / $3.176** |
| `gemini-3.8-flash` | $0.75 / $3.75 | **$0.60 / $3.00** (list doubles 1 Jan 2027) |

`qwen3-coder-480b-a35b-instruct` is the closest "coding specialist" replacement in that list, and `deepseek-v4-flash` is the cheapest per token; the Gemini row is there because its list price doubles on January 1, so today's number is not next month's.

## FIM is the harder half — and relays do not solve it

Tab autocomplete and FIM are not the same API as chat. Mistral had a dedicated FIM endpoint; Poixe AI does not expose one. On 31 December 2026 we sent `POST` requests with an empty JSON body to `https://api.poixe.com/v1/completions`, `https://api.poixe.com/v1/fim/completions` and `https://api.poixe.com/fim/completions`: all three returned `404 page not found`. Poixe's documented text entry points are Chat Completions (`/v1/chat/completions`), Responses (`/v1/responses`), Anthropic Messages (`/v1/messages`) and Gemini Content (`/v1beta/...`).

So the split looks like this:

- **Chat, agent, code review:** move to any model in the table above, same OpenAI-compatible base URL and key.
- **Tab completion / FIM:** run it locally with Ollama (`qwen2.5-coder` is what Continue's docs use) or pick a hosted tool that still ships a FIM endpoint. Verify the endpoint exists before you migrate.
- **Vendor path:** Mistral's own recommendation, the Vibe VS Code extension, Vibe CLI and Vibe Desktop app. (We wrote about putting Vibe on a relay separately.)

## Migration checklist

1. Grep for `codestral-latest`, `codestral-2508`, `codestral.mistral.ai` and `/fim/completions` — include CI secrets, editor settings and `.env` files. Codestral used a separate key type, so look for that too.
2. Split uses: autocomplete/FIM calls need a FIM-capable server; chat and generation calls can move to a normal chat model.
3. If you use Continue, replace the Codestral block with the Ollama entry from Continue's autocomplete docs, or point chat at an OpenAI-compatible base URL.
4. In your own code, treat `400 invalid_model` as configuration, not as a transient error — log it and fall back; retrying will not help.
5. Switch while Codestral still answers, so you can compare suggestions before the deadline.

## Sources

- [Mistral docs: Models — Deprecated & retired models](https://docs.mistral.ai/models#deprecated--retired-models) — Codestral 25.08 row: `codestral-2508`, `codestral-latest`, deprecation 2026-11-30, retirement 2026-12-31, Alternative `-`, read 2026-12-31
- [Mistral docs: Codestral model card](https://docs.mistral.ai/models/codestral-25-08) — version, dates, Premier license, 128K context, feature list, read 2026-12-31
- [Mistral docs: Model lifecycle policy](https://docs.mistral.ai/inference/model-lifecycle) — retirement behaviour (`400 invalid_model` or replacement, `403` when the tier excludes it)
- [GitHub: zed-industries/zed#67663](https://github.com/zed-industries/zed/issues/67663) — Mistral retirement email, quoted 2026-11-30
- [Continue docs: Autocomplete deep dive](https://docs.continue.dev/customize/deep-dives/autocomplete) — Codestral config and Ollama local autocomplete setup
- [Poixe docs: OpenAI Chat Completions protocol](https://docs.poixe.com/cn/api-reference/text-api/openai-completions/overview) and [Anthropic Messages protocol](https://docs.poixe.com/cn/api-reference/text-api/anthropic-messages/overview)
- `https://api.poixe.com/v1/models` (188 IDs, no Mistral models) and `https://backend.poixe.com/api/tool/price_v2` (8.0折), read 2026-12-31
- [Poixe AI pricing](https://poixe.com/pricing)
