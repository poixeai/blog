---
title: "TinkerBench results: GPT-6.3 Astra leads at 31.4, and the best agents fine-tune a small model to run 29x cheaper (December 2026)"
pubDatetime: 2026-12-19T19:12:00Z
modDatetime: 2026-12-19T19:12:00Z
description: "Thinking Machines' TinkerBench (December 18, 2026) gives an agent $250 of Tinker credits and asks it to fine-tune a small model for one task. GPT-6.3 Astra leads at 31.4, Claude Fable 5.2 and Opus 5.5 follow; Artificial Analysis' independent board has Astra at 30.5. Full score table, what Pareto lift means, and what the trainer models cost on Poixe AI."
tags: [tinkerbench, benchmark, fine-tuning, thinking-machines, poixe]
draft: false
ogImage: "../../../assets/images/blog/tinkerbench-cover.png"
---

![Artificial Analysis TinkerBench-AA leaderboard: GPT-6.3 Astra (max) 30.5, Claude Fable 5.2 (max) 27.2, Claude Sonnet 5.5 (max) 24.5, Claude Opus 5.5 (max) 23.8, Gemini 4 Neon (xhigh) 23.4](../../../assets/images/blog/tinkerbench-cover.png)

*Artificial Analysis' independent TinkerBench-AA board (chart from the AA article, December 18, 2026): GPT-6.3 Astra (max) 30.5, Claude Fable 5.2 (max) 27.2, Gemini 4 Neon (xhigh) 23.4.*

Most agent benchmarks ask a model to do the work. TinkerBench, published by Thinking Machines Lab on December 18, 2026, asks something different: can an agent pick a small open-weight model, prepare the data, build an eval and run the fine-tuning itself so that a cheaper model does the work instead? It is a benchmark of agents doing machine-learning engineering, scored on the quality and cost of the model they produce.

The headline results: on Thinking Machines' own board, GPT-6.3 Astra tops out at 31.4, Claude Fable 5.2 is second at 28.7, Claude Opus 5.5 third at 26.9. On the independent TinkerBench-AA board hosted by Artificial Analysis, GPT-6.3 Astra (max) leads at 30.5 and Claude Fable 5.2 (max) is on 27.2. The lab's summary is that the best agents improve task performance by about 30% and the fine-tuned model then completes the task at roughly 1% of a frontier model's inference cost.

## How one TinkerBench task works

There are 20 tasks, developed with Proximal: 10 are public on GitHub, Harbor Hub and Hugging Face, and 10 stay private with Thinking Machines and Artificial Analysis. Each task hands the agent a use case, raw data and a fixed budget of $250 in Tinker credits. The agent then:

1. picks an open-weight base model from the provided list,
2. converts the raw data into training data,
3. builds an eval to measure progress,
4. fine-tunes the model on Tinker (a LoRA in the SVG example), and
5. submits a checkpoint.

A hidden test set then grades the checkpoint on both quality and inference cost. Tasks run without internet access to limit contamination. Examples include classification, knowledge extraction, forecasting, support agents, predicting time series such as weather or page views, and redrawing a picture as SVG code.

## What the score means

The score is a **Pareto lift** from 0 to 100. It measures how far the fine-tuned model pushes past the performance-versus-cost frontier of the untrained models. Thinking Machines normalises it against a hypothetical model that is perfectly capable and 1,000× cheaper: 0 means no gain over the off-the-shelf models, 100 means perfect quality at one-thousandth of the task's cost limit. The reported numbers are averages over three runs, each with a $250 Tinker budget.

## The Thinking Machines board

