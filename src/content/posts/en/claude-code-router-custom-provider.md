---
title: "Claude Code Router custom provider: add Poixe AI and route Claude Code through it (2026)"
pubDatetime: 2026-12-20T04:05:00Z
modDatetime: 2026-12-20T04:05:00Z
description: "Claude Code Router (CCR) v3 setup with Poixe AI: add a custom API endpoint, let CCR discover the 186 models, create a client key, launch Claude Code from an Agent Config profile, plus routing rules, fallbacks and the four errors that bite."
tags: [claude-code, claude-code-router, custom-provider, api-gateway, routing, tutorial]
draft: false
ogImage: "../../../assets/images/blog/claude-code-router-custom-provider-cover.png"
---

![GitHub: musistudio/claude-code-router repository page showing 38.6k stars and the MIT license](../../../assets/images/blog/claude-code-router-custom-provider-cover.png)

*GitHub, musistudio/claude-code-router (captured 2026-12-20): 38.6k stars, MIT, latest release v3.1.6.*

Claude Code Router (CCR) started as a small proxy that let Claude Code talk to non-Anthropic models. By v3 it is a full local control plane: a desktop app or npm CLI that sits on `http://127.0.0.1:3456`, holds your providers and keys, spawns Claude Code, Codex, Grok CLI, Kimi CLI, OpenCode, Kilo Code and others, and logs every request. The repo has 38,646 stars and ships under MIT.

This guide adds Poixe AI as a custom provider in CCR v3, launches Claude Code through it, and covers the routing pieces worth turning on.

## Install CCR

```bash
npm install -g @musistudio/claude-code-router@latest
ccr ui
```

The CLI needs Node.js 22 or newer. `ccr ui` starts a background service and opens the management UI at `http://127.0.0.1:3458`; the model gateway stays on `http://127.0.0.1:3456`. There are also signed desktop builds for macOS, Windows and Linux, and a Docker path. Note that v3 stores configuration in `config.sqlite` under `~/.claude-code-router` (Windows: `%APPDATA%\claude-code-router`); the old `config.json` is only a migration source now, so tutorials showing a JSON file are describing v2.

## Add Poixe as a custom provider

1. Open **Providers** → **Add Provider**.
2. Under **Select preset provider**, choose **Other / custom API endpoint**.
3. Name it `Poixe`, and set **API endpoint** to `https://api.poixe.com/v1`.
4. Enter your Poixe API key in the credentials step.

CCR then auto-detects which protocols and models the endpoint supports. Its protocol list covers OpenAI Chat, OpenAI Responses, Anthropic Messages, Gemini Generate and Gemini Interactions — and Poixe answers three of them on one address without translating between them, so auto-detection has something real to find. If a detection misses, open Advanced settings, pick the protocol manually and verify.

For models, CCR reads the endpoint's model list — Poixe returns 186 IDs, flat and hyphenated (`claude-sonnet-5-5`, `gpt-6.3-astra`, `deepseek-v4-flash`). Select the ones you want exposed, or add any missing ID under **Custom models**. Hit **Check Connection**: CCR sends a real request with the current endpoint, key, protocol and selected models. Output is length-limited but still consumes a few tokens, so test only the models you need.

Poixe bills official list × 0.8 with a $5 minimum top-up; a handful of the billed prices per 1M tokens (snapshot 2026-12-20):

| Model ID | Input | Output |
|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 |
| deepseek-v4-flash | $0.24 | $0.96 |
| gemini-3.8-flash | $0.60 | $3.00 |
| claude-sonnet-5-5 | $1.60 | $8.00 |
| claude-opus-5-5 | $3.20 | $16.00 |
| gpt-6.3-astra | $6.40 | $32.00 |

## Create a client key and a Claude Code profile

The gateway and the management UI use two different credentials. After adding the provider, go to **API Keys** and create a CCR client key — model requests to the gateway need it; the UI token does not work for inference.

Then open **Agent Config** → **Add Profile** → **Claude Code**:

