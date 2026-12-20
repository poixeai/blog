---
title: "Crush custom provider: add Poixe AI with one key and 186 models (2026)"
pubDatetime: 2026-12-20T00:12:00Z
modDatetime: 2026-12-20T00:12:00Z
description: "Add a custom OpenAI-compatible provider to Charm's Crush terminal agent: provider add with --type completions, https://api.poixe.com/v1, model add for Claude Sonnet 5.5, auto-discovery of 186 models, large/small slots, session affinity headers and the errors that follow a wrong type or a missing /v1."
tags: [crush, charm, terminal, coding-agent, custom-provider, openai-compatible, tutorial]
draft: false
ogImage: "../../../assets/images/blog/crush-custom-provider-cover.png"
---

![Charm Crush GitHub repository page](../../../assets/images/blog/crush-custom-provider-cover.png)

*Charm's Crush repo on GitHub: 29,778 stars and 2,435 forks when checked on December 20, 2026. Source: github.com/charmbracelet/crush.*

Crush is Charm's terminal coding agent — a single Go binary with a model picker, LSP context and MCP support — and it is built for people who want to bring their own LLM endpoint. The docs put it plainly: any OpenAI-compatible or Anthropic-compatible API can be added as a **custom provider** in a couple of commands.

That makes it a good match for a relay key. One Poixe AI key reaches 186 model IDs at `https://api.poixe.com/v1` (`/v1/models`, checked December 20, 2026), priced at 20% off list, and you can switch between Claude, GPT, Gemini and DeepSeek mid-session without restarting.

## Install Crush

```bash
brew install charmbracelet/tap/crush        # macOS / Linux
npm install -g @charmland/crush             # any OS
winget install charmbracelet.crush          # Windows
go install github.com/charmbracelet/crush@latest
```

Config lives in a `crushrc` — yes, Bash — at `~/.config/crush/crushrc` (or `%USERPROFILE%\.config\crush\crushrc` on Windows). The old `crush.json` format still loads but the docs mark it deprecated, so new setups should use `crushrc`. Precedence, lowest number wins:

| Priority | File |
|---|---|
| 1 | `./.crushrc` |
| 2 | `./crushrc` |
| 3 | `~/.config/crush/crushrc` |

Project config is searched in the working directory and up to the Git root; `crush --clean` starts without reading any of it, which is the fastest way to tell a local override from a real bug.

## Add Poixe as a custom provider

Provider **type** is not cosmetic — it tells Crush which wire format to speak:

| Type | Use for | Poixe base URL |
|---|---|---|
| `completions` | OpenAI-compatible chat completions on a non-OpenAI provider | `https://api.poixe.com/v1` |
| `responses` | OpenAI Responses API, typically when proxying OpenAI | `https://api.poixe.com/v1` |
| `messages` | Anthropic Messages API | `https://api.poixe.com/v1` |

For most models on Poixe, `completions` is the right one. In `~/.config/crush/crushrc`:

```bash
provider add poixe \
  --name "Poixe AI" \
  --type completions \
  --base-url "https://api.poixe.com/v1" \
  --api-key "$POIXE_API_KEY"
```

Keep the `/v1` in the base URL — Crush appends `/chat/completions` itself. Legacy values (`openai`, `openai-compat`, `anthropic`) are migrated automatically at load, so old configs keep working.

![Crush documentation: Custom Providers page](../../../assets/images/blog/crush-custom-provider-2.png)

*Crush's "Custom Providers" docs, including the three provider types and the session affinity header option. Source: crush.charm.land, captured 2026-12-20.*

## Register the models you use

Declaring a model lets Crush show a friendly name, the context window, and per-token pricing for the cost display. Prices are in dollars per million tokens; Poixe's rates are list × 0.8:

| Model ID | Input | Output | Cache hit |
|---|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 | $0.008 |
| gemini-helium | $1.20 | $6.00 | $0.06 |
| claude-sonnet-5-5 | $1.60 | $8.00 | $0.16 |
| gpt-6.3-astra | $6.40 | $32.00 | $0.32 |

(Poixe pricing endpoint, December 20, 2026.) Then:

```bash
model add poixe/claude-sonnet-5-5 \
  --name "Claude Sonnet 5.5" \
  --context-window 200000 \
  --default-max-tokens 64000 \
  --price-input 1.6 \
  --price-output 8 \
  --price-cache-hit 0.16

model add poixe/claude-haiku-5-5 \
  --name "Claude Haiku 5.5" \
  --context-window 200000 \
  --default-max-tokens 32000 \
  --price-input 0.08 \
  --price-output 0.4 \
  --price-cache-hit 0.008
```

