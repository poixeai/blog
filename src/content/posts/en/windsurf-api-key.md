---
title: "Windsurf API key: Windsurf is now Devin Desktop — what happened to BYOK, and where your own key still works (2026)"
pubDatetime: 2026-12-19T00:10:00Z
modDatetime: 2026-12-19T00:10:00Z
description: "Windsurf became Devin Desktop on June 2, 2026, and the old provider-API-keys page now lands on a Devin login. What 'Windsurf API key' means today, what Devin Desktop actually charges, and which tools still let you bring your own key through a relay like Poixe AI."
tags: [windsurf, devin-desktop, api-key, byok, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/windsurf-api-key-cover.png"
---

![Windsurf is now Devin Desktop — Cognition's announcement, June 2, 2026](../../../assets/images/blog/windsurf-api-key-cover.png)

*Cognition's announcement, captured 2026-12-19: Windsurf became Devin Desktop on June 2, 2026.*

If you searched "windsurf api key" or "windsurf add api key" and ended up reading a docs page titled "Devin Desktop", you are not in the wrong place. Windsurf changed names, and the "bring your own API key" feature people search for changed with it. Here is what is actually true as of 2026-12-19, and what to use instead.

## Windsurf is Devin Desktop now

On **June 2, 2026**, Cognition rebranded Windsurf as **Devin Desktop**. The official FAQ is explicit about what did and did not change:

- **Same IDE, new name.** Editor, extensions, keybindings and workflows are still there; settings are ported automatically.
- **Pricing unchanged.** Existing Windsurf plans (including legacy Enterprise) keep working as before.
- **The local agent is Devin Local**, which shares its architecture with Devin CLI. Cascade lives on as legacy documentation.
- **`windsurf.com` redirects to `devin.ai/desktop`**. The documentation domain `docs.windsurf.com` now serves Devin Docs.

So when someone says "Windsurf API key" in 2026, there are three different things they might mean: a BYOK provider key for the editor, an enterprise service key for the usage API, or a model-provider key for an unrelated tool. Only one of them is still real.

## What "Windsurf API key" used to mean: BYOK for Claude

Windsurf's Cascade agent once had a documented **BYOK (Anthropic Key)** option. The Windsurf plugin changelog (v2.0.4 and v2.1.4) spelled it out:

> "You can now bring your own API Key from Anthropic to use the Claude 4 Sonnet, Claude 4 Sonnet (Thinking), Claude 4 Opus, and Claude 4 Opus (Thinking) models in Cascade. To use BYOK, go to provide API keys (`windsurf.com/subscription/provider-api-keys`) and input your key. Once entered, go back to Windsurf and reload the window... This is only available for Free and Pro users at this time."

That is what most old blog posts and videos describe. Today:

- Opening `windsurf.com/subscription/provider-api-keys` lands on a **Devin login page** (checked in a headless browser on 2026-12-19).
- The current Devin Desktop **AI Models** page (pricing table dated November 9, 2026) lists per-token rates for extra usage and no BYOK entry.
- Cognition's enterprise deployment FAQ states plainly that "Devin is a **compound AI system** and does not currently support third-party LLM API keys."

In other words: **the old Cascade BYOK path is gone**. Devin Desktop bills inference through its own plans and credits; you cannot drop an Anthropic, OpenAI or DeepSeek key into it and pay the provider directly.

## The other "Windsurf API key": enterprise service keys

There is one API key that still exists under the Devin Desktop brand: the **Enterprise API for usage analytics and configuration**, which authenticates with a **service key** (created under team settings → Service Keys, sent as `service_key` in the request body, not as a bearer header). It requires an Enterprise plan, and the permissions are things like Analytics Read and Billing Read.

It is **not a model key** — you cannot use it to call Claude or GPT. If a tutorial tells you to "get a Windsurf API key" to run inference outside the editor, that does not exist.

![Windsurf → Devin: the official cover image from the rebrand announcement](../../../assets/images/blog/windsurf-api-key-2.jpg)

*The official cover image from devin.ai/blog/windsurf-is-now-devin-desktop.*

## What Devin Desktop costs instead

Devin Desktop is sold as **Free, Pro, Max, Teams and Enterprise**. Prices from devin.ai/pricing on 2026-12-19:

| Plan | Price | Notes |
|---|---|---|
| Free | $0 | Free SWE model, 2 concurrent cloud sessions |
| Pro | $20 / month | Usage allowance that refreshes daily and weekly; frontier models |
| Max | $200 / month | Heavier allowance, weekly refresh, every major model provider |
| Teams | $80 / month | Flat price, shared on-demand credits up to 100 members |
| Enterprise | Custom | SSO, SCIM, admin controls, billing in ACUs |

Past the included allowance, Pro and Max consume on-demand credits at API pricing. Token rates on the models page (published November 9, 2026) include SWE-2 Flash free on Pro/Max/Teams, Claude Sonnet 5.5 Medium at $2.00 per million input tokens, Claude Opus 5.5 Medium at $4.00 and Claude Fable 5.2 at $8.00 input / $40.00 output.

That is a fine deal if you like Devin Desktop. It is not "bring your own key" pricing — which is why people who went looking for the old setting usually end up in one of the tools below.

## Where your own key still works

If the real goal is "use my own API key in a coding agent", the answer is a different client. The tools that today accept a custom OpenAI-compatible or Anthropic-compatible base URL include:

| Tool | Where to set the endpoint | Protocol |
|---|---|---|
| Claude Code | `ANTHROPIC_BASE_URL` + `ANTHROPIC_AUTH_TOKEN` env vars | Anthropic Messages |
| Codex CLI | `~/.codex/config.toml` → `base_url` | Responses |
| Cline / Roo Code | Settings → API Provider → OpenAI Compatible | Chat Completions |
| Kilo Code | Settings → Providers → Custom provider, or `~/.config/kilo/kilo.json` | OpenAI Compatible / Responses / Anthropic |
| OpenCode | `opencode.json` custom provider | Chat Completions / Anthropic |
| Continue | `config.yaml` model provider `openai` + `apiBase` | Chat Completions |
| Zed | Settings → LLM API → OpenAI compatible | Chat Completions |

With a relay such as [Poixe AI](https://poixe.com/pricing), one key covers all of them: `https://api.poixe.com/v1` for OpenAI-compatible clients, `https://api.poixe.com` for Anthropic Messages (no `/v1`). The catalogue was 185 models at the 2026-12-19 snapshot, official prices discounted to 80%, top-ups from $5. For Claude Code, three lines are enough:

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN="<Poixe API Key>"
export ANTHROPIC_MODEL="claude-sonnet-5"
```

## FAQ

**Is Windsurf discontinued?** No. It was renamed Devin Desktop on June 2, 2026; existing plans keep working.

**Can I use my own Anthropic key in Windsurf / Devin Desktop?** The current documentation does not list a BYOK option, and Cognition says third-party LLM keys are not supported. The old provider-API-keys page redirects to a Devin login.

**Is there a Devin API key for models?** No — the Devin Desktop API is an Enterprise-only usage/analytics API authenticated with service keys, not an inference API.

**What should I use instead?** If you want your own key and per-token billing, pick an editor or CLI that takes a custom base URL (Claude Code, Codex CLI, Cline, Roo Code, Kilo Code, OpenCode) and point it at your provider or a relay.

## Sources

- Cognition — Windsurf is now Devin Desktop: https://devin.ai/blog/windsurf-is-now-devin-desktop
- Devin Desktop FAQ: https://docs.devin.ai/desktop/devin-desktop-faq
- Devin Desktop — AI Models and pricing: https://docs.devin.ai/desktop/models
- Devin Desktop — Plans and Usage: https://docs.devin.ai/desktop/accounts/usage
- Devin pricing: https://devin.ai/pricing
- Devin Enterprise deployment FAQ (third-party LLM keys): https://docs.devin.ai/enterprise/deployment/overview
- Devin Desktop API reference (service keys): https://docs.devin.ai/desktop/accounts/api-reference/api-introduction
- Windsurf plugin changelog (BYOK, v2.0.4 / v2.1.4): https://docs.devin.ai/windsurf/plugins/changelog
- Poixe AI pricing and models: https://poixe.com/pricing · https://api.poixe.com/v1/models (snapshot 2026-12-19)