| Trainer model (harness) | Score | Perf. gain | Cost cut | Tinker $ | Inference $ | Total |
|---|---|---|---|---|---|---|
| GPT-6.3 Astra (Codex 0.163.0) | 31.4 | +28.2 | 29× | 242 | 32 | 274 |
| Claude Fable 5.2 (Claude Code 2.1.154) | 28.7 | +27.9 | 23× | 232 | 131 | 363 |
| Claude Opus 5.5 (Claude Code) | 26.9 | +25.5 | 19× | 224 | 36 | 260 |
| GPT-6.2 Astra (Codex 0.163.0) | 24.6 | +21.5 | 19× | 247 | 30 | 277 |
| Gemini 4 Neon (Antigravity 1.5.27) | 24.2 | +23.5 | 18× | 237 | 36 | 273 |
| GPT-6.2 Sol (Codex 0.163.0) | 19.7 | +15.5 | 17× | 218 | 9 | 227 |
| Gemini 4 Carbon (Antigravity 1.5.27) | 18.2 | +18.4 | 12× | 207 | 46 | 253 |
| Claude Haiku 5.5 (Claude Code) | 16.5 | +11.2 | 13× | 158 | 3 | 161 |
| Kimi K3.1 Pro (Kimi Code 2.10.0) | 12.4 | +6.0 | 12× | 108 | 21 | 129 |
| Amazon Ergo 1.0 (OpenCode 2.5.1) | 11.4 | +6.6 | 10× | 186 | 4 | 190 |
| Claude Sonnet 5 (Claude Code) | 11.2 | +5.2 | 10× | 192 | 34 | 226 |
| DeepSeek V4.1 Flash 1214 (OpenCode 2.5.1) | 11.1 | +6.0 | 15× | 97 | 1 | 98 |
| Inkling 2 Small (OpenCode 2.5.1) | 11.0 | +3.9 | 11× | 145 | 1 | 146 |

*Thinking Machines' expanded results (Table in the December 18 post). "Total" is Tinker spend plus agent inference spend per run, added here from the two published columns.*

Two patterns stand out. Spending the full budget did not decide the ranking — GPT-6.3 Astra used $242 of its $250 and finished in 6.5 hours, while Claude Fable 5.2 spent $232 on Tinker but $131 on its own inference and took 14.9 hours. And the fine-tuned models were, in the lab's words, "between 10–218× less expensive on inference" while scoring "similar to the best closed-source models."

## The independent board: Artificial Analysis

Artificial Analysis ran the full 20-task set with its own Stirrup harness — two runs per task instead of three, a $250 budget and a 22-hour limit — and says its numbers are not directly comparable with Thinking Machines'. Its findings:

- GPT-6.3 Astra (max) 30.5, Claude Fable 5.2 (max) 27.2, and Gemini 4 Neon (xhigh) 23.4 as the best model outside OpenAI and Anthropic. Claude Sonnet 5.5 (max) lands at 24.5 and Opus 5.5 (max) at 23.8, ahead of Neon.
- On average, the models Astra fine-tuned were about 25× cheaper to run than the untrained starting model and scored about 25 points higher on a 0–100 quality scale.
- In 40% of runs, open-weight agents submitted a checkpoint that was *lower* quality than the base model but cheaper, which still earned a positive score in 88% of those cases. Among the top five models only about 10% of runs ended below the baseline.
- The top OpenAI, Anthropic and Google models started from the same base model, Inkling 2 Mini, in 70% of runs, while open-weight agents picked more varied bases.
- Budget use ranged from Grok 4.7 spending 23% of its per-task budget to Gemini 4 Neon spending 92%. Astra spent about $63 less on Tinker per task than Neon and still scored 7 points higher.
- On the SVG-reconstruction task, Astra ran for nearly 10 hours and ended with roughly a 20× cost reduction and 62% higher SVG quality than the base Inkling 2 Mini model.

![Artificial Analysis TinkerBench-AA: base model choice mix (top) and Pareto lift score versus Tinker spend per task (bottom)](../../../assets/images/blog/tinkerbench-2.png)

*Which open-weight base models agents chose, and what each scored per dollar of Tinker spend (chart from the Artificial Analysis article, December 18, 2026).*

Thinking Machines also tested whether more money helps: three models on four tasks with budgets from $10 to $1,000 improved as the budget grew. The lab's pitch is that agents let more people fine-tune, ending with "many custom, expert models, built by the people who need them."

## What this costs if you buy tokens on a relay

One thing to keep separate: Tinker credits pay for training, and the agent's own tokens pay for the loop around it — exploring the task, writing data scripts, running evals. Thinking Machines reports both, and the agent inference column is the part a Poixe AI key can cover, because the trainer models on the board are mostly models a relay already resells.

