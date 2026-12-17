---
title: "Aider + Poixe AI: OPENAI_API_BASE, the openai/ model prefix and unknown-model warnings (2026)"
pubDatetime: 2026-12-17T02:05:00Z
modDatetime: 2026-12-17T02:05:00Z
description: "Aider talks to any OpenAI-compatible endpoint with two env vars and an openai/ model prefix. Working config for Poixe AI, .aider.conf.yml, weak model, prompt caching and the 120-second timeout."
tags: [aider, coding-agents, api-gateway, tutorial]
draft: false
ogImage: "../../../assets/images/blog/aider-poixe-cover.png"
---

![Aider documentation: OpenAI compatible APIs](../../../assets/images/blog/aider-poixe-cover.png)

*Aider's OpenAI compatible APIs page (captured 2026-12-17): two environment variables, then `aider --model openai/<model-name>`.*

Aider is the old-school option in a field of agentic IDEs: a terminal pair programmer that edits files in your git repo and commits for you. It still has the simplest bring-your-own-endpoint story of any coding agent — no config schema, no login flow, two environment variables — which also makes it the one people misconfigure.

Here is what a working Aider + Poixe AI setup looks like, what Aider does *not* know about the endpoint, and the two flags that matter when the endpoint is a relay.

## Two variables and a prefix

```bash
python -m pip install aider-install
aider-install

export OPENAI_API_BASE=https://api.poixe.com/v1
export OPENAI_API_KEY=$POIXE_API_KEY

cd /path/to/your/repo
aider --model openai/claude-sonnet-5-5
```

On Windows use `setx OPENAI_API_BASE ...` and `setx OPENAI_API_KEY ...`, then restart the shell.

Three things in that block are easy to get wrong:

- **The `/v1` is required.** Aider (via LiteLLM) appends `/chat/completions` to the base. That is the opposite of Claude Code's Anthropic route, which takes `https://api.poixe.com` without `/v1`.
- **The `openai/` prefix is a routing marker, not part of the model name.** It tells LiteLLM to call the `/chat/completions` endpoint at your base URL. Drop it and Aider tries to resolve the model as a native provider.
- **Use the exact model ID from the endpoint.** Poixe writes Claude as `claude-sonnet-5-5`, not `anthropic/claude-sonnet-5.5`.

## Put it in .aider.conf.yml or .env

Aider reads `.aider.conf.yml` (home directory, repo root, current directory, in that order — last one wins) and `.env` files from the same locations.

```yaml
# .aider.conf.yml
model: openai/claude-sonnet-5-5
openai-api-base: https://api.poixe.com/v1
weak-model: openai/claude-haiku-5-5
cache-prompts: true
timeout: 120
```

| Setting | What it does | Why you care on a relay |
|---|---|---|
| `weak-model` | Model for commit messages and chat summarisation | Defaults to the main model; point it at a cheap one so housekeeping does not bill Sonnet tokens |
| `cache-prompts` | Marks cacheable prompt prefixes | Poixe keeps Claude Code-style cache affinity; caching cuts input price on long sessions (cached input is billed at a fraction of list) |
| `timeout` | API timeout in seconds | Poixe's main domain drops requests at 120 seconds through Cloudflare; a shorter timeout surfaces it as an error instead of a hang |
| `model-metadata-file` | Context window and cost per model | Without it, Aider's token/cost display for unknown models is guesswork |
| `check-model-accepts-settings` | Refuses to send unsupported parameters | Stops 400s on models that do not take reasoning or edit-format settings |

One quirk from Aider's own sample config: only OpenAI and Anthropic API keys can go in the YAML file. Anything else belongs in `.env`.

## Your endpoint has 186 models; Aider does not know that

Aider does not call `/v1/models`. `aider --list-models claude` lists the model catalogue bundled with LiteLLM, not what your endpoint serves — so do not read a missing entry as "not supported". Pull the real list yourself:

```bash
curl -s https://api.poixe.com/v1/models | grep -o '"id":"[^"]*"' | grep -i claude
```

As checked on 2026-12-17 that endpoint returns 186 models. Useful ones for Aider: `claude-sonnet-5-5` and `claude-opus-5-5` for main work, `claude-haiku-5-5` for commits, `gpt-6.3-astra` or `deepseek-flash` for cheaper passes, `kimi-k2.7-code` for code-heavy edits. 106 of the 186 are free models, marked with a `:free` suffix.

