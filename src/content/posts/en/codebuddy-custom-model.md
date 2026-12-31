---
title: "CodeBuddy custom model setup: models.json, CODEBUDDY_BASE_URL and Poixe AI (CLI 2.192.0, December 2026)"
pubDatetime: 2026-12-31T00:15:00Z
modDatetime: 2026-12-31T00:15:00Z
description: "CodeBuddy Code reads custom models from ~/.codebuddy/models.json, and the url field has to be the full /v1/chat/completions path. A tested config that points CodeBuddy at Poixe AI, the env-var route the docs discourage, and the four mistakes that turn into 404s and 400s."
tags: [codebuddy, api-gateway, coding-agents, poixe]
draft: false
ogImage: "../../../assets/images/blog/codebuddy-custom-model-cover.png"
---

![CodeBuddy CLI documentation for models.json, captured 31 December 2026](../../../assets/images/blog/codebuddy-custom-model-cover.png)

*Tencent Cloud's CodeBuddy CLI documentation for `models.json`, captured on 31 December 2026. The same file drives custom models in CodeBuddy Code (CLI) and the IDE plugin.*

CodeBuddy — Tencent's coding agent, shipped as an IDE plugin and the `codebuddy` CLI — is not in Poixe AI's docs yet. The docs list Claude Code, Codex CLI, Gemini CLI and OpenCode, so anyone who wants to run CodeBuddy on an OpenAI-compatible key is left reading Tencent's own models.json page and guessing.

Here is the setup that works, checked on **31 December 2026** with CodeBuddy Code **2.192.0** (`codebuddy --version`), plus what happened when each piece was deliberately broken.

## Where CodeBuddy reads custom models

Two files, same schema:

| Level | Path | Notes |
|---|---|---|
| User | `~/.codebuddy/models.json` | Applies to every project |
| Project | `<project>/.codebuddy/models.json` | Wins over the user file for the same `id` |

`availableModels` is the exception: a project-level list replaces the user-level list completely instead of merging. Both files hot-reload (about one second of debounce), so you do not have to restart the CLI after editing. Every model added this way gets a `custom` tag in the picker.

## A models.json that points CodeBuddy at Poixe

```json
{
  "models": [
    {
      "id": "deepseek-v4-flash",
      "name": "Poixe DeepSeek V4 Flash",
      "vendor": "Poixe AI",
      "apiKey": "${POIXE_API_KEY}",
      "maxInputTokens": 128000,
      "maxOutputTokens": 8192,
      "url": "https://api.poixe.com/v1/chat/completions",
      "supportsToolCall": true,
      "supportsImages": false
    }
  ],
  "availableModels": ["deepseek-v4-flash"]
}
```

```bash
export POIXE_API_KEY=sk-...   # or put it in ~/.bashrc / ~/.zshrc
codebuddy --model deepseek-v4-flash
```

Two things about that file are worth calling out. First, the top-level `models` field is an **array** in the official docs as of today; several third-party setup guides still show an object keyed by model ID. The array form is what we ran and what the CLI accepted. Second, `apiKey` and `url` both accept `${VAR}` references, which is how you keep a key out of a file you might commit.

![CodeBuddy docs, Configuration Structure section: the models array and availableModels whitelist](../../../assets/images/blog/codebuddy-custom-model-2.png)

*The structure table on CodeBuddy's docs page, 31 December 2026: `models` is an array, `url` takes the complete endpoint path, and `url` / `apiKey` accept `${VAR}` references.*

## The url field is where 404s come from

CodeBuddy wants the **complete request path**, not a base URL:

- Correct: `https://api.poixe.com/v1/chat/completions`
- Wrong: `https://api.poixe.com/v1` (this is the one everybody copies from other tools)

The only exception is `"api": "openai-responses"`, where `url` takes the base (`https://api.poixe.com/v1`) and the CLI appends `/responses` itself. Without that field, the docs say only the OpenAI chat-completions format is supported.

## Fields that matter