Adjust `context_window` to the model you actually pick — Poixe's `/v1/models` returns IDs only, so take the window from the model page. Optional per-model flags worth knowing: `--thinking toggleable` exposes a thinking toggle, `--supports-images true` enables vision, and `--reasoning-level` lists reasoning tiers so one model appears as a single picker entry.

## Let Crush discover the list instead

If you leave the model list empty on a custom provider with a base URL, **discovery runs on its own** and reads the provider's `/models` endpoint. Pointed at Poixe that is 186 IDs. Adding `--discover-models true` to `provider add` merges discovered models with the ones you declared, and your explicit entries win on conflicts. That is the low-maintenance setup: discover everything, hand-declare only the two or three models you actually use, so pricing and context windows are right where it matters.

## Pin the large and small slots

Crush has two model slots: `large` is the main coding model, `small` handles lighter background work such as naming sessions.

```bash
model large poixe/claude-sonnet-5-5 --think
model small poixe/claude-haiku-5-5
```

After that, `$(model large)` inside `crushrc` prints the current selection, and pressing `ctrl+l` still opens the model picker to switch mid-session.

## Session affinity headers

Every request Crush sends carries an opaque hash of the session ID in `x-session-id` and `x-session-affinity`, so a gateway in front of several upstreams can pin a session and keep its prompt cache warm. If your gateway reads a header of its own, name it:

```bash
provider add poixe --session-affinity-header x-your-gateway-session
```

The name must be a valid HTTP header name or the config fails to load. This matters more on custom providers than on built-ins, which usually ship with their routing header preset in Catwalk.

## Anthropic Messages, if you prefer that path

Poixe also exposes `/v1/messages`, so the Anthropic-compatible type works too:

```bash
provider add poixe-anthropic \
  --name "Poixe (Anthropic)" \
  --type messages \
  --base-url "https://api.poixe.com/v1" \
  --api-key "$POIXE_API_KEY" \
  --extra-header anthropic-version 2023-06-01

model add poixe-anthropic/claude-sonnet-5-5 \
  --name "Claude Sonnet 5.5 (Messages)" \
  --context-window 200000 \
  --default-max-tokens 64000 \
  --thinking toggleable \
  --supports-images true
```

This mirrors Crush's own Anthropic example, which uses a base URL ending in `/v1` and sets the `anthropic-version` header explicitly. Use one path or the other — mixing a `completions` URL into a `messages` provider is the most common misconfiguration.

## When it does not work

| Symptom | Cause to check |
|---|---|
| 400 on every request | Provider type does not match the endpoint (e.g. `messages` pointed at a Chat Completions URL) |
| 404 from `/chat/completions` | `base_url` missing `/v1`, or already ending in `/chat/completions` |
| Model not found | ID written with dots (`claude-sonnet-5.5`) instead of Poixe's hyphenated `claude-sonnet-5-5` |
| Config changes ignored | A `./crushrc` or `./.crushrc` in the project overrides the global file — check with `crush --clean` |
| Auth header missing | `$POIXE_API_KEY` unset; headers that resolve to an empty string are dropped from the request |
| Provider refused to load | `--session-affinity-header` value is not a valid HTTP header name |

## Sources

- [Crush docs — Custom Providers](https://crush.charm.land/providers/custom) (provider types, OpenAI-compatible and Anthropic-compatible examples, session affinity headers; checked 2026-12-20)
- [Crush docs — Provider and Model Commands](https://crush.charm.land/providers/reference) (`provider add` / `model add` / `model large` flags, discovery behaviour, dropped empty headers; checked 2026-12-20)
- [Crush docs — Configuration](https://crush.charm.land/configuration) (`crushrc` paths and precedence, legacy `crush.json`, `--clean`; checked 2026-12-20)
- [Crush docs — Local Models](https://crush.charm.land/providers/local) (auto-discovery rules for OpenAI-compatible providers; checked 2026-12-20)
- [charmbracelet/crush on GitHub](https://github.com/charmbracelet/crush) (29,778 stars, 2,435 forks via GitHub API on 2026-12-20)
- [Poixe AI models](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing) (186 model IDs, ×0.8, $5 minimum; checked 2026-12-20); [free models](https://poixe.com/products/free) (~106 models)
- Related on this blog: [Goose custom provider](/blog/posts/en/goose-custom-provider/), [OpenCode custom provider](/blog/posts/en/opencode-custom-provider-poixe/), [Poixe base URLs explained](/blog/posts/en/poixe-base-url-guide/)
