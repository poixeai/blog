---
title: "Genkit custom base URL: openAICompatible's baseURL, the /v1 rule and the 2.x package rename (2026)"
pubDatetime: 2026-12-21T11:25:00Z
modDatetime: 2026-12-21T11:25:00Z
description: "How to point Google's Genkit JS at any OpenAI-compatible relay: openAICompatible({ name, apiKey, baseURL }), why the model id needs the plugin-name prefix, the /v1 suffix rule, why openAI({ baseURL }) fails TypeScript, and the maxOutputTokens drop in 1.45.0. Poixe AI example: https://api.poixe.com/v1, 186 models, list price × 0.8."
tags: [genkit, openai-compatible, base-url, typescript, google]
draft: false
ogImage: "../../../assets/images/blog/genkit-custom-openai-base-url-cover.png"
---

![GitHub social preview for genkit-ai/genkit: "Open-source framework for building agentic apps in JavaScript, Go, Dart, and Python, built and used in production by Google", 7k stars, 918 forks](../../../assets/images/blog/genkit-custom-openai-base-url-cover.png)

*GitHub's social preview for `genkit-ai/genkit` (formerly `firebase/genkit`), downloaded 2026-12-21: 7k stars, 918 forks, Apache-2.0.*

Genkit is Google's open-source framework for agentic apps in JavaScript, Go, Dart and Python: 6,740 stars and 918 forks on `genkit-ai/genkit` (queried 2026-12-21). On npm the JS SDK sits at **1.45.0** (published December 8, 2026) with `next` at `2.0.0-dev.2`. The OpenAI-compatible providers live in `@genkit-ai/compat-oai` 1.45.0, and the upcoming 2.x renames that package to `@genkit-ai/openai`.

If you want a relay — a company gateway, a local server, or an aggregator such as Poixe AI — the generic `openAICompatible()` plugin is the right entry point, and there are three traps worth knowing before your first `ai.generate()`.

## The configuration that works

```ts
import { genkit } from 'genkit';
import { openAICompatible } from '@genkit-ai/compat-oai';

export const ai = genkit({
  plugins: [
    openAICompatible({
      name: 'poixe',                              // plugin namespace
      apiKey: process.env.POIXE_API_KEY,
      baseURL: 'https://api.poixe.com/v1',        // must include /v1
    }),
  ],
});

const { text } = await ai.generate({
  model: 'poixe/deepseek-v4-flash',               // <name>/<model id>
  prompt: 'Tell me a joke.',
});
```

I installed `genkit@1.45.0` and `@genkit-ai/compat-oai@1.45.0` and stubbed `fetch` in the plugin options to see the exact URL Genkit builds. This config posts to `https://api.poixe.com/v1/chat/completions`. Replace the key with a dummy and the stub returns 401; Genkit surfaces it as `UNAUTHENTICATED: 401 ...`.

![Genkit docs page for the OpenAI-compatible plugin: Configuration bullets for name, apiKey and baseURL, plus the openAICompatible code sample](../../../assets/images/blog/genkit-custom-openai-base-url-2.png)

*The Genkit docs page for `openAICompatible`, captured 2026-12-21: `name`, `apiKey`, `baseURL`, plus any OpenAI Node SDK `ClientOptions` such as `timeout` or `defaultHeaders`.*

## Three traps, all reproduced locally

**1. A bare model id is not found.** `model: 'deepseek-v4-flash'` fails before any HTTP call with `NOT_FOUND: Model 'deepseek-v4-flash' not found`. The model reference is always `<plugin name>/<model id>` — `poixe/deepseek-v4-flash` here, `localLlama/llama3` in the docs' Ollama example. Any id under the namespace resolves dynamically, so you do not need to register each model.

**2. `baseURL` must include `/v1`.** With `baseURL: 'https://api.poixe.com'` the captured request went to `https://api.poixe.com/chat/completions`, which a gateway answers with 404. A trailing slash is harmless — the OpenAI Node SDK normalises `https://api.poixe.com/v1/` to `/v1/chat/completions`.

**3. `openAI({ baseURL })` is a TypeScript error.** Besides `openAICompatible`, the package exports `openAI` (from `@genkit-ai/compat-oai/openai`), a preconfigured plugin for OpenAI's own catalogue. In 1.45.0 its options type is `Omit<PluginOptions, 'name' | 'baseURL'>`, so `npx tsc --noEmit` stops with:

