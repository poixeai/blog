---
title: "Claude Code Desktop gateway setup: the Developer-menu switch that runs the Code tab on your own API key (2026)"
pubDatetime: 2026-12-25T03:10:00Z
modDatetime: 2026-12-25T03:10:00Z
description: "The Code tab in Claude Desktop normally needs a Claude subscription, with one exception: third-party inference. Enable Developer Mode, open Developer > Configure Third-Party Inference, point it at a gateway that implements POST /v1/messages, and the Code tab runs on your own API key. Field-by-field values for Poixe AI, the model-picker rules, and the four things that stop working."
tags: [claude-code, claude-desktop, api-gateway, api-tips]
draft: false
ogImage: "../../../assets/images/blog/claude-code-desktop-gateway-cover.png"
---

![Claude Desktop's Configure third-party inference window, Connection section, with the provider set to Gateway](../../../assets/images/blog/claude-code-desktop-gateway-cover.png)

*Claude Desktop's third-party inference window, Connection section (image from Anthropic's docs, 2026-12-25): provider set to Gateway, base URL, credential kind, model discovery.*

"Claude Code desktop" is where people land after the CLI works and they want a window, a diff view and a project folder picker. The catch is in Anthropic's own feature table: Claude Code Desktop is listed under **features that require a Claude subscription** — not reachable with an API key. The same page then adds the exception: Desktop is the partial case, because gateway routing can be configured in the app, and Claude Desktop on third-party (3P) runs the Code tab on a self-hosted LLM gateway.

So yes, the desktop Code tab can run on a relay key. You do it through a menu that is hidden until you turn on Developer Mode, and you fill in six fields. Here is the whole path, plus where it breaks.

## Enable the Developer menu and open the form

1. Install Claude Desktop (macOS and Windows builds; Linux is in beta with apt / .deb packages) and launch it. You do not need to sign in with a Pro or Max account for the gateway path, and you do not need the CLI or Node.js — the app ships Claude Code.
2. From the menu bar: **Help → Troubleshooting → Enable Developer Mode**. The app restarts and a **Developer** menu appears.
3. Open **Developer → Configure Third-Party Inference…**. In the sidebar pick **Connection**, set **Inference provider** to **Gateway**, and fill the **Gateway credentials** card.
4. Click **Test connection**. If it passes, click **Apply Changes**, then **Save & Restart**, and send a message in the Code tab.

![Request path through an LLM gateway: Claude Desktop sends a request and credential to the gateway, the gateway forwards to the model provider and returns the response](../../../assets/images/blog/claude-code-desktop-gateway-2.png)

*Anthropic's diagram of the request path (claude.com docs, 2026-12-25): Claude Desktop → LLM gateway → model provider. Single sign-on is optional; a static key skips the identity provider entirely.*

## The six fields, with Poixe AI's values

The form is the same six keys as the `inferenceGateway*` configuration, so what you type here is what an admin would push by MDM later.

| Field in the app | Config key | Value for Poixe AI |
|---|---|---|
| Inference provider | `inferenceProvider` | `gateway` |
| Credential kind | `inferenceCredentialKind` | Static API key (`static`) |
| Gateway base URL | `inferenceGatewayBaseUrl` | `https://api.poixe.com` |
| Gateway API key | `inferenceGatewayApiKey` | your Poixe token |
| Gateway auth scheme | `inferenceGatewayAuthScheme` | `x-api-key` |
| Model discovery | `modelDiscoveryEnabled` | on (default) |

Two details do most of the damage if you get them wrong. First, **leave `/v1` off the base URL**: the docs are explicit that the app adds `/v1/messages` itself, so `https://api.poixe.com/v1` becomes `/v1/messages` doubled and you get a 404. Second, **pick `x-api-key`, not Bearer**: Poixe's Anthropic-compatible endpoint documents `X-Api-Key` (equivalent to `x-api-key`) with an `anthropic-version: 2023-06-01` header, and its Claude Code guide sets `ANTHROPIC_API_KEY`, which is the same header. Bearer is the app's default and will simply 401.

This is the same endpoint the CLI uses — Poixe exposes `POST https://api.poixe.com/v1/messages` with streaming, tools and multimodal blocks — so nothing about the gateway is special to Desktop.

## What a gateway has to implement

Anthropic's 3P docs list the contract. A relay that passes these checks works in the Code tab:

| Endpoint | Required? | Why |
|---|---|---|
| `POST /v1/messages` with streaming and tool use | required | every Code tab session |
| `GET /v1/models` | optional | model picker discovery |
| `GET /api/oauth/usage` | optional | shows per-user limits; unused with a static key |

