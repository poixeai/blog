---
title: "antirez's ds4 (DwarfStar): run DeepSeek V4 Flash locally, and point Codex CLI or Claude Code at it (2026)"
pubDatetime: 2026-12-21T13:50:00Z
modDatetime: 2026-12-21T13:50:00Z
description: "Salvatore Sanfilippo's ds4 engine hit 25k GitHub stars this week. What it runs on (Mac Metal, DGX Spark, Strix Halo), the real tokens-per-second numbers from the README, the local OpenAI/Anthropic-compatible server, and the client configs for Codex CLI, Claude Code, OpenCode and Pi."
tags: [deepseek, local-llm, inference, coding-agent, openai-compatible]
draft: false
ogImage: "../../../assets/images/blog/ds4-dwarfstar-deepseek-v4-flash-cover.png"
---

![The antirez/ds4 repository on GitHub showing 25.2k stars](../../../assets/images/blog/ds4-dwarfstar-deepseek-v4-flash-cover.png)

*`antirez/ds4` on GitHub, 2026-12-21: 25.2k stars, 2.5k forks, no releases yet — build from source.*

Redis author Salvatore Sanfilippo ("antirez") has spent most of 2026 building a different kind of LLM runtime. **ds4**, also called **DwarfStar**, is a small native inference engine written in C that goes the other way from llama.cpp: instead of running every GGUF model, it is specialized for a short list — DeepSeek V4 Flash and V4.1 Flash, DeepSeek V4 PRO, GLM 5.2/5.3 and 5.3 Flash, Mistral 5 Nano/Flash, Qwen3.8 Flash Next, Qwen4-35B-A3B — and it ships its own GGUFs.

The repository surfaced on GitHub Trending in mid-December and showed **25,180 stars, 2,462 forks, 1,192 commits and 74 contributors** when queried on 2026-12-21 (MIT license, last push 2026-12-19). It has **no published releases** — you clone and `make`.

## What the README claims, and on what hardware

The goal is stated plainly: run a few excellent large models on hardware people can own. The supported backends:

| Backend | Hardware | Notes |
|---|---|---|
| Metal | Apple Silicon Macs, 64 GB for Qwen3.8 Flash Next, 96 GB+ for DeepSeek and GLM | Primary target; SSD streaming on smaller machines |
| CUDA | NVIDIA DGX Spark as the main goal, plus multi-GPU Ada/Lovelace cards such as L40S | An 8×L40S setup is quoted at about **126 t/s aggregate** with 16 sessions |
| ROCm | AMD Strix Halo (e.g. Framework Desktop) | Qwen3.8 Flash Next and other models with vision |

Two 128 GB Macs connected over RDMA can run 4-bit DeepSeek Flash or GLM 5.3 Flash with tensor parallelism; pipeline parallelism glues machines together to sum RAM.

The README also publishes its own speed table for **Qwen4-35B-A3B Q4** on three machines (first 8,192 tokens of *I promessi sposi*, 96 generated tokens, greedy, warm disk cache):

| Machine | Read prompt (t/s) | Generate (t/s) | With `--mtp` |
|---|---:|---:|---:|
| M5 Max, 40 GPU cores (Metal) | 1,832 | 69.2 | 79.3 |
| DGX Spark (CUDA) | 2,300 | 35.7 | 40.5 |
| Gorgon Halo, Radeon 8065S (ROCm) | 1,445 | 25.5 | 30.1 |

Those are the project's own baselines, not independent benchmarks. For DeepSeek V4 Flash Q2 on a 128 GB M5 Max, the README points at a recorded throughput chart in `speed-bench/` rather than a headline number.

## It is also a local API server

The part that matters for coding agents: `./ds4-server --ctx 32768` listens on `http://127.0.0.1:8000` and speaks four protocols — including the two your tools already use.

![DwarfStar SERVER.md API table: /v1/models, /v1/chat/completions, /v1/responses, /v1/completions, /v1/messages](../../../assets/images/blog/ds4-dwarfstar-deepseek-v4-flash-2.png)

*`docs/SERVER.md` in the ds4 repository, captured 2026-12-21. The server exposes OpenAI-style, Responses-style and Anthropic-style routes.*

| Endpoint | What it is for |
|---|---|
| `GET /v1/models` | Loaded model info and input/output modalities |
| `POST /v1/chat/completions` | OpenAI-style chat (tools, SSE streaming, reasoning separated) |
| `POST /v1/responses` | Responses-style requests and continuations |
| `POST /v1/completions` | Plain text completions |
| `POST /v1/messages` | Anthropic-style messages |

The repository's `docs/CLIENTS.md` gives copy-paste client configs. **Codex CLI** uses the Responses path:

```toml
[model_providers.ds4]
name = "DwarfStar"
base_url = "http://127.0.0.1:8000/v1"
wire_api = "responses"
stream_idle_timeout_ms = 1000000
```

then `codex --model deepseek-v4-flash -c model_provider=ds4`. **Claude Code** uses the Anthropic route with a shell wrapper:

```sh
unset ANTHROPIC_API_KEY
export ANTHROPIC_BASE_URL="http://127.0.0.1:8000"
export ANTHROPIC_AUTH_TOKEN="***"
export ANTHROPIC_MODEL="deepseek-v4-flash"
```

OpenCode gets an `@ai-sdk/openai-compatible` provider block in `~/.config/opencode/opencode.json`, and Pi gets a provider entry in `~/.pi/agent/models.json`. In all cases the client's context limit must stay at or below the server's `--ctx`, and output tokens count against it.

## The caveats, which the author states himself

- **Beta quality, fast changing.** The README says instabilities and regressions are possible despite a QA run before each release.
- **Not a general GGUF runner.** It needs the GGUFs the project produces; a generic quant file from elsewhere is not supported.
- **Model support is opportunistic.** A model can be dropped when a better one arrives.
- **No auth or TLS.** The server binds to localhost by default; for anything internet-facing you add authentication and TLS yourself.
- **AI-built, openly.** The README includes an "AI full disclosure": the software is developed with strong assistance from coding agents, with humans leading ideas, testing and debugging.

## Local or API? Compare with the real numbers

If you do not own a 96–128 GB machine, the honest answer is to call the same model through an API. DeepSeek V4 Flash on Poixe AI is listed at **$0.30 / $1.19 per million input/output tokens** (price snapshot 2026-12-21), and the platform's 20% discount makes it roughly **$0.24 / $0.95**. At that rate, the cost of running a model locally for a month is mostly the electricity and the opportunity cost of a workstation that can hold the weights.

Where ds4 wins is clear anyway: offline use, data that cannot leave the machine, and unlimited experimentation with quantisation and steering. Where it does not: you want one stable endpoint for a team, billed per token, with no build step — that is what a relay like `https://api.poixe.com/v1` is for, and the client configs above work against it by changing one URL.

## Sources

- antirez/ds4 repository and README: https://github.com/antirez/ds4 (stars/forks queried 2026-12-21 via GitHub API)
- Server docs: https://github.com/antirez/ds4/blob/main/docs/SERVER.md
- Client setup docs: https://github.com/antirez/ds4/blob/main/docs/CLIENTS.md
- Models and memory requirements: https://github.com/antirez/ds4/blob/main/docs/MODELS.md
- Performance and benchmarking: https://github.com/antirez/ds4/blob/main/docs/PERFORMANCE.md
- Poixe AI model list and price snapshot queried 2026-12-21: https://api.poixe.com/v1/models , https://poixe.com/pricing
