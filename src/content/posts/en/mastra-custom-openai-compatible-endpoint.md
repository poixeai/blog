---
title: "Mastra custom OpenAI-compatible endpoint: model id, url, apiKey and the responses flag (2026)"
pubDatetime: 2026-12-20T12:20:00Z
modDatetime: 2026-12-20T12:20:00Z
description: "Mastra's model router accepts a model object { id, url, apiKey } for any OpenAI-compatible endpoint — here is the working Poixe AI setup, why a url model never reads env vars, how api: 'responses' is wired, and how providerOptions get keyed. Poixe AI: https://api.poixe.com/v1, 186 models, official list price × 0.8."
tags: [mastra, typescript, api-gateway, tutorial]
draft: false
ogImage: "../../../assets/images/blog/mastra-custom-openai-compatible-endpoint-cover.png"
---

![mastra-ai/mastra on GitHub](../../../assets/images/blog/mastra-custom-openai-compatible-endpoint-cover.png)

*The `mastra-ai/mastra` repository on GitHub, captured 2026-12-20: 30.3k stars, 3.2k forks.*

Mastra 1.91.0 (npm `@mastra/core`, published 2026-12-18; 30.3k stars on GitHub) wants you to write models as strings like `"openai/gpt-6.2-sol"` and let it find `OPENAI_API_KEY`. Anything outside its catalogue — a gateway, a proxy, a local server — takes a model object instead: `{ id, url, apiKey }`. The object looks simple and has four sharp edges: which half of the id gets sent upstream, why the API key must be on the object, when to add `api: "responses"`, and which `providerOptions` key actually reaches your endpoint. Here is a working config for Poixe AI (186 models, list price × 0.8, $5 minimum top-up) plus the code paths behind it.

## Install and the shortest working config

```bash
npm install @mastra/core
```

Node 22.13 or newer is required. Then point an agent at the endpoint:

```typescript
import { Agent } from "@mastra/core/agent";

const agent = new Agent({
  id: "poixe-analyst",
  name: "Poixe Analyst",
  instructions: "Answer in one short sentence.",
  model: {
    id: "custom/deepseek-v4-flash",           // <label>/<model-id>
    url: "https://api.poixe.com/v1",          // base URL, not /chat/completions
    apiKey: process.env.POIXE_API_KEY,
  },
});

const result = await agent.generate("Reply with the single word OK.");
console.log(result.text);
```

![Mastra docs: Use local models with Mastra — model id custom/... with a custom url](../../../assets/images/blog/mastra-custom-openai-compatible-endpoint-2.png)

*Mastra's Model Providers page, captured 2026-12-20: the "Use local models" section explains the `id` forms and the base-URL rule.*

## id, url and apiKey

| Field | What Mastra does with it | Gotcha |
|---|---|---|
| `id` | Split on `/`: the first segment becomes the provider label, everything after it is the model id sent upstream | `custom/deepseek-v4-flash` posts model `deepseek-v4-flash`; the label itself is arbitrary |
| `id` with a gateway shape | `gateway/provider/model` when the remote namespaces models by provider, e.g. `openrouter/google/gemini-2.5-flash` | Poixe ids are flat, so `custom/<id>` is the right form |
| `url` | Passed as `baseURL` to an OpenAI-compatible client | Must be the base URL ending in `/v1`; the full chat endpoint becomes `/v1/chat/completions/...` |
| `apiKey` | Put on the model object and sent as the bearer token | Required: for a `url` model Mastra does not look up environment variables, and falls back to an empty string |

That last row is not a docs oversight — it is in the code. In the model router's `resolveAuth`, a configured `url` short-circuits to `{ apiKey: this.config.apiKey ?? '', ... }`, and the custom gateways page says the same in plain words: "Mastra doesn't read an API key from environment variables for a `url` model, so also set `apiKey` when the endpoint requires authentication." If you omit it, you get a 401 from the gateway, not a missing-environment-variable error.

## Chat Completions or Responses

With a custom `url`, Mastra builds the client as `createOpenAICompatible({ name: providerId, apiKey, baseURL, headers, supportsStructuredOutputs: true }).chatModel(modelId)`. That is OpenAI Chat Completions, which is also the protocol Poixe recommends as its default and the one almost every vendor behind the gateway implements.

If the endpoint really serves the OpenAI Responses API, add `api: "responses"` and the router swaps in `createOpenAI({ apiKey, baseURL, headers }).responses(modelId)` instead:

```typescript
model: {
  id: "custom/gpt-6.3-astra",
  url: "https://api.poixe.com/v1",
  apiKey: process.env.POIXE_API_KEY,
  api: "responses",
}
```

Poixe notes that Responses is only available when the model's vendor supports Responses itself — it does not translate one protocol into the other. When you leave `api` out, it defaults to `"chat"`.

## providerOptions follow the first segment of the id

