---
title: "JetBrains AI Assistant API key: use Poixe AI as an OpenAI-compatible provider (2026)"
pubDatetime: 2026-12-19T22:10:00Z
modDatetime: 2026-12-19T22:10:00Z
description: "JetBrains AI Assistant API key setup: Settings → Tools → AI Assistant → Providers & API keys → OpenAI-compatible, URL https://api.poixe.com/v1, Tool calling, Test Connection, plus the manual Model Assignment step and the separate AI Completion (FIM) provider. Checked 2026-12-20."
tags: [jetbrains, intellij, ai-assistant, byok, api-key, tutorial]
draft: false
ogImage: "../../../assets/images/blog/jetbrains-ai-assistant-api-key-cover.png"
---

![JetBrains AI in IDEs banner showing the Agent Sessions panel](../../../assets/images/blog/jetbrains-ai-assistant-api-key-cover.png)

*JetBrains' official banner for AI in its IDEs: the Agent Sessions panel listing parallel tasks with diff size, cost and duration.*

If you write Java, Kotlin or Go, the AI plugin you already have installed is **JetBrains AI Assistant**. Since December 2025 it supports bring-your-own-key (BYOK) across chat, agents and the assistant's features, and one of the accepted provider types is **OpenAI-compatible**. That is the door a relay key walks through: point AI Assistant at `https://api.poixe.com/v1`, paste one key, and the model picker fills up.

This is the setup checked on December 20, 2026 against the AI Assistant 2026.3 documentation, plus the parts that trip people up: models from an OpenAI-compatible endpoint are **not** assigned to features automatically, and code completion is configured in a completely separate box.

## What BYOK gets you without a JetBrains AI subscription

The docs list these provider types under **Third-party AI providers**: Anthropic, Google (Gemini API or Vertex AI), OpenAI, and any OpenAI-API-compatible endpoint (LiteLLM is the example they give), plus local Ollama and LM Studio. With one of those configured, AI Chat and integrated agents — Junie and Claude Agent — can run on your provider's models without an active JetBrains AI plan.

JetBrains still sells the hosted version, so here is the list price for comparison:

| JetBrains AI plan | Price | Included AI credits |
|---|---|---|
| AI Free | $0 | 3 per 30 days |
| AI Pro | $10 | 10 per 30 days |
| AI Ultimate | $30 | 35 per 30 days |

One AI credit is $1, and credits only cover features that call JetBrains-hosted cloud models. Two fine print lines matter: organizations are billed differently (AI Pro $20 / 20 credits, AI Ultimate $60 / 70 credits), and **purchased AI credits are not available for use in China**. With your own key, the meter is the provider's, and JetBrains' blog states that keys are stored locally on your machine and never shared with JetBrains.

## Add Poixe AI as an OpenAI-compatible provider

![JetBrains AI Assistant settings: Provider set to OpenAI-compatible with URL, API key and Tool calling](../../../assets/images/blog/jetbrains-ai-assistant-api-key-2.png)

*JetBrains' docs screenshot of the Third-party AI providers box: Provider, URL, API key, Test Connection and the Tool calling checkbox.*

1. Open **Settings → Tools → AI Assistant → Providers & API keys**.
2. Under **Third-party AI providers**, set **Provider** to **OpenAI-compatible**.
3. Fill the fields:

| Field | Value for Poixe AI |
|---|---|
| URL | `https://api.poixe.com/v1` |
| API Key | your Poixe key (`sk-...`) |
| Tool calling | tick it if you use MCP servers and the model supports tool calls |

4. Click **Test Connection**, then **Apply**.

If you instead start from the AI Chat tool window, choose **Bring your own API key** and the wizard walks the same path: Provider → Base URL → Key → Model → Continue.

The URL stops at `/v1`. AI Assistant appends the path itself, so `https://api.poixe.com/v1/chat/completions` is wrong. One key covers all 186 model IDs on Poixe (`/v1/models`, checked December 20), priced at 20% off the official list, with a $5 minimum top-up and roughly 106 models that run free.

## The model picker fills up, but features stay on JetBrains models

This is the first gotcha. After **Apply**, open AI Chat and click the model selector: a separate section appears for your provider, and its models also show up in compatible agents. What does *not* happen is automatic assignment:

| Model source | How models reach AI Assistant features |
|---|---|
| Anthropic, Google, OpenAI | Automatically, via each feature's assigned and fallback model lists |
| OpenAI-compatible endpoint, Ollama, LM Studio | Manually, in **Models Assignment** |

