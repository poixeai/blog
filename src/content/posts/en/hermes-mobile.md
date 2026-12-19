---
title: "Hermes Mobile: the official app that puts a self-hosted Hermes agent on your phone — free, while App Store plans cost about 50% more (December 2026)"
pubDatetime: 2026-12-19T23:25:00Z
modDatetime: 2026-12-19T23:25:00Z
description: "Nous Research launched Hermes Mobile on December 17, 2026 for iPhone, iPad and Android. The app is a client for your Hermes gateway (self-hosted is free, no subscription), supports approvals from notifications, routines, voice mode and per-chat model choice, works with any OpenAI-compatible endpoint such as Poixe AI — and in-app subscriptions cost about 50% more than the web. Checked 2026-12-20."
tags: [hermes, hermes-mobile, nous-research, ai-agent, mobile-app, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/hermes-mobile-cover.png"
---

![Hermes Mobile official cover: Your Machines screen with a home server, a PC, a laptop and a Hermes Cloud agent](../../../assets/images/blog/hermes-mobile-cover.png)

*Nous Research's official Hermes Mobile card, showing the "Your Machines" screen. Source: hermesagent.com/mobile.*

On December 17, 2026, Nous Research put **Hermes Mobile** on the App Store and Google Play — the official phone app for Hermes Agent, the open-source agent whose GitHub repository has 274,578 stars (checked December 20, 2026). The app is free, and connecting it to an agent you run yourself costs nothing.

The catch to understand first: Hermes Mobile is **not** an agent running on your phone. It is a client. The agent keeps running on the Hermes gateway on your computer or server, or in Nous Research's hosted Hermes Cloud, and the phone connects to it. Sessions, memory, skills and routines are the same ones the Desktop app, the web app, the CLI and your messaging channels use.

## What the app actually gives you

The launch page groups the features by screen. On the phone you get:

- **Chat and tasks** — research, write, code or automate from the phone instead of waiting to get back to a desk.
- **Routines** — describe a scheduled job in plain language ("a weekday morning brief") and the agent sets it up.
- **Approvals** — when the agent wants to run something, you can approve or deny it from the push notification.
- **Voice** — a Live mode for talking to the agent hands-free, plus voice messages.
- **Connections** — email, chat, payments and monitoring services (the marketing screenshot shows Slack, Discord, Shopify and SendGrid).
- **Providers** — switch between Nous Portal, ChatGPT, Anthropic, Google, xAI and OpenRouter.
- **Machines** — Hermes Cloud agents, your PC, your laptop and home servers, all in one list.

![Hermes Mobile Providers screen listing Nous Portal, ChatGPT or Codex Subscription, Anthropic Account, xAI, OpenRouter and Google AI Studio](../../../assets/images/blog/hermes-mobile-2.webp)

*The Providers screen in Hermes Mobile. Source: hermesagent.com/mobile.*

Push previews are encrypted end to end with AES-256-GCM on the agent and decrypted on the phone; when the phone is locked, both iOS and Android show a generic alert instead. Per-chat model selection is part of the app, and the model list comes from whatever the gateway is configured with — which is where a relay key fits in (more on that below).

## Self-hosting it: six steps and two hard rules

The official guide for connecting the app to your own machine is worth reading before you touch a tunnel. In short:

1. Run `hermes update`. Recent versions install the `hermes-mobile-app-connector` plugin automatically; if it was skipped, `hermes plugins install hermes-mobile-app-connector && hermes plugins enable hermes-mobile-app-connector`.
2. Keep the gateway running in the background — **Settings → System → Startup → Run Hermes in the background at login** on Desktop, or `hermes gateway install` then `hermes gateway start` from the CLI.
3. Put a private HTTPS tunnel in front of the webapp, which listens on `127.0.0.1:9120`: **Tailscale Serve** (`tailscale serve --bg 9120`) or a **named Cloudflare Tunnel**.
4. Enable Nous Portal OAuth and register the URL: **Settings → Machines → Web access → My own URL** on Desktop, or `hermes auth add nous` and `hermes webapp register --public-url https://<your-host>` from the CLI.
5. In the app, tap **Connect to a Self-Hosted Server** and enter the `https://` address **without a port number**, then sign in with your Nous account.
6. Pair notifications under **Settings → Notifications → Instances → Set up notifications**, and pick what you want to hear about: Agent Replies, Approvals & Questions, Automations & Deliveries, Gateway Status.

Two rules from the documentation are not negotiable. Never port-forward `9120` on your router without TLS — the webapp speaks plain HTTP internally, so the wire would carry session tokens and full agent control. And use `tailscale serve`, never `tailscale funnel`: funnel publishes the gateway to the public internet, while serve restricts it to devices on your own tailnet. If you use Cloudflare, a named tunnel rather than a rotating `trycloudflare.com` quick tunnel, and no Cloudflare Access wall in front of the OAuth gate.

## Pricing: self-hosted is free, the stores are not

Connecting the app to your own gateway needs no subscription — in-app purchases exist only for Hermes Cloud instances and Portal credits. The hosted plans, from the official cloud page:

| Plan | Price | Usage | Cloud hosting |
|---|---|---|---|
| Free | $0, pay as you go | Free models only | — |
| Plus | $20 / month | Shared | 4 GB RAM, 25 GB disk |
| Super | $100 / month | 5× Plus | 4 GB RAM, 100 GB disk |
| Ultra | $200 / month | 10× Plus | 8 GB RAM, 100 GB disk |

All paid tiers include usage in Hermes Agent, access to 200+ models, built-in tool use and one Cloud agent.

Buying the same thing inside the app is a different price. The Decoder reported on December 18 that App Store subscriptions in Germany run €34.99 to €349.99 a month against $20–$200 on the web, that Google Play is cheaper than Apple's store, and that credit packs are marked up too:

| Item | Web (official) | German App Store (reported) | Google Play (reported) |
|---|---|---|---|
| Plus | $20 / month | €34.99 | €26.99 |
| Super | $100 / month | €179.99 | €129.99 |
| Ultra | $200 / month | €349.99 | not stated |
| $10 credit pack | $10 | €17.99 | €15.99 |
| $100 credit pack | $100 | €179.99 | €165.99 |

The Decoder notes the markup is higher than it needs to be to cover Apple's standard 30% commission, and that US App Store subscriptions cost about 50% more than the web. There is also a built-in nudge to buy on the web: the documentation says the in-app shop is deliberately hidden when your account already has an active web subscription or an open web invoice, to prevent duplicate billing. If you plan to pay for Cloud, sign up at portal.nousresearch.com first.

## One region note: iOS in mainland China

The FAQ lists supported regions as everywhere the App Store and Google Play operate, **except restricted jurisdictions and Mainland China on iOS**. Requirements are iPhone on iOS 26.0 or newer or Android 9 and up; on an older phone, the documentation points to the web app at portal.nousresearch.com. Only sign in or enter keys in the app published by Nous Research — the company warns against third-party clients and suggests revoking keys at the portal if you ever entered them elsewhere.

## Using Poixe AI with the agent behind the app

Hermes Agent works with any OpenAI-compatible endpoint — the providers documentation says plainly that if a server implements `/v1/chat/completions`, you can point Hermes at it. That includes a Poixe AI key:

```bash
hermes model
# Select "Custom endpoint (self-hosted / VLLM / etc.)"
# API base URL: https://api.poixe.com/v1
# API key: sk-...
# Model name: claude-sonnet-5-5
```

Or in `~/.hermes/config.yaml` on the host:

```yaml
model:
  default: claude-sonnet-5-5
  provider: custom
  base_url: https://api.poixe.com/v1
  key_env: POIXE_API_KEY
```

Then switch models inside a session with `/model custom:claude-sonnet-5-5`. Because the phone is only a client, the key stays on the gateway — you do not paste it into the app, and the models you can pick per chat are whatever that gateway has configured. Poixe is priced at 20% off official list, with a $5 minimum top-up, 186 model IDs on `/v1/models` and roughly 106 models free (checked December 20, 2026):

| Model | Input | Output | 100K in + 10K out |
|---|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 | $0.012 |
| deepseek-v4-flash | $0.24 | $0.96 | $0.034 |
| gemini-3.8-flash | $0.60 | $3.00 | $0.090 |
| claude-sonnet-5-5 | $1.60 | $8.00 | $0.240 |
| claude-opus-5-5 | $3.20 | $16.00 | $0.480 |
| gpt-6.3-astra | $6.40 | $32.00 | $0.960 |

## What it does not do yet

- **No host, no agent.** If your computer is asleep or the tunnel drops, the phone shows a disconnected machine. The computing happens on the gateway, not on the phone.
- **Device access is not enabled.** Calendar, Health and similar on-device integrations are listed as not currently available.
- **iOS 26 only.** That leaves out older iPhones that cannot take the upgrade.
- **Approvals deserve care.** Hermes 1.0 lets a remote or Cloud agent use the desktop's terminal, files and screen once permitted, with "Ask every time" as an option. On a phone it is easy to tap approve on a lock screen — review what is being asked first.

Hermes Mobile arrived two weeks after Hermes Agent 1.0 "The Olympus Release" (December 8, 2026) and follows the same architecture: one gateway per machine, every interface a client of it. For anyone already running Hermes on a home server, the app is the missing remote control; for everyone else, the honest summary is that it is a very good phone client for an agent you still have to host — or pay Nous Research to host.

## Sources

- [Hermes Mobile — official page](https://hermesagent.com/mobile) (features, provider list, app store links; checked 2026-12-20)
- [Hermes Agent docs — Hermes Mobile](https://hermesagent.com/docs/user-guide/mobile) (gateway port 9120, six setup steps, tunnel and TLS rules, notification pairing, AES-256-GCM previews, supported OS versions, region FAQ, subscription FAQ; checked 2026-12-20)
- [Hermes Agent docs — LLM and model providers](https://hermesagent.com/docs/integrations/providers) (any OpenAI-compatible endpoint, `hermes model` custom endpoint flow, `config.yaml` example, `/model custom:<model>`; checked 2026-12-20)
- [Hermes Cloud plans](https://hermesagent.com/cloud) (Free / Plus $20 / Super $100 / Ultra $200, usage and hosting table; checked 2026-12-20)
- [The Decoder — Nous Research launches Hermes Mobile for iPhone and Android, but app store subscribers pay about 50 percent more](https://the-decoder.com/nous-research-launches-hermes-mobile-for-iphone-and-android-but-app-store-subscribers-pay-about-50-percent-more/) (December 18, 2026: German App Store and Google Play prices, credit pack markups, US App Store comparison)
- [Nous Research on X — Hermes Agent 1.0.0](https://x.com/NousResearch/status/2130395444509323555) and [v1.0.0 release notes](https://github.com/NousResearch/hermes-agent/releases/tag/v1.0.0) (December 8, 2026: Olympus release, gateway architecture context)
- [GitHub — NousResearch/hermes-agent](https://github.com/NousResearch/hermes-agent) (274,578 stars, 62,729 forks, pushed 2026-12-19; checked 2026-12-20)
- [Poixe AI models](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing) (186 models, ×0.8, $5 minimum, checked 2026-12-20); [free models](https://poixe.com/products/free) (~106 models, checked 2026-12-17)
- Related on this blog: [Using one API key for Claude Code and Codex CLI](/blog/posts/en/using-one-api-key-for-claude-code-and-codex-cli/), [Poixe Base URL guide](/blog/posts/en/poixe-base-url-guide/)
