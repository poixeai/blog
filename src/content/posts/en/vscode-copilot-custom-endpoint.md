---
title: "VS Code Copilot custom model: connect Poixe AI with the Custom Endpoint provider (2026)"
pubDatetime: 2026-12-19T23:20:00Z
modDatetime: 2026-12-19T23:20:00Z
description: "Use a Poixe AI key in VS Code Copilot: Chat: Manage Language Models → Add Models → Custom Endpoint (vendor customendpoint), apiType chat-completions / responses / messages, chatLanguageModels.json example with https://api.poixe.com/v1, the Copilot-harness setting and fixes for \"model not showing\". Checked 2026-12-20."
tags: [vscode, github-copilot, byok, custom-endpoint, api-key, tutorial]
draft: false
ogImage: "../../../assets/images/blog/vscode-copilot-custom-endpoint-cover.webp"
---

![VS Code documentation cover: Add model providers and local models](../../../assets/images/blog/vscode-copilot-custom-endpoint-cover.webp)

*VS Code's official documentation card for model providers. Source: code.visualstudio.com.*

GitHub Copilot in VS Code now has a proper front door for relay keys. Since VS Code 1.122 (May 28, 2026) the **Custom Endpoint** provider is in Stable and BYOK works without signing into GitHub: you pick an API type (Chat Completions, Responses or Anthropic Messages), paste a key, and your models show up next to the Copilot ones in the picker.

Poixe AI speaks all three of those protocols on one key, so this is a ten-minute setup: one endpoint, 186 model IDs (`/v1/models`, checked December 20, 2026), priced at 20% off list.

## What BYOK in VS Code actually covers

Bring Your Own Key (BYOK) connects any compatible model provider while you keep the VS Code chat experience and its tools. The documentation is blunt about the boundary: BYOK applies to **chat and utility tasks** (title generation, commit messages, intent detection). Semantic search, inline suggestions and anything that needs embeddings still require a GitHub account and a Copilot plan. For those, BYOK changes nothing.

Also worth knowing: the Custom Endpoint provider replaces the old OpenAI Compatible provider, and existing entries from `github.copilot.chat.customOAIModels` migrate into an OpenAI Compatible group.

## Add Poixe AI to Copilot in VS Code

The official flow is seven steps; steps 1–6 are the part you do once per machine.

![VS Code documentation section "Add a custom endpoint model": seven steps and a chatLanguageModels.json example](../../../assets/images/blog/vscode-copilot-custom-endpoint-2.png)

*VS Code's docs for the Custom Endpoint provider: the seven steps and an example config. Source: code.visualstudio.com, captured 2026-12-20.*

1. Open the Language Models editor: click the gear icon in the model picker, or run **Chat: Manage Language Models** from the Command Palette.
2. Select **Add Models**, then **Custom Endpoint**.
3. Enter a group name — this is the label shown in the model picker (for example `Poixe AI`).
4. Enter a display name and the API key. VS Code then opens `chatLanguageModels.json`.
5. Choose the API type: **Chat Completions**, **Responses** or **Messages**.
6. Edit the model entries in `chatLanguageModels.json` and save.
7. Pick the model in the chat model picker. If it does not appear, restart VS Code.

Here is a working entry for Poixe with the Chat Completions API. Keys should go through `${input:...}` so the file never contains a raw secret:

```json
[
  {
    "name": "Poixe AI",
    "vendor": "customendpoint",
    "apiKey": "${input:poixeApiKey}",
    "apiType": "chat-completions",
    "models": [
      {
        "id": "claude-sonnet-5-5",
        "name": "Claude Sonnet 5.5 (Poixe)",
        "url": "https://api.poixe.com/v1/chat/completions",
        "toolCalling": true,
        "vision": true,
        "maxInputTokens": 200000,
        "maxOutputTokens": 64000
      }
    ]
  }
]
```

Three details decide whether this works:

- `vendor` must be `customendpoint`. A typo here silently turns the entry into something else.
- `url` is the **full endpoint URL**, path included. Provide `https://api.poixe.com/v1/chat/completions`, not just the base URL. (If you leave the path off, VS Code appends one for the API type and inserts `/v1` when it is missing — convenient, but do not rely on it across three different API types.)
- `maxInputTokens + maxOutputTokens` must not exceed the model's context window; VS Code uses the sum as the context size it displays. The numbers above are the shape of the official example — adjust them to the model you actually pick.

Add more models to the `models` array with the same structure, e.g. `gemini-3.8-flash`, `deepseek-v4-flash`, `gpt-6.3-astra`, `kimi-k3`. Optional per-model flags from the reference: `thinking`, `streaming` (on by default), `supportsReasoningEffort` (adds the Thinking Effort picker), `reasoningEffortFormat`, `editTools` (`find-replace`, `multi-find-replace`, `apply-patch`, `code-rewrite`), `contextWindow` and `modelOptions`.

## Chat Completions, Responses or Messages?

Poixe exposes all three paths, and the auth header VS Code sends depends on what you choose:

| API type | Poixe URL | Header VS Code sends |
|---|---|---|
| `chat-completions` | `https://api.poixe.com/v1/chat/completions` | `Authorization: Bearer <key>` |
| `responses` | `https://api.poixe.com/v1/responses` | `Authorization: Bearer <key>` |
| `messages` | `https://api.poixe.com/v1/messages` | `x-api-key: <key>` |

