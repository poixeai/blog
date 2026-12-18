---
title: "Gemini Helium: Google replaces Gemini 4 Hydrogen after five weeks, same $1.50/$7.50 (December 2026)"
pubDatetime: 2026-12-18T17:05:00Z
modDatetime: 2026-12-18T17:05:00Z
description: "Gemini Helium is Google's new fast model for high-volume work, taking over from Gemini 4 Hydrogen with 40% fewer output tokens, five thinking levels and the same $1.50/$7.50 price. Here is what changed, what it scores, and what it still can't do."
tags: [gemini, model-release, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/gemini-helium-cover.png"
---

![Gemini Helium official launch cover from Google](../../../assets/images/blog/gemini-helium-cover.png)

*Official cover: Google blog, "Introducing Gemini Helium", 2026-12-18.*

Google shipped **Gemini Helium** on 2026-12-18, about five weeks after launching Gemini 4 Hydrogen — and immediately made Helium its replacement for Hydrogen in the Gemini app. The model ID drops the generation number: it is `gemini-helium`, not `gemini-4-helium`. Google is simplifying naming for current models, so expect more of these bare names.

The pitch is not "smarter than the frontier models." It is the opposite: Helium is a fast, cheap model meant to run under a bigger planner (Gemini 4 Neon or Carbon) as a worker, in parallel subagents, and in high-volume coding.

## Price: unchanged, and that's the point

| Per 1M tokens (standard) | Gemini Helium | Gemini 4 Hydrogen |
|---|---|---|
| Input | $1.50 | $1.50 |
| Output (incl. thinking tokens) | $7.50 | $7.50 |
| Context caching | $0.075 | $0.075 |
| Free tier | Yes (data used to improve products) | Yes (same) |

Same prices as Hydrogen. The savings come from using fewer tokens: at default thinking, Google says Helium matches Hydrogen's top intelligence score while using **over 40% fewer output tokens**. In its internal live coding tests, estimated cost dropped 20–30% at medium thinking, and coding turns finished up to twice as fast at xhigh. Google also reports **40% fewer developer cancellations or reverts** of its edits compared with Hydrogen.

Caching is implicit only — explicit caching is not supported on Gemini 4 models, per the caching docs. The floor for a cached prefix is 4,096 tokens, with a 95% read discount on all tiers and no storage fee. Anything relying on explicit cache creation has to change.

## Specs and thinking levels

- **Context window:** 1,048,576 tokens, unified (input, thinking and output share one budget).
- **Max output:** 65,536 tokens per request by default, up to 1M from the shared window.
- **Thinking levels:** five — `minimal`, `low`, `medium`, `high` (default), `xhigh`. `minimal` is branded as "near-off thinking" and was reintroduced so latency-sensitive routing workloads can move off older Flash models.
- **Modalities in:** text, image, video, audio, documents (PDF, Office, OpenDocument). **Out:** text only.
- **Inputs by default:** unspecified video parts now default to automatic processing — short clips go static, long recordings go agentic (up to 88% token savings on long videos, according to the docs), and background jobs fall back to static unless you set `processing: "auto"`. PDFs default to rendered 288 DPI page images instead of extracted text; you can ask for both.
- **Works:** function calling, structured outputs, code execution, computer use, file search, Google Search and Maps grounding, Batch, Flex and Priority inference.
- **Does not:** image generation, audio generation, Live API.

## Benchmarks (Google's numbers)

The official launch page and model card put Helium ahead of Hydrogen almost everywhere, with one exception on the table Google itself published:

| Benchmark | Gemini Helium | Gemini Hydrogen | Note |
|---|---|---|---|
| Artificial Analysis Intelligence Index v5.1 | 55 (xhigh) | 50 | Behind only larger frontiers |
| SWE-sweep (mini-SWE) | 9.1% | 5.3% | Repository bug fixing |
| SWE-sweep (Antigravity CLI, parallel subagents) | 18.9% | 13.5% | |
| Terminal-Bench 4.1 (cheating-adjusted) | 60.0% | 59.7% | Claude Sonnet 5.5 scored 63.9% |
| AutomationBench v1.5 | 52.0% | 44.0% | Zapier's benchmark |
| HLE-Diamond | 64.7% | 58.8% | xhigh |
| Agents' Last Exam v1.1 | 74.3% | 67.3% | |
| GraphWalks (256k–1M) | 86.8% | 58.5% | Long-context accuracy |

![Gemini Helium official evaluation table](../../../assets/images/blog/gemini-helium-2.png)

*Google's evaluation table from the launch post (first frame of the published chart), 2026-12-18.*

All of these are vendor-run or partner-run evaluations; nobody outside Google has reproduced them yet. Treat the gaps as directional.

## Where you can use it

- **Gemini API and AI Studio:** available on both free and paid tiers, through both `generateContent` and the Interactions API.
- **Gemini app:** replaces Hydrogen as the low-end model. Pro and Ultra users can pick it; free users get it through automatic model selection.
- **AI Mode in Search:** rolling out for Google AI Pro and Ultra subscribers.
- **Google Antigravity and Gemini for business:** available today. Google suggests pairing Helium with Gemini 4 Neon, which plans and coordinates while Helium does parallel worker tasks.
- **Google Cloud:** per The Next Web, the model is for now limited to verified enterprise customers in some regions.

## If you use a relay like Poixe

As of 2026-12-18 17:00 UTC, **Poixe does not list `gemini-helium` yet** — its `/v1/models` returns 185 models, including `gemini-4-hydrogen`, `gemini-4-neon` and `gemini-4-argon`, but no Helium. On Poixe, `gemini-4-hydrogen` is billed at official price × 0.8, so $1.20 input / $0.06 cache / $6.00 output per 1M tokens; when Helium lands it has the same list price as Hydrogen, so the same math should apply. Switching code over today means waiting for the relay to add the ID.

If you are on the official API, migration is a model string change: `gemini-helium`, with `thinking_level` set to the lowest level that meets your quality bar. Google recommends evaluating the levels with a high `max_output_tokens` first, because the limit covers both visible output and thinking tokens — hit it and you can get a truncated or empty reply while thinking tokens are still billed.

## Sources

- Google Blog, [Introducing Gemini Helium](https://blog.google/innovation-and-ai/models-and-research/gemini-models/introducing-gemini-helium/) (2026-12-18)
- Google AI Studio Docs, [What's new in Gemini Helium](https://aistudio.google.com/docs/whats-new-gemini-helium) (read 2026-12-18)
- Google AI Studio Docs, [Gemini Helium model page and pricing](https://aistudio.google.com/docs/models/gemini-helium) (read 2026-12-18)
- Gemini API Docs, [Models](https://ai.google.dev/gemini-api/docs/models) and [Context caching](https://aistudio.google.com/docs/caching) (read 2026-12-18)
- The Next Web, [Google replaces Gemini 4 Hydrogen with Helium after five weeks](https://thenextweb.com/news/gemini-helium-replaces-hydrogen-google) (2026-12-18)
- Poixe AI, [Pricing](https://poixe.com/pricing) and `GET https://api.poixe.com/v1/models` (checked 2026-12-18)
- Related on this blog: [Gemini 4 Argon deprecated / Carbon](/blog/posts/en/gemini-4-argon-deprecated-carbon/), [Gemini API free tier](/blog/posts/en/gemini-api-free-tier-2026/), [Gemini CLI + Poixe setup](/blog/posts/en/gemini-cli-poixe-ai-setup/)
