---
title: "Reasoning effort API 2026: Claude effort, OpenAI reasoning.effort and Gemini thinking_level — cost and 400s"
pubDatetime: 2026-12-17T21:20:00Z
modDatetime: 2026-12-17T21:20:00Z
description: "How to set reasoning depth on Claude (output_config.effort), OpenAI (reasoning.effort) and Gemini (thinking_level), which values each model rejects with 400, how thinking tokens are billed, and what one call costs on Poixe AI."
tags: [reasoning, api-guide, claude, openai, gemini]
draft: false
ogImage: "../../../assets/images/blog/reasoning-effort-api-cover.png"
---

![OpenAI's reasoning guide: the reasoning.effort table and which models reject none](../../../assets/images/blog/reasoning-effort-api-cover.png)

*OpenAI's Reasoning models guide, checked December 18, 2026: `reasoning.effort` values differ by model, and `none` returns HTTP 400 on GPT-6 Astra, GPT-6.2 and GPT-6.1 Sol.*

Every provider now ships a knob that decides how long the model thinks before it answers. They all mean the same thing, they all take different field names, they all charge for it the same way — as output tokens — and each one has a list of values that silently fails with a 400. Here is the side-by-side as of December 18, 2026, straight from the vendors' own docs, plus what the thinking actually costs when you call through Poixe AI at 8折.

## One knob, three names

| | Claude | OpenAI | Gemini |
|---|---|---|---|
| Where | `output_config.effort` | `reasoning.effort` (Responses) / `reasoning_effort` (Chat Completions) | `generation_config.thinking_level` |
| Levels | `low` `medium` `high` `xhigh` `max` | `none` `minimal` `low` `medium` `high` `xhigh` `max` (model-dependent) | `minimal` `low` `medium` `high` `xhigh` (model-dependent) |
| Default | `high`; `medium` on Opus 5.5 / Haiku 5.5 | model-dependent; `gpt-5.5`, `gpt-6.1-sol`, GPT-5.6 and GPT-6 Sol/Luna default `medium` | on by default; `high` on Gemini 4 Neon/Hydrogen, `medium` on Gemini 4 Carbon and 3.8 Flash |
| Billed as | output tokens (thinking counts toward `max_tokens`) | output tokens (`usage.output_tokens_details.reasoning_tokens`) | output tokens (`usage.total_thought_tokens`) |

## Claude: effort replaced the thinking budget

Anthropic's current doc is explicit: **the effort parameter is the recommended way to control thinking depth** wherever adaptive thinking is available. You set it on the messages request:

```python
resp = client.messages.create(
    model="claude-opus-5-5",
    max_tokens=16000,
    messages=[{"role": "user", "content": "..."}],
    output_config={"effort": "medium"},
)
```

Three things bite people here:

- **Effort is applied to every output token**, not only thinking blocks — text, tool-call arguments and thinking. Lower effort also means fewer and terser tool calls.
- **Defaults are per model.** Opus 5.5 and Haiku 5.5 default to `medium`; every other model that supports effort defaults to `high`. Setting `effort` to the model's default is identical to omitting it. Anthropic's own advice for Opus 5.5 and 4.7/4.8 is to start at `xhigh` for coding and agentic work, and to re-run an effort sweep after switching models, because calibration differs per generation.
- **It is a behavioral signal, not a token cap.** At `low`, Claude still thinks on genuinely hard problems — just less than it would at `high`.

The old manual budget is mostly gone. On Claude 4.7 and later (including Opus 5.5, Sonnet 5.5, Haiku 5.5), `thinking: {"type": "enabled", "budget_tokens": N}` is rejected with a 400 — you migrate to `thinking: {"type": "adaptive"}` plus `output_config.effort`. Going the other way also fails: Opus 4.5 and earlier extended-thinking-only models return a 400 on `type: "adaptive"`, and there `budget_tokens` must still be at least 1,024 and less than `max_tokens`. One more: sending `thinking: {"type": "disabled"}` to Opus 5.5 returns 400 at every effort level; on Sonnet 5.5 you can use `{"type": "between_tools"}` at `low`/`medium`/`high` but it 400s at `xhigh`/`max`.

To see what thinking cost you, read `usage.output_tokens_details.thinking_tokens`; in streaming it only appears on the final `message_delta`. And keep effort constant inside a cached conversation — changing the top-level value between requests invalidates cached prefixes, while Anthropic's per-message effort (a `system` message in `messages`) preserves the cache.

![Claude's Effort docs: the five effort levels and which models support each](../../../assets/images/blog/reasoning-effort-api-2.png)

*Claude's Effort docs, checked December 18, 2026: five levels, and `xhigh` is not available on every model that has `max`.*

## OpenAI: reasoning.effort and the values that 400

OpenAI's guide is blunt about the trap: values are **model-dependent**, and unsupported ones are not downgraded — they fail. `gpt-6.3-astra` accepts `low`, `medium`, `high`, `xhigh`, `max`. GPT-6 Astra does not support `none` and returns HTTP 400 if you send it; `gpt-6.1-sol` refuses both `none` and `minimal` and defaults to `medium`; GPT-6.2 Astra and Sol reject `none`. The field is `reasoning.effort` in the Responses API and `reasoning_effort` in Chat Completions — but Chat Completions does not support function calling with GPT-6 Astra or GPT-6.1 Sol, so tool-heavy code should be on Responses.

Reasoning also eats context. OpenAI recommends reserving at least **25,000 tokens** for reasoning plus output while you experiment, and `max_output_tokens` must be large enough to hold both, or your answer gets cut off. Reasoning tokens occupy the context window and are billed as output tokens; you read them at `usage.output_tokens_details.reasoning_tokens`. On supported GPT-5.6 and GPT-6 models there is a second, independent switch, `reasoning.mode: "pro"`, which does more model work and bills it at the same token rates — GPT-6.3 Astra does not support `pro`.

Two useful details: `reasoning.summary: "auto"` opts into a readable reasoning summary (raw reasoning tokens are never exposed), and to change effort mid-conversation without blowing the prompt cache you insert a `configuration_update` item in the input rather than changing the request-level field.

## Gemini: thinking_level is on by default

Gemini models do dynamic thinking unless told otherwise, and `thinking_level` is the control. Defaults vary widely: `gemini-4-neon` and `gemini-4-hydrogen` default to `high` and are the only two that accept `xhigh`; `gemini-4-carbon` and `gemini-3.8-flash` default to `medium`; `gemini-3.5-flash-lite` defaults to `minimal`; `gemini-2.5-flash-lite` is off. `minimal` is not supported on Gemini 4 models or `gemini-3.8-flash` — sending it is a request error, not a fallback.

Google's own warning is worth quoting in spirit: `xhigh` can cause overthinking and exhaust `max_output_tokens` on simple prompts such as text or JSON extraction. Run your evals at every level with a high `max_output_tokens`, then pick the lowest level that holds your quality bar. For Gemini 4 with `background=False`, the default synchronous output cap is 65,536 tokens (32,768 for non-streaming `gemini-4-carbon`); anything longer needs `max_output_tokens` above that plus `background=True` or client-side continuation. Thinking tokens are billed on top of output tokens and reported as `total_thought_tokens`.

## What reasoning costs on Poixe AI

Poixe AI bills official token prices with a platform discount (8折 on the standard route), and reasoning/thinking tokens land in the output column — so the knob is a cost knob. This is one request with 10K input, 30K thinking tokens and 2K visible output, prices checked against Poixe's pricing API on December 18, 2026:

| Model | Official in/out per 1M | Poixe 8折, thinking 30K | Same call, no thinking | Extra spent on thinking |
|---|---|---|---|---|
| claude-opus-5-5 | $4 / $20 | $0.5440 | $0.0640 | $0.4800 |
| claude-sonnet-5-5 | $2 / $10 | $0.2720 | $0.0320 | $0.2400 |
| claude-haiku-5-5 | $0.10 / $0.50 | $0.0136 | $0.0016 | $0.0120 |
| gpt-6.3-astra | $8 / $40 | $1.0880 | $0.1280 | $0.9600 |
| gemini-4-neon | $3 / $15 | $0.4080 | $0.0480 | $0.3600 |
| gemini-4-hydrogen | $1.50 / $7.50 | $0.2040 | $0.0240 | $0.1800 |
| gemini-3.8-flash | $0.75 / $3.75 | $0.1020 | $0.0120 | $0.0900 |

Dropping a batch job from `high` to `low`, or from Opus to Haiku, moves the bill by an order of magnitude — far more than switching relays ever will. (Prices are a reconstruction from the platform price API and official list prices; check [poixe.com/pricing](https://poixe.com/pricing) at call time.)

## Two Poixe-specific gotchas for thinking workloads

**Encrypted reasoning gets filtered.** Poixe's docs say that on the Responses protocol it strips `include: ["reasoning.encrypted_content"]` from requests and deletes `type: "reasoning"` items (and any `encrypted_content` field) from history, because multi-key routing means the org that issued an encrypted blob may not be the org that receives it next turn. That removes a hard `invalid_encrypted_content` 400, but the docs are candid that stateless multi-turn runs lose the reasoning-continuation boost, which can show up as repeated plans in long agent tasks. The doc does not list `reasoning.effort` itself as filtered.

**Long thinking hits the 120-second CDN timeout.** Poixe's base-URL page notes a hard 120s Cloudflare timeout on `https://api.poixe.com/` and explicitly recommends the secondary endpoints for "deep thinking" and long streams: `https://api-eu-central-1-dc8.poixe.com` and `https://api-eu-central-1-dc15.poixe.com` (bare metal, no CDN, theoretical cap around 600s, single point each — implement failover in the client). The backup domains `de-fsn-std.api-px.com` and `nl-ams-cn.api-px.com` behave identically.

Claude speaks the Anthropic Messages protocol at `https://api.poixe.com` (no `/v1`); OpenAI and Gemini use `https://api.poixe.com/v1`. For token math before you send, see our [token counting comparison](https://poixeai.github.io/blog/posts/en/token-counting-api-claude-openai-gemini/).

## Sources

- https://platform.claude.com/docs/en/build-with-claude/effort (checked 2026-12-18)
- https://platform.claude.com/docs/en/build-with-claude/extended-thinking (checked 2026-12-18)
- https://developers.openai.com/api/docs/guides/reasoning (checked 2026-12-18)
- https://ai.google.dev/gemini-api/docs/thinking (checked 2026-12-18)
- https://docs.poixe.com/cn/api-reference/introduction/base-url
- https://docs.poixe.com/cn/api-reference/introduction/differences/reasoning-encrypted_content
- https://docs.poixe.com/cn/docs/models-pricing/pricing
- https://backend.poixe.com/api/tool/price_v2 (prices, 2026-12-18)
- https://poixe.com/pricing
