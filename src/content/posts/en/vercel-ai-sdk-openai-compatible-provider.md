---
title: "Vercel AI SDK custom base URL: Poixe AI as an OpenAI-compatible provider (2026)"
pubDatetime: 2026-12-20T03:10:00Z
modDatetime: 2026-12-20T03:10:00Z
description: "Point the Vercel AI SDK at Poixe AI with @ai-sdk/openai-compatible: createOpenAICompatible, baseURL https://api.poixe.com/v1, includeUsage for streaming, generateText, tool calling, the Anthropic Messages variant, and the four errors you actually hit."
tags: [vercel-ai-sdk, openai-compatible, base-url, typescript, api-gateway, tutorial]
draft: false
ogImage: "../../../assets/images/blog/vercel-ai-sdk-openai-compatible-provider-cover.png"
---

![Vercel AI SDK docs: OpenAI Compatible Providers, with the createOpenAICompatible snippet](../../../assets/images/blog/vercel-ai-sdk-openai-compatible-provider-cover.png)

*AI SDK v7 docs, OpenAI Compatible Providers (captured 2026-12-20): install `@ai-sdk/openai-compatible`, create a provider instance, done.*

In the Vercel AI SDK (the `ai` package), a model is always created by a provider instance. Dozens of first-party and community packages exist, and for anything that is not on the list there is **`@ai-sdk/openai-compatible`** — one package that talks to any endpoint implementing the OpenAI Chat Completions API. That makes it the cleanest way to put a relay like Poixe AI behind an AI SDK app: one `baseURL`, one key, 186 model IDs, official list price × 0.8 and a $5 minimum top-up (checked 2026-12-20).

This is the exact setup, the options that change behaviour, and the errors you will actually see.

## Install

```bash
pnpm add ai @ai-sdk/openai-compatible zod
```

`ai` is the core SDK, `@ai-sdk/openai-compatible` is the provider package, and `zod` is only needed once you add tools or structured output.

## Create the provider instance

Put it in one file and import it everywhere:

```ts
// lib/poixe.ts
import { createOpenAICompatible } from '@ai-sdk/openai-compatible';

export const poixe = createOpenAICompatible({
  name: 'poixe',
  baseURL: 'https://api.poixe.com/v1',
  apiKey: process.env.POIXE_API_KEY!,
  includeUsage: true,
});
```

Four details from the AI SDK docs are worth keeping:

- **`baseURL` is a prefix, not a full URL.** Poixe's OpenAI-compatible root is `https://api.poixe.com/v1`; the `/v1` is part of it, and the SDK appends `/chat/completions` itself.
- **`name`** is a label attached to the provider in errors and metadata. `poixe` is fine; it does not appear in the URL.
- **`apiKey`** accepts a string, a promise, or a function that runs before each request. Use the function if you rotate tokens or issue short-lived keys.
- **`includeUsage: true`** adds `stream_options.include_usage` to streaming requests, which is what makes token counts available on streamed calls. It defaults to off.

Two optional flags matter for relays: `supportsStructuredOutputs: true` if you want `generateObject` with JSON schema on a model that supports it, and `supportsMultiPartToolContent: true` only if the provider accepts content arrays in `tool` messages.

## generateText and streamText

```ts
import { generateText } from 'ai';
import { poixe } from './lib/poixe';

const { text, usage } = await generateText({
  model: poixe('claude-sonnet-5-5'),
  prompt: 'Write a one-line git commit message for a README typo fix.',
});

console.log(text);
console.log(usage.inputTokens, usage.outputTokens);
```

```ts
import { streamText } from 'ai';

const result = streamText({
  model: poixe('gpt-5.3-codex'),
  prompt: 'Explain what a 302 status code means in two sentences.',
});

for await (const chunk of result.textStream) process.stdout.write(chunk);
const usage = await result.usage; // inputTokens / outputTokens / totalTokens
```

Model IDs are whatever `GET https://api.poixe.com/v1/models` returns (186 on 2026-12-20). Common coding picks: `gpt-5.3-codex`, `claude-sonnet-5-5`, `gemini-3.8-flash`, `deepseek-v4-flash`, `kimi-k3`, `qwen3-coder-480b-a35b-instruct`. They are exact strings — `claude-sonnet-5.5` with a dot is not the same model on this platform.

## The same key, three protocols

Poixe AI accepts four text protocols on one entry address and does no protocol translation: a Chat Completions request goes through the provider's own Chat Completions implementation. That is why `@ai-sdk/openai-compatible` is the default recommendation — it is the protocol with the broadest model coverage on the platform.

![Poixe docs: Text API Protocol Compatibility, four protocols at a glance](../../../assets/images/blog/vercel-ai-sdk-openai-compatible-provider-2.png)

*Poixe docs, Text API Protocol Compatibility (captured 2026-12-20): Chat Completions, Responses, Anthropic Messages and Gemini Content, no translation layer.*

If you want the native Claude route, install `@ai-sdk/anthropic` and pass Poixe's Messages prefix:

```ts
import { createAnthropic } from '@ai-sdk/anthropic';

export const claude = createAnthropic({
  baseURL: 'https://api.poixe.com/v1',
  apiKey: process.env.POIXE_API_KEY!,
});
```

