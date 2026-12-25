---
title: "Ling-Harness: Ant Group's MIT terminal coding agent built on pi — install lingcode and point it at your own API key (December 2026)"
pubDatetime: 2026-12-25T06:07:00Z
modDatetime: 2026-12-25T06:07:00Z
description: "Ant Group's inclusionAI published Ling-Harness v1.0.0 on 24 December 2026: an MIT-licensed terminal coding agent built on pi, shipped as a single binary called lingcode with deterministic output guards, compaction fidelity and verification loops for hours-long runs. How to install it, the models.json config for an OpenAI-compatible relay, and the caveats that come with a one-day-old project."
tags: [ling-harness, lingcode, coding-agent, open-source, api-key]
draft: false
ogImage: "../../../assets/images/blog/ling-harness-lingcode-cover.png"
---

![inclusionAI/Ling-Harness repository on GitHub, 25 December 2026](../../../assets/images/blog/ling-harness-lingcode-cover.png)

*`github.com/inclusionAI/Ling-Harness`, screenshot 25 December 2026: 11 stars, 3 forks, MIT license, v1.0.0 released the day before.*

Ant Group's **inclusionAI** published **Ling-Harness v1.0.0** on 24 December 2026, one day after creating the repository. It is an MIT-licensed terminal coding agent built on [pi](https://github.com/earendil-works/pi) by Mario Zechner, and it ships as a single binary called **`lingcode`** for macOS, Linux and Windows on x64 and arm64. GitHub reported 11 stars, 3 forks and 17 commits on 25 December — day-one numbers, so treat this as a brand-new project, not a settled tool.

The pitch is narrower than "another Claude Code": Ling-Harness is built around jobs that run for hours, across many files and several context compactions, and its stated principle is that the discipline such runs need belongs in the harness's deterministic logic, not in prompts that rely on the model to comply.

## What you get

- An interactive terminal UI plus headless mode (`lingcode -p "..."`), a JSON event mode, an RPC server, and an SDK for embedding it.
- Bookkeeping that Claude Code and Codex CLI users will recognise: sessions saved to `~/.lingcode/agent/sessions/`, `AGENTS.md` / `CLAUDE.md` context files, `@file` references, `!command` shell escapes, `/model` switching, `/resume`, `/tree`, `/fork`.
- Five harness plugins on by default (table below); `--disable-extensions <names>` turns them off individually.

| Harness mechanism | What it does |
|---|---|
| Degenerate-output recovery | Sanitises repeated or broken model output, rebuilds literal tool-call frames before retrying, and trips a breaker if a command's output keeps repeating identically |
| Guided workflow + verification | Turns explore → reproduce → fix → verify into context facts and a contract instead of a prompt request; the verification loop is opt-in and runs in an independent read-only context |
| Faithful compaction | Anchors the task statement, keeps verbatim sections in summaries and both ends of tool output, and ties the compaction threshold to the output budget |
| Deterministic tool semantics | Fixes command timeout, working-directory persistence and exit codes; adds edit tolerance and miss diagnostics |
| Sub-agents | The primary agent can delegate parallel work that reports back through the session |

![The Custom Models doc in the Ling-Harness repository, 25 December 2026](../../../assets/images/blog/ling-harness-lingcode-2.png)

*`packages/coding-agent/docs/models.md`, screenshot 25 December 2026: custom providers live in `~/.lingcode/agent/models.json`.*

## Install

There is no npm package, no installer script and no self-update. Download an archive from the [latest release](https://github.com/inclusionAI/Ling-Harness/releases/latest), unpack it, and put the binary on your `PATH`:

```bash
mkdir -p ~/apps
tar -xzf lingcode-linux-x64.tar.gz -C ~/apps      # linux-arm64 / darwin-arm64 / darwin-x64
export PATH="$HOME/apps/lingcode:$PATH"           # add to your shell profile
cd /path/to/project
lingcode
```

Each archive bundles its own runtime, so Node.js is not required. Windows ships `.zip` files on the same x64/arm64 matrix. Every release includes `SHA256SUMS`, and the macOS binaries are ad-hoc signed — Gatekeeper may need `xattr -d com.apple.quarantine ~/apps/lingcode/lingcode` on first run. Upgrading means downloading a newer archive. If you have used Claude Code, much of this is familiar: `lingcode` follows the same session model, `AGENTS.md` or `CLAUDE.md` loading, and `read` / `write` / `edit` / `bash` tool set.

## Signing in, and pointing it at your own key

Built-in subscription logins include ChatGPT Plus/Pro (Codex), GitHub Copilot and xAI; API-key providers store the key in `~/.lingcode/agent/auth.json`. Run `/login` in a session, or export a standard environment variable such as `ANTHROPIC_API_KEY` and skip config entirely.

For a gateway that is not built in, add a provider to `~/.lingcode/agent/models.json`. This is the working shape for Poixe AI's OpenAI-compatible endpoint:

```json
{
  "providers": {
    "poixe": {
      "baseUrl": "https://api.poixe.com/v1",
      "api": "openai-completions",
      "apiKey": "$POIXE_API_KEY",
      "models": [
        { "id": "claude-sonnet-5-6" },
        { "id": "gpt-6.3-astra" },
        { "id": "deepseek-v4-flash" }
      ]
    }
  }
}
```

```bash
export POIXE_API_KEY=sk-...
lingcode --model poixe/claude-sonnet-5-6 "find out why the login test is flaky and fix it"
```

`apiKey` resolves `$ENV`, `${ENV}` or a `!command` at request time, and `/model` reloads `models.json` in place. Two things bite first-timers: `--model` takes a `provider/id` pattern (plus an optional `:thinking` suffix), and `settings.json`'s `defaultProvider` / `defaultModel` must agree with `models.json` — if they don't, ling-harness falls back to the first provider that has a key, "which may be an unrelated service", the docs warn. The Anthropic-native route (`"api": "anthropic-messages"`, base `https://api.poixe.com` with no `/v1`) works the same way; the pi write-up on this blog covers the compatible-endpoint details and where the `compat` flags for the `developer` role and `reasoning_effort` apply.

## Caveats worth knowing before you run it

- **No built-in permission system.** README: Ling-Harness runs with the permissions of the user who launched it. Use a container or sandbox if you need boundaries.
- **Early project.** One release, 11 stars, 2 open issues on 25 December. Expect rough edges; it is a fork, and `docs/lingcode-divergence.md` says which packages diverge from upstream.
- **No telemetry, no self-update.** Network access is limited to the providers you configure and helper downloads (`PI_OFFLINE=1` blocks the latter). Project settings and extensions only load after you trust a folder.
- **License:** MIT, with contributions under Ant Group's CLA. It is a derivative work of pi and explicitly not affiliated with the pi project.

## Sources

- [github.com/inclusionAI/Ling-Harness](https://github.com/inclusionAI/Ling-Harness) — README, quickstart, CLI reference (read 25 December 2026)
- [models.md: custom providers](https://github.com/inclusionAI/Ling-Harness/blob/main/packages/coding-agent/docs/models.md) — `~/.lingcode/agent/models.json`, value resolution, compat flags
- [v1.0.0 release](https://github.com/inclusionAI/Ling-Harness/releases/tag/v1.0.0) — 24 December 2026, per-platform archives
- [inclusionAI organization](https://github.com/inclusionAI) — "open-source projects from Ant Group"
- Poixe AI: [model list](https://api.poixe.com/v1/models) · [pricing](https://poixe.com/pricing) · [docs](https://docs.poixe.com)
- Related on this blog: [Pi CLI API key and custom endpoint](/blog/posts/en/pi-cli-poixe-api/)