```
error TS2353: Object literal may only specify known properties, and 'baseURL' does not exist in type 'OpenAIPluginOptions'.
```

At runtime the options are spread into the OpenAI client anyway, and my run confirmed `openAI({ apiKey, baseURL }).model('openai/deepseek-v4-flash')` does hit your URL — the plugin's resolver accepts any `openai/<id>`. The README's custom-models example still passes `baseURL` to `openAI()`, which works in plain JavaScript and fails type-checking. For a relay, use `openAICompatible()`.

## maxOutputTokens is dropped in 1.45.0

In this version `toOpenAIRequestBody` destructures `maxOutputTokens` with the source comment `// unused`, drops `topK` too, and spreads everything else into the body. The body captured with `config: { maxOutputTokens: 64 }` contained only `model` and `messages`; `temperature` arrived normally, and a raw `config: { max_tokens: 64 }` came through as `max_tokens`. The same happened through `openAI()`.

The 2.x pre-release fixes this with a `tokenCapField` option on `openAICompatible` (`'max_tokens'` or `'max_completion_tokens'`). Left unset, the README says 2.x logs a warning and drops `maxOutputTokens` — so pass `tokenCapField: 'max_tokens'` there.

Two smaller notes: `config.strict: true` with an output schema adds `additionalProperties: false` recursively and rejects `.optional()`, `.default()` and `z.record`; OpenAI requires an object root, so `openAI()` wraps arrays, enums and scalars in a `value` property and unwraps the reply.

## The 2.x rename, if you are on `next`

The migration section of the plugin README lists what changes when `@genkit-ai/compat-oai` becomes `@genkit-ai/openai` (npm currently serves `2.0.0-dev.2` under the `latest` tag for the new name):

- Requires Genkit 2.x, Node.js 22.12+ and ESM (`"type": "module"`).
- Install `@genkit-ai/openai`; the `/openai` subpath is removed, so `import { openAI } from '@genkit-ai/openai'` replaces `.../openai`.
- The default export is now `openAI`; use the named export for `openAICompatible`.
- Other providers move to subpaths: `@genkit-ai/openai/xai`, `/deepseek`, `/mistral`.
- Raw provider payloads move from `response.custom` to `response.raw`.
- A `transport` key (`'chat_completions'` or `'responses'`) picks the API per request, plugin or model reference. Behind a custom base URL, Responses-only models (such as `gpt-5.4-pro`) fall back to `chat_completions`, and an explicit `transport` always wins.

## Poixe AI numbers (checked 2026-12-20)

Poixe AI serves four protocols without conversion; Genkit's compat plugin only calls Chat Completions, so pick a model that speaks it. Base URL `https://api.poixe.com/v1`; 186 model IDs in `/v1/models`; about 106 free; $5 minimum top-up; the 2,000 tier applies a 0.8 multiplier.

| Model | List price (in / out per 1M) | Poixe at 0.8 |
|---|---|---|
| deepseek-v4-flash | $0.2985 / $1.194 | $0.24 / $0.96 |
| gpt-6.3-astra | $8 / $40 | $6.40 / $32 |
| claude-sonnet-5-5 | $2 / $10 | $1.60 / $8 |
| gemini-helium | $1.50 / $7.50 | $1.20 / $6 |

## Sources

- Genkit repository and plugin source, `@genkit-ai/compat-oai` 1.45.0 (tag `genkit@1.45.0`): https://github.com/genkit-ai/genkit — `js/plugins/compat-oai/README.md`, `src/index.ts`, `src/openai/index.ts`, `src/model.ts`, `js/plugins/openai/README.md` (2.x)
- Genkit OpenAI-compatible plugin docs: https://genkit.dev/docs/integrations/openai-compatible/
- npm registry, queried 2026-12-21: `genkit`, `@genkit-ai/compat-oai`, `@genkit-ai/openai`
- Local checks on Node.js: request URL capture with a stubbed `fetch`, `tsc --noEmit` against 1.45.0 types
- Poixe AI pricing and docs: https://poixe.com/pricing , https://docs.poixe.com
