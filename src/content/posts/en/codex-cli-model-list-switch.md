---
title: "Codex CLI model list and switch: /model, -m, config.toml and custom providers (December 2026)"
pubDatetime: 2026-12-28T08:15:00Z
modDatetime: 2026-12-28T08:15:00Z
description: "How to see the Codex CLI model list (codex debug models), switch models mid-session with /model, set a default in config.toml, pass -m to codex exec, and why a relay returns 'not allowed for provider default under relay format openai_responses'. Tested on Codex CLI 0.180.0."
tags: [codex-cli, coding-agents, configuration, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-model-list-switch-cover.png"
---

![Codex CLI docs: set the active model with /model](../../../assets/images/blog/codex-cli-model-list-switch-cover.png)

*OpenAI's Codex developer-commands reference, "Set the active model with /model". Screenshot: learn.chatgpt.com, 2026-12-28.*

Codex CLI can be told which model to use in four different places — a flag, a slash command, `config.toml`, and the model catalog the binary ships with — and they override each other in ways that are easy to get wrong. Here is how each one works on **0.180.0**, what the picker actually shows, and what happens when the provider on the other end is a relay rather than OpenAI.

## How to see the Codex CLI model list

The picker in the terminal is not the full list. To print the model catalog the CLI is really using, run:

```bash
codex debug models --bundled
```

That dumps JSON. `--bundled` shows only the catalog baked into the current binary, without refreshing from OpenAI's remote model endpoint; drop the flag to see what the remote refresh adds for your account. On 0.180.0 the bundled catalog had **15 entries, 12 of them visible** in the picker:

| Model ID | Context | Default effort | Reasoning levels |
|---|---|---|---|
| `gpt-6.3-astra` | 272k | low | low → ultra, plus `persistent` |
| `gpt-6.2-sol` | 500k | low | low, medium, high, xhigh, max, ultra |
| `gpt-6.2-astra` | 272k | low | low → ultra |
| `gpt-6-astra` | 272k | low | low → ultra |
| `gpt-6.1-sol` | 500k | low | low → ultra |
| `gpt-6.1-terra` | 500k | low | low → ultra |
| `gpt-6-sol` | 272k | medium | low → ultra |
| `gpt-6-luna` | 272k | medium | low → max |
| `gpt-5.6-sol` | 272k | low | low → ultra |
| `gpt-5.6-terra` | 272k | medium | low → ultra |
| `gpt-5.6-luna` | 272k | medium | low → max |
| `gpt-5.5` | 272k | medium | low → xhigh |

Three more entries are in the file but hidden from the picker: `gpt-daybreak-blue-latest`, `gpt-daybreak-red-latest` (cyber/Daybreak access) and `codex-auto-review` (the reviewer behind `/review` auto-approval). Your account and workspace can add or remove models, which is why the official docs point at [model availability by plan](https://learn.chatgpt.com/docs/pricing#feature-availability).

## Switching models inside a session

Type `/model` in the composer and pick from the list. The same command takes arguments:

```text
/model gpt-6.3-astra --reasoning=high
/model --reasoning=xhigh
```

The second form keeps the current model and only changes its effort — handy when a debugging task suddenly needs more thinking. Run `/status` afterwards to confirm the active model and effort. `/fast` toggles a Fast service tier where the catalog advertises one (the picker hides `/fast` for models that don't), and `/presets` stores a model + permissions combination under a number so you can recall it.

## Setting a model for one run

For non-interactive work, pass the flag:

```bash
codex -m gpt-6.2-sol "summarise this diff"
codex exec -m gpt-6.2-sol --effort high --json "run lint and propose fixes"
```

`-m` / `--model` works on the TUI and on `codex exec`; `--effort` is separate. `codex resume` also accepts model overrides, so you can continue an old thread on a newer model. `-p/--profile <name>` layers `$CODEX_HOME/<name>.config.toml` on top of your base config — the clean way to keep a "cheap model for refactors, frontier model for debugging" pair. One small 0.180.0 annoyance: `-c/--config` is now marked deprecated in `codex --help`, and the output tells you to prefer dedicated flags or `config.toml`.

## Setting the default model in config.toml

![Codex config docs: Default model section with model = "gpt-6.1-sol"](../../../assets/images/blog/codex-cli-model-list-switch-2.png)

*The config basics page: the default model is a single `model` key. Screenshot: learn.chatgpt.com/docs/config-file/config-basic, 2026-12-28.*

```toml
model = "gpt-6.1-sol"
model_provider = "openai"
model_reasoning_effort = "medium"
```

The reference lists a few more model-related keys worth knowing: `review_model` (a separate model for `/review`), `model_context_window` (override the context size), `model_verbosity` (low/medium/high on GPT-5-class Responses), `openai_base_url` (point the built-in `openai` provider elsewhere), and `model_catalog_json` (load your own catalog file). `models.new_thread.model_reasoning_effort` sets the effort only for brand-new threads.

## Custom models through a relay

To run models that aren't in OpenAI's catalog, declare your own provider:

```toml
model_provider = "poixe"
model = "gpt-6.2-sol"

[model_providers.poixe]
name = "poixe"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "POIXE_API_KEY"
```

Codex speaks the **Responses** API, not Chat Completions, and that is where most "model not allowed" errors come from. On **December 28, 2026** we sent one short `POST /v1/responses` per model to `api.poixe.com` (Poixe listed 188 model IDs that day):

| Model sent | Result |
|---|---|
| `gpt-6.2-sol` | **200** (1.8 s) |
| `gpt-6.1-sol` | **200** (4.0 s) |
| `deepseek/deepseek-v4-flash` | **200** (1.2 s) |
| `claude-sonnet-5-6` | 400 — "not allowed for provider default under relay format openai_responses" |
| `gemini-3.8-flash` | 400 — same error |
| `kimi-k3` | 400 — same error |
| `grok-4.7` | 503 — model overloaded |
| `anthropic/claude-sonnet-5-6` | 400 — "not allowed for provider anthropic" |

So a gateway's `/v1/models` list is not a Codex model list. Bare IDs only work for the OpenAI family; writing `deepseek/deepseek-v4-flash` unlocks DeepSeek on Responses (the response's `model` field comes back as `deepseek-flash`), while the same `provider/model` trick still gets Claude and Gemini rejected. Those three work fine on Chat Completions — just not for a Responses-only client like Codex.

Local models have their own path: `codex --oss` plus `oss_provider = "lmstudio"` or `"ollama"` in `config.toml`. Whatever you pick, set the effort in the same place — `gpt-6.2-sol` defaults to `low`, so a hard task will behave noticeably better with `--effort high` or `/model --reasoning=xhigh`.

## Sources

- [Codex CLI — Developer commands](https://learn.chatgpt.com/docs/developer-commands?surface=cli) (`/model`, `codex debug models`, checked 2026-12-28)
- [Codex CLI — Config basics](https://learn.chatgpt.com/docs/config-file/config-basic) and [Configuration reference](https://learn.chatgpt.com/docs/config-file/config-reference) (checked 2026-12-28)
- `codex --version`, `codex --help`, `codex exec --help` and `codex debug models --bundled` on codex-cli 0.180.0, 2026-12-28
- `https://api.poixe.com/v1/models` (188 IDs) and one `/v1/responses` request per model, 2026-12-28
- [Poixe AI pricing](https://poixe.com/pricing)
