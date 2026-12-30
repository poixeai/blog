---
title: "Nipux Blitz-1 API pricing: $0.10 in and $0.50 out per million tokens, ~700 tokens/sec, model ID blitz-1 (December 2026)"
pubDatetime: 2026-12-30T15:15:00Z
modDatetime: 2026-12-30T15:15:00Z
description: "Blitz-1 is Nipux's first model: a block-diffusion conversion of a Qwen model that writes about 700 tokens per second at $0.10/$0.50 per million tokens, with a 262K context, reasoning_effort levels, tools and JSON output. Base URL, a curl call, the rate limits, the self-reported benchmarks, what the $5 credit is worth, and where it is and is not available on 30 December 2026."
tags: [nipux, blitz-1, api-pricing, diffusion-llm, api]
draft: false
ogImage: "../../../assets/images/blog/nipux-blitz-1-api-pricing-cover.png"
---

![Nipux docs, Models page: Blitz-1 at $0.10 per million tokens in, $0.50 out, about 700 tokens per second, context length 262,144 tokens](../../../assets/images/blog/nipux-blitz-1-api-pricing-cover.png)

*Nipux's docs, Models page for `blitz-1` (captured 30 December 2026): one model, two prices, a 262,144-token context.*

**Nipux** put its first model, **Blitz-1**, on its own API this week. The pitch is speed: it is a block-diffusion language model — a diffusion conversion of a Qwen model, per the launch post — that writes whole blocks of tokens in parallel instead of one token at a time. Nipux quotes **about 700 tokens per second** from its own pre-release measurement; its X post says "up to 1,000 tokens per second". The headline price is **$0.10 per million input tokens and $0.50 per million output tokens**.

Here is the practical part: model ID, base URL, the price table, the limits, and what the benchmarks are worth.

## Price and what is included

