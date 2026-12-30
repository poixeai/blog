---
title: "OpenCode API key free: the 10 free models, where the key comes from, and why they only work inside OpenCode (2026)"
pubDatetime: 2026-12-30T06:15:00Z
modDatetime: 2026-12-30T06:15:00Z
description: "OpenCode's Console pricing table lists 10 free chat models plus Jev 1.13 Free, and signing up costs nothing. But the docs say it plainly: free-tier chat models require OpenCode, so a key used from Claude Code, Codex or curl hits paid models or a Go subscription. How to create the oc_sk_ key, what each free model does with your data, and the 4.6% + $0.31 top-up fee."
tags: [opencode, api-key, free-models, coding-agents, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/opencode-api-key-free-cover.png"
---

![OpenCode Console model pricing table, first rows all marked Free](../../../assets/images/blog/opencode-api-key-free-cover.png)

*opencode.ai/docs/console/models, captured 2026-12-30: the pricing table opens with ten chat models whose input, output and cached-read columns all read "Free".*

**Is there a free OpenCode API key?** Yes and no, and the difference matters. OpenCode Console is free to sign up for — no seat fees — and its pricing table lists ten chat models priced at **Free** (plus `jev-1.13-free`, a System One model). You can create an API key in a couple of clicks and it looks like `oc_sk_...`. What the docs also say, in the sentence nobody quotes, is that **free-tier chat models require OpenCode**: use the key from Claude Code, Codex or your own script and you are limited to paid models or a Go subscription.

Here is the whole picture, in the order it bites you.

## Where the key comes from

1. Sign in at `opencode.ai/console` and pick a workspace (personal workspace by default).
2. Open **API keys** from the account menu (owners and admins can also use **API › API keys** in the sidebar).
3. **Create API key** → name it → optionally change expiry → **Create** → copy it.

![OpenCode Console API keys section: personal vs service account keys, oc_sk_ prefix](../../../assets/images/blog/opencode-api-key-free-2.png)

*The API keys section of opencode.ai/docs/console/api (2026-12-30): personal keys act as you, service-account keys act for automation.*

Things to know about the key itself:

- The prefix is `oc_sk_`, the **full key is shown only once**; afterwards Console shows the prefix.
- Expiry options are Never, 1, 7, 30, 90 days or a custom 1–365. Owners can restrict the choices workspace-wide.
- A key works in exactly one workspace, the one selected at creation. No workspace header needed.
- **Personal key** = acts as you, counts to your budget. **Service account key** = a non-human member with its own budget, created by owners/admins; better for CI and shared machines.

In OpenCode v2 the key does not live in `~/.local/share/opencode/auth.json` any more — credentials moved into the server's SQLite database (`opencode debug paths db` shows where). Inside the TUI you do not paste keys by hand: `/connect`, pick OpenCode, sign in.

## The free models, and what they do with your data

These are the ten free chat models in the table on 2026-12-30. Everything else in the table has a price.

| Model ID | Notes from the docs |
|---|---|
| `big-pickle` | Stealth model, free for a limited time; collected data may be used to improve it |
| `muse-ember-1.1-free` | Only available in certain regions; not used for training, 30-day retention |
| `tidepool-alpha-free` | Stealth, data retained and used to improve the model |
| `iceman-free` | Stealth, data retained and used to improve the model |
| `deepseek-v4.1-flash-free` | Zero-retention provider, no training on your data |
| `flint-v1.1-free` | Data may be used to improve the model, 30-day retention |
| `hy4-flash-free` | Zero-retention provider, no training on your data |
| `mimo-v2.6-flash-free` | Free for a limited time, run to collect feedback |
| `nemotron-3.5-lightning-free` | NVIDIA trial endpoints, logged for security and product improvement |
| `nemotron-3.5-super-vl-free` | Same NVIDIA trial terms, vision-language |

Three of them are stealth models. Four of them carry terms where your prompts may be used to improve the model, and two NVIDIA ones are explicitly trial use, "do not submit personal or confidential data". The genuinely clean options are the DeepSeek V4.1 Flash 1214 and Hy4.1 flash free endpoints.

Free models show up in `/models` inside OpenCode, selected like any other as `opencode/<model-id>`. To hide them: `OPENCODE_DISABLE_FREE_MODELS=1`.

## The sentence that limits everything

From the Endpoints section of the same docs page: "Free-tier chat models require OpenCode; use paid models or Go from other clients."

So:

- **Inside OpenCode**, free models work with your Console login, no credits.
- **From outside** (Claude Code, Codex, a curl script, a gateway), the same API key only reaches paid models.
- **The free tier excludes other categories too**: embeddings, transcription and speech models are not included, even though paid access exists for them.

If you want to call models from another client, the paid path is prepaid credits: top-ups carry a **4.6% + $0.31 processing fee**, so $50 costs $52.61 and the full $50 lands in the balance. At zero balance paid requests return **HTTP 402**, and the balance never goes negative. The alternative is **OpenCode Go** — $10/month, Go Plus $40/month, Go Teams $20/member/month — which covers Go and Go Plus the subscriber plus the workspace's API keys.

## If what you need is a key that works everywhere

The other way round is a gateway: one OpenAI-compatible key, any client. Poixe AI's `/v1/models` returned **188 model IDs on 2026-12-30**; base URL `https://api.poixe.com/v1`, list price × 0.8, $5 minimum top-up. Two honest caveats: none of those 188 IDs carry a `:free` suffix today (Poixe documents free models under `poixe.com/products/free` instead, which is a page, not something you can grep from `/v1/models`), and free-tier terms differ from vendor to vendor — read them before sending code.

To use it in OpenCode, add a custom provider block to `opencode.jsonc` and point the model at it; OpenCode remains free and open source, Console is optional. The cost tradeoff is simple: Console's free tier is real but client-locked and mostly data-for-inference; a relay's free-ish tier is priced in credits, not in prompts.

**Quick answers.** Free key? Yes, `oc_sk_` keys are free to create. Free models outside OpenCode? No. Do free models train on your data? Five say data may be used; pick the two zero-retention ones. Do credits expire? The docs list no expiry — but top-ups cost 4.6% + $0.31.

## Sources

- OpenCode docs, [Console models](https://opencode.ai/docs/console/models) (pricing, free models, privacy and the "require OpenCode" line; accessed 2026-12-30)
- OpenCode docs, [Console API overview](https://opencode.ai/docs/console/api) (API keys, personal vs service account, `oc_sk_` prefix)
- OpenCode docs, [Billing](https://opencode.ai/docs/console/billing) (4.6% + $0.31 fee, HTTP 402 at zero balance)
- OpenCode docs, [Go](https://opencode.ai/docs/console/go) ($10 / $40 / $20 per member per month)
- Poixe AI, [`/v1/models`](https://api.poixe.com/v1/models), [pricing](https://poixe.com/pricing) and [free models page](https://poixe.com/products/free) (pulled 2026-12-30; 188 IDs, no `:free` suffix in the list, 8.0 折, $5 minimum top-up)
