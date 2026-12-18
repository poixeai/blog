---
title: "Qwen Code API key: settings.json, a custom OpenAI-compatible relay, and the free quota that's gone (2026)"
pubDatetime: 2026-12-18T23:10:00Z
modDatetime: 2026-12-18T23:10:00Z
description: "Qwen Code's free Qwen OAuth quota is gone: sign-in now needs a chat.qwen.ai Plus or Pro plan. Here are the five auth routes, the one-file ~/.qwen/settings.json that points qwen at an OpenAI-compatible relay like Poixe AI, model IDs and prices, plus 401, 404 and stuck-auth fixes."
tags: [qwen-code, qwen, api-key, cli, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/qwen-code-api-key-cover.jpg"
---

![Official Qwen Code artwork: one coding agent across terminal, desktop and web, chat, and editor](../../../assets/images/blog/qwen-code-api-key-cover.jpg)

*Official Qwen Code banner from the project README, captured 2026-12-19: the same agent in the terminal, desktop/web app, chat channels and editors.*

Qwen Code is Alibaba's open-source coding agent for the terminal — run `qwen` in a project and it reads files, plans, edits and calls tools. The project also ships a desktop app, a web shell (`qwen serve`) and VS Code, Zed and JetBrains integrations. The latest release is **v0.30.6** (December 17, 2026).

Search "Qwen Code API key" and most guides skip the part that changed: the old free Qwen OAuth allowance is gone. As of the docs updated December 12, 2026, Qwen OAuth sign-in **requires a Plus or Pro subscription** from chat.qwen.ai, and the project's issue tracker still has an open report about the sign-in menu offering the discontinued free tier. If you want to pay per token instead, you bring a QwenCloud key, a Model Studio key — or any OpenAI-compatible key, which is where a relay fits in.

## Five ways to authenticate Qwen Code

The first-run screen or `/auth` inside a session offers five top-level options:

| Option | What you need | How you're billed |
|---|---|---|
| Qwen Account with Subscription | Qwen account with a chat.qwen.ai Plus or Pro plan | Your subscription |
| QwenCloud | Token Plan key (`sk-sp-…`) or Standard API key; pick China (千问AI平台) or International on purpose | Monthly credits or pay-as-you-go |
| Alibaba ModelStudio | Coding Plan (weekly quota), Token Plan, or a Standard API key | Plan or per token |
| Third-party providers | Built-in list: DeepSeek, Grok, MiniMax, Z.AI, Kimi, Idealab, ModelScope, OpenRouter, Requesty | That provider's rates |
| Custom Provider | Any OpenAI-, Anthropic- or Gemini-compatible base URL + key | That provider's rates |

The first four are Qwen's own billing lanes. The fifth is how you connect a relay, a local server or a proxy.

## The one-file setup: ~/.qwen/settings.json

Everything can be configured in a single file, so `qwen` starts without any `/auth` prompts. This example points Qwen Code at [Poixe AI](https://poixe.com/pricing), which serves 185 models on an OpenAI-compatible API at 20% off official list prices (8.0 折):

```json
{
  "modelProviders": {
    "openai": [
      {
        "id": "qwen3-coder-480b-a35b-instruct",
        "name": "Qwen3 Coder 480B (Poixe)",
        "baseUrl": "https://api.poixe.com/v1",
        "description": "Qwen3 Coder via Poixe AI",
        "envKey": "OPENAI_API_KEY"
      }
    ]
  },
  "env": {
    "OPENAI_API_KEY": "sk-your-poixe-key"
  },
  "security": {
    "auth": {
      "selectedType": "openai"
    }
  },
  "model": {
    "name": "qwen3-coder-480b-a35b-instruct"
  }
}
```

Four fields matter: `modelProviders` declares models per protocol (`openai`, `anthropic`, `gemini`); `envKey` names the environment variable that holds the key; `security.auth.selectedType` says which protocol to use on startup; and `model.name` must match one of the `id` values. Each model entry accepts `id` (required), `name`, `baseUrl`, `envKey`, `wireApi` (`chat-completions` or `responses`) and `generationConfig`.

You can mix protocols in the same file. For Anthropic-protocol models through Poixe, add an `anthropic` entry with `baseUrl` set to `https://api.poixe.com` — the Anthropic Messages base URL takes **no** `/v1`.

![Qwen Code terminal interface showing the /auth "Connect a Provider" menu](../../../assets/images/blog/qwen-code-api-key-2.jpg)

*The `/auth` provider menu in Qwen Code (official screenshot): ModelStudio, third-party providers, or a custom provider.*

## Interactive setup and the removed `qwen auth` command

Choose `/auth` → **Custom Provider** and Qwen Code asks for the base URL and key, then fetches the endpoint's model IDs — a 5-second authenticated request with no redirect following. If the endpoint can't list models, type the IDs manually. Setting `security.auth.selectedType` by hand skips this and installs no capability hints, so the interactive route is still the one that knows things like reasoning-effort ladders.

Inside a session, `/model` switches between configured models, and `qwen --model "qwen3-coder-480b-a35b-instruct"` picks one per terminal. Two housekeeping changes catch people out: the standalone `qwen auth` CLI command was **removed** (use `/auth` and `/doctor`), and a failed interactive login can leave `security.auth.selectedType` saved, making the UI hang on the next start — delete that field and restart.

## Environment variables, highest to lowest

The docs' priority order:

| Priority | Source | Notes |
|---|---|---|
| 1 | CLI flags (`--openai-api-key`) | Always wins |
| 2 | Shell `export` | Overrides `.env` and `settings.json` → `env` |
| 3 | `.env` file | Auto-loads the first one found: `.qwen/.env`, `.env`, then `~/.qwen/.env`, `~/.env` |
| 4 | `settings.json` → `env` | Fallback only; stored in plain text |

For the OpenAI-compatible protocol the defaults are `OPENAI_API_KEY`, `OPENAI_BASE_URL`, `OPENAI_MODEL`, and `OPENAI_WIRE_API=responses` switches to the Responses API — useful because Poixe supports Chat Completions, Responses and Anthropic Messages on the same key.

## Which models to run, and what they cost

Prices from Poixe's public price feed on December 19, 2026, USD per 1M tokens, official list first and the 8.0 折 figure second:

| Model ID | List in / out | Poixe (8.0 折) in / out |
|---|---|---|
| qwen3-coder-480b-a35b-instruct | $0.82 / $3.28 | $0.66 / $2.62 |
| qwen3-235b-a22b-instruct-2507 | $0.27 / $1.10 | $0.22 / $0.88 |
| qwen-plus-latest | $0.11 / $0.27 | $0.09 / $0.22 |
| qwen-turbo | $0.04 / $0.08 | $0.03 / $0.06 |
| claude-sonnet-5 | $3.00 / $15.00 | $2.40 / $12.00 |

Poixe also has an approximate free tier of 106 models (its free page says coverage is over 57%; free chat models take a `:free` suffix), a $5 minimum top-up, and a 120-second request timeout. Check `GET https://api.poixe.com/v1/models` before hardcoding an ID.

## "Not working" fixes

| Symptom | Cause | Fix |
|---|---|---|
| 401 authentication error | The variable named by `envKey` is empty, or a shell export overrides the file | `echo $OPENAI_API_KEY`; pass `--openai-api-key` to test |
| 404 or "model not found" | `baseUrl` missing `/v1`, or wrong model ID | Use `https://api.poixe.com/v1` for OpenAI protocol |
| Auth screen hangs on startup | A failed login left `security.auth.selectedType` behind | Remove the field from `settings.json` and restart |
| `qwen auth` is not a command | The CLI command was removed | Use `/auth` inside a session; `/doctor` checks current auth |
| TLS errors on a corporate network | A proxy intercepts TLS | `NODE_EXTRA_CA_CERTS=/path/ca.crt`, or `qwen --proxy <url>` |
| Something breaks after adding extensions | A hook, skill or MCP server | Start with `qwen --safe-mode` to isolate it |

## Sources

- Qwen Code authentication guide: https://qwenlm.github.io/qwen-code-docs/en/users/configuration/auth/ (updated 2026-12-12, accessed 2026-12-19)
- Qwen Code troubleshooting: https://qwenlm.github.io/qwen-code-docs/en/users/support/troubleshooting/ (accessed 2026-12-19)
- Qwen Code README and releases: https://github.com/QwenLM/qwen-code and https://api.github.com/repos/QwenLM/qwen-code/releases (v0.30.6, 2026-12-17)
- Discontinued free OAuth tier report: https://github.com/QwenLM/qwen-code/issues/17505
- QwenCloud and Alibaba ModelStudio endpoints: Qwen Code auth guide, QwenCloud section (accessed 2026-12-19)
- Poixe AI model list, pricing feed and free tier: https://api.poixe.com/v1/models, https://backend.poixe.com/api/tool/price_v2, https://poixe.com/products/free (checked 2026-12-19)