| Item | Blitz-1 |
|---|---|
| Model ID | `blitz-1` (there is one model) |
| Input | $0.10 per 1M tokens |
| Output (including reasoning tokens) | $0.50 per 1M tokens |
| Cached input | $0.10 per 1M — read faster, same price |
| Context | 262,144 tokens, input + output combined |
| Images | 1 token per 32×32 px, about 4,100 tokens max per picture |
| Speed | ~700 tokens/sec (Nipux's own number); "up to 1,000" in the X post |
| Starter credit | $5 on new API accounts, worth about 10M output tokens |
| Monthly fee | None |

Two things to notice. **There is no cache discount**: the docs say cached prompt tokens are read faster but "cost the same", so a long repeated system prompt costs $0.10 per million every time. And **the output limit is the context limit** — the 262,144 tokens are shared between what you send and what it writes, thinking included.

## How to call it

The API speaks the OpenAI format. Base URL: `https://api.nipux.com/v1`.

```bash
curl https://api.nipux.com/v1/chat/completions \
  -H "Authorization: Bearer $NIPUX_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "blitz-1",
    "messages": [{"role": "user", "content": "Say hello in three languages."}]
  }'
```

In Python it is the same three-line switch Nipux's post describes:

```python
client = OpenAI(
    base_url="https://api.nipux.com/v1",
    api_key=os.environ["NIPUX_API_KEY"],
)

reply = client.chat.completions.create(model="blitz-1", messages=messages)
```

A **Responses API** is also documented. One catch: it is stateless — `previous_response_not_found` (400) comes back if you reference an earlier response, because "earlier responses are not kept". Send the whole conversation each time.

## Reasoning effort, pictures, tools, JSON

`reasoning_effort` takes `none` (default), `low`, `high` or `xhigh`. With `none` it answers at once; with `xhigh` the docs warn the thinking can run to "tens of thousands" of tokens — billed as output, returned as `reasoning_content`, counted in `usage` as `reasoning_tokens`. Ask for a stream if a person is waiting.

It reads text and pictures, returns JSON, and calls tools. It does not read audio or other files (convert to text first) and it does not look anything up on its own.

## Coding agents it ships configs for

The docs include copy-paste settings for several agents, each pointing at the same base URL and `NIPUX_API_KEY`. Codex is the one that needs a specific version — **0.174 or newer** — and it talks to the Responses API:

```toml
# ~/.codex/config.toml
model = "blitz-1"
model_provider = "nipux"

[model_providers.nipux]
name = "nipux"
base_url = "https://api.nipux.com/v1"
env_key = "NIPUX_API_KEY"
wire_api = "responses"
```

There are also recipes for **OpenCode** (`~/.config/opencode/opencode.json`, model `nipux/blitz-1`), **Cline**, **Aider** (`aider --model openai/blitz-1`), **Continue**, **Crush** and **Pi**. Codex's `wire_api = "responses"` is worth remembering, because the Responses API here keeps no state: send the whole conversation each turn.

## Rate limits and errors

- **1,000 requests per minute per project.** No limit on tokens per minute and no concurrency cap; all keys in a project share the RPM number, and a second key does not add more. Responses carry `x-ratelimit-limit-requests`, `-remaining-requests` and `-reset-requests`.
- 429 comes back as `rate_limit_exceeded` with a `retry-after` header.
- `context_length_exceeded` (400) means messages alone do not fit; the error says how long they were, and failed requests cost nothing.
- `model_not_found` (404) — "use blitz-1". `insufficient_credits` (402) — top up.

## Benchmarks: Nipux's own numbers

![Nipux Blitz-1 benchmark table: Terminal-Bench 2.1 68.3%, LiveCodeBench 80.5%, GPQA Diamond 87.1%, HMMT 89.4%, AIME 2026 97.5%, SWE-Bench Pro V2 97.7%](../../../assets/images/blog/nipux-blitz-1-api-pricing-2.png)

*The benchmark table from Nipux's launch post (blog, 28 December 2026). Blitz-1's column is self-reported at xhigh effort; the comparison columns are read from Vals AI, MathArena and Scale AI on 28 December.*

| Test | Blitz-1 (self-reported, xhigh) | GPT-5.5 | Claude Opus 4.8 | Gemini 3.1 Pro |
|---|---|---|---|---|
| Terminal-Bench 2.1 | 68.3% | 76.4% | 71.9% | 70.8% |
| LiveCodeBench | 80.5% | 85.3% | 87.8% | 88.5% |
| GPQA Diamond | 87.1% | 93.2% | 92.4% | 95.5% |
| HMMT Feb 2026 | 89.4% | 98.5% | 95.5% | 94.7% |
| AIME 2026 | 97.5% | 100% | 100% | 98.3% |
| SWE-Bench Pro V2 | 97.7% | 96.9% (GPT-6 Astra) | 99.4% (Claude Opus 5) | 99.2% (Gemini 4 Argon) |

Treat the left column as vendor-reported until someone independent runs it. Nipux's own framing is "within ten points of flagship models from earlier this year, at about ten times the speed". The speed comparison — 700 vs 187 (DeepSeek V4.1 Flash), 176 (Gemini 3.5 Flash-Lite), 156 (Claude Haiku 5.5), 106 (GPT-6 Luna) — comes from OpenRouter medians for 20–26 December, with Blitz-1's figure being Nipux's own.

## Where it is available, and the cheaper alternative

On **30 December 2026**, Blitz-1 is on Nipux's own API, and third-party routers have picked it up: **NanoGPT** lists `nipux/blitz-1` at $0.106 in / $0.53 out (a markup over list), added 30 December.

It is **not on Poixe AI yet** — `/v1/models` returned 188 model IDs on 30 December and none of them was `blitz-1`. Worth knowing before you budget: the two models Nipux compares itself to on price, **GPT-6 Luna** and **Claude Haiku 5.5**, both list at $0.10 / $0.50, and on Poixe they bill at 8.0 折 — **$0.08 in / $0.40 out**. So Blitz-1's claim is speed at the same list price, not the cheapest token.

**The honest caveats:** speed depends on the text (parallel decoding settles predictable code faster than poetry), the "1,000 tokens/sec" figure is a peak not a median, weights are closed, and there is no prompt-cache discount. If your workload is repeated long prompts, a cached model at $0.006 per million may beat a faster one at $0.10.

## Sources

- Nipux, "Introducing Blitz-1" (28 December 2026): https://www.nipux.com/blog/blitz-1
- Nipux docs, Models: https://app.nipux.com/docs/models
- Nipux docs, Tokens and costs: https://app.nipux.com/docs#costs
- Nipux docs, Rate limits: https://app.nipux.com/docs#limits
- Nipux docs, Errors and retries: https://app.nipux.com/docs#errors
- Nipux docs, Coding agents: https://app.nipux.com/docs#agents
- Nipux on X, 29 December 2026: https://x.com/nipuxx/status/2138103526446231882
- Nipux homepage (price and speed comparison): https://www.nipux.com/
- NanoGPT model page: https://nano-gpt.com/models/text/nipux/blitz-1
- Poixe AI pricing (8.0 折): https://poixe.com/pricing
- Poixe AI docs: https://docs.poixe.com
