---
title: "Cursor is now Grok Build: custom API base URL and relay setup (2026)"
pubDatetime: 2026-12-17T13:05:00Z
modDatetime: 2026-12-17T13:05:00Z
description: "Cursor was renamed Grok Build on November 30, 2026. The OpenAI API key and base URL override are still under Settings > Models > API Keys — here is how to point them at a relay, and the three things that silently break."
tags: [cursor, grok-build, api-gateway, byok, setup]
draft: false
ogImage: "../../../assets/images/blog/grok-build-cursor-relay-cover.png"
---

![Cursor is now Grok Build announcement page](../../../assets/images/blog/grok-build-cursor-relay-cover.png)

*The official announcement, November 30, 2026: Cursor becomes the Grok Build desktop app.*

If you searched for how to use a 中转 API with Cursor and found guides telling you to open **Cursor Settings**, that menu no longer exists. Cursor was renamed **Grok Build** on November 30, 2026, after SpaceX closed its $60 billion acquisition of Anysphere in August. The desktop app kept the same settings, including the OpenAI base URL override — only the label changed.

Here is the current path, the exact fields, and the three caveats that make people think their key is broken when it is not.

## The setting moved one label, not one folder

Open **Grok Build Settings → Models → API Keys**. Under the OpenAI section you get two controls:

| Field | What to enter |
|---|---|
| OpenAI API Key | Your relay key, toggle **on** |
| Override OpenAI Base URL | `https://api.poixe.com/v1` |
| Custom model | The exact model ID from the gateway's `/v1/models` |

The desktop changelog for December 10 confirms both **API Keys** and the **base URL** setting are reachable from Settings search, so typing "base URL" is the fastest way to find it. Old menu names still work if you are on a build from before the rename.

Two small rules: the URL must end in `/v1` and must **not** include `/chat/completions` — Grok Build appends the path itself. And paste the key without a `Bearer` prefix, then actually flip the OpenAI API Key toggle; saving the key alone is not enough.

![Grok Build official docs: Bring your own API key](../../../assets/images/blog/grok-build-cursor-relay-2.png)

*Grok Build's own documentation lists OpenAI, Anthropic, Google, Azure and AWS Bedrock as bring-your-own-key providers.*

## Picking a model that will actually route

After you add a custom model ID and start a new chat, turn **Auto** off and select that model manually. A reply in the chat does not prove the route worked — check the request in your relay's log (Poixe's dashboard logs show the model, provider and settled cost per request).

Model IDs differ by platform. On Poixe, IDs use hyphens rather than dots, and you can read the live list with one call:

```bash
curl -s https://api.poixe.com/v1/models | grep -o '"id":"[^"]*"' | head
```

Pick a standard text model rather than an image or reasoning-only ID; Grok Build's own docs limit OpenAI key support to "standard, non-reasoning chat models". Through Poixe the billing is the provider's official price times a platform discount — the docs use an 80% rate (20% off) as the example — and top-ups are in USD.

## Three things that break, and none of them is your key

### 1. The base URL override is global

While **Override OpenAI Base URL** is on, every model that is not Anthropic or Google gets sent to that endpoint — including Grok Build's own models. Composer and grok IDs then fail with `This model does not support custom API keys`. The fix is not a config flag: toggle the override off when you go back to built-in models, and on again when you need the relay.

### 2. Claude IDs do not use the override

Model IDs starting with `claude-` are routed to the Anthropic key slot, not the OpenAI base URL. So you cannot reach a relay's Claude models through the OpenAI override — and pasting a relay key into the Anthropic slot will just be sent to Anthropic and rejected. For Claude through a relay, use a client that speaks the Anthropic Messages protocol, such as Claude Code pointed at `ANTHROPIC_BASE_URL=https://api.poixe.com` (the Anthropic endpoint does not take `/v1`). For the OpenAI route, Codex CLI, OpenCode, Aider and Continue all accept an OpenAI-compatible `base_url`.

### 3. Your plan has to include personal keys

Grok Build's BYOK docs list the individual plans that allow it: Premium, Super and Ultra, plus the legacy Pro, Pro+ and Ultra plans. On Teams and Enterprise an admin also has to allow personal API keys, and eligible third-party tokens carry a $0.25 per million token Grok Build Token Rate even when you bring your own key. One more from the same page: requests with your own key are assembled on Grok Build's servers, so the product's zero data retention policy does not apply — your provider's privacy policy does.

Tab completion is separate: it always uses Grok Build's built-in models, whatever key you enter. Custom keys cover chat models only.

## Error messages, translated

| What you see | Likely cause |
|---|---|
| `401` | Key is wrong, revoked or the balance is empty |
| `404` / `Invalid URL` | Base URL missing `/v1` or has `/chat/completions` appended |
| `Model name is not valid` | OpenAI API Key toggle is off — turn it on and open a **new** chat |
| `does not work with your current plan or api key` | Toggle is off, or the plan excludes BYOK |
| Built-in models fail after setup | Override is still on; switch it off |

## When the desktop app is the wrong tool

Grok Build's relay support only covers chat and agent models through the OpenAI-compatible override. If your work is Claude Code-style terminal coding, skip the editor: point the CLI at the relay directly and you keep the Anthropic endpoint, streaming, prompt caching and the 120-second request window without a per-plan switch.

- **Claude Code**: `ANTHROPIC_BASE_URL` = `https://api.poixe.com`, key in `ANTHROPIC_AUTH_TOKEN`
- **Codex CLI**: `base_url` = `https://api.poixe.com/v1`, `wire_api = "responses"`
- **OpenCode / Aider / Continue**: OpenAI-compatible provider with `https://api.poixe.com/v1`

Same key, same balance, no seat requirement.

## Sources

- [Cursor is now Grok Build — official announcement, November 30, 2026](https://grok.com/news/cursor-is-now-grok-build)
- [Grok Build docs: Bring your own API key](https://docs.grok.com/build/agents-window/help/models-and-usage/api-keys)
- [Grok Build desktop changelog (December 10, 2026 — Settings search finds API Keys and base URL)](https://grok.com/product/build/changelog)
- [LLM Gateway guide to Grok Build](https://llmgateway.io/guides/grok-build) and [UnoRouter's Cursor (Grok Build) guide](https://unorouter.com/en/docs/integrations/cursor) — community verification of the override behaviour
- [Poixe docs: model pricing and platform discount](https://docs.poixe.com/cn/docs/models-pricing/pricing.md), [top-up](https://docs.poixe.com/cn/docs/dashboard/top-up.md), [pricing page](https://poixe.com/pricing)
