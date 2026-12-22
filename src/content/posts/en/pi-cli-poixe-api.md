---
title: "Pi CLI API key and custom endpoint: models.json setup for an OpenAI-compatible gateway (December 2026)"
pubDatetime: 2026-12-22T14:10:00Z
modDatetime: 2026-12-22T14:10:00Z
description: "Pi CLI ships with dozens of providers but not every relay, so you add one in ~/.pi/agent/models.json. Here is the working config for an OpenAI-compatible gateway (baseUrl, api, apiKey with $ENV interpolation, model list), how Pi's credential precedence works, a price table for nine models at Poixe AI's 20% off list, and the pitfalls: unknown model IDs, catalog overrides, compat flags and auth.json."
tags: [pi, api-gateway, models-json, api-key, claude-code]
draft: false
ogImage: "../../../assets/images/blog/pi-cli-poixe-api-cover.png"
---

![GitHub repository page for earendil-works/pi: 128.3k stars, MIT license, v1.11.0 release](../../../assets/images/blog/pi-cli-poixe-api-cover.png)

*`github.com/earendil-works/pi`, screenshot taken 22 December 2026: 128.3k stars, MIT, latest release v1.11.0.*

Pi CLI is the terminal coding agent from Earendil — a deliberately small harness (four tools, system prompt plus tool definitions under 1,000 tokens, per Earendil's own write-up) that has picked up 128.3k GitHub stars and is used by Shopify, Cloudflare, DeepSeek and others. It is model-agnostic, but **it does not ship an entry for every gateway**. If you want it to talk to an OpenAI- or Anthropic-compatible relay, you add a provider in `models.json`.

This is the setup for **Pi CLI → Poixe AI** (or any OpenAI-compatible endpoint), with the price table you'll need to sanity-check the bill.

## Install, and where the files live

```bash
curl -fsSL https://pi.dev/install.sh | sh     # macOS / Linux
npm install -g --ignore-scripts @earendil-works/pi-coding-agent   # needs Node 22.19+
pi --version
```

Configuration lives in the **agent directory**, `~/.pi/agent` by default (override with `PI_CODING_AGENT_DIR`):

| File | What it holds |
|---|---|
| `settings.json` | preferences, defaults, resource paths |
| `models.json` | custom endpoints, models, overrides |
| `auth.json` | keys and OAuth credentials saved by `/login` |

## The models.json file

Add a provider whose `api` is `"openai-completions"` and whose `baseUrl` is the gateway's `/v1` root:

```json
{
  "$schema": "https://pi.dev/schemas/models.schema.json",
  "providers": {
    "poixe": {
      "baseUrl": "https://api.poixe.com/v1",
      "api": "openai-completions",
      "apiKey": "$POIXE_API_KEY",
      "models": [
        { "id": "claude-sonnet-5-6" },
        { "id": "claude-opus-5-6" },
        { "id": "gpt-6.3-astra" },
        { "id": "deepseek-v4-flash" },
        { "id": "gemini-helium" }
      ]
    }
  }
}
```

![Pi documentation section "Configure a compatible endpoint" with the models.json example](../../../assets/images/blog/pi-cli-poixe-api-2.png)

*From the Pi docs, "Choose a Model → Configure a compatible endpoint" (docs.pi.dev/latest/models, last updated 15 Dec 2026).*

Then:

```bash
export POIXE_API_KEY=sk-...        # never commit this
pi --model poixe/claude-sonnet-5-6
```

Inside Pi, `/model` searches the catalog, and **opening `/model` reloads `models.json`** — no restart needed. `pi --provider poixe --model sonnet` restricts lookup to one provider; `--api-key` is a one-off key override. `apiKey` and `headers` values accept `$NAME`, `${NAME}`, a literal, or a leading `!command`.

Which credential wins: runtime `--api-key` → `auth.json` (from `/login`) → `apiKey` in `models.json` → the provider's environment variable. That is worth knowing when a key seems ignored.

## Prices at 8 折, with a monthly sanity check

Poixe prices nine of these models at 20% off list (`level_config 2000: 0.8`). Values are USD per million tokens, input / cache read / output, pulled from the pricing API on **22 Dec 2026**. Poixe's `/v1/models` listed **188 IDs** that day; top-up starts at **$5**.

| Model | Model ID | List (in/cache/out) | Poixe 8折 | Monthly* |
|---|---|---|---|---|
| Claude Opus 5.6 | `claude-opus-5-6` | 4.00 / 0.20 / 20.00 | 3.20 / 0.16 / 16.00 | $61.92 |
| Claude Sonnet 5.6 | `claude-sonnet-5-6` | 2.00 / 0.10 / 10.00 | 1.60 / 0.08 / 8.00 | $30.96 |
| Claude Fable 5.2 | `claude-fable-5-2` | 8.00 / 0.20 / 40.00 | 6.40 / 0.16 / 32.00 | $119.52 |
| GPT-6.3 Astra | `gpt-6.3-astra` | 8.00 / 0.40 / 40.00 | 6.40 / 0.32 / 32.00 | $123.84 |
| Kimi K3 | `kimi-k3` | 2.94 / 0.29 / 14.71 | 2.35 / 0.23 / 11.77 | $48.62 |
| Gemini Helium | `gemini-helium` | 1.50 / 0.075 / 7.50 | 1.20 / 0.06 / 6.00 | $23.22 |
| DeepSeek V4 Pro | `deepseek-v4-pro` | 1.34 / 0.045 / 4.03 | 1.07 / 0.04 / 3.22 | $13.86 |
| DeepSeek V4.1 Flash | `deepseek-v4-flash` | 0.30 / 0.006 / 1.19 | 0.24 / 0.005 / 0.96 | $3.71 |
| Qwen3-Coder 480B | `qwen3-coder-480b-a35b-instruct` | 0.82 / 0 / 3.28 | 0.66 / 0 / 2.62 | $9.84 |

\*Assumption, not a quote: 30M input tokens per month with 90% cache hits, plus 3M output tokens. Change the mix and the ranking shifts — output tokens cost 8–20× input on the top models.

## Optional: the other wire protocol

Poixe also exposes an Anthropic Messages endpoint at `https://api.poixe.com` (**no `/v1`**), and Pi lists `"anthropic-messages"` among its `api` values. Model IDs are identical on both wires; whether the Anthropic-native route buys you anything over `openai-completions` is worth testing before you rely on it — we didn't benchmark that combination here, so treat the OpenAI-compatible config above as the known path.

## Pitfalls

1. **Model IDs are not validated by Pi.** A typo in `id` becomes a 404/400 from the gateway, not a config error. Copy IDs from `curl https://api.poixe.com/v1/models`.
2. **Overriding a built-in provider is not the same as adding one.** `{"anthropic": {"baseUrl": "..."}}` re-points Anthropic but keeps Anthropic's model list and auth; a separate provider key (like `poixe` above) keeps the gateway explicit.
3. **Don't flip `compat` flags blindly.** The docs are blunt: "Compatibility settings should describe verified differences in the endpoint's request or response behavior. Do not enable them based only on an endpoint advertising OpenAI or Anthropic compatibility."
4. **`cost` is for display, and it is optional.** If you add it, all four fields (`input`, `output`, `cacheRead`, `cacheWrite`) are required — don't guess them; the table above gives the first three.
5. **Reasoning models may need `thinkingFormat`.** DeepSeek-style `thinking.type` and OpenRouter-style `reasoning.effort` differ; `thinkingFormat` (or `thinkingLevelMap`) tells Pi what to send.
6. **Pi is not Claude Code.** It ships no sub-agents or plan mode by default; you add those as extensions. That minimalism is also why the same model cost about half as much on Pi as on Claude Code in the study TechCrunch cited.

## Sources

- Pi docs "Choose a Model", "Configuration", "Models Configuration", "Command Line": https://docs.pi.dev/latest/models · https://docs.pi.dev/latest/configuration · https://docs.pi.dev/latest/models-configuration · https://docs.pi.dev/latest/cli
- Pi repository and README (MIT, 128.3k stars — Github API, 22 Dec 2026): https://github.com/earendil-works/pi · https://api.github.com/repos/earendil-works/pi
- Earendil, "Pi, Minimal and Performant" (4 Aug 2026): https://earendil.com/posts/pi-autoresearch-and-databricks/
- TechCrunch, "Earendil releases Pi Roam" (21 Dec 2026): https://techcrunch.com/2026/12/21/earendil-releases-pi-roam-an-open-source-agentic-operating-system/
- Poixe AI pricing and models: https://api.poixe.com/v1/models · https://backend.poixe.com/api/tool/price_v2 · https://poixe.com/pricing · https://docs.poixe.com