Until you assign them, your Poixe models only work in chat. Go back to **Providers & API keys**, find **Models Assignment**, and set **Core features** (in-editor code generation, commit messages, and the default chat model) and **Instant helpers** (chat title, name suggestions). Local models also expose a context-window field, default 64,000 tokens.

Two limits to know: agents cannot use local models, and an administrator on JetBrains IDE Services or JetBrains Central can lock down or block BYOK entirely — if the provider dropdown is greyed out, that is why.

## Code completion is a second, separate provider

Inline completion and next edit suggestions ignore everything above. They live in **AI Completion** on the same settings page, where you pick **OpenAI Compatible** and fill API key, Base URL, Model, Model context, Max output tokens and Prompt schema.

The model has to be built for completion. JetBrains says general-purpose chat models are usually not suitable: a code completion model needs Fill-in-the-Middle (FIM) support, and next edit prediction needs a model that predicts edits, not just insertions. If the model is recognised, the prompt schema is chosen automatically; otherwise pick a FIM schema for the family (for example `(fim) DeepSeek`). Note that completion fires on pauses while you type, so a metered key burns tokens fast — treat this as an opt-in experiment rather than the default.

## Troubleshooting

| Symptom | Likely cause |
|---|---|
| **Test Connection** fails | URL missing `/v1`, or includes the full method path; key truncated on paste |
| Connected, but no third-party models in chat | Check the model selector for the provider's own section; reopen the AI Chat tool window after Apply |
| Chat works, code generation still acts like JetBrains models | Endpoint models need manual **Models Assignment** |
| Code completion does nothing | Chat model is not FIM-capable, or the prompt schema does not match the model family |
| Ollama works in chat but agents ignore it | Local models are not available to agents, by design |
| Provider dropdown is disabled | Admin policy via JetBrains IDE Services or JetBrains Central |

## What it costs per task on a Poixe key

Prices below are the official list price with Poixe's 20% discount applied, per 1M tokens, from the pricing API on December 20:

| Model | Input | Output | 100K in + 10K out |
|---|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 | $0.012 |
| deepseek-v4-flash | $0.24 | $0.96 | $0.034 |
| gemini-3.8-flash | $0.60 | $3.00 | $0.090 |
| claude-sonnet-5-5 | $1.60 | $8.00 | $0.240 |
| claude-opus-5-5 | $3.20 | $16.00 | $0.480 |
| gpt-6.3-astra | $6.40 | $32.00 | $0.960 |

Typical picks for IDE work: `claude-sonnet-5-5` for chat and refactors, `gemini-3.8-flash` or `deepseek-v4-flash` for cheap background tasks, `gpt-6.3-astra` when a task is worth it. Because the key is one endpoint, switching models is a dropdown change — and if you also drive Claude Code or Codex CLI, the same key works there with the base URL `https://api.poixe.com` (no `/v1`) for Anthropic Messages and `https://api.poixe.com/v1` for OpenAI-style configs.

## Sources

- [JetBrains AI Assistant — Use third-party and local models](https://www.jetbrains.com/help/ai-assistant/use-custom-models.html) (provider list, OpenAI-compatible steps, Models Assignment, AI Completion FIM requirements; modified 2026-12-07, checked 2026-12-20)
- [JetBrains AI Assistant — Bring your own key (BYOK)](https://www.jetbrains.com/help/ai-assistant/bring-your-own-key-byok.html) (chat-start wizard: Base URL, Key, Model; 2026.3 help, checked 2026-12-20)
- [JetBrains AI Assistant — Providers & API keys reference](https://www.jetbrains.com/help/ai-assistant/settings-reference-providers-and-api-keys.html) (field table including Tool calling, AI Completion settings; checked 2026-12-20)
- [JetBrains AI plans and usage](https://www.jetbrains.com/help/ai-assistant/licensing-and-subscriptions.html) (AI Free/Pro/Ultimate prices and credits, "purchased AI credits are not available for use in China"; 2026-10-14, checked 2026-12-20)
- [JetBrains blog — Bring Your Own Key (BYOK) Is Now Live in JetBrains IDEs](https://blog.jetbrains.com/ai/2025/12/bring-your-own-key-byok-is-now-live-in-jetbrains-ides/) (December 2025; keys stored locally, Junie and Claude Agent support)
- [Poixe AI models](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing) (186 models, ×0.8, $5 minimum, checked 2026-12-20); [free models](https://poixe.com/products/free) (~106 models; checked 2026-12-17)
- Related on this blog: [Warp custom inference endpoint](/blog/posts/en/warp-custom-inference-endpoint/), [Obsidian Copilot API key](/blog/posts/en/obsidian-copilot-api-key/), [Poixe Base URL guide](/blog/posts/en/poixe-base-url-guide/)