Here is the trap: the AI SDK's Anthropic provider defaults to `https://api.anthropic.com/v1` and appends `/messages`, so the prefix already contains `/v1`. Claude Code does the opposite — its `ANTHROPIC_BASE_URL` is `https://api.poixe.com` with **no** `/v1`, because the Anthropic client appends the full `/v1/messages` path. Copy the wrong one and you get a 404.

The `@ai-sdk/openai` provider is another separate case: since AI SDK 5 its default model call uses the **Responses API** (`openai.chat()` keeps Chat Completions). Poixe serves Responses only for models whose upstream provider offers it, so keep `openai-compatible` for mixed model lists.

## Tool calling

```ts
import { generateText, tool, isStepCount } from 'ai';
import { z } from 'zod';
import { poixe } from './lib/poixe';

const result = await generateText({
  model: poixe('gemini-3.8-flash'),
  tools: {
    price: tool({
      description: 'Look up the billed price of a model per 1M tokens',
      inputSchema: z.object({ modelId: z.string() }),
      execute: async ({ modelId }) => ({ modelId, input: 0.48, output: 2.4 }),
    }),
  },
  stopWhen: isStepCount(5),
  prompt: 'What does gemini-3.8-flash cost per million input tokens?',
});
```

Tools need a model with function calling; every frontier model on Poixe has it, small local-style models may not, and the failure shows up as a 400 or an empty tool block rather than a clean message. In AI SDK v7 the tool schema field is `inputSchema`, and the step guard is `stopWhen: isStepCount(n)`.

## What it costs

Billed prices per 1M tokens (official list × 0.8, snapshot 2026-12-20):

| Model ID | Input | Output | 100K in + 10K out |
|---|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 | $0.012 |
| deepseek-v4-flash | $0.24 | $0.96 | $0.034 |
| gemini-3.8-flash | $0.60 | $3.00 | $0.090 |
| claude-sonnet-5-5 | $1.60 | $8.00 | $0.240 |
| gpt-6.2-sol | $1.60 | $8.00 | $0.240 |
| claude-opus-5-5 | $3.20 | $16.00 | $0.480 |
| gpt-6.3-astra | $6.40 | $32.00 | $0.960 |

Around 106 of the 186 models are free to call — useful for dev loops and evals before you switch the model ID to a paid one. Usage comes back in `usage` when `includeUsage` is on, so you can log real spend per request instead of estimating.

## Four errors and what they mean

- **401 on every call** — the env var is empty at runtime, or the key was pasted with `Bearer ` in front. `createOpenAICompatible` adds the header itself.
- **404 with a path like `/v1/models` or `/chat/completions` missing `/v1`** — `baseURL` was set to `https://api.poixe.com`. Use the full `https://api.poixe.com/v1`.
- **404 "model not found"** — the ID is a typo, or you copied an OpenRouter-style namespaced ID (`anthropic/claude-sonnet-5-5`). Poixe uses flat hyphenated IDs.
- **HTML response or hang at ~120 s** — the primary endpoint sits behind Cloudflare with a hard 120-second timeout, and the timeout returns an HTML page, not JSON. For long agent runs switch the base URL to the bare-metal node `https://api-eu-central-1-dc8.poixe.com/v1` (no 120 s cap), and remember Poixe's Recoveries API exists to fetch a timed-out response instead of paying for a retry.

## Sources

- [AI SDK docs — OpenAI Compatible Providers](https://ai-sdk.dev/providers/openai-compatible-providers): install, `createOpenAICompatible`, options, capabilities (checked 2026-12-20)
- [AI SDK docs — Anthropic provider](https://ai-sdk.dev/providers/ai-sdk-providers/anthropic): default `baseURL` is `https://api.anthropic.com/v1`, `apiKey` sent as `x-api-key` (checked 2026-12-20)
- [AI SDK docs — OpenAI provider](https://ai-sdk.dev/providers/ai-sdk-providers/openai) and [migration notes](https://ai-sdk.dev/docs/migration-guides/migration-guide-5-0): `openai()` uses the Responses API by default, `openai.chat()` keeps Chat Completions (checked 2026-12-20)
- [AI SDK docs — Tools and tool calling](https://ai-sdk.dev/docs/ai-sdk-core/tools-and-tool-calling): `tool()`, `inputSchema`, `stopWhen: isStepCount(n)` (checked 2026-12-20)
- [Poixe docs — Text API Protocol Compatibility](https://docs.poixe.com/en/api-reference/introduction/protocols): four protocols, no translation layer (checked 2026-12-20)
- [Poixe docs — Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url): primary endpoint, 120 s cap, bare-metal secondary endpoints (checked 2026-12-20)
- [Poixe AI models](https://api.poixe.com/v1/models) (186 IDs) · [pricing](https://poixe.com/pricing) (×0.8, $5 minimum) · [free models](https://poixe.com/products/free) (~106) (checked 2026-12-20)
- Related on this blog: [LangChain ChatOpenAI base_url](/blog/posts/en/langchain-chatopenai-base-url/), [Poixe base URLs explained](/blog/posts/en/poixe-base-url-guide/), [Poixe API errors and timeouts](/blog/posts/en/poixe-api-errors-timeout-troubleshooting/)
