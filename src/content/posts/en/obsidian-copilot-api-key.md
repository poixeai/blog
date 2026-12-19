---
title: "Obsidian Copilot API key: add Poixe AI as a custom provider (186 models, 2026)"
pubDatetime: 2026-12-19T21:10:00Z
modDatetime: 2026-12-19T21:10:00Z
description: "Obsidian Copilot API key setup for V4: Settings → Copilot → BYOK → Add a custom provider, Base URL https://api.poixe.com/v1, model IDs from /v1/models, the Enable CORS switch, and which tabs the key does not cover. Checked 2026-12-20."
tags: [obsidian, copilot, byok, api-key, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/obsidian-copilot-api-key-cover.png"
---

![logancyang/obsidian-copilot repository page on GitHub](../../../assets/images/blog/obsidian-copilot-api-key-cover.png)

*The plugin repo on GitHub, screenshot 2026-12-20: AGPL-3.0, 8.1k stars, latest release 4.2.0.*

Copilot for Obsidian is the plugin people install when they want an AI panel inside their vault. Version 4 changed what it is: the main view, Copilot Chat, now runs one of three coding agents — OpenCode, Claude Code or Codex — against your notes, while the old chat box survives as Quick Chat and Quick Ask.

If you hold a relay key, the part worth reading is **BYOK**. Under Settings → Copilot → BYOK the plugin accepts any OpenAI-compatible endpoint, which means an Obsidian Copilot API key can simply be one Poixe AI key: 186 models behind one base URL, official list price at 20% off, $5 minimum top-up, and roughly 106 models that run free. This is what we checked on December 20, 2026 against Copilot V4 (4.2.0).

## Which model sources Copilot V4 accepts

Copilot pulls models from four places, and they do not mix. From the docs:

| Model source | Quick Chat | Copilot Chat |
|---|---|---|
| Copilot-hosted models (license) | Yes | OpenCode |
| Your API key or endpoint (BYOK) | Yes | OpenCode, when the provider is shown there |
| Models reported by OpenCode | No | OpenCode |
| Claude Code account | No | Claude |
| Codex account | No | Codex |

Two consequences matter before you paste a key:

- BYOK models show up in Quick Chat on desktop and mobile. In Copilot Chat they only reach the **OpenCode** agent; the Claude and Codex tabs read their own CLI logins and ignore BYOK.
- "Adding a key does not change the models supplied by Claude Code or Codex," the docs say. If you want Poixe under the Claude tab, point the Claude Code CLI at Poixe and Copilot inherits it (below).

## Add Poixe AI as a custom provider

![Copilot docs, Bring your own key (BYOK) section](../../../assets/images/blog/obsidian-copilot-api-key-2.png)

*Copilot's docs: the five BYOK steps, the status badges, and where each model list is curated. Screenshot 2026-12-20.*

1. Open **Settings → Copilot → BYOK**.
2. Click **Add a provider**, then choose **Add a custom provider** at the bottom — not Ollama or LM Studio, which are Self-host presets.
3. Fill the dialog:

| Field | Value for Poixe AI |
|---|---|
| Display name | `Poixe AI` |
| API key | your Poixe key (`sk-...`) |
| Base URL | `https://api.poixe.com/v1` |
| Enable CORS | leave off first; see the CORS section |
| Model ID | an exact id from `https://api.poixe.com/v1/models`, e.g. `gpt-6.3-astra`, `claude-opus-5-5`, `kimi-k3` |

4. Click **Test**. The badge should read **Verified**.
5. Tick the models you want, then **Save**.

The base URL is where most setups break. It stops at `/v1`: no trailing slash, and never `/chat/completions`, because Copilot appends the path itself. A wrong base URL usually shows up as an empty model list rather than an auth error. Copilot discovers models from the endpoint's `/v1/models` response (Poixe answers with 186 ids on Dec 20), and you can always type an ID by hand.

Free chat models on Poixe take a `:free` suffix in the model field, for example `claude-3-5-haiku-20241022:free`. Add that exact string as a model ID and Quick Chat can run on the free bucket; the quotas are per-day and the free list is meant for testing, not production.

## CORS: what api.poixe.com returns from Obsidian

The docs mention an **Enable CORS** switch and warn that responses then arrive after completion instead of streaming. We checked what Poixe answers for Obsidian's desktop origin on December 20, 2026:

| Request | Response |
|---|---|
| `OPTIONS /v1/chat/completions`, `Origin: app://obsidian.md` | `204`, `access-control-allow-origin: app://obsidian.md`, allows `authorization,content-type` |
| Same with `Origin: https://example.com` | `204`, `access-control-allow-origin: https://example.com` |
| `POST` with an `Origin` header and no key | `400` JSON that still carries `access-control-allow-origin` |

Poixe echoes the caller's origin on preflight instead of keeping an allowlist, so the switch can stay off and streaming should work as-is. Turn Enable CORS on only if **Test** passes but Quick Chat returns nothing; the trade-off is that replies arrive in one piece.

## Claude Code and Codex tabs still use their own logins

To make the Copilot Chat **Claude** agent bill a Poixe key, configure the Claude Code CLI itself — `/status` inside the CLI should show the base URL and credential. Put this under `env` in `~/.claude/settings.json`, or export it:

```bash
export ANTHROPIC_BASE_URL="https://api.poixe.com"   # no /v1 for Messages
export ANTHROPIC_API_KEY="sk-..."
```

Copilot then inherits the CLI's auth and model list under **Basic → Agents → Claude**. Codex works the same way through `base_url = "https://api.poixe.com/v1"` in its `config.toml`. One key covers both.

## Where the key is stored

Provider keys go into this device's **Obsidian Keychain**, not the vault's `data.json`. The docs are explicit about it, because a synced vault would otherwise carry your key to every machine. Sync the vault and the credential stays behind. To remove a key, delete the provider under BYOK.

## Troubleshooting

| Symptom | Likely cause |
|---|---|
| Model list empty, Test fails | Base URL missing `/v1`, has a trailing slash, or includes `/chat/completions` |
| **Invalid key** | Key truncated on paste |
| **Check failed** | Network or rate limit; hover the badge, reopen BYOK to retry |
| Verified, but Quick Chat sends nothing | Turn on **Enable CORS** in the provider dialog |
| Model missing from the OpenCode list | OpenCode can't route that provider; use it in Quick Chat |
| Claude or Codex tab ignores the key | Those agents use their CLI accounts, not BYOK |

## Sources

- [Copilot for Obsidian — Model Sources and BYOK](https://docs.obsidiancopilot.com/llm-providers) (five BYOK steps, `/v1/models` discovery, Enable CORS note, Claude/Codex accounts; checked 2026-12-20)
- [Copilot for Obsidian — Settings](https://docs.obsidiancopilot.com/settings) (BYOK field table, Keychain storage, "a custom OpenAI-compatible provider must have a Base URL"; checked 2026-12-20)
- [logancyang/obsidian-copilot on GitHub](https://github.com/logancyang/obsidian-copilot) (AGPL-3.0, 8.1k stars, release 4.2.0; README FAQ on free use and mobile; screenshot 2026-12-20)
- [Poixe AI models](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing) (186 models, ×0.8, $5 minimum; checked 2026-12-20); [free models](https://poixe.com/products/free) (~106 models, 57%+ of the catalogue; checked 2026-12-17)
- Related on this blog: [Poixe Base URL guide](/blog/posts/en/poixe-base-url-guide/), [Claude Code API key env vars](/blog/posts/en/claude-code-api-key-env-var/), [Codex CLI API key setup](/blog/posts/en/codex-cli-api-key-setup/), [Warp custom inference endpoint](/blog/posts/en/warp-custom-inference-endpoint/)