- **Profile name**: e.g. `Claude Code - Poixe`. Desktop launches use `ccr-app "<name>"`, the CLI uses `ccr "<name>"`.
- **Scope**: `Only opened from CCR` (default) only affects Claude Code launched from CCR; `System default` writes it as your global Claude Code config. Only one enabled system-default profile per agent is allowed.
- **Entry mode**: CLI & APP, CLI only, or App only.
- **Model**: the default CCR model. You can leave it blank to keep Claude Code's own default, and override individual tiers — Fable, Opus, Sonnet, Haiku — with different provider models (strong model for Opus, cheap one for Haiku, for example).

Save, then launch from the profile card, or run `ccr "Claude Code - Poixe"`. Inside Claude Code, `/model` lists the models CCR exposes so you can switch mid-session; the request log confirms which provider and model actually served the call.

![Claude Code Router desktop dashboard: overview, provider quota cards, token and cost metrics](../../../assets/images/blog/claude-code-router-custom-provider-2.png)

*CCR v3 desktop dashboard (official image): the gateway listens on 127.0.0.1:3456, with provider quota cards, token and cost metrics.*

## Routing and fallbacks worth enabling

- **Built-in Claude Code route** sends main requests to the profile model when the client has not selected a recognized model. CCR also strips the `x-anthropic-billing-header` system message so it does not disturb routing.
- **Subagent auto-routing**: fill in the **Description** field on models you want Claude Code's `Agent` / `Task` / `Workflow` calls to pick from. CCR injects the described models into the tool description; the spawned prompt starts with a `<CCR-SUBAGENT-MODEL>provider/model</CCR-SUBAGENT-MODEL>` tag and CCR routes that request to the tagged model. No descriptions, no injection.
- **Fallback**: configure Retry or ordered Fallback targets globally or per rule; when fallback fires, responses carry `x-ccr-fallback-attempts`, `x-ccr-fallback-failures` and `x-ccr-fallback-model` headers.
- **Credential pool**: add several upstream keys with priority, weight and local limits (`rpm`, `tpm`, `rpd`…) if you rotate keys or share quota.

## Four errors and what they mean

- **Requests bypass CCR** — Claude Code was opened directly instead of from CCR, the profile is disabled, or its scope does not cover this project.
- **401 / 403 from the provider** — wrong key, disabled credential, or endpoint and protocol mismatch. Re-run the connectivity check on the provider page.
- **`model not found`** — the model name exists in the provider list but not in the routing rule or profile, or vice versa; compare all three.
- **A request hits the wrong model** — check `request model`, `resolved provider` and `resolved model` in the logs, then rule order; custom rules match top to bottom and the first enabled match wins.

If estimated cost shows `$0.00` for Poixe models, CCR just has no catalog price for that ID — fill in the per-million token prices in the model metadata and new requests will be estimated correctly.

## Sources

- [Claude Code Router — Add a provider](https://ccrdesk.top/en/guides/provider/) and [Provider config](https://ccrdesk.top/en/configuration/providers/): custom endpoint, protocols, model discovery, Check Connection, credential pool (checked 2026-12-20)
- [Claude Code Router — Install and start](https://ccrdesk.top/en/guides/install/) and [CLI reference](https://ccrdesk.top/en/guides/cli/): Node 22+, `ccr ui`, ports 3456/3458, config directory (checked 2026-12-20)
- [Claude Code Router — Connect Agent Config](https://ccrdesk.top/en/guides/agent-profile/) and [Claude Code setup](https://ccrdesk.top/configuration/agents/claude-code/): scopes, entry modes, tier overrides, `/model` (checked 2026-12-20)
- [Claude Code Router — Routing](https://ccrdesk.top/en/routing/) and [Q&A](https://ccrdesk.top/en/troubleshooting/): subagent tags, fallbacks, error triage (checked 2026-12-20)
- [GitHub — musistudio/claude-code-router](https://github.com/musistudio/claude-code-router): 38,646 stars, MIT, v3.1.6 released 2026-11-21 (checked 2026-12-20)
- [Poixe AI models](https://api.poixe.com/v1/models) (186 IDs) · [pricing](https://poixe.com/pricing) (×0.8, $5 minimum) · [free models](https://poixe.com/products/free) (~106) (checked 2026-12-20)
- Related on this blog: [Claude Code relay guide](/blog/posts/en/claude-code-china-relay-guide/), [Claude Code without a subscription](/blog/posts/en/claude-code-without-subscription/), [Poixe API errors and timeouts](/blog/posts/en/poixe-api-errors-timeout-troubleshooting/)