| Field | What it does | Watch out for |
|---|---|---|
| `id` | The model ID sent in requests | Must match the gateway's ID exactly |
| `url` | Full endpoint | Missing `/chat/completions` = 404 |
| `apiKey` | Key or `${VAR}` | An undefined variable keeps the literal `${...}` and every call fails |
| `maxInputTokens` / `maxOutputTokens` | Compaction and output caps | Too low and long files get truncated silently |
| `supportsToolCall` | Enables the agent's edit/run tools | Left off, CodeBuddy turns into a chat box |
| `supportsImages` | Image input | Set only if the model takes images |
| `supportsReasoning` | Reasoning mode | Optional |
| `availableModels` | Whitelist for the picker | Once set, built-in models disappear too |

## Headless check

```bash
codebuddy -p "reply with the single word: pong" --model deepseek-v4-flash
```

`-p` is non-interactive mode. The environment-variables page notes that `CODEBUDDY_API_KEY` is always the key used in `-p` runs.

## What we tested, and what the errors looked like

1. Installed with `npm install -g @tencent-ai/codebuddy-code` (Node 26 here); the docs also list pnpm, yarn, bun and Homebrew (`Tencent-CodeBuddy/tap`). `codebuddy --version` printed `2.192.0`.
2. Wrote the `models.json` above with a **deliberately invalid** key, no Tencent account login at all, and ran `-p`.
3. CodeBuddy reached the configured URL and printed Poixe's own error: `400 Incorrect API key provided.` A wrong path would have produced a 404 from the gateway, so the config is landing on the right route — only the credential was fake.

That last point is the useful part: an invalid key is a cheap way to verify a custom-model config without spending anything.

## The env-var shortcut the docs tell you not to use

The environment-variables page is explicit about `CODEBUDDY_BASE_URL`: "Do not use it to add a third-party model; configure that in `models.json`."

We tried it anyway, after moving `models.json` out of the way:

```bash
export CODEBUDDY_BASE_URL=https://api.poixe.com/v1
export CODEBUDDY_API_KEY=sk-invalid
export CODEBUDDY_MODEL=deepseek-v4-flash
codebuddy -p "reply pong"
```

On 2.192.0 this produced the same `400 Incorrect API key provided.` — so the three variables do route to a third-party endpoint in practice. Note the difference from `models.json` though: `CODEBUDDY_BASE_URL` is a **base** URL (`/v1`), because the CLI appends `/chat/completions` itself. If you need several models with different limits, stick to `models.json`; the env route is a one-model shortcut.

## Four things that break it

1. **Responses API for Claude or Gemini.** Do not set `"api": "openai-responses"` on those entries. Poixe's `/v1/responses` allowlist only covers OpenAI-family bare IDs; Claude, Gemini, Qwen and Kimi return a 400 in that format, while the six Codex IDs only work there. Keep them on chat completions.
2. **Model IDs from other gateways.** Poixe uses flat hyphen IDs (`claude-sonnet-5-6`, `kimi-k3`, `deepseek-v4-pro`), not the `anthropic/claude-sonnet-5.6` style. Check `GET https://api.poixe.com/v1/models` — 188 IDs on 31 December — before pasting a name.
3. **A project file shadowing your user file.** Same `id` in `.codebuddy/models.json` replaces the user-level entry, which is handy per repo and confusing when a stale one is committed.
4. **`availableModels` as an afterthought.** It is a whitelist for everything, built-ins included.

On the Poixe side: prices follow the official list at a 0.8 multiplier, top-ups start at $5, and about 106 of the models are free (site figures as of December 2026). You can watch spend per key on the Poixe pricing page before pointing a full agent at it.

## Sources

- CodeBuddy CLI docs, models.json Configuration Guide: https://www.codebuddy.ai/docs/cli/models
- CodeBuddy CLI docs, Environment Variables: https://www.codebuddy.ai/docs/cli/env-vars
- CodeBuddy CLI docs, Installation: https://www.codebuddy.ai/docs/cli/installation
- Poixe AI model list (188 IDs, queried 31 December 2026): https://api.poixe.com/v1/models
- Poixe AI pricing: https://poixe.com/pricing
- Poixe AI docs: https://docs.poixe.com
