---
title: "Antigravity CLI API key: how to run agy with your own Gemini API key (and a custom base URL)"
pubDatetime: 2026-12-18T21:05:00Z
modDatetime: 2026-12-18T21:05:00Z
description: "Antigravity CLI (agy) can run on your own Gemini API key from Google AI Studio instead of a Google sign-in: set modelProvider to gemini, export GEMINI_API_KEY, and optionally point GOOGLE_GEMINI_BASE_URL at a Gemini-compatible relay. Exact settings.json, common errors, costs, and what the desktop App does differently."
tags: [antigravity, gemini-cli, api-key, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/antigravity-cli-api-key-cover.png"
---

![Antigravity CLI authenticated with a Gemini API key; the header shows "Gemini API key" instead of an email](../../../assets/images/blog/antigravity-cli-api-key-cover.png)

*Antigravity's own docs screenshot: when `agy` runs on a Gemini API key, the header says **Gemini API key** where your account email usually sits.*

If you search for how to give Antigravity CLI an API key, most answers are outdated by six months. `agy` replaced Gemini CLI for individual accounts when Gemini CLI's free tier was cut off on June 18, 2026, and its authentication is different: by default it shares a Google sign-in with the Antigravity App and IDE extensions. Since late 2026, though, Google ships a documented **API key mode** for the CLI — and a second, less advertised switch that sends requests to any Gemini-compatible endpoint.

Here is the whole setup, checked against Google's Antigravity docs on **December 19, 2026** (CLI `1.5.30`, released December 12, 2026).

## What API key mode is (and is not)

Google's Authenticate page writes it plainly: *"Run Antigravity CLI with your own Gemini API key instead of a signed-in Google account. Model requests go directly to the Gemini API, and the CLI never establishes an account session."*

That makes it the right choice for three cases:

- Headless machines and CI runs where no browser is available for OAuth.
- SSH sessions where the browser redirect is awkward.
- People who want Gemini API per-token billing in Google AI Studio instead of spending an Antigravity plan quota.

Two caveats up front: it is **Gemini models only** (the key mode has no Claude/third-party partner models), and the CLI reads the key **only** from an environment variable. No `.env` files.

## Step 1 — set modelProvider to gemini

Create or edit `~/.gemini/antigravity-cli/settings.json`:

```json
{
  "modelProvider": "gemini"
}
```

This is the step everyone misses. Exports alone do nothing: Google's docs state that **only setting `GEMINI_API_KEY` on its own has no effect**, and the CLI will keep using account sign-in. `gemini` is the only accepted value.

## Step 2 — export GEMINI_API_KEY

```bash
export GEMINI_API_KEY="your-ai-studio-key"
```

Create the key in [Google AI Studio](https://aistudio.google.com/app/api-keys). Notes from the docs:

- The CLI reads `GEMINI_API_KEY`, **not** `GOOGLE_API_KEY`, and it does not load `.env` files.
- On Windows PowerShell: `$env:GEMINI_API_KEY = "your-key"`, or `setx GEMINI_API_KEY "your-key"` to persist.

Add the export to `~/.bashrc` or `~/.zshrc` if you want it to survive a new terminal.

## Step 3 — start agy and check the header

```bash
agy
```

The sign-in screen is skipped. Instead of your account email, the header shows `Gemini API key` (screenshot above). One behavior worth knowing: in this mode `/logout` does nothing, because there is no stored account session to clear.

To go back to account login later, delete `modelProvider` from `settings.json` and restart. Be careful about the inverse: **the CLI will not start if `modelProvider` is still `gemini` and the key variable is unset.**

## Point the CLI at a custom Gemini-compatible endpoint

The CLI also reads one more variable, which the docs describe as *"To send model requests to a different Gemini-compatible endpoint"*:

```bash
export GOOGLE_GEMINI_BASE_URL="https://your-endpoint.example.com"
```

That is the enterprise LLM proxy / gateway path, and it is CLI-only. Antigravity's docs explicitly say the desktop App has **no custom endpoint URL** and always talks to the public Gemini Developer API.

Two implementation details from gateway integrations (Google's CLI docs do not spell them out): pass the host only — no `/v1` or `/v1beta` suffix — because `agy` appends `/v1beta` itself, and the key travels in the `X-Goog-Api-Key` header. That is the same shape as the Gemini API, which is what makes a Gemini-compatible relay possible at all.

## Using it with a relay such as Poixe

The honest status after testing on December 19, 2026, without a live token on the test machine:

- Poixe's Gemini Content protocol lives at the same paths: `POST https://api.poixe.com/v1beta/models/gemini-4-hydrogen:generateContent` with header `x-goog-api-key`. With a deliberately invalid key, the endpoint answers **HTTP 400 "Incorrect API key provided."** from Poixe's own system layer — so the path exists and authenticates against Poixe keys, not Google keys.
- Streaming uses `:streamGenerateContent?alt=sse`, same as Google.
- However, `GET https://api.poixe.com/v1beta/models` returns **404 page not found** (checked December 19). Google's Gemini API supports that list endpoint; Poixe does not expose it on the Gemini protocol.

So try it with two lines, but expect the model picker to be the failure point rather than chat itself:

```bash
export GOOGLE_GEMINI_BASE_URL="https://api.poixe.com"
export GEMINI_API_KEY="sk-your-poixe-token"
```

If `agy` errors while listing models, fall back to something Poixe actually documents:

- **Gemini CLI** with the exact same two variables — [Poixe's Gemini CLI guide](https://docs.poixe.com/en/use-cases/code/gemini-cli) uses `GOOGLE_GEMINI_BASE_URL="https://api.poixe.com"` and `GEMINI_API_KEY`, and Gemini CLI's model list can be constrained locally.
- **Claude Code** or **Codex CLI** against Poixe's Anthropic / OpenAI endpoints if you just need a working agent with a relay key. Poixe lists 185 models on `/v1/models` as of December 19 (about 106 free), bills at 8 折 (official list × 0.8) with a $5 minimum top-up, and its Gemini models include `gemini-4-hydrogen`, `gemini-4-neon`, `gemini-3.8-flash` and `gemini-2.5-flash`.

## The desktop App's version is different

Antigravity App `2.38.0+` has its own "Bring your own Gemini API key" option:

1. Sign in with a **personal** Google account (Workspace / Gemini Enterprise accounts are not supported).
2. Open **Settings → Models → API Keys** (above Model Quota), paste a Google AI Studio key, press Enter.
3. Before deleting it later: delete the key and click **Relaunch**.

![Antigravity App Settings > Models > API Keys showing an active masked Gemini API key above the quota cards](../../../assets/images/blog/antigravity-cli-api-key-2.png)

*Antigravity App's API Keys section. The key takes precedence over the plan quota and has no on/off toggle — you delete it or replace it, then relaunch.*

Differences that bite people in practice: the App only routes **local conversations and commit message generation** through your key; cloud conversations, voice mode and non-model features still use your plan. While a key is active, partner models (Claude, OpenAI) disappear from local conversations until you delete it. And there is no automatic fallback — if the key runs out or gets revoked, requests just fail.

## Troubleshooting API key mode in the CLI

| Symptom | Cause | Fix |
|---|---|---|
| CLI exits at startup: `GEMINI_API_KEY` is not set | `modelProvider` is `gemini`, key missing from env | Export `GEMINI_API_KEY`, or remove `modelProvider` |
| CLI signs in normally and ignores your setting | `modelProvider` has a typo or another value | Only `gemini` works; fix spelling and restart |
| Key set via `GOOGLE_API_KEY` or a `.env` file has no effect | CLI reads only `GEMINI_API_KEY` from the environment | Export it in the shell or profile |
| Requests fail mid-session with a generic model error | Key is invalid, revoked, or lacks access to that model | The CLI only checks the key is non-empty at startup — it surfaces on the first message |

## Cost

In API key mode nothing is charged to an Antigravity plan: tokens bill at Gemini Developer API rates in Google AI Studio, and Google charges **$0 seat fees** for the API-key path. If you are comparing relays, Poixe prices the same Gemini models at 0.8× list with a $5 minimum top-up; example: `gemini-4-neon` is $3.00 / $15.00 official vs $2.40 / $12.00 on Poixe, and `gemini-3.8-flash` is $0.75 / $3.75 vs $0.60 / $3.00 (prices checked December 19, 2026).

## Sources

- [Antigravity Docs — Authenticate (Antigravity CLI → Using a Gemini API key)](https://antigravity.google/docs/install?tab=cli#using-a-gemini-api-key) (checked 2026-12-19)
- [Antigravity Docs — Gemini API (custom Gemini-compatible gateway, `GOOGLE_GEMINI_BASE_URL`)](https://antigravity.google/docs/gemini-api) (checked 2026-12-19)
- [Antigravity Docs — Choose a model (Bring your own Gemini API key, limitations)](https://antigravity.google/docs/models#bring-your-own-gemini-api-key) (checked 2026-12-19)
- [Antigravity Docs — Getting started (CLI install script)](https://antigravity.google/docs/getting-started?tab=cli), [releases.json](https://antigravity.google/api/releases.json) (CLI 1.5.30, 2026-12-12)
- [Antigravity pricing](https://antigravity.google/pricing) ($0 seat fees on the API-key tab)
- [Poixe Docs — Google Gemini Content protocol](https://docs.poixe.com/en/api-reference/text-api/google-gemini-content/overview), [Poixe Docs — Gemini CLI](https://docs.poixe.com/en/use-cases/code/gemini-cli), [Poixe models](https://api.poixe.com/v1/models), [Poixe pricing](https://poixe.com/pricing) (checked 2026-12-19)
- Related on this blog: [Gemini CLI free tier is gone](/blog/posts/en/gemini-cli-free-tier-2026/), [Gemini CLI + Poixe AI setup](/blog/posts/en/gemini-cli-poixe-ai-setup/)