## The "unknown model" warning is a cost warning

![Aider-AI/aider on GitHub: 50.5k stars, v0.86.0](../../../assets/images/blog/aider-poixe-github.png)

*Aider's repository (captured 2026-12-17): 50.5k stars, 13,138 commits, latest release v0.86.0 — the last commit is about seven months old, so budget for a quiet project.*

Because Aider knows none of these IDs, it warns that the model is not recognised and falls back to defaults. That is not fatal, but two numbers go wrong: the context window it assumes and the per-token cost it prints. If you use a long-context model, or you want a trustworthy `$` figure after a session, declare them:

```json
// .aider.model.metadata.json
{
  "openai/claude-sonnet-5-5": {
    "max_input_tokens": 1000000,
    "max_output_tokens": 64000,
    "input_cost_per_token": 0.0000016,
    "output_cost_per_token": 0.000008
  }
}
```

Fill the window and output limits from the vendor's current model page — they are the fields Aider cannot guess. The rates above are Poixe's 8.0 折 price for Sonnet 5.5 ($1.60 in / $8.00 out per million, against an official list price of $2 / $10). For behaviour settings such as edit format, `.aider.model.settings.yml` is the file, and `--check-model-accepts-settings` will tell you when the endpoint rejects a parameter.

## What it costs

| Model | Official list (in / out, 1M) | On Poixe (8.0 折) |
|---|---|---|
| claude-sonnet-5-5 | $2.00 / $10.00 | $1.60 / $8.00 |
| claude-haiku-5-5 (≤100K prompt) | $0.10 / $0.50 | $0.08 / $0.40 |
| gpt-6.3-astra | $8.00 / $40.00 | $6.40 / $32.00 |

Haiku 5.5 is tiered: prompts above 100K tokens bill $0.50 in / $2.50 out at list, $0.40 / $2.00 on Poixe.

Top-up starts at $5, and the same key covers all 186 models. Aider's prompt cache actually works here: on an 8-file editing session most of the input is a repeated prefix, and cached input is billed at a discount rather than full rate.

## Quick troubleshooting

| Symptom | Likely cause |
|---|---|
| `AuthenticationError` / 401 | `OPENAI_API_KEY` not exported in the shell running Aider, or you exported it after the config loads |
| 404 on every request | Base URL missing `/v1`, or you left the `openai/` prefix off the model |
| `model not found` | Model ID copied with a provider namespace; use `claude-sonnet-5-5` style IDs |
| Works for a minute, then dies | You hit Poixe's 120-second Cloudflare timeout on the main domain; switch to the direct or backup endpoint from the docs |
| Stars help but no repo map | Context too large for the model's real window; set `model-metadata-file` or lower `map-tokens` |

## TL;DR

| Question | Answer |
|---|---|
| Base URL | `https://api.poixe.com/v1` (with `/v1`) |
| Model syntax | `openai/claude-sonnet-5-5` |
| Config | `.aider.conf.yml` or `.env`; token list via `curl .../v1/models` |
| Unknown-model warning | Cosmetic until you care about context size or cost; fix with `.aider.model.metadata.json` |
| Budget | 8.0 折 of list, $5 minimum top-up, 106 free models |

## Sources

- Aider — OpenAI compatible APIs (install, `OPENAI_API_BASE`, `openai/` prefix): https://aider.chat/docs/llms/openai-compat.html
- Aider — YAML config file: https://aider.chat/docs/config/aider_conf.html
- Aider — Options reference (`--weak-model`, `--timeout`, `--cache-prompts`, `--model-metadata-file`, `--check-model-accepts-settings`): https://aider.chat/docs/config/options
- Aider — Model warnings: https://aider.chat/docs/llms/warnings.html
- Aider on GitHub (50.5k stars, v0.86.0, checked 2026-12-17): https://github.com/Aider-AI/aider
- Poixe AI — Base URL and 120-second timeout: https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe AI pricing (8.0 折, $5 minimum) and free models: https://poixe.com/pricing · https://poixe.com/products/free
- Model list (186 models, checked 2026-12-17): https://api.poixe.com/v1/models
