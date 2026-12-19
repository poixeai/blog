---
title: "OpenAI Skydive alternatives: Freefall, Opensky and DeskDive compared (December 2026)"
pubDatetime: 2026-12-19T06:05:00Z
modDatetime: 2026-12-19T06:05:00Z
description: "OpenAI shipped Skydive on December 14, 2026 — a macOS desktop agent controlled by voice that is 10x faster than ChatGPT's old computer use. Four days later three open-source alternatives exist: Freefall (31k stars), Opensky (5.8k) and DeskDive (3.5k). What each one does, the numbers they claim, and how to run them with your own API key."
tags: [openai, skydive, freefall, opensky, deskdive, desktop-agent]
draft: false
ogImage: "../../../assets/images/blog/skydive-alternatives-cover.png"
---

![How Skydive replaces screenshot loops with a live video and audio stream (OpenAI)](../../../assets/images/blog/skydive-alternatives-cover.png)

*OpenAI's illustration of Skydive: live video and audio streams instead of the old screenshot loop (openai.com, December 14, 2026).*

On **December 14, 2026**, OpenAI launched **Skydive**, a new interface in the ChatGPT desktop app for macOS that lets you talk (or type) to your computer while the model watches the screen, clicks, types and moves across apps in real time. Four days later, the open-source community has three working clones — and the most popular one already has more stars than most funded developer tools.

## What OpenAI claims for Skydive

| Metric | OpenAI's published figure |
|---|---|
| Speed vs existing ChatGPT computer use | over 10x faster |
| Response time, Default tier | 17x faster |
| Response time, Fastest tier | 26x faster |
| Comparison baseline | same model, GPT-6.1 Terra on the old Fast tier |
| OSWorld 2.1, time per task | ~2 minutes (was 11 minutes; humans average 1.6 hours) |
| How it works | live video + audio streaming, not screenshot round-trips |
| Availability | ChatGPT macOS app (macOS 26+), Pro users outside EEA/UK/Switzerland, Business Premium worldwide |

Usage draws from your existing ChatGPT and Codex limits. If you spent an entire allowance on Skydive, OpenAI's table says Pro 100 gets 5 hours/week, Pro 200 10 hours/week, Pro 500 (Default) 25 hours/week, Pro 500 (Fastest) 2.7 hours/week, and Business Premium 5 hours/week. OpenAI says images, video and audio are never stored or retained. Two Esc presses or moving your mouse takes control back.

## The three open-source alternatives

All three repositories were created on **December 14–15, 2026**. Star counts below are from the GitHub API on **December 19, 2026** and will keep moving.

### Freefall — the fork everyone starred first

- Repository: https://github.com/walidboulanouar/freefall · MIT · Python
- Stars (Dec 19): ~31,300 · version 0.3.0 (Dec 17)
- Platforms: macOS 14+ on Apple silicon (main path); Windows MSI and Linux AppImage in preview

Freefall is a menu-bar app with push-to-talk (⌃Space default) and an on-screen companion that shows where it is about to act. It works with **any model**: OpenAI, Anthropic, Google Gemini, OpenRouter, Ollama, LM Studio, vLLM or any OpenAI-compatible server — or your ChatGPT plan through an already signed-in Codex CLI. There is a demo model for users with no API key.

The design splits work between a planner model that writes one command per line and executes each line as it is written, and a faster decision model that answers small questions (is this speech for me, is the step done, is this risky). Common commands — "scroll down", "next tab", "open Safari" — skip the model entirely and run locally; the README says they take **about a millisecond**. Four modes: Dry-run, Background, Drive and Guide. Sending messages, deleting or paying triggers a countdown confirmation.

### Opensky — broadest platform and model support

- Repository: https://github.com/saadkamal/opensky · MIT · Electron/JavaScript
- Stars (Dec 19): ~5,800 · version v0.9.2
- Platforms: macOS, Windows, Linux (Mac and Windows installers are signed; the Mac app is notarized)

Opensky adds three ways to bring a model: sign in with a ChatGPT account, use your own API key (OpenRouter, DeepSeek, etc.), or run fully offline with Ollama plus Whisper. It also works without an account or key at launch: type `label Hello` or `open downloads` and those built-in commands run locally. The UI ships in 74 languages including Simplified Chinese. Before clicking, it highlights the candidate button locally and lets you decide whether to act.

### DeskDive — a single Rust binary with a local confirm gate

- Repository: https://github.com/lymvista/DeskDive · MIT OR Apache-2.0 · Rust
- Stars (Dec 19): ~3,500 · version v0.4.0
- Platforms: Linux (X11 + Wayland in release archives), macOS, Windows

DeskDive has no Electron shell and no CUDA requirement: one **14–18 MB** binary. Its README's measured highlights on Linux X11 at 1080p: 5.74 ms capture, 10.74 ms stop acknowledgement, 24.83 ms pointer action. Physical mouse or keyboard input pauses execution immediately. Risky actions wait for a local `Confirm` click on the desktop overlay that **MCP callers cannot approve** — relevant because DeskDive ships its own MCP server that Claude Code, Codex, OpenCode and Cursor can connect to. On Windows the binary is not yet Authenticode-signed; on Wayland some backends return `Unavailable` when they cannot verify physical input origin.

## Side-by-side

| | Freefall | Opensky | DeskDive |
|---|---|---|---|
| License / stack | MIT, Python | MIT, Electron/JS | MIT or Apache-2.0, Rust |
| Stars (2026-12-19) | ~31.3k | ~5.8k | ~3.5k |
| Platforms | macOS main; Win/Linux preview | macOS/Windows/Linux | Linux/macOS/Windows |
| Model sources | Any (OpenAI, Anthropic, Gemini, OpenRouter, Ollama, vLLM, ChatGPT via Codex CLI) | ChatGPT account, API key, Ollama + Whisper offline | Any, plus MCP for coding agents |
| Distinguishing feature | Fastest to try, acts while you talk | Most access options, 74 UI languages | Smallest binary, local-only confirm gate |

## Which one to pick

- **Mac user who wants the closest feel to Skydive:** Freefall.
- **Windows, or want to skip keys during setup:** Opensky.
- **You already drive Claude Code / Codex / Cursor and want the agent to reach the desktop:** DeskDive via MCP.

All three are self-reported benchmarks with no independent verification, and all three were created less than a week ago — expect breaking changes. They also all need screen recording and microphone permissions, so either pick a local-model path or limit sharing to one app window.

If you bring your own key, any OpenAI-compatible endpoint works. [Poixe AI](https://poixe.com/pricing) exposes 185 models on one key at `https://api.poixe.com/v1` (list prices at 20% off, $5 minimum top-up) and the Anthropic-compatible base at `https://api.poixe.com` — the same base URL a BYO-key desktop agent asks for. It does not ship a Skydive-style desktop product itself.

## Sources

- OpenAI, "Meet Skydive" (December 14, 2026): https://openai.com/index/meet-skydive/
- ChatGPT Learn, "Skydive" (accessed 2026-12-19): https://learn.chatgpt.com/docs/features/skydive
- Freefall repo: https://github.com/walidboulanouar/freefall
- Opensky repo: https://github.com/saadkamal/opensky
- DeskDive repo: https://github.com/lymvista/DeskDive
- GitHub API star counts, queried 2026-12-19
- Poixe AI pricing and model list (checked 2026-12-19): https://poixe.com/pricing and https://api.poixe.com/v1/models