This is the part people get wrong. On the Chat Completions path Mastra keys `providerOptions` by the first segment of the model id: for `custom/deepseek-v4-flash` that key is `custom`, for `lmstudio/qwen/qwen3-30b-a3b` it is `lmstudio`. A camelCase spelling of the segment also works, and if the segment contains a period, the part before the first period is used.

```typescript
const response = await agent.generate("Summarize this incident.", {
  providerOptions: {
    custom: { reasoningEffort: "low", parallel_tool_calls: false },
  },
});
```

Two rules from the docs decide whether a key survives:

- `openaiCompatible` only accepts the typed options `user`, `reasoningEffort`, `textVerbosity` and `strictJsonSchema`; other keys under it are dropped. `openai` is ignored on the Chat path unless `openai` is itself the id segment, while with `api: "responses"` only `openai` applies.
- Keys that reach the request body as written replace fields of the same name that the framework set — including `model`, `temperature` from `modelSettings`, and the structured-output `response_format`. `reasoning_effort`, `verbosity`, `messages`, `tools`, `tool_choice`, `stream` and `stream_options` are set afterwards and cannot be replaced this way. Use `reasoningEffort` / `textVerbosity` for those two.

Options under a key that does not apply are dropped without a warning, so "my setting had no effect" almost always means the key is wrong.

## The AI SDK alternative, and a fallback chain

If you would rather use the Vercel AI SDK provider directly, Mastra accepts that object anywhere a model string is allowed:

```typescript
import { Agent } from "@mastra/core/agent";
import { createOpenAI } from "@ai-sdk/openai";

const poixe = createOpenAI({
  baseURL: "https://api.poixe.com/v1",
  apiKey: process.env.POIXE_API_KEY,   // undefined falls back to OPENAI_API_KEY
});

const agent = new Agent({
  id: "poixe-sol",
  name: "Poixe Sol",
  instructions: "Answer in one short sentence.",
  model: poixe.chat("gpt-6.2-sol"),
});
```

Note `.chat(...)`: calling `poixe("gpt-6.2-sol")` uses the OpenAI Responses API, so a Chat-Completions-only endpoint needs the explicit `.chat()` form. Also, `createOpenAI()` falls back to `OPENAI_API_KEY` when `apiKey` is undefined and sends it to your `baseURL` — set your own key before creating the provider.

Mastra also takes an array of models for failover; it tries the next entry on a 500, a rate limit or a timeout, each with its own `maxRetries`, which is handy when one gateway route is degraded.

## What Poixe charges behind that URL

Vendor list price, then the platform discount, from a USD balance. On 2026-12-20 the discount is 8.0折 (× 0.8):

| Model | List in / out per 1M | Poixe in / out per 1M |
|---|---|---|
| `gemini-helium` | $1.50 / $7.50 | $1.20 / $6.00 |
| `gemini-4-neon` | $3 / $15 | $2.40 / $12.00 |
| `gpt-6.2-sol` | $2 / $10 | $1.60 / $8.00 |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 |
| `claude-opus-5-5` | $4 / $20 | $3.20 / $16.00 |
| `deepseek-v4-flash` | $0.2985 / $1.194 | $0.24 / $0.96 |

`GET https://api.poixe.com/v1/models` returned 186 ids on 2026-12-20, the site advertises about 106 free models, and top-ups start at $5. Long-running agent streams on the main endpoint hit a 120-second Cloudflare timeout; the docs list secondary endpoints without that limit.

## Sources

- [Mastra docs — Model Providers](https://mastra.ai/models) (model object, local/custom endpoints, `api: "responses"`, providerOptions keys, AI SDK providers, fallbacks) — checked 2026-12-20
- [Mastra docs — Custom model gateways](https://mastra.ai/models/gateways/custom-gateways) ("Mastra doesn't read an API key from environment variables for a `url` model")
- Mastra source: [`router.ts`](https://github.com/mastra-ai/mastra/blob/main/packages/core/src/llm/model/router.ts) (`resolveAuth`, `createOpenAICompatible(...).chatModel`, `createOpenAI(...).responses`), [`gateway-resolver.ts`](https://github.com/mastra-ai/mastra/blob/main/packages/core/src/llm/model/gateway-resolver.ts) (id parsing)
- [`@mastra/core` on npm](https://www.npmjs.com/package/@mastra/core) (1.91.0, 2026-12-18, Apache-2.0, Node ≥ 22.13) and [mastra-ai/mastra on GitHub](https://github.com/mastra-ai/mastra) (30.3k stars, queried 2026-12-20)
- [Poixe Docs — Protocol compatibility](https://docs.poixe.com/en/api-reference/introduction/protocols) and [Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url)
- Poixe live checks on 2026-12-20: `GET https://api.poixe.com/v1/models` → 186 ids; price API (`backend.poixe.com/api/tool/price_v2`) discount 0.8 for the models above
