---
title: "Vercel AI Gateway auto routing is in public beta: vercel/auto, four difficulty tiers, and no BYOK (December 2026)"
pubDatetime: 2026-12-27T06:30:00Z
modDatetime: 2026-12-27T06:30:00Z
description: "On December 26 Vercel opened Auto Routing in public beta: send model vercel/auto and a vercel/decision classifier rates the request Light, Standard, Advanced or Frontier before picking a target model. No routing surcharge, but a decision call is a second billed request, the classifier has a 1.5 second deadline, and Bring Your Own Key is not supported."
tags: [ai-gateway, vercel, api-gateway, routing, pricing]
draft: false
ogImage: "../../../assets/images/blog/vercel-auto-routing-ai-gateway-cover.png"
---

![Vercel changelog cover: "Auto Routing is now available on AI Gateway", with a request branching to Gemini, Claude, Kimi and OpenAI](../../../assets/images/blog/vercel-auto-routing-ai-gateway-cover.png)

*Official cover from the Vercel changelog entry "Auto Routing is now available on AI Gateway", published December 26, 2026.*

Vercel moved **Auto Routing** on its AI Gateway into public beta on **December 26, 2026**. Instead of naming a model, you send `"model": "vercel/auto"` and the gateway picks a target for you: a small classifier model rates each request, then the request goes to the top-ranked model on the gateway's curated lineup. The documentation page was last updated December 23, 2026 — the changelog went out three days later.

The idea is not new (OpenRouter, LiteLLM and others have routers), but the implementation choices are specific enough to be worth reading before you point a coding agent at it. Here is what the docs and changelog actually say.

## Four difficulty tiers

The classifier is a gateway model called `vercel/decision`. It returns how likely the request belongs to each tier; the gateway then ranks eligible targets against that rating.

| Tier | Example tasks (from the Vercel docs) |
| :--- | :--- |
| Light | Single-step mechanical work: renaming a symbol, fixing a typo, a lookup question |
| Standard | One well-specified function, a straightforward bug fix, summarizing provided text |
| Advanced | Multi-file changes, debugging with incomplete information, weighing design tradeoffs |
| Frontier | Concurrency bugs, architecture decisions, research-level math, multi-source financial/legal analysis |

`vercel/decision` never answers your prompt. It reads the latest user message plus as much recent context as fits (for long messages, the start and the end), and after tool calls it keeps room for your earlier request and the assistant's last proposal — so a reply like "go ahead" is rated by the work it approves, not by its three words. If there is nothing to read, for example a request with only a system prompt, no decision call runs at all.

Ranking also has heuristics: cheaper models win when they can cover the rated difficulty as well as a pricier one, price matters less as the Frontier probability rises, and providers that are degraded get deprioritized on near ties.

![Vercel docs, AI Gateway Auto Routing: "The decision model rates the request" and the four-tier table](../../../assets/images/blog/vercel-auto-routing-ai-gateway-2.png)

*Screenshot: vercel.com/docs, AI Gateway → Models & Providers → Auto Routing. Captured 2026-12-27.*

## What the routing actually costs

There is no subscription fee and no routing surcharge. But the gateway bills a `vercel/auto` call as **up to two standard requests**:

- the **decision call**, when one runs, at the decision model's per-token rates — logged as its own `vercel/decision` request on provider `vercel`;
- the **routed request**, at the served model and provider's standard rates.

And the decision call is billed whenever it runs, even if the pin keeps the conversation on the same model, even if the call answers after its **1.5 second** deadline. On timeout, failure, no eligible provider, or no user text to read, the gateway falls back to a fixed difficulty estimate that "leans toward Standard" and ranks with that. Vercel lists the cases where no decision call runs (tool-result turns on a warm pin, reused ratings between tool steps, fewer than two targets left, and so on).

Switching models mid-conversation adds a small note to the next request so the new model knows a switch happened: about **100 input tokens, billed with your prompt**, skipped for JSON output, forced tool calls and provider-stored conversations.