Checked on 2026-12-20 at Poixe AI: 186 models on `/v1/models`, about 106 free, list price × 0.8, $5 minimum top-up. The trainer models that are on Poixe:

| Trainer model ID on Poixe | Poixe per 1M (in / out) | 100K in + 10K out |
|---|---|---|
| `claude-haiku-5-5` | $0.08 / $0.40 | $0.012 |
| `claude-sonnet-5` | $2.40 / $12.00 | $0.360 |
| `claude-sonnet-5-5` | $1.60 / $8.00 | $0.240 |
| `claude-opus-5-5` | $3.20 / $16.00 | $0.480 |
| `claude-fable-5-2` | $6.40 / $32.00 | $0.960 |
| `gemini-4-neon` | $2.40 / $12.00 | $0.360 |
| `gemini-4-carbon` | $3.20 / $16.00 | $0.480 |
| `gpt-6.2-sol` | $1.60 / $8.00 | $0.240 |
| `gpt-6.2-astra` | $6.40 / $32.00 | $0.960 |
| `gpt-6.3-astra` | $6.40 / $32.00 | $0.960 |
| `grok-4.7` | $1.60 / $4.80 | $0.208 |
| `deepseek-v4-flash` | $0.24 / $0.96 | $0.034 |

Missing from Poixe on 2026-12-20: Amazon Ergo 1.0, Kimi K3.1 Pro (Poixe carries `kimi-k3`), DeepSeek V4.1 Flash 1214 (Poixe carries `deepseek-v4-flash`), and nearly all the open-weight base models the agents trained on — Inkling 2 Mini, Inkling 2 Small, Qwen3.5/3.6, Qwen3.8 and Nemotron 3.5 are absent, with `gpt-oss-120b` the exception. Tinker itself is not sold through Poixe, and a checkpoint you fine-tune is not a model a relay serves; that part stays on your own infrastructure or Tinker's.

So the realistic setup today is: run the training loop with Claude Code, Codex or OpenCode pointed at a relay, pay Tinker separately for training, then serve the resulting small model yourself. Whether that pays off depends on how much of a task repeats — the benchmark's own argument is that a team pays once to train and then serves a model that is 10–218× cheaper per task.

## Caveats

TinkerBench results are vendor-run on one side and partner-run on the other, with different harnesses (Codex, Claude Code, Antigravity, Kimi Code, OpenCode), different run counts and a single $250 budget per task. Scores sit between 11 and 31 on a 0–100 scale, so "31.4" is not "31% correct" — it is a normalised distance from the untrained frontier. The 10 public tasks can be re-run; the other 10 cannot yet.

## Sources

- [Thinking Machines — TinkerBench: Measuring Agent Performance on Fine-Tuning Tasks](https://thinkingmachines.ai/news/tinkerbench/) (December 18, 2026: task design, Pareto lift definition, expanded results table, budget experiment, 10–218× inference cost claim)
- [Artificial Analysis — TinkerBench-AA: how well AI agents fine-tune off-the-shelf models for real-world tasks](https://artificialanalysis.ai/articles/tinkerbench-aa) (December 18, 2026: scores, harness, budget-use and base-model stats; checked 2026-12-20)
- [thinking-machines-lab/tinkerbench on GitHub](https://github.com/thinking-machines-lab/tinkerbench) and the [GitHub API](https://api.github.com/repos/thinking-machines-lab/tinkerbench) (Apache-2.0, Python, created 2026-12-18, 21 stars; checked 2026-12-20)
- [Poixe AI models](https://api.poixe.com/v1/models) and [Poixe pricing](https://poixe.com/pricing) (186 models, ~106 free, ×0.8, $5 minimum; checked 2026-12-20)
- Related on this blog: [OpenAI fine-tuning API shutdown](/blog/posts/en/openai-fine-tuning-api-shutdown/), [AA Intelligence Index v5.1](/blog/posts/en/aa-intelligence-index-v5-1/), [cheapest LLM API for coding](/blog/posts/en/cheapest-llm-api-for-coding/)
