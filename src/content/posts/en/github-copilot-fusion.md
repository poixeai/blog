---
title: "GitHub Copilot Fusion: how it picks a model (or three) and what it costs (December 2026)"
pubDatetime: 2026-12-18T16:10:00Z
modDatetime: 2026-12-18T16:10:00Z
description: "Copilot Fusion is a runtime model router: you pick Fusion instead of a model, and it decides between one model, a draft-and-judge cascade, or parallel critics. GitHub's own numbers: 58% cheaper and 41% less energy than Opus 5.5 Max with Claude Code on Terminal-Bench 4.1."
tags: [github-copilot, coding-agent, model-routing, news]
draft: false
ogImage: "../../../assets/images/blog/github-copilot-fusion-cover.jpg"
---

![GitHub Copilot Fusion model picker with effort level set to High](../../../assets/images/blog/github-copilot-fusion-cover.jpg)

*GitHub's official header image for Copilot Fusion: the model picker with Fusion enabled and effort level set to High.*

On December 15 GitHub streamed Copilot Day, and its follow-up Q&A landed on the GitHub Blog on December 17. The headline feature is **GitHub Copilot Fusion**, a router that sits where the model picker normally is: you choose Fusion instead of a model, and GitHub decides which model — or models — handles each request.

Here is how the routing actually works, the effort levels, the numbers GitHub published, and the limits that matter before you switch your team to it.

## Three execution patterns

For each request, Copilot Fusion looks at what the task needs (reasoning, code generation, debugging, tool use) and picks the cheapest approach that still meets the quality bar for the effort level you chose. It also checks each model's real-time health and availability before routing.

| Pattern | What happens |
|---|---|
| **Single** | One model does the work. Most requests run this way. |
| **Cascade** | An efficient model writes a draft, a judge accepts it or escalates to a stronger model. |
| **Critique** | One model drafts, several models review it in parallel, and the first model revises. Reviewers point out problems but never edit the draft. |

The pattern is chosen per prompt, so two prompts in the same conversation can use different patterns. GitHub says choosing the pattern is lightweight, and Fusion only adds model calls when a task warrants them. After the answer arrives, hover over the effort level name to see which models were used.

![GitHub Docs: About GitHub Copilot Fusion](../../../assets/images/blog/github-copilot-fusion-2.png)

*GitHub Docs, "About GitHub Copilot Fusion" (captured 2026-12-18): "You select Copilot Fusion in the model picker, but you aren't selecting a specific model."*

## Effort levels

| Level | Priority | Typical use |
|---|---|---|
| **Fusion Standard** | Balances cost, quality and latency | Everyday work; Fusion picks one model per task |
| **Fusion High** | Balanced orchestration with moderate token savings | Bigger, well-scoped coding tasks, fixing a complex bug, changes across several files |
| **Fusion Max** | Frontier capability while still considering token efficiency | Deep reasoning and the most thorough analysis |
| **Fusion Fast** | Only for scenarios that require fast models | Not selectable; VS Code inline chat only |

Fusion is generally available in VS Code, Visual Studio, JetBrains IDEs, Copilot CLI, the Copilot app, the cloud Copilot on github.com, and GitHub Mobile. It's part of Copilot on every plan (per the GitHub Blog post) — though the docs note it won't appear in the model picker at all if none of the models it wants are available to you.

## What it costs, in GitHub's own numbers

There is no separate charge for Fusion. You pay each model it calls at that model's standard rate. Fusion High and Fusion Max can call more than one model for one task, so they can burn more AI credits than Standard. Through December 31, 2026, GitHub is giving paid plans 30% off Fusion model usage.

The savings claim comes from an analysis with Microsoft's AI for Good Lab on **Terminal-Bench 4.1**: 66 tasks, five attempts per configuration, 330 attempts per agent, averaged over all attempts including failures.

| Per attempt on Terminal-Bench 4.1 | Copilot Fusion Max | Claude Code + Opus 5.5 Max | Claude Code + Kimi K3.1 Pro (best open-weight) |
|---|---|---|---|
| Success rate | 71.2% (235/330) | 65.8% (217/330) | 59.7% (197/330) |
| Average cost | $6.02 | $14.30 | $3.29 |
| Estimated energy | 471 Wh | 800 Wh | 258 Wh |

Compared with the runner-up, Fusion Max cost **58% less** and used an estimated **41% less energy** — 18 more successful attempts as well. Energy figures are modeled from token usage, not measured from telemetry, and error bars allow 36–46% savings.

