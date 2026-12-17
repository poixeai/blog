---
title: "Perplexity Hydra 1 Flash: open weights, $0.15/$0.50 per million tokens, and 4-agent teams that match Opus 5.5 on cost"
pubDatetime: 2026-12-17T10:12:00Z
modDatetime: 2026-12-17T10:12:00Z
description: "Perplexity released Hydra 1 Flash on December 16, 2026: a 321B-parameter MoE post-trained from GLM-5.3-Flash with multi-agent RL, MIT-licensed weights, 1M context and $0.15/$0.50 pricing on the Perplexity API. Benchmarks, caveats, and the CLI command to run a 4-peer research session."
tags: [perplexity, open-weights, multi-agent, news]
draft: false
ogImage: "../../../assets/images/blog/perplexity-hydra-1-flash-cover.png"
---

![Hugging Face model card for perplexity-ai/hydra-1-flash](../../../assets/images/blog/perplexity-hydra-1-flash-cover.png)

*The Hugging Face model card, captured 2026-12-17: "a 321B-parameter MoE model (8 of 288 experts active per token) post-trained from GLM-5.3-Flash with large-scale asynchronous reinforcement learning for single-agent and multi-agent web research."*

On **December 16, 2026**, Perplexity released **Hydra 1 Flash** — an open-weight research model trained so that several copies of itself can work one question as a team. The release ships the weights (MIT, FP8-GPTQ), a technical report, and a Rust harness on GitHub (Apache-2.0). It is the lab's first open-weight model, and the pricing is the part that will get copied.

## What Hydra 1 Flash actually is

| Item | Value |
|---|---|
| Base model | `zai-org/GLM-5.3-Flash`, 321B total parameters, 288 experts per layer, 8 active per token |
| Training | Pure RL post-training (rank-32 LoRA, CISPO, mixed-effort training), no supervision on inter-agent messages |
| Final run | About 212B trained tokens, 12,000 live-web sandboxes, 1,000 NVIDIA GB300 GPUs for roughly five days |
| Weights | MIT license, merged FP8-GPTQ |
| Context | 1,048,576 input tokens, up to 32,768 output tokens |

The trick is how the copies talk to each other. Peers share the same policy weights, write short JavaScript programs in a sandbox to run batched searches and parse pages, and coordinate asynchronously over a shared message board. One designated peer submits the final answer. During training, the harness proxied external web calls through a hosted service that handled credentials and cost accounting, and stripped results from task-blocked hosts to prevent answer leakage.

## Price and where to call it

Perplexity's changelog lists `perplexity/hydra-1-flash` on both the **Agent API and the Orchestrator API**, available at every usage tier, at **$0.15 per million input tokens, $0.50 per million output tokens, $0.03 cached input**. That is exactly the list price of the GLM-5.3-Flash base model — whose $0.00 promotional rate ended on December 16 as well.

Context is the other headline: 1,048,576 input tokens and 32,768 output tokens per response, enough for a long research trace in a single window.

## The benchmark numbers, with the fine print

Perplexity's own benchmark is **WANDR**, a wide-and-deep research task where each table row needs a cited source. From the technical report:

- Single agent, high effort: mean reward rises from **29.8% to 63.6%** as RL training scales to 212B trained tokens.
- At matched effort, single-agent Hydra scores **more than 35 points higher than GLM-5.3-Flash**, outscores Claude Sonnet 5.5, and matches **Claude Opus 5.5 at a lower cost per task**.
- Team size is a second scaling axis. At high effort, going from 1 to 4 peers raises the score from **65.5% to 80.6%** while cutting **modeled** latency from **97 to 69.3 minutes**. Teams of 8 and 16 reuse the 4-peer checkpoint with no extra training.
- The four-agent configuration is Pareto-optimal against Sonnet 5.5 and Opus 5.5, and Hydra beats GPT-6.2 Sol at lower cost.

Independent numbers come from Vals AI, running its own harness and retrieval tools. On **Legal Research Bench v2**, Hydra scored **55.77% at $0.09 per task** versus 47.60% at $0.23 for the base GLM-5.3-Flash — first among open-weight models as of December 16. On **Finance Agent v2.1** it scored 63.52% at $0.06 against 60.59% at $0.07 for the base.