Poixe accepts either header style on `/v1/messages`: with no key the gateway answers HTTP 400 `Incorrect API key provided`, and a request with `x-api-key: sk-test` or `Authorization: Bearer sk-test` gets the same 400 from the key check rather than a rejection of the header format (checked December 20, 2026). For Claude models the Messages path is the native one; for everything else start with Chat Completions.

One caveat for Responses: it is stateful by default, meaning VS Code sends only new history with `previous_response_id`. The docs say to set `"statefulResponses": false` for stateless servers to avoid missing-tool-call errors. Poixe's documentation does not say whether it retains response state, so if tool calls start failing on the Responses path, set it to `false` before blaming the model.

If a gateway needs a non-standard header, add `requestHeaders` with the `${apiKey}` token — VS Code substitutes the stored key at request time and skips its inferred header when you supply a well-known one.

## Turn it on for the Copilot harness (and check your org policy)

This is the step people miss. BYOK behaves differently per agent harness:

| Harness | What it needs |
|---|---|
| Copilot harness | Enable `chat.agentHost.byokModels.enabled` (experimental). For SSH, dev tunnels or WSL remote sessions also `chat.agentHost.byokModels.directEndpoints.enabled` (experimental) |
| Claude or Codex harness | Follow that harness's own setup — adding a model in the editor does not configure its auth |
| Local harness | BYOK works without the flag, without GitHub sign-in and without a Copilot plan; the Local harness is slated to be removed, so plan on Copilot harness |

On Copilot Business or Enterprise, an administrator must enable the **Bring Your Own Language Model Key in VS Code** policy in the Copilot policy settings on GitHub before the provider can be added.

The documentation's FAQ is clear that BYOK models can be used without a Copilot plan and without signing into a GitHub account — selecting the model in chat works, while Copilot-service features stay locked.

## When the model does not show up or requests fail

| Symptom | Check first |
|---|---|
| Model missing from the picker | `toolCalling: true` for agent use — models without tool calling are not offered to agents |
| Still missing after saving | Enable `chat.agentHost.byokModels.enabled`, then reload the window |
| Business/Enterprise: Add Models greyed out | Admin policy not enabled |
| `Incorrect API key provided` (HTTP 400) | `${input:...}` variable not filled, key truncated, or wrong `apiType` header |
| 404 from the endpoint | `url` missing the API path, or the path does not match `apiType` |
| Tool calls break on Responses | Set `"statefulResponses": false` |
| Error is hard to read in chat | Check the Copilot logs or inspect the chat interaction for the exact HTTP status |

## What a Poixe key costs per task

Prices are Poixe's official-price-minus-20% rates per 1M tokens from the pricing endpoint on December 20, 2026:

| Model | Input | Output | 100K in + 10K out |
|---|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 | $0.012 |
| deepseek-v4-flash | $0.24 | $0.96 | $0.034 |
| gemini-3.8-flash | $0.60 | $3.00 | $0.090 |
| claude-sonnet-5-5 | $1.60 | $8.00 | $0.240 |
| claude-opus-5-5 | $3.20 | $16.00 | $0.480 |
| gpt-6.3-astra | $6.40 | $32.00 | $0.960 |

The same key covers the whole ID list: 186 models, roughly 106 of them free with daily quotas, $5 minimum top-up. One key also drives Claude Code (`https://api.poixe.com`, no `/v1`, for Anthropic Messages) and Codex CLI (`https://api.poixe.com/v1`), so the VS Code, terminal and agent setups can share a single wallet.

## Sources

- [VS Code docs — Add model providers and local models](https://code.visualstudio.com/docs/agent-customization/model-providers) (BYOK scope, Custom Endpoint steps, `chatLanguageModels.json` reference, auth header rules, `statefulResponses`, harness and policy notes; page dated 12/15/2026, checked 2026-12-20)
- [VS Code docs — AI language models in VS Code](https://code.visualstudio.com/docs/copilot/customization/language-models) (model picker, `chat.utilityModel` / `chat.utilitySmallModel`, BYOK utility tasks; checked 2026-12-20)
- [Visual Studio Magazine — VS Code 1.122 Lets BYOK Work Without GitHub Sign-In](https://visualstudiomagazine.com/articles/2026/05/29/vs-code-1-122-lets-byok-work-without-github-sign-in.aspx) (Custom Endpoint reaches Stable; inline suggestions and NES still require sign-in; May 29, 2026)
- [microsoft/vscode #316189](https://github.com/microsoft/vscode/issues/316189) (Custom Endpoint provider: Chat Completions, Responses, Messages API support)
- [Poixe AI models](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing) (186 model IDs, ×0.8, $5 minimum, checked 2026-12-20); [free models](https://poixe.com/products/free) (~106 models, checked 2026-12-17)
- Related on this blog: [JetBrains AI Assistant API key](/blog/posts/en/jetbrains-ai-assistant-api-key/), [Warp custom inference endpoint](/blog/posts/en/warp-custom-inference-endpoint/), [Obsidian Copilot API key](/blog/posts/en/obsidian-copilot-api-key/)