Where the savings came from:

| Average tokens per attempt | Copilot Fusion Max | Opus 5.5 Max + Claude Code |
|---|---|---|
| Fresh input tokens | 557,075 | 744,202 |
| Cached input tokens | 9,852,386 | 23,332,368 |
| Output tokens | 261,396 | 269,135 |
| Total tokens | 10,670,857 | 24,345,704 |

Fusion Max used **56% fewer tokens** in total while generating only 3% fewer output tokens. Across 37,447 requests, lower-cost models wrote nearly two-thirds of its output, and GitHub puts about two-thirds of the energy saving down to that model mix rather than token counts. On the Artificial Analysis Coding Agent Index, GitHub says Fusion Max used about half the tokens and about 40% less time per task than Claude Code with Opus 5.5 Max.

## Code review: Adaptive effort is now the default-in-waiting

The same post details code review changes that affect the same credit budget. **Adaptive review effort** is generally available: it weighs each pull request's complexity and risk and reviews at Lite, Balanced, or Max, never above the ceiling your enterprise, org or repo sets, and every review shows the level it picked.

| Level | Average estimated AI credits per review |
|---|---|
| Lite | $0.25 |
| Balanced | $1.50 |
| Max | $10 |

Max runs independent passes with models from different providers and reconciles them into one review. Adaptive becomes the default review effort wherever no other setting picks one on **January 14, 2027**. Automatic reviews at Adaptive effort are 30% off through December 31, 2026. Secret protection AI scan, dependency vulnerabilities and license compliance are now GA — all off by default, all adding credits.

## Local models, and the limits

Local models are in public preview and only usable at Fusion Standard. On Windows, Fusion can route to MAI Code 1.1 Flash installed locally; in Copilot CLI, a local Qwen3.8 Flash Next via a provider such as Ollama (the model has to show up as `qwen3.8-flash-next-local`). You have to switch on experimental features first: `copilot --experimental` or `/experimental on`, or "Local model auto routing" under Settings → Experimental in the app.

A few limits are worth knowing before you hand a team over:

- Fusion only picks from models your plan includes and your org allows. An enterprise admin can disable a model for Fusion without disabling it everywhere; if a model Max requires is off, Max disappears from the picker.
- Fusion has no context window of its own. Each step runs under the limit of the model running it; the number shown for Fusion is a conservative pick based on the smallest model it uses.
- Fusion runs separately from subagents and doesn't start them. If Fusion throws a draft away, file edits the draft already made are not undone automatically — review changes before committing.
- The model pool and execution patterns can change over time. GPT-6.3 Astra is generally available in GitHub Copilot, including in Fusion.

## If you would rather pick the model yourself

Copilot Fusion optimizes for you staying inside GitHub's ecosystem and its AI credits. If your workflow is API-first — scripts, n8n, Claude Code, Codex CLI — the alternative is routing through an aggregator yourself. Poixe AI lists 185 models (106 of them free, checked 2026-12-18), including GPT-6.3 Astra at 0.8× official list price ($6.40 input / $32 output per million tokens after the discount), plus Claude, Gemini, Qwen and DeepSeek behind one key, with a $5 minimum top-up. That gives you the same "one key, many models" idea without a subscription in front of it.

## Sources

- GitHub Blog, [How GitHub Copilot Fusion picks a model, and other questions from GitHub Copilot Day](https://github.blog/ai-and-ml/how-github-copilot-fusion-picks-a-model-and-other-questions-from-github-copilot-day/) (December 17, 2026)
- GitHub Blog, [How GitHub Copilot Fusion can save energy on coding agent tasks](https://github.blog/ai-and-ml/github-copilot/how-github-copilot-fusion-can-save-energy-on-coding-agent-tasks/) (December 15, 2026)
- GitHub Docs, [About GitHub Copilot Fusion](https://docs.github.com/en/copilot/concepts/models/copilot-fusion)
- Poixe AI: `GET https://api.poixe.com/v1/models`, `backend.poixe.com/api/tool/model_statistics`, `backend.poixe.com/api/tool/price_v2` (checked 2026-12-18)
- Related on this blog: [GitHub Copilot vs Claude Code cost math](/blog/posts/en/github-copilot-vs-claude-code-cost/), [GPT-6.3 Astra API](/blog/posts/en/gpt-6-3-astra-api/)