Two caveats worth keeping. WANDR is Perplexity's own benchmark, and the latency and cost figures are **modeled**, not wall-clock: they price tokens, web tool calls and parallel time. And every peer's tokens and searches are billed, so a 4-peer team costs more per question than a single agent even when it finishes faster.

## The cost math against closed models

Per million tokens, input / output:

| Model | Price | 100K in + 10K out |
|---|---:|---:|
| Hydra 1 Flash (Perplexity API) | $0.15 / $0.50 | $0.020 |
| GLM-5.3-Flash (Perplexity API) | $0.15 / $0.50 | $0.020 |
| Claude Sonnet 5.5 (official) | $2.00 / $10.00 | $0.30 |
| Claude Sonnet 5.5 (Poixe, 8.0 折) | $1.60 / $8.00 | $0.24 |
| Claude Opus 5.5 (official) | $4.00 / $20.00 | $0.60 |
| Claude Opus 5.5 (Poixe, 8.0 折) | $3.20 / $16.00 | $0.48 |

At list price, the Opus 5.5 comparison is roughly **30×** Hydra's token cost on the same traffic, or 24× through a relay. Even a 4-peer Hydra team billing four times the tokens lands around $0.08 for that request — which is the argument Perplexity is making.

## Running it yourself

![GitHub repository page for perplexityai/hydra](../../../assets/images/blog/perplexity-hydra-1-flash-2.png)

*The harness repo, captured 2026-12-17: "An asynchronous multi-agent reinforcement learning system for research," Apache-2.0, Rust CLI.*

```bash
cargo install --locked --git https://github.com/perplexityai/hydra.git hydra-harness
export PERPLEXITY_API_KEY=...

# interactive session, 4 peers (includes the coordinator)
hydra chat --model perplexity/hydra-1-flash --peers 4 --allow-shell

# one-shot question
hydra run --model perplexity/hydra-1-flash --peers 4 --allow-shell \
  "Compare the Voyager 1 and 2 launches and verify the dates with NASA."
```

The README requires Rust 1.95+ on macOS or Linux, warns that `--allow-shell` lets agents run commands with your permissions, and recommends a Docker sandbox. Useful flags: `--no-search` disables web search, `--steps` caps steps per peer, `--max-tokens` caps tokens per response. You can also serve the FP8 weights locally with vLLM or SGLang and point the CLI at an OpenAI-compatible endpoint.

## Can you call it through Poixe AI yet?

No — not as of **2026-12-17**. `GET https://api.poixe.com/v1/models` returns 186 IDs, and none contain `hydra` or `glm`; the catalog has no GLM family at all right now. If you want Hydra today, you need a Perplexity API key or your own GPUs. For everything else on the catalog, one relay key still covers Claude, GPT and Gemini models at 8.0 折 from a $5 top-up — see the [OpenAI API in China](https://poixeai.github.io/blog/posts/en/openai-api-china/) setup or the [base URL guide](https://poixeai.github.io/blog/posts/en/poixe-base-url-guide/).

## Sources

- Hugging Face — perplexity-ai/hydra-1-flash model card: https://huggingface.co/perplexity-ai/hydra-1-flash
- Technical report — Hydra: Scaling Multi-Agent Reinforcement Learning for Research: https://r2cdn.perplexity.ai/research/perplexity-hydra-1.pdf
- Perplexity changelog (Hydra 1 Flash on Agent and Orchestrator API, pricing, 1M context): https://docs.perplexity.ai/changelog
- Perplexity blog — Hydra: Scaling multi-agent reinforcement learning for research (Dec 16, 2026): https://www.perplexity.ai/hub/blog/hydra-multi-agent-rl-for-research
- GitHub — perplexityai/hydra (harness, CLI, flags, Apache-2.0): https://github.com/perplexityai/hydra
- Poixe AI model list: https://api.poixe.com/v1/models (186 models, checked 2026-12-17)
- Anthropic API pricing (Opus 5.5, Sonnet 5.5): https://platform.claude.com/docs/en/about-claude/pricing
- Poixe AI pricing (8.0 折): https://poixe.com/pricing