Poixe implements `/v1/messages` and its `/v1/models` returns a `{"data":[{"id":…}]}` list of 188 model IDs (checked 2026-12-25), including `claude-opus-5-6`, `claude-sonnet-5-6`, `claude-sonnet-5`, `claude-sonnet-5-5` and `claude-haiku-5-5`.

## The model picker only shows "recognizably Claude" IDs

With discovery on, the app fills the picker from your gateway's model list but **filters to IDs that look like Claude models**. On Poixe that is fine — the Claude family is named `claude-*` — but the 150-plus GPT, Gemini, Grok and Qwen IDs stay out of the desktop picker. If you want a specific list, or your gateway has no `/v1/models`, set `inferenceModels`; the first entry becomes the default:

```json
"inferenceModels": [
  {"name": "claude-opus-5-6", "supports1m": true},
  {"name": "claude-sonnet-5-6", "supports1m": true},
  "claude-sonnet-5"
]
```

`supports1m` is what adds the 1M-context option to the picker. Keep a `claude-sonnet-5` entry (or an Opus / older Sonnet entry tagged with a tier) if you rely on Auto mode: while its built-in safety check is running, Auto mode on a gateway looks for that model.

## What the Code tab costs through the gateway

Poixe bills every model at 0.8× official list, prepaid from a $5 top-up. The Claude models Desktop will show, per million tokens (checked 2026-12-25):

| Model ID | List in / out | Poixe 0.8× in / out | Cache read (0.8×) |
|---|---|---|---|
| `claude-opus-5-6` | $4 / $20 | **$3.20 / $16.00** | $0.16 |
| `claude-sonnet-5-6` | $2 / $10 | **$1.60 / $8.00** | $0.08 |
| `claude-haiku-5-5` | $0.10 / $0.50 | **$0.08 / $0.40** | $0.008 |

## Four things that change once a gateway is configured

- **Shell environment variables are ignored.** Desktop sets `ANTHROPIC_BASE_URL` itself for local sessions and documents that moving yours into a settings file does not help. The in-app form is the only switch.
- **Anthropic-hosted cloud environments disappear** from the environment selector, and **Remote Control is unavailable**. You run sessions locally.
- **SSH sessions need Claude Desktop v1.40609.0 or later**, the host in `sshHostAllowlist`, and a gateway the remote machine can reach — a gateway at `localhost` will not work.
- **Subscription-only features stay off**: cloud sessions, mobile, the Chrome extension, computer use, voice dictation and Artifacts are all listed as claude.ai-account features. The Code tab itself works; the extras around it do not.

If the app says `Gateway was unreachable`, it could not reach the base URL at startup — check the URL and the network path first, then rerun the `curl` test against `/v1/messages`. If the key is right and the model is missing, it is the picker filter, not the gateway: list the exact IDs in `inferenceModels`.

## Sources

- Claude Code docs, "Connect Claude Code to an LLM gateway" — Desktop app section and desktop-app configuration (2026-12-25): https://code.claude.com/docs/en/llm-gateway-connect
- Claude Code docs, "Get started with the desktop app" (install, Code tab, subscription note, platform downloads): https://code.claude.com/docs/en/desktop-quickstart
- Claude Code docs, "Feature availability" — features that require a Claude subscription and the Desktop 3P exception: https://code.claude.com/docs/en/feature-availability
- Claude docs (3P), "Deploy Claude Desktop on 3P with an LLM gateway" (gateway requirements, base URL rule, models, in-app steps): https://claude.com/docs/third-party/claude-desktop/gateway
- Claude docs (3P), "In-app configuration" (Enable Developer Mode path, form screenshot, Apply Changes / Export): https://claude.com/docs/third-party/claude-desktop/in-app-configuration
- Claude docs (3P), "Configuration reference" — `inferenceGatewayBaseUrl`, `inferenceGatewayAuthScheme`, `inferenceModels`, `modelDiscoveryEnabled`: https://claude.com/docs/third-party/claude-desktop/configuration
- Claude Code docs, "Desktop application" — what Desktop sets itself (`ANTHROPIC_BASE_URL`): https://code.claude.com/docs/en/desktop
- Poixe AI docs, Anthropic Messages protocol (`POST https://api.poixe.com/v1/messages`, `X-Api-Key`, `anthropic-version`): https://docs.poixe.com/en/api-reference/text-api/anthropic-messages/overview
- Poixe AI docs, Claude Code setup (`ANTHROPIC_BASE_URL=https://api.poixe.com`, `ANTHROPIC_API_KEY`): https://docs.poixe.com/en/use-cases/code/claude-code
- Poixe AI model list (188 IDs) and `price_v2` feed (0.8× Claude pricing), checked 2026-12-25: https://api.poixe.com/v1/models · https://poixe.com/pricing
