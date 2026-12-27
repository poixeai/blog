---
title: "Android CLI is now an official Claude Code and Codex plugin: 40+ skills, Compose previews, Crashlytics"
pubDatetime: 2026-12-27T22:20:00Z
modDatetime: 2026-12-27T22:20:00Z
description: "Google's Android CLI update adds official agent plugins for Claude Code, Codex and Antigravity, plus android preview, signals, profiler, analyze and input commands and 40+ skills. The install lines, what each command returns, the 77% and 5.5x claims Google makes, and how to point it at a cheaper API key."
tags: [claude-code, codex, android, agent-tools, skills]
draft: false
ogImage: "../../../assets/images/blog/android-cli-claude-code-plugin-cover.webp"
---

![Android Developers blog header: What's new in Android CLI and skills](../../../assets/images/blog/android-cli-claude-code-plugin-cover.webp)

*The Android Developers blog header for the Android CLI and skills update, December 15, 2026. Source: developer.android.com.*

Android builds stopped being a "chat window plus a terminal" job in 2026. Android CLI went 1.0 back in May, and Google's **December 15, 2026** update turns it into something your coding agent installs like any other plugin: there are now **official agent plugins for Claude Code, OpenAI's Codex and Google Antigravity**, plus **40+ Android skills** across 20 domains. If you let Claude Code drive Android projects, this is a two-line install.

## Install it

```bash
# Claude Code
claude plugin marketplace add android/android-cli-plugin
claude plugin install android-cli@android-cli-plugin

# OpenAI Codex
codex plugin marketplace add android/android-cli-plugin
codex plugin add android-cli@android-cli-plugin
```

Inside a Claude Code session the same thing is `/plugin marketplace add android/android-cli-plugin` then `/plugin install android-cli@android-cli-plugin`. On Antigravity it is `agy plugin install android-cli-plugin@antigravity-plugins-official`, or the GUI path **Customizations > Build with Google**. All three add one component: the `android-cli` skill.

![The Android CLI plugin listed as installed and enabled in Claude Code](../../../assets/images/blog/android-cli-claude-code-plugin-2.png)

*Google's own screenshot of the plugin manager after install: "Installed Android CLI. Plugin is now active." Author: Google / Android, component: Skills: android-cli. Source: developer.android.com.*

## What the plugin actually gives the agent

Android CLI is Google's "agent-first" command line: descriptive commands, structured output, so the model stops guessing flags and burning turns. The plugin wires that toolkit into the agent so it can create projects, manage virtual devices, inspect live UI layouts, run Journeys, and search the official Android Knowledge Base.

The December update added six things worth knowing about, each with a Google-reported number attached:

| Command | What it does | Google's claim |
| :--- | :--- | :--- |
| `android preview` | List and render Jetpack Compose Previews to PNG (`android preview render --fqn <name>`, `--component-tree` for JSON) with no emulator or IDE | UI tasks finished **77% faster** in internal evals |
| `android signals` | Pull Firebase Crashlytics into the agent: `crashes list`, `facets`, `samples`, `describe --include=stack`; `heaps list/describe/download` turns OOM heap dumps into Perfetto traces | — |
| `android device remote` | Reserve a physical device through Device Streaming: `projects`, `models`, `create` | — |
| `android device hub` | Desktop window that mirrors and controls devices connected over adb | — |
| `android input` | Tap, scroll, swipe and type using semantic selectors like `'text=Submit'` instead of pixel coordinates | **25% faster** task execution |
| `android profiler` / `android analyze` | Record Perfetto `systemtrace`, capture JVM heap dumps; inspect .apk/.aab/.aar/.jar for DEX size and R8 shrinking | **5.5x fewer output tokens** than manual multi-step inspection |

That last number is the one to care about if you pay per token: shrinking a build already produces a lot of text, and an agent reading it turn by turn is the expensive way.

## The 40+ skills

Skills are Markdown instruction packs the agent loads when the task matches. Google says the repository now covers **40+ skills in 20 Android domains**, including:

- `android-permissions-security`, `android-jni-security`, `anr-audit-and-fix` — audit and fix permissions, native code and ANRs
- `jetpack-compose-performance` — checks UI across seven categories (layouts, animations, state) for recompositions and backwards writes; Google says Photos and Health teams already run it in review
- `ios-to-android`, `adaptive`, `wear-widgets`, `glance-canonical-layouts`, `glance-appwidget-updates-and-memory`
- `ink-app-builder`, `ink-custom-brush-builder`, `projected-hardware`, `android-for-cars-parked-apps`
- `mlkit-agent-api`, `litert-lm`, `litert-runtime`, `ml-kit-genai-decision`, `ml-kit-genai-embedding`
- `verified-email`, `phone-number-verification`, `credential-issuer`, `credential-holder`, `credential-verifier`

Two are spotlighted in the post, and you add them individually:

```bash
android skills add play-policy-insights      # review code, manifest and SDKs against Play policy
android skills add jetpack-compose-performance
```

`play-policy-insights` is the sleeper: Google Play rejections rarely come from code that does not compile, they come from a data-safety declaration that does not match the SDKs you shipped. An agent that checks that before you upload is worth more than another lint pass.

## Running it on a cheaper key

None of this changes which model you pay for — the plugin is local tooling, the tokens still go to Claude Code or Codex. If the bill is the problem, both can be pointed at an OpenAI/Anthropic-compatible gateway. Poixe AI, for example, lists **188 model IDs** on its `/v1/models` endpoint on **2026-12-28**, charges **80% of list price** (a 0.8 multiplier on every model), takes a **$5 minimum top-up**, and advertises roughly **106 free models**.

- Claude Code: `ANTHROPIC_BASE_URL=https://api.poixe.com` (no `/v1` on the Anthropic endpoint) plus `ANTHROPIC_API_KEY`
- Codex CLI: `https://api.poixe.com/v1` as the OpenAI-compatible base URL

One extra bit of setup: `plugin marketplace add` clones the `android/android-cli-plugin` repository, so from mainland China you will need a proxy for that single command, even if the model endpoint itself is domestic-reachable.

## The catches

- **The percentages are Google's internal evals.** 77%, 25% and 5.5x were measured on Google's own task sets and hardware; the sign is right, the magnitude will differ on your repo.
- **Two commands need cloud sign-in.** `android signals` wants `android auth login` and `--firebase-app`; `android device remote` needs a Google Cloud project and consumes Device Streaming quota, which is a paid resource.
- **Skills do not upgrade a weak model.** They hand the model the right API names and checklists. Give a small model `android preview` and it still has to notice that the layout looks wrong.
- **`android preview` needs previews.** If your Compose screens lack `@Preview` functions, there is nothing to render — start by adding previews to the screens you care about.
- **Plugin updates are manual.** `claude plugin` does not auto-pull a new `android-cli` skill version; revisit the marketplace when Google ships more.

## Sources

- Android Developers blog, "Compose Previews, Crashlytics signals, profiling, and 40+ skills — what's new in Android CLI and skills" (December 15, 2026): https://developer.android.com/blog/posts/android-cli-skills-compose-previews-crashlytics-profiling
- Agent plugins documentation (install lines per agent): https://developer.android.com/tools/agents/android-cli/agent-plugins
- Android CLI: https://developer.android.com/cli · Android skills browse: https://developer.android.com/tools/agents/android-skills/browse
- InfoQ coverage (December 27, 2026): https://infoq.com/news/2026/12/android-cli-skills-updates
- Poixe: https://poixe.com/pricing · https://docs.poixe.com · `GET https://api.poixe.com/v1/models` (188 IDs, 2026-12-28)
