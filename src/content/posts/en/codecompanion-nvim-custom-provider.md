---
title: "CodeCompanion.nvim custom provider: how to point Neovim at Poixe AI (2026)"
pubDatetime: 2026-12-25T14:10:00Z
modDatetime: 2026-12-25T14:10:00Z
description: "CodeCompanion custom provider setup for Neovim: extend the openai_compatible adapter, use https://api.poixe.com without /v1, set the model ID by hand, and avoid the two errors that break every first try. Working Lua config, prices and gotchas."
tags: [neovim, codecompanion, openai-compatible, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/codecompanion-nvim-custom-provider-cover.png"
---

![CodeCompanion.nvim repository page on GitHub](../../../assets/images/blog/codecompanion-nvim-custom-provider-cover.png)

*The CodeCompanion.nvim repo on GitHub — 6,998 stars when checked on 2026-12-25.*

CodeCompanion (`olimorris/codecompanion.nvim`, Apache-2.0, ~7k stars) is the plugin most Neovim users reach for when they want an AI chat, inline edits and agents in the editor. It ships adapters for Anthropic, OpenAI, Gemini, DeepSeek, Kimi, Mistral, OpenRouter and xAI. For anything that speaks OpenAI's Chat Completions API — a company gateway, LM Studio, vLLM, or an aggregator like Poixe AI — you extend the `openai_compatible` adapter. That is covered in [the official guide](https://codecompanion.olimorris.dev/guides/openai-compatible-providers.html); this post is the concrete Poixe version, including the two settings that break a first attempt.

![CodeCompanion docs: Connecting an OpenAI-Compatible Provider](../../../assets/images/blog/codecompanion-nvim-custom-provider-2.png)

*CodeCompanion's docs, v20.7.0: the `openai_compatible` adapter takes a URL, a key and a name.*

## The adapter config

Drop this into your CodeCompanion `setup()` call (lazy.nvim users: inside `opts`):

```lua
require("codecompanion").setup({
  adapters = {
    http = {
      poixe = function()
        return require("codecompanion.adapters").extend("openai_compatible", {
          formatted_name = "Poixe AI",
          env = {
            url = "https://api.poixe.com",   -- no /v1 here
            api_key = "POIXE_API_KEY",       -- the env var's name, not the key
          },
          schema = {
            model = {
              default = "claude-sonnet-5-6",
              choices = {
                "claude-sonnet-5-6",
                "claude-opus-5-6",
                "gpt-5.6-luna",
                "gemini-helium",
                "kimi-k2.7-code",
              },
            },
          },
        })
      end,
    },
  },
})
```

Four details decide whether this works:

- **`url` must not end in `/v1`.** The adapter appends `chat_url` (default `/v1/chat/completions`) and `models_endpoint` (default `/v1/models`). Write `https://api.poixe.com/v1` and every request becomes `/v1/v1/chat/completions`, which returns a 404 that looks like a dead gateway.
- **`api_key` is the name of an environment variable.** CodeCompanion resolves it at request time, so the secret stays in your shell (`export POIXE_API_KEY=...`) instead of `init.lua`. `cmd:` and `file:` prefixes also work, e.g. `file:~/.config/poixe/key`.
- **Leave `api_key` out and it sends `OPENAI_API_KEY`.** The docs call this out explicitly. If you also have an OpenAI key exported, your gateway gets the wrong token and you get a 401.
- **`formatted_name` is cosmetic but worth setting.** Without it every adapter built on `openai_compatible` shows up as "OpenAI Compatible" in the chat header and debug window.

## Set the model by hand, don't trust /v1/models

If no model is set, the adapter calls `models_endpoint` and uses the first ID it gets. On 2026-12-25, `GET https://api.poixe.com/v1/models` returned **188 IDs** and the first one was `grok-3-mini` — an alphabetical accident, not a coding model. Two more rules from the docs: the model list is cached for 1,800 seconds (`adapters.http.opts.cache_models_for`), and every adapter built on `openai_compatible` shares that one cache, so if you define a second gateway it can be offered the first one's models. Set `default` and `choices` on each adapter.

## Make it the default for chat and inline

```lua
interactions = {
  chat = { adapter = "poixe" },
  inline = { adapter = { name = "poixe", model = "claude-sonnet-5-6" } },
},
```

In an open chat buffer, `ga` lists every adapter under `adapters.http` alongside the built-in presets; add `adapters.http.opts.show_presets = false` to show only your own. The inline adapter takes a different model than chat, which is useful: keep a fast model for one-line rewrites and the expensive one for chat.

## What the same key buys

Poixe bills in three steps — compute the provider's official cost, apply the platform discount, deduct from your USD balance. The price API's `level_config` reported `0.8` on paid routes on 2026-12-25, and its `price_config` per model looks like this:

| Model ID | List in / out per 1M | Poixe (× 0.8) in / out |
|---|---|---|
| `claude-sonnet-5-6` | $2.00 / $10.00 | $1.60 / $8.00 |
| `claude-opus-5-6` | $4.00 / $20.00 | $3.20 / $16.00 |
| `gpt-5.6-luna` | $0.20 / $1.20 | $0.16 / $0.96 |
| `gemini-helium` | $1.50 / $7.50 | $1.20 / $6.00 |
| `kimi-k2.7-code` | $0.96 / $3.97 | $0.77 / $3.18 |

The same key speaks three protocols on one host, so switching adapters later is a config change and not a new account: OpenAI-compatible at `https://api.poixe.com/v1/chat/completions` (what you just set up), Gemini Content at `https://api.poixe.com/v1beta/models/<id>:generateContent` with an `x-goog-api-key` header, and Anthropic Messages with base `https://api.poixe.com`.

## When it doesn't work

- **401** — the env var is empty in the Neovim process, or the adapter fell back to `OPENAI_API_KEY`. Start Neovim from a shell where `echo $POIXE_API_KEY` prints something.
- **404 on every chat** — `url` includes `/v1`, or you pasted the full `chat_url` into `url`.
- **Model not found** — copy the ID exactly from `/v1/models`; IDs differ between platforms (`gemini-helium` has no generation number, Claude uses hyphens not dots).
- **Empty replies or tool errors on cheap models** — `openai_compatible` assumes streaming, tool calls and vision are supported. Turn off what a model lacks: `opts = { stream = false, tools = false, vision = false }`.
- **Need the Responses API** — a gateway serving `/v1/responses` wants the `openai` adapter with a full URL, not `openai_compatible`.
- **Debugging** — set `opts.log_level = "DEBUG"`, send one message, then run `:checkhealth codecompanion` to find the log file.

## Sources

- [CodeCompanion docs — Connecting an OpenAI-Compatible Provider](https://codecompanion.olimorris.dev/guides/openai-compatible-providers.html) — checked 2026-12-25 (docs version v20.7.0)
- [CodeCompanion docs — Configuring HTTP Adapters](https://codecompanion.olimorris.dev/configuration/adapters-http.html) — adapter defaults, `env` forms, caching
- [olimorris/codecompanion.nvim](https://github.com/olimorris/codecompanion.nvim) — README; 6,998 stars via GitHub API on 2026-12-25
- [Poixe Docs — Model Pricing](https://docs.poixe.com/en/docs/models-pricing/pricing) and [Poixe API reference — OpenAI Chat Completions](https://docs.poixe.com/en/api-reference/text-api/openai-completions/overview)
- Poixe live checks on 2026-12-25: `GET https://api.poixe.com/v1/models` → 188 ids, first id `grok-3-mini`; price API `gemini/default/*`, `claude/anthropic/*`, `chatgpt/default/*`, `kimi/default/*` with `level_config` 0.8