## Session affinity is the part relay users will recognize

`vercel/auto` turns automatic caching on and pins a conversation to the model and provider that served it, so follow-ups reuse that provider's warm prompt cache instead of paying to re-read tens of thousands of tokens of context on a different vendor. While the cache is warm the pin holds, and a new user message can only move it to a **more capable** model — never down. Tool-result turns stay on the pinned model with no decision call. Once the cache goes cold, the next message is rated freely and can drop to a cheaper target. Pass `sessionId` or an `x-session-id` header to group conversations; set `sessionAffinity: false` to rate every request.

That is the same problem Poixe's docs call **cache affinity routing** — pinning a user's requests to one channel so the upstream cache keeps hitting. Different mechanism, same reason: a per-request router has to pay for the cache miss it just created.

## Steering, and where to see what happened

You can steer in plain language inside the message, in any language, including from coding agents like Claude Code: "use your smartest model", "switch to a cheaper model", "go back to auto". You cannot name a specific model — the gateway only steps up or down one target, jumps to the strongest target, or re-ranks. With a session ID the choice sticks until you say otherwise.

Every decision is exposed: `providerMetadata.gateway.routing.canonicalSlug` and `finalProvider` name the model that answered, `router.candidates` lists the planned attempt order, and `decision.outcome` reports `rated`, `pin`, `skipped`, `timeout`, `unavailable` or `failed`. Each decision call also shows up in logs as its own `vercel/decision` request with its own usage and cost.

## What it will not do

- **No Bring Your Own Key.** Auto Routing uses Vercel's provider credentials. If your billing and keys live in a relay account, you cannot plug that key into `vercel/auto`.
- **Text HTTP requests only.** Non-language requests return 400; batch jobs and WebSocket connections are not supported.
- **AI SDK 6 or later** (AI SDK 5 requests to `vercel/auto` are refused).
- **You cannot edit the target lineup.** Team model and provider allowlists can narrow it; the list itself is Vercel's and changes as labs ship. Today's gateway page for the model lists Gemini 4 Neon, GPT-6.2 Sol and Gemini Helium as routing targets.
- **Provider scope mirrors the subprocessor list**, and decision calls only run on providers with Zero Data Retention that do not train on prompts.

## Fixed model ID vs auto routing

| | `vercel/auto` | Fixed ID on a relay (e.g. `api.poixe.com`) |
| :--- | :--- | :--- |
| Model choice | Classifier picks per request | You pick, from the 188 IDs on `/v1/models` |
| Billing per turn | 1 routed request + 1 decision call | 1 request |
| Price | Standard per-token rates, no surcharge | List price at 8.0 折, top-up from $5 |
| Reproducibility | Target lineup updates as new models launch | Same ID until the vendor retires it |
| BYOK | Not supported | Your own account key |
| When a provider fails | Falls back down the ranked list | `503 model_overloaded`, you retry |

Vercel's own guidance is the fairest summary: use `vercel/auto` when prompt difficulty varies a lot and you do not want to maintain that logic; call a model directly when every request should use the same model — evaluations, reproducible output, or a feature only one model supports.

With a public beta, a second billed request you cannot see in the response body, and no BYOK, the sensible move is to watch `decision.outcome` and the `vercel/decision` line items on a small share of traffic before moving an agent's whole loop onto it.

## Sources

- Vercel Changelog, "Auto Routing is now available on AI Gateway" (December 26, 2026): https://vercel.com/changelog/auto-routing-now-available-on-ai-gateway
- Vercel Docs, AI Gateway → Auto Routing (tiers, pricing, limits, routing metadata): https://vercel.com/docs/ai-gateway/models-and-providers/auto-routing
- Vercel AI Gateway model page for `vercel/auto`: https://vercel.com/ai-gateway/models/vercel/auto
- Poixe Docs, Prompt Caching (cache affinity routing): https://docs.poixe.com/en/api-reference/introduction/prompt-caching
- Poixe model list, 188 IDs: https://api.poixe.com/v1/models (checked 2026-12-27)
