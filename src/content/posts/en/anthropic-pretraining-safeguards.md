---
title: "Anthropic will block Claude pretraining research starting with its next Opus model (December 2026)"
pubDatetime: 2026-12-19T07:10:00Z
modDatetime: 2026-12-19T07:10:00Z
description: "Anthropic says its next Opus model will refuse LLM pretraining work — training data, tokenizers, architectures, optimizers and scaling — for all users by default, with visible blocks and a fallback to earlier Claude models. Here is what the Dec 18 post actually says."
tags: [anthropic, claude, ai-safety, news]
draft: false
ogImage: "../../../assets/images/blog/anthropic-pretraining-safeguards-cover.png"
---

![Anthropic: Expanding our safeguards on AI research (Dec 18, 2026)](../../../assets/images/blog/anthropic-pretraining-safeguards-cover.png)

*The announcement page (anthropic.com/news/expanding-safeguards-ai-research, captured 2026-12-19).*

On December 18, 2026, Anthropic co-founder and Responsible Scaling Officer Sam McCandlish published a post titled *Expanding our safeguards on AI research*. It contains one concrete policy change and one disclosure about how Claude models are already being trained.

The policy: **starting with Anthropic's next Opus model, Claude will refuse work on LLM pretraining** — training data, tokenizers, model architectures, optimizers and scaling at every model size. The disclosure: since Claude Fable 5.2 launched in November, Anthropic has been training released models so they improve more slowly at AI research and development. Both measures aim to keep released models from moving substantially beyond Claude Opus 5.5 at LLM research.

No release date for the next Opus model was given.

## What gets blocked, and how

| Item | Detail |
|---|---|
| Starts with | Anthropic's next Opus model |
| Blocked on day one | LLM pretraining data, tokenizers, model architectures, optimizers, scaling (all sizes) |
| Not blocked yet | Most reinforcement learning and kernel work |
| Who is affected | All users by default, including researchers and enterprises |
| What users see | Visible blocks; blocked work falls back to an earlier Claude model in Anthropic's apps |
| API developers | Must opt in to the fallback |
| Out of scope | Coding, and ML on non-LLM models (financial, recommendation, fraud) |
| Internal models | Anthropic's own research models carry no such limits |

Anthropic says the blocks apply to everyone by default for two reasons: it often cannot tell who is behind a request, and a useful algorithmic finding spreads fast. A compute multiplier published by a startup in the morning could be in use at labs worldwide by the afternoon. The company concedes the blocks "won't be perfect" and will flag some legitimate work and unrelated requests; it says it is working on accuracy.

## The real target: compute multipliers

The post's argument turns on **compute multipliers** — algorithmic improvements that let a model be trained to the same capability with fewer chips. A medium-sized one can halve the compute needed; multipliers compound, so three separate 2× improvements divide compute by eight.

Chips can be export-controlled because they come from a handful of fabs. Algorithms cannot. They travel through papers, leaks, code and job changes, and once shared cannot be recalled. McCandlish writes that a compute multiplier that once took a human team over a year to find might now be found by a frontier model in hours.

He lists three risks if anyone with a Claude account can hunt for them:

1. **Dangerous models spread** — safety training on the hosted model does not help if the model helps you build a new one that refuses nothing.
2. **Progress outpaces control** — each multiplier makes a more capable model, which can find more multipliers, a loop Anthropic and Dario Amodei have called dangerous to run without human oversight.
3. **China catches up** — McCandlish says US labs are rarely more than 6–12 months ahead of the best Chinese models, and that lead rests on chips and algorithms. Anthropic already runs distillation defenses; blocking multiplier discovery closes the other door.

## The training changes, in numbers

Anthropic disclosed the training changes quietly when Claude Fable 5.2 launched in November, and McCandlish admits the company did not detail them at the time. Unlike the request blocks, these changes are baked into the model and limit what Claude knows about pretraining methods, architectures and kernels — rather than altering how it behaves.

Anthropic published two internal evaluations of Fable 5.2 against a version trained without the changes:

| Metric | Fable 5.2 with changes | Without changes |
|---|---|---|
| Honesty (Elo) | 1,137 | 1,118 |
| "No wrong fact stated" | 86.7 | 87.3 |
| Coding / ML benchmarks | Within noise | Within noise |

Anthropic also addresses a June 2026 incident: a safeguard that silently weakened Claude's responses, which the company later changed to a visible fallback. McCandlish calls the invisible trigger "the wrong choice" and stresses the training changes are not triggered by specific prompts.

## What about Anthropic's own models?

The obvious objection: internal research models have no such limits. Anthropic's answer is that the danger is in spread. When its own models find a compute multiplier, Anthropic can guard it, test the resulting models and slow down. When a released model hands one to someone else, it cannot. The company says the limits carry commercial costs and expects them to be unpopular.

Related voluntary steps mentioned in the post: Anthropic delayed its next major pretraining run by at least six weeks, is testing a 14-day waiting period before using new frontier models on capabilities research, and supports laws requiring 60–90 day waiting periods for all frontier developers.

## What this means if you use Claude through an API

- **Existing models keep working.** The baseline named in the post is Claude Opus 5.5; on Poixe AI the current Claude lineup includes `claude-opus-5-5`, `claude-sonnet-5-5`, `claude-fable-5-2` and `claude-haiku-4-5`, all billed at 80% of official list prices.
- **Blocks only start with the next Opus.** No date has been announced, and the post does not say whether other model tiers follow.
- **API apps need to opt in.** The automatic fallback to an earlier model exists in Anthropic's own apps; developers calling the API have to enable it.
- **Ordinary coding work is unaffected in scope**, but if your team uses Claude for LLM training research, expect visible refusals and build the fallback into your pipeline.
- **Public endpoints can differ.** Anthropic's policy applies to requests hitting Claude models; whether a relay supports the opt-in fallback depends on the gateway and should be tested before you rely on it.

The full post is worth reading uncut — especially the "What about our own work?" section, which is the most candid part: Anthropic is asking the industry to accept a capability limit on released models that it does not accept on its internal ones.

## Sources

- Anthropic, *Expanding our safeguards on AI research* (Dec 18, 2026): https://www.anthropic.com/news/expanding-safeguards-ai-research
- Anthropic, December 2026 AI R&D risk update: https://www.anthropic.com/dec-2026-aird-risk-update
- Dario Amodei, *Pacing the frontier, part 2*: https://darioamodei.com/post/we-must-pace-the-frontier-part-2
- Anthropic distillation defenses: https://www.anthropic.com/news/distillation-defenses
- Poixe AI model list: https://api.poixe.com/v1/models (queried 2026-12-19) · pricing: https://poixe.com/pricing
